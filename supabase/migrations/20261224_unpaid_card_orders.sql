-- A card order is not a live order until the money lands.
--
-- Build 152 wrote a card order as «بانتظار تأكيد المتجر» before the customer had
-- paid anything, so opening the card page and closing it put a live order in
-- front of the market. This migration makes the payment decide:
--
--   * a non-cash order is born in its own status, awaitingPayment («بانتظار
--     الدفع»), which the merchant list never returns;
--   * the moment the money is actually taken (payment_state becomes captured,
--     or authorized on a simulated payment) the order moves to awaitingMerchant,
--     exactly as it did before. «authorized» on its own is not money: the
--     PayMob intention is written as authorized before the customer has typed a
--     card number, so it must not release anything;
--   * an order nobody paid for cancels itself after 15 minutes;
--   * cash orders are untouched: they still go straight to the merchant.

-- ── 1. the status may now say «بانتظار الدفع» ───────────────────────────────
alter table public.orders drop constraint if exists orders_status_check;
alter table public.orders add constraint orders_status_check
  check (status in ('awaitingPayment','awaitingMerchant','confirmed','preparing','onTheWay','delivered','cancelled'));

-- ── 1b. what happened to an order that died before its money ────────────────
-- expired_at says the clock killed it (not the customer, not the market), and
-- needs_review marks money that landed on an order nobody is going to fulfil.
alter table public.orders add column if not exists expired_at timestamptz;
alter table public.orders add column if not exists needs_review boolean not null default false;
alter table public.orders add column if not exists review_reason text;

-- ── 2. a non-cash order is born waiting for its money ───────────────────────
-- Done in the database, not in the app: an old build, a retried sync or a
-- hand-written insert gets the same treatment.
create or replace function public.orders_hold_unpaid()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if new.payment_method is distinct from 'cash' then
    -- The client writes this row, so nothing it says about the money is
    -- believed: a build that sends status = 'awaitingMerchant' with a made-up
    -- payment_state still lands waiting for its money. Only the service role,
    -- which is where the gateway and the webhook live, may write a card order
    -- as anything else.
    if coalesce(auth.role(), '') in ('authenticated', 'anon') then
      new.status := 'awaitingPayment';
      new.payment_state := 'none';
      new.is_test_payment := false;
      new.captured_at := null;
      new.merchant_confirmed := false;
    elsif coalesce(new.payment_state, 'none') = 'none' then
      new.status := 'awaitingPayment';
    end if;
  end if;
  return new;
end;
$$;

drop trigger if exists orders_hold_unpaid on public.orders;
create trigger orders_hold_unpaid
  before insert on public.orders
  for each row execute function public.orders_hold_unpaid();

-- ── 3. the money landing is what releases it to the market ──────────────────
create or replace function public.orders_release_paid()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  -- Money landed on an order that is already dead. Neither fulfil it silently
  -- nor keep the money silently: mark it for a person to reconcile or refund.
  if new.payment_state = 'captured'
     and new.status = 'cancelled'
     and coalesce(new.needs_review, false) = false then
    new.needs_review := true;
    new.review_reason := case
      when new.expired_at is not null then 'paid_after_expiry'
      else 'paid_after_cancel'
    end;
    return new;
  end if;

  if new.status = 'awaitingPayment'
     and (new.payment_state = 'captured'
          -- the simulated gateway has no capture step: its authorize is the
          -- payment, and it is marked is_test_payment when it happens
          or (new.payment_state = 'authorized' and new.is_test_payment is true))
  then
    new.status := 'awaitingMerchant';
  end if;
  return new;
end;
$$;

drop trigger if exists orders_release_paid on public.orders;
create trigger orders_release_paid
  before update of payment_state on public.orders
  for each row execute function public.orders_release_paid();

-- ── 3b. the client cannot write the money columns of its own order ──────────
-- orders_update_own lets a customer update every column of their own row, so
-- without this a modified or older build could simply write payment_state =
-- 'captured' and release an unpaid order, or write status = 'awaitingMerchant'
-- and skip the release rule entirely. A client's writes to those columns are
-- discarded rather than refused, so a cancellation still goes through and no
-- screen breaks. The service role - the gateway, the webhook, the merchant
-- functions - is untouched.
create or replace function public.orders_guard_client_writes()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if coalesce(auth.role(), '') in ('authenticated', 'anon') then
    new.payment_state := old.payment_state;
    new.is_test_payment := old.is_test_payment;
    new.captured_at := old.captured_at;
    new.merchant_confirmed := old.merchant_confirmed;
    new.payment_reference := old.payment_reference;
    new.needs_review := old.needs_review;
    new.review_reason := old.review_reason;
    new.expired_at := old.expired_at;
    -- The one status change a customer owns: cancelling their own order.
    if new.status is distinct from old.status and new.status <> 'cancelled' then
      new.status := old.status;
    end if;
  end if;

  -- Nobody, whatever they are, can move an unpaid order into fulfilment. The
  -- merchant's confirm-order takes an order by id, so without this a merchant
  -- holding an id could confirm an order the gateway never paid for.
  if old.status = 'awaitingPayment'
     and new.status not in ('awaitingPayment', 'awaitingMerchant', 'cancelled')
  then
    new.status := old.status;
  end if;
  return new;
end;
$$;

drop trigger if exists orders_guard_client_writes on public.orders;
create trigger orders_guard_client_writes
  before update on public.orders
  for each row execute function public.orders_guard_client_writes();

-- ── 4. an unpaid order cancels itself ───────────────────────────────────────
-- Cancelling is the same UPDATE a person would make, so the customer still gets
-- the usual «تم إلغاء الطلب» notification and the order leaves the customer's
-- active list.
create or replace function public.expire_unpaid_orders(p_minutes int default 15)
returns int
language plpgsql
security definer
set search_path = public
as $$
declare
  killed int;
begin
  with dead as (
    update public.orders
       set status = 'cancelled',
           expired_at = now()
     where status = 'awaitingPayment'
       and created_at < now() - make_interval(mins => greatest(coalesce(p_minutes, 15), 1))
    returning 1
  )
  select count(*) into killed from dead;
  return killed;
end;
$$;

revoke all on function public.expire_unpaid_orders(int) from public;
grant execute on function public.expire_unpaid_orders(int) to service_role;

-- ── 4b. a flagged order is said out loud, not left in a column ──────────────
create or replace function public.announce_review_order()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if new.needs_review is true and coalesce(old.needs_review, false) = false then
    insert into public.notifications (user_id, title, body, kind, order_id)
    values (
      new.user_id,
      'الدفع اتأكد بعد إلغاء الطلب',
      'طلب ' || new.code || ' اتلغى قبل ما الدفع يتأكد، والفلوس اتخصمت. '
        'بنراجعه ونرجّعلك المبلغ.',
      'payment',
      new.id
    );
    insert into public.notifications (user_id, title, body, kind, order_id)
    select p.id,
           'دفع بعد إلغاء الطلب — يحتاج مراجعة',
           'طلب ' || new.code || ' اتلغى وبعدها الدفع اتأكد. راجعه وارجّع المبلغ.',
           'order',
           new.id
      from public.profiles p
     where p.role = 'merchant' and p.phone is not null;
  end if;
  return new;
end;
$$;

drop trigger if exists orders_announce_review on public.orders;
create trigger orders_announce_review
  after update on public.orders
  for each row execute function public.announce_review_order();

-- The schedule is the belt; merchant/my-orders calls the same function on every
-- load as the braces, so an unpaid order stays out of the market even on a
-- project where pg_cron is not installed.
do $$
begin
  if exists (select 1 from pg_available_extensions where name = 'pg_cron') then
    begin
      create extension if not exists pg_cron;
    exception when others then
      raise notice 'pg_cron not available: %', sqlerrm;
    end;
    if exists (select 1 from pg_extension where extname = 'pg_cron') then
      if exists (select 1 from cron.job where jobname = 'expire-unpaid-orders') then
        perform cron.unschedule('expire-unpaid-orders');
      end if;
      perform cron.schedule(
        'expire-unpaid-orders',
        '* * * * *',
        'select public.expire_unpaid_orders(15)'
      );
    end if;
  end if;
end;
$$;

-- ── 5. the orders this bug already leaked to the market ─────────────────────
-- A card order older than the window that was never paid, and that the market
-- has not confirmed, is exactly the row the merchant is looking at now. It is
-- cancelled here, once, so the fix starts from a clean list.
update public.orders
   set status = 'cancelled'
 where status = 'awaitingMerchant'
   and payment_method is distinct from 'cash'
   and coalesce(payment_state, 'none') = 'none'
   and coalesce(merchant_confirmed, false) = false
   and created_at < now() - interval '15 minutes';

-- ── 6. an unpaid order must not ring the market's phone ─────────────────────
-- Hiding the row is not enough: push_new_order fired on every insert with no
-- condition, so an order still waiting for its money would still push «طلب
-- جديد» to the merchant and sit in the bell. The insert push now skips
-- awaitingPayment, and a second trigger pushes the same notification the
-- moment the order is released to awaitingMerchant, so a paid card order still
-- alerts exactly once, just when the money lands.
drop trigger if exists push_new_order_after_insert on public.orders;
create trigger push_new_order_after_insert
  after insert on public.orders
  for each row when (new.status <> 'awaitingPayment')
  execute function public.push_new_order();

drop trigger if exists push_new_order_on_release on public.orders;
create trigger push_new_order_on_release
  after update on public.orders
  for each row when (old.status = 'awaitingPayment' and new.status = 'awaitingMerchant')
  execute function public.push_new_order();
