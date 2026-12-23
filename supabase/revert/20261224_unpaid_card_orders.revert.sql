-- Undo 20261224_unpaid_card_orders.sql.
--
-- Kept out of supabase/migrations/ on purpose: `supabase db push` must not run
-- this. Paste it into the SQL editor only if the fix has to come off.
--
-- What it cannot undo: orders the migration already cancelled stay cancelled,
-- and the status a released order moved to is not rewound. This file puts the
-- schema, the triggers and the schedule back the way they were.

-- 1. stop the sweep
do $$
begin
  if exists (select 1 from pg_extension where extname = 'pg_cron') then
    if exists (select 1 from cron.job where jobname = 'expire-unpaid-orders') then
      perform cron.unschedule('expire-unpaid-orders');
    end if;
  end if;
end;
$$;

-- 2. the triggers and their functions
drop trigger if exists orders_announce_review on public.orders;
drop function if exists public.announce_review_order();

drop trigger if exists orders_release_paid on public.orders;
drop function if exists public.orders_release_paid();

drop trigger if exists orders_guard_client_writes on public.orders;
drop function if exists public.orders_guard_client_writes();

drop trigger if exists orders_hold_unpaid on public.orders;
drop function if exists public.orders_hold_unpaid();

drop function if exists public.expire_unpaid_orders(int);

-- 3. the columns
alter table public.orders drop column if exists expired_at;
alter table public.orders drop column if exists needs_review;
alter table public.orders drop column if exists review_reason;

-- 4. the status has to go back to the six it knew, so any order still waiting
--    for its money is put back where the old code would have left it.
update public.orders set status = 'awaitingMerchant' where status = 'awaitingPayment';

alter table public.orders drop constraint if exists orders_status_check;
alter table public.orders add constraint orders_status_check
  check (status in ('awaitingMerchant','confirmed','preparing','onTheWay','delivered','cancelled'));

-- 5. the push triggers, back to the single unconditional one
drop trigger if exists push_new_order_on_release on public.orders;
drop trigger if exists push_new_order_after_insert on public.orders;
create trigger push_new_order_after_insert
  after insert on public.orders
  for each row execute function public.push_new_order();
