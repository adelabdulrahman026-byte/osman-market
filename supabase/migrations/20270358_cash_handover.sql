-- 20270358 — تسليم الكاش بين الطيار والفرع
--
-- العمود driver_earnings.cash_state كان فيه ثلاث حالات (in_hand / waiting_branch
-- / confirmed) بس مفيش أي حاجة بتكتب غير الأولى: زرار «سلّمت الكاش للفرع» في
-- تطبيق الطيار مفيهوش أكشن، ومفيش مكان في تطبيق التاجر يأكد الاستلام.
--
-- الدالتين هنا هما الطرفين: الطيار يسلم، والفرع يأكد. كل واحدة بتشتغل على
-- صفوف كسب الطلبات الدليفري بس (kind = 'delivery')، وبترجع عدد الصفوف اللي
-- اتغيرت عشان الشاشة تعرف تقول اتحفظ ولا لأ.
--
-- آمن لو اتشغل أكتر من مرة.

create or replace function public.driver_hand_cash()
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_driver uuid := auth.uid();
  v_count integer := 0;
begin
  if v_driver is null then
    return jsonb_build_object('ok', false, 'error', 'لازم تسجل دخول الأول');
  end if;

  update public.driver_earnings
     set cash_state = 'waiting_branch'
   where driver_id = v_driver
     and kind = 'delivery'
     and cash_state = 'in_hand';

  get diagnostics v_count = row_count;
  return jsonb_build_object('ok', true, 'count', v_count);
end;
$$;

grant execute on function public.driver_hand_cash() to authenticated;

create or replace function public.merchant_confirm_cash(p_order uuid)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_count integer := 0;
begin
  if not exists (
    select 1 from public.profiles
     where id = auth.uid() and role in ('merchant', 'admin')
  ) then
    return jsonb_build_object('ok', false, 'error', 'مش مسموح');
  end if;

  update public.driver_earnings
     set cash_state = 'confirmed'
   where order_id = p_order
     and kind = 'delivery'
     and cash_state in ('in_hand', 'waiting_branch');

  get diagnostics v_count = row_count;
  if v_count = 0 then
    return jsonb_build_object('ok', false, 'error', 'مفيش كاش متسجل على الطلب ده');
  end if;
  return jsonb_build_object('ok', true, 'count', v_count);
end;
$$;

grant execute on function public.merchant_confirm_cash(uuid) to authenticated;
