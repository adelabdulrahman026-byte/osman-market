-- 20261214_location_stop_keeps_last_point.sql
-- Delivery app (driver side). Applied to live project jswandwvasileehciyyt on 2026-12-14.
-- A stop used to DELETE the location row, so the customer app received "never shared a
-- position" and "shared for ten minutes then stopped" as the same nothing, and told a
-- customer whose captain had been tracked «موقع الكابتن مش متاح».
-- The row and its last point are now kept and stopped_at is set; the next fix clears
-- it. Three states stay distinguishable: no row (never shared), a row with an old
-- updated_at (stale fix), a row with stopped_at (shared, then stopped).
-- The customer read policy still requires the order to be onTheWay, so a delivered
-- order keeps its row without exposing it.

alter table public.order_driver_locations
  add column if not exists stopped_at timestamptz;
comment on column public.order_driver_locations.stopped_at is 'Set when the app stops sharing. The row and its last point are kept so a customer can tell "never shared" (no row) from "shared and stopped" (row with stopped_at). Cleared on the next fix.';

create or replace function public.share_order_location(
  p_order_id uuid, p_lat double precision, p_lng double precision,
  p_accuracy_m double precision, p_stop boolean default false
) returns void language plpgsql security definer set search_path to 'public' as $$
declare
  v_driver uuid;
  v_status text;
  v_dispatched timestamptz;
  v_detail text;
begin
  if auth.uid() is null then
    insert into public.location_diagnostics(order_id, driver_id, stage, detail, accuracy_m)
    values (p_order_id, null, 'share_refused', 'unauthorized', p_accuracy_m);
    raise exception 'unauthorized';
  end if;

  select driver_id, status, dispatched_at into v_driver, v_status, v_dispatched
    from public.orders where id = p_order_id for update;

  if v_driver is distinct from auth.uid() then
    v_detail := 'not assigned driver (order driver=' || coalesce(v_driver::text, 'null') || ')';
    insert into public.location_diagnostics(order_id, driver_id, stage, detail, accuracy_m)
    values (p_order_id, auth.uid(), 'share_refused', v_detail, p_accuracy_m);
    raise exception 'not assigned driver';
  end if;

  if p_stop then
    -- Keep the last point. Deleting it made "never shared" and "shared then
    -- stopped" arrive at the customer as the same nothing.
    update public.order_driver_locations
       set stopped_at = now()
     where order_id = p_order_id;
    insert into public.location_diagnostics(order_id, driver_id, stage, detail)
    values (p_order_id, auth.uid(), 'share_stopped', 'stop requested by the app');
    return;
  end if;

  if v_status <> 'onTheWay' or v_dispatched is null then
    v_detail := 'order not in transit (status=' || coalesce(v_status, 'null') ||
                ', dispatched_at=' || coalesce(v_dispatched::text, 'null') || ')';
    insert into public.location_diagnostics(order_id, driver_id, stage, detail, accuracy_m)
    values (p_order_id, auth.uid(), 'share_refused', v_detail, p_accuracy_m);
    raise exception 'order not in transit';
  end if;

  if not exists (select 1 from public.profiles where id = auth.uid() and role = 'driver') then
    insert into public.location_diagnostics(order_id, driver_id, stage, detail, accuracy_m)
    values (p_order_id, auth.uid(), 'share_refused', 'not driver', p_accuracy_m);
    raise exception 'not driver';
  end if;

  if p_lat is null or p_lng is null or p_accuracy_m is null
     or not (p_lat between -90 and 90) or not (p_lng between -180 and 180)
     or not (p_accuracy_m between 0 and 5000) then
    v_detail := 'invalid coordinates (lat=' || coalesce(p_lat::text, 'null') ||
                ', lng=' || coalesce(p_lng::text, 'null') ||
                ', accuracy_m=' || coalesce(p_accuracy_m::text, 'null') || ')';
    insert into public.location_diagnostics(order_id, driver_id, stage, detail, accuracy_m)
    values (p_order_id, auth.uid(), 'share_refused', v_detail, p_accuracy_m);
    raise exception 'invalid coordinates';
  end if;

  insert into public.order_driver_locations(order_id, driver_id, lat, lng, accuracy_m, updated_at, stopped_at, trail)
  values (p_order_id, auth.uid(), p_lat, p_lng, p_accuracy_m, clock_timestamp(), null,
          jsonb_build_array(jsonb_build_object('lat', p_lat, 'lng', p_lng)))
  on conflict (order_id) do update set
    driver_id = excluded.driver_id,
    lat = excluded.lat,
    lng = excluded.lng,
    accuracy_m = excluded.accuracy_m,
    updated_at = excluded.updated_at,
    stopped_at = null,
    trail = (
      select coalesce(jsonb_agg(x.point order by x.n), '[]'::jsonb)
        from (
          select point, n
            from jsonb_array_elements(order_driver_locations.trail || excluded.trail)
                 with ordinality as e(point, n)
           order by n desc limit 60
        ) x
    );
end $$;
