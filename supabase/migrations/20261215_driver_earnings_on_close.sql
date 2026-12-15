-- Osman Market — write the captain's earning when a delivery order closes.
-- Applied to project jswandwvasileehciyyt (osman-market) on 2026-12-15 via the dashboard SQL editor.
--
-- Why this shape: the payout maths already exists in public.osman_ledger_sync(p_driver):
-- it reads the tiers from public.delivery_settings where key = 'driver_pay'
-- ({enabled, tiers:[{min_order_value, amount_egp}]}), prices every load of every
-- delivered order for that driver, and inserts into public.driver_earnings with
-- order_id set, skipping rows that already exist. Nothing called it when an order
-- closed, so a delivered order paid nothing. The trigger below calls it at close,
-- for every path that closes an order (delivery app, merchant app), not just one.

-- 1) Hard idempotency: at most one delivery payout row per order per driver.
create unique index if not exists driver_earnings_delivery_order_uniq
  on public.driver_earnings (order_id, driver_id)
  where kind = 'delivery' and order_id is not null;

-- 2) The write at close.
create or replace function public.record_driver_earnings_on_delivery()
returns trigger
language plpgsql
security definer
set search_path to 'public'
as $function$
declare v_drv uuid;
begin
  for v_drv in
    select distinct s.d from (
      select new.driver_id as d
      union
      select ol.driver_id from public.order_lines ol
       where ol.order_id = new.id and ol.status <> 'removed'
    ) s where s.d is not null
  loop
    perform public.osman_ledger_sync(v_drv);
  end loop;
  return null;
end
$function$;

drop trigger if exists on_order_delivered_record_earnings on public.orders;
create trigger on_order_delivered_record_earnings
  after update of status on public.orders
  for each row
  when (new.status = 'delivered' and old.status is distinct from 'delivered')
  execute function public.record_driver_earnings_on_delivery();
