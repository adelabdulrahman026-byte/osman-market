-- 20261214_offer_only_assignment.sql
-- Delivery app (driver side). Applied to live project jswandwvasileehciyyt on 2026-12-14.
-- An order reaches a driver only through an offer he accepts. The merchant keeps
-- the ability to assign one himself.
--
-- 1. orders_require_offer: a driver cannot take an order that was not offered to
--    him. The claim endpoint (delivery-claim-order) writes with the service role,
--    so row-level security could not stop it; this trigger can.
-- 2. offer_next_driver no longer force-assigns as a fallback. When nobody is
--    eligible, or the three offers are gone, the order is left unassigned and the
--    merchant is told to pick a captain himself.
-- 3. force_assign_order stays the merchant's tool: a caller with a session must be
--    a merchant. The service role (edge functions, cron) still passes.
--
-- Kill switch, no DDL needed:
--   insert into public.delivery_settings (key, value) values ('offer_only_assign', 'false'::jsonb)
--   on conflict (key) do update set value = excluded.value;
--
-- Full rollback:
--   drop trigger if exists orders_require_offer on public.orders;
--   drop function if exists public.on_order_assign_require_offer();
--   drop function if exists public.offer_escalate_to_merchant(uuid, text);
--   (offer_next_driver and force_assign_order then need the 20261214_order_offers.sql
--    versions re-applied, which restore the automatic force-assign fallback.)

create or replace function public.offer_escalate_to_merchant(p_order_id uuid, p_code text)
returns void
language plpgsql
security definer
set search_path to 'public'
as $fn$
begin
  if exists (select 1 from public.notifications n where n.order_id = p_order_id and n.title = 'محدش قبل الطلب ⏰') then
    return;
  end if;
  insert into public.notifications (user_id, title, body, kind, order_id)
  select p.id, 'محدش قبل الطلب ⏰',
         'طلب ' || coalesce(p_code, '') || ' مستني — محدش قبل العرض. اختار كابتن بنفسك من الطلبات.',
         'order', p_order_id
    from public.profiles p
   where p.role = 'merchant' and p.phone is not null;
end $fn$;

create or replace function public.offer_next_driver(p_order_id uuid)
returns uuid
language plpgsql
security definer
set search_path to 'public', 'extensions', 'net', 'vault'
as $fn$
declare
  v_order record;
  v_driver uuid;
  v_offer uuid;
  v_key text;
  v_url text := 'https://jswandwvasileehciyyt.supabase.co/functions/v1/send-push';
  v_offers int;
  v_limit int;
  v_title text := 'طلب جديد للتوصيل 🛵';
  v_body text;
  v_seconds int := 60;
begin
  select id, code, status, driver_id into v_order from public.orders where id = p_order_id;
  if v_order.id is null then return null; end if;
  if v_order.driver_id is not null then return null; end if;
  if v_order.status not in ('confirmed','preparing','onTheWay') then return null; end if;

  v_limit := public.setting_int('offers_before_forcing', 3);
  select count(*) into v_offers from public.order_offers where order_id = p_order_id and kind = 'assign';

  -- Three offers and no answer: the order goes back to the merchant, it is not
  -- assigned behind his back.
  if v_offers >= v_limit then
    perform public.offer_escalate_to_merchant(p_order_id, v_order.code);
    return null;
  end if;

  select p.id into v_driver
    from public.profiles p
    join public.device_tokens d on d.phone = p.phone and d.app = 'delivery'
   where p.role = 'driver'
     and not exists (select 1 from public.order_offers o
                      where o.order_id = p_order_id and o.driver_id = p.id and o.kind = 'assign')
     and not exists (select 1 from public.orders a
                      where a.driver_id = p.id and a.status = 'onTheWay'
                        and coalesce(a.dispatched_at, a.updated_at, a.created_at) > now() - interval '3 hours')
   order by random() limit 1;

  if v_driver is null then
    perform public.offer_escalate_to_merchant(p_order_id, v_order.code);
    return null;
  end if;

  insert into public.order_offers (order_id, driver_id, kind, expires_at)
  values (p_order_id, v_driver, 'assign', now() + make_interval(secs => v_seconds))
  returning id into v_offer;

  v_body := 'طلب ' || coalesce(v_order.code, '') || ' مستني ردك خلال دقيقة';
  insert into public.notifications (user_id, title, body, kind, order_id)
  values (v_driver, v_title, v_body, 'order', p_order_id);

  select decrypted_secret into v_key from vault.decrypted_secrets where name = 'send_push_service_key' limit 1;
  if v_key is not null then
    perform net.http_post(
      url := v_url,
      headers := jsonb_build_object('Content-Type','application/json','Authorization','Bearer '||v_key),
      body := jsonb_build_object(
        'app','delivery',
        'user_ids', jsonb_build_array(v_driver),
        'title', v_title,
        'body', v_body,
        'channel_id','osman_delivery_orders_v2',
        'data', jsonb_build_object('type','order_offer','order_id',p_order_id,'offer_id',v_offer,
                                   'expires_at',(now() + make_interval(secs => v_seconds)))),
      timeout_milliseconds := 5000);
  end if;

  return v_offer;
end $fn$;

create or replace function public.on_order_assign_require_offer()
returns trigger
language plpgsql
security definer
set search_path to 'public'
as $fn$
declare
  v_merchant boolean;
begin
  if old.driver_id is not null or new.driver_id is null then
    return new;
  end if;
  if not public.setting_bool('offer_only_assign', true) then
    return new;
  end if;
  -- a forced assignment carries its own stamp (force_assign_order, merchant)
  if new.assigned_forced_at is distinct from old.assigned_forced_at then
    return new;
  end if;
  -- a merchant assigning from his own session
  if auth.uid() is not null then
    select exists (select 1 from public.profiles p
                    where p.id = auth.uid() and p.role = 'merchant') into v_merchant;
    if v_merchant then
      return new;
    end if;
  end if;
  -- otherwise the driver must still be holding the offer he was given
  if exists (select 1 from public.order_offers o
              where o.order_id = new.id
                and o.driver_id = new.driver_id
                and o.answered_at is null) then
    return new;
  end if;
  raise exception 'الطلب ده مش معروض عليك — لازم تقبل العرض الأول'
    using errcode = 'P0001';
end $fn$;

drop trigger if exists orders_require_offer on public.orders;
create trigger orders_require_offer
  before update of driver_id on public.orders
  for each row execute function public.on_order_assign_require_offer();

create or replace function public.force_assign_order(p_order_id uuid)
returns uuid
language plpgsql
security definer
set search_path to 'public', 'extensions', 'net', 'vault'
as $fn$
declare
  v_order record;
  v_driver record;
  v_key text;
  v_url text := 'https://jswandwvasileehciyyt.supabase.co/functions/v1/send-push';
  v_title text := 'طلب اتعين لك 🛵';
  v_body text;
begin
  if not public.setting_bool('force_assign_enabled', true) then return null; end if;
  -- a driver must not be able to hand himself an order through this
  if auth.uid() is not null and not exists (
       select 1 from public.profiles p where p.id = auth.uid() and p.role = 'merchant') then
    raise exception 'التعيين اليدوي للتاجر بس' using errcode = 'P0001';
  end if;
  select id, code, status, driver_id, user_id into v_order from public.orders where id = p_order_id;
  if v_order.id is null then return null; end if;
  if v_order.driver_id is not null then return null; end if;
  if v_order.status not in ('confirmed','preparing','onTheWay') then return null; end if;
  select p.id, p.name, p.phone into v_driver
    from public.profiles p
    join public.device_tokens d on d.phone = p.phone and d.app = 'delivery'
   where p.role = 'driver'
   order by (select count(*) from public.orders a
              where a.driver_id = p.id and a.status = 'onTheWay'
                and coalesce(a.dispatched_at, a.updated_at, a.created_at) > now() - interval '3 hours') asc,
            coalesce((select max(a.created_at) from public.orders a where a.driver_id = p.id), 'epoch'::timestamptz) asc,
            random()
   limit 1;
  if v_driver.id is null then return null; end if;
  update public.orders
     set driver_id = v_driver.id,
         status = 'onTheWay',
         assigned_forced_at = now(),
         driver_name = coalesce(v_driver.name, ''),
         driver_phone = coalesce(v_driver.phone, '')
   where id = p_order_id and driver_id is null and status in ('confirmed','preparing','onTheWay');
  if not found then return null; end if;
  v_body := 'طلب ' || coalesce(v_order.code, '') || ' اتعين لك. اتجه للمتجر.';
  insert into public.notifications (user_id, title, body, kind, order_id)
  values (v_driver.id, v_title, v_body, 'order', p_order_id);
  insert into public.notifications (user_id, title, body, kind, order_id)
  select m.id, 'اتعين تلقائيًا 🛵',
         'طلب ' || coalesce(v_order.code, '') || ' اتعين للكابتن ' || coalesce(v_driver.name, '') || ' بعد ما محدش قبله',
         'order', p_order_id
    from public.profiles m where m.role = 'merchant' and m.phone is not null;
  select decrypted_secret into v_key from vault.decrypted_secrets where name = 'send_push_service_key' limit 1;
  if v_key is not null then
    perform net.http_post(
      url := v_url,
      headers := jsonb_build_object('Content-Type','application/json','Authorization','Bearer '||v_key),
      body := jsonb_build_object('app','delivery','user_ids',jsonb_build_array(v_driver.id),
                                 'title',v_title,'body',v_body,'channel_id','osman_delivery_orders_v2',
                                 'data',jsonb_build_object('type','order_assigned','order_id',p_order_id)),
      timeout_milliseconds := 5000);
  end if;
  return v_driver.id;
end $fn$;

insert into public.delivery_settings (key, value) values ('offer_only_assign', 'true'::jsonb)
on conflict (key) do update set value = excluded.value, updated_at = now();
