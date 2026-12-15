-- 20261216_test_card_payments.sql
--
-- Paymob is not activated on the store's account yet, so the gateway is faked.
-- Only the gateway is faked: the rules are the real ones. An online order is a
-- HOLD at checkout («المبلغ محجوز») and becomes paid when the merchant
-- confirms, exactly like a real card order, and nothing on any screen says the
-- payment was not real.
--
-- The difference is kept in the data only, so real money can be separated
-- later:
--   orders.is_test_payment       = true
--   payments.reference           = 'TEST-<order id>'
--   payments.gateway_payload     = {"test": true}
--
-- Cash on delivery never goes through this path.

alter table public.orders
  add column if not exists is_test_payment boolean not null default false;

-- 1. The hold. The payments row is written by the database, not by the app, so
--    a test order cannot be held on the order and missing from payments.
create or replace function public.record_test_payment()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if new.is_test_payment is not true then
    return new;
  end if;
  if exists (select 1 from public.payments where order_id = new.id) then
    return new;
  end if;
  insert into public.payments (
    order_id, user_id, method, amount, state, reference, gateway_payload,
    authorized_at
  ) values (
    new.id, new.user_id, new.payment_method, new.total, 'authorized',
    'TEST-' || new.id, jsonb_build_object('test', true), now()
  );
  return new;
end;
$$;

drop trigger if exists orders_record_test_payment on public.orders;
create trigger orders_record_test_payment
  after insert on public.orders
  for each row execute function public.record_test_payment();

-- 2. The capture. With a real gateway the merchant confirmation calls
--    payment-capture; a test order has no gateway, so the same moment is
--    written here instead: the hold becomes the payment.
create or replace function public.capture_test_payment()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if new.is_test_payment is not true then
    return new;
  end if;
  if new.merchant_confirmed is true and new.payment_state = 'authorized' then
    new.payment_state := 'captured';
    new.captured_at := coalesce(new.captured_at, now());
  end if;
  return new;
end;
$$;

drop trigger if exists orders_capture_test_payment on public.orders;
create trigger orders_capture_test_payment
  before update on public.orders
  for each row execute function public.capture_test_payment();

-- 3. Keep the payments row saying the same thing as the order.
create or replace function public.sync_test_payment_row()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if new.is_test_payment is not true then
    return new;
  end if;
  if new.payment_state = 'captured' then
    update public.payments
       set state = 'captured',
           captured_at = coalesce(captured_at, now())
     where order_id = new.id;
  elsif new.payment_state = 'refunded' then
    update public.payments
       set state = 'voided',
           voided_at = coalesce(voided_at, now())
     where order_id = new.id;
  end if;
  return new;
end;
$$;

drop trigger if exists orders_sync_test_payment on public.orders;
create trigger orders_sync_test_payment
  after update on public.orders
  for each row execute function public.sync_test_payment_row();

revoke all on function public.record_test_payment() from public, anon, authenticated;
revoke all on function public.capture_test_payment() from public, anon, authenticated;
revoke all on function public.sync_test_payment_row() from public, anon, authenticated;
