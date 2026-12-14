-- 20261214_force_assign_driver_choice.sql
--
-- force_assign_order takes a driver. With p_driver_id null it behaves as before:
-- the least busy driver with a delivery device token, ties rotating by who was
-- assigned longest ago. With a driver named, that driver gets the order, and the
-- call refuses with a distinct hint the merchant app can branch on:
-- driver_not_found (no such driver profile), driver_no_token (he has never
-- registered the delivery app), driver_busy (he is already onTheWay on another
-- order inside the same three-hour window).
--
-- The guard fails closed: any real session must be a merchant, so a session with
-- no uid is refused as well as a driver's. A call with no JWT at all is the
-- internal cascade path from offer_next_driver under pg_cron and is allowed;
-- an outside caller cannot reach that state, because PostgREST always carries at
-- least the anon JWT and anon no longer holds execute on this function.
--
-- The automatic pick skips a driver who is already riding, so a busy driver is
-- never handed a second order by the fallback. If that leaves nobody, the
-- function returns null, the order stays unassigned, and the cascade escalates
-- to the merchant.
--
-- THE BODY BELOW IS THE DEPLOYED DEFINITION, VERBATIM, not a hand-written copy.
-- It was read out of pg_get_functiondef at 20:26 EET on 2026-12-14, after the
-- three edits of that evening were applied and proven live. The previous version
-- of this file was 147 characters shorter than production because it had no
-- merchant guard at all and was formatted differently; that is why it was
-- regenerated rather than patched.
--
-- Proven live before this file was written: merchant named (assigned), merchant
-- unnamed (assigned), driver refused merchant_only, anon refused 42501, internal
-- no-jwt call allowed, busy driver makes the auto pick return null with the
-- order left unassigned.

drop function if exists public.force_assign_order(uuid, uuid);

CREATE OR REPLACE FUNCTION public.force_assign_order(p_order_id uuid, p_driver_id uuid DEFAULT NULL::uuid)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions', 'net', 'vault'
AS $function$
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
  if auth.role() is not null and (auth.uid() is null or not exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'merchant')) then raise exception 'التعيين اليدوي للتاجر بس' using errcode = 'P0001', hint = 'merchant_only'; end if;
  select id, code, status, driver_id, user_id into v_order from public.orders where id = p_order_id;
  if v_order.id is null then return null; end if;
  if v_order.driver_id is not null then return null; end if;
  if v_order.status not in ('confirmed','preparing','onTheWay') then return null; end if;
  if p_driver_id is not null then select p.id, p.name, p.phone into v_driver from public.profiles p where p.id = p_driver_id and p.role = 'driver';
  if v_driver.id is null then raise exception 'الكابتن ده مش موجود في الحسابات' using errcode = 'P0001', hint = 'driver_not_found'; end if;
  if not exists (select 1 from public.device_tokens dt where dt.phone = v_driver.phone and dt.app = 'delivery') then raise exception 'الكابتن ده مش مسجل على تطبيق الكابتن' using errcode = 'P0001', hint = 'driver_no_token'; end if;
  if exists (select 1 from public.orders a where a.driver_id = v_driver.id and a.id <> p_order_id and a.status = 'onTheWay' and coalesce(a.dispatched_at, a.updated_at, a.created_at) > now() - interval '3 hours') then raise exception 'الكابتن ده معاه أوردر شغال دلوقتي' using errcode = 'P0001', hint = 'driver_busy'; end if;  else select p.id, p.name, p.phone into v_driver
    from public.profiles p
    join public.device_tokens d on d.phone = p.phone and d.app = 'delivery'
   where p.role = 'driver' and not exists (select 1 from public.orders a2 where a2.driver_id = p.id and a2.id <> p_order_id and a2.status = 'onTheWay' and coalesce(a2.dispatched_at, a2.updated_at, a2.created_at) > now() - interval '3 hours')
   order by (select count(*) from public.orders a
              where a.driver_id = p.id and a.status = 'onTheWay'
                and coalesce(a.dispatched_at, a.updated_at, a.created_at) > now() - interval '3 hours') asc,
            coalesce((select max(a.created_at) from public.orders a where a.driver_id = p.id), 'epoch'::timestamptz) asc,
            random()
   limit 1; end if;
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
end $function$;

revoke all on function public.force_assign_order(uuid, uuid) from public;
revoke all on function public.force_assign_order(uuid, uuid) from anon;
grant execute on function public.force_assign_order(uuid, uuid) to authenticated, service_role;
