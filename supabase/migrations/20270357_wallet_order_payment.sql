-- 20270357 — الدفع من محفظة عثمان باي على الطلب، والإرجاع عند الإلغاء
--
-- المشكلة: المحفظة كانت معروضة في شاشة الدفع من غير أي دالة بتخصم من الرصيد.
-- العميل يختارها، الطلب يتسجل، ومفيش فلوس بتتحرك — يعني طلب مجاني.
--
-- الحل: دالة واحدة بتقفل صف العميل وتخصم وتكتب سطر في الـledger وتعلّم الطلب
-- مدفوع، كل ده في معاملة واحدة. الطلب نفسه مقفول بـ for update، والـledger
-- مفتاحه الأساسي هو رقم الطلب اللي جاي من التطبيق، فالتكرار أو إعادة المحاولة
-- مايخصموش مرتين.
--
-- والإرجاع: تريجر على orders — أول ما الطلب يتحول لـcancelled وكان مدفوع
-- بالمحفظة، الرصيد يرجع مرة واحدة بس (سطر الإرجاع نفسه هو اللي بيمنع التكرار).
--
-- آمن لو اتشغل أكتر من مرة.

-- الطلبات نفسها: القيد على payment_method كان بيسمح بـcash/card/fawry/wallet
-- بس، فطلب المحفظة كان بيترفض قبل ما يتكتب أصلاً (23514). بنعيد بناء القيد
-- بنفس القيم القديمة + osmanPay، فمفيش صف قديم بيتأثر.
alter table public.orders drop constraint if exists orders_payment_method_check;
alter table public.orders
  add constraint orders_payment_method_check
  check (payment_method in ('cash', 'card', 'fawry', 'wallet', 'osmanPay'));

alter table public.wallet_ledger drop constraint if exists wallet_ledger_kind_check;
alter table public.wallet_ledger
  add constraint wallet_ledger_kind_check
  check (kind in ('convert', 'qr_credit', 'order_payment', 'order_refund', 'adjust'));

create or replace function public.pay_order_with_wallet(
  p_order uuid,
  p_request_id text
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_customer uuid := auth.uid();
  v_order public.orders;
  v_balance numeric(12, 2);
  v_existing public.wallet_ledger;
begin
  if v_customer is null then
    return jsonb_build_object('ok', false, 'error', 'لازم تسجل دخول الأول');
  end if;
  if p_request_id is null or length(btrim(p_request_id)) < 8 then
    return jsonb_build_object('ok', false, 'error', 'رقم العملية مطلوب');
  end if;

  -- نفس العملية اتبعتت مرتين: نرجع نفس الإجابة بدل ما نخصم تاني.
  select * into v_existing from public.wallet_ledger where id = p_request_id;
  if found then
    return jsonb_build_object(
      'ok', true,
      'order_id', p_order,
      'balance_egp', v_existing.balance_after,
      'already', true
    );
  end if;

  select * into v_order from public.orders where id = p_order for update;
  if v_order.id is null then
    return jsonb_build_object('ok', false, 'error', 'الطلب مش موجود');
  end if;
  if v_order.user_id is distinct from v_customer then
    return jsonb_build_object('ok', false, 'error', 'الطلب ده مش طلبك');
  end if;
  if v_order.payment_method <> 'osmanPay' then
    return jsonb_build_object('ok', false, 'error', 'الطلب مش متسجل على المحفظة');
  end if;
  if v_order.status = 'cancelled' then
    return jsonb_build_object('ok', false, 'error', 'الطلب ملغي');
  end if;
  if v_order.payment_state = 'captured' then
    return jsonb_build_object('ok', true, 'order_id', p_order, 'already', true);
  end if;

  select wallet_balance_egp into v_balance
    from public.profiles where id = v_customer for update;
  if v_balance is null then
    return jsonb_build_object('ok', false, 'error', 'مفيش حساب للمحفظة');
  end if;
  if v_balance < v_order.total then
    return jsonb_build_object(
      'ok', false,
      'error', 'الرصيد مش كافي',
      'balance_egp', v_balance,
      'total', v_order.total
    );
  end if;

  update public.profiles
     set wallet_balance_egp = wallet_balance_egp - v_order.total
   where id = v_customer
  returning wallet_balance_egp into v_balance;

  insert into public.wallet_ledger
    (id, customer_id, kind, points, amount_egp, balance_after)
  values
    (p_request_id, v_customer, 'order_payment', 0, -v_order.total, v_balance);

  update public.orders
     set payment_state = 'captured'
   where id = p_order;

  return jsonb_build_object(
    'ok', true,
    'order_id', p_order,
    'paid', v_order.total,
    'balance_egp', v_balance
  );
end;
$$;

grant execute on function public.pay_order_with_wallet(uuid, text) to authenticated;

create or replace function public.wallet_refund_cancelled_order()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_balance numeric(12, 2);
begin
  if new.status = 'cancelled'
     and old.status is distinct from 'cancelled'
     and new.payment_method = 'osmanPay'
     and new.payment_state = 'captured' then
    if not exists (
      select 1 from public.wallet_ledger where id = 'refund:' || new.id::text
    ) then
      update public.profiles
         set wallet_balance_egp = wallet_balance_egp + new.total
       where id = new.user_id
      returning wallet_balance_egp into v_balance;
      if v_balance is not null then
        insert into public.wallet_ledger
          (id, customer_id, kind, points, amount_egp, balance_after)
        values
          ('refund:' || new.id::text, new.user_id, 'order_refund', 0,
           new.total, v_balance);
        new.payment_state := 'refunded';
      end if;
    end if;
  end if;
  return new;
end;
$$;

drop trigger if exists orders_wallet_refund on public.orders;
create trigger orders_wallet_refund
  before update on public.orders
  for each row
  execute function public.wallet_refund_cancelled_order();
