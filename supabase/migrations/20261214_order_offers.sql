-- 20261214_order_offers.sql
--
-- Assign-then-respond: an order that is ready to be taken is offered to one
-- driver at a time instead of appearing in a list every driver can see.
--
-- The offer is a row here; the driver accepts or rejects it from a card with a
-- countdown. Accepting is still the existing claim call, whose atomic update
-- (driver_id is null and a claimable status) is what stops two drivers from
-- taking the same order. Nothing in this file duplicates that guard.
--
-- Cascade: one driver at a time, up to three drivers, each offer living 60
-- seconds. When the third offer expires with no answer the order is escalated
-- to the merchant instead of being offered again.
--
-- The app answers an offer with these two functions. Accepting still calls the
-- existing claim endpoint first (its atomic update is the only guard), then
-- settle_offer records the answer; a 409 from the claim means superseded.
--
-- Reversible:
--   drop trigger if exists order_offer_new on public.orders;
--   drop function if exists public.offer_next_driver(uuid);
--   drop function if exists public.expire_order_offers();
--   drop table if exists public.order_offers;
--   (then re-run 20261213_push_new_order_driver.sql to restore the broadcast)

create table if not exists public.order_offers (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id) on delete cascade,
  driver_id uuid not null references public.profiles(id) on delete cascade,
  kind text not null default 'assign' check (kind in ('assign', 'partner')),
  offered_at timestamptz not null default now(),
  expires_at timestamptz not null,
  answered_at timestamptz,
  answer text check (answer in ('accepted', 'rejected', 'expired', 'superseded')),
  unique (order_id, driver_id, kind)
);

create index if not exists order_offers_driver_open
  on public.order_offers (driver_id, expires_at)
  where answered_at is null;

create index if not exists order_offers_order
  on public.order_offers (order_id);

alter table public.order_offers enable row level security;

-- A driver may read his own offers. Every write goes through a function.
drop policy if exists "order_offers_read_own" on public.order_offers;
create policy "order_offers_read_own" on public.order_offers
  for select to authenticated
  using (driver_id = auth.uid());

revoke all on public.order_offers from anon;
grant select on public.order_offers to authenticated;

-- Offers one order to the next eligible driver. Returns the offer id, or null
-- when nobody is eligible, the order is already taken, or the cascade is done.
create or replace function public.offer_next_driver(p_order_id uuid)
returns uuid
language plpgsql
security definer
set search_path = public, extensions, net, vault
as $$
declare
  v_order record;
  v_driver uuid;
  v_offer uuid;
  v_key text;
  v_url text := 'https://jswandwvasileehciyyt.supabase.co/functions/v1/send-push';
  v_offers int;
  v_title text := 'طلب جديد للتوصيل 🛵';
  v_body text;
  v_seconds int := 60;
begin
  select id, code, status, driver_id into v_order
  from public.orders where id = p_order_id;
  if v_order.id is null then return null; end if;
  if v_order.driver_id is not null then return null; end if;
  if v_order.status not in ('confirmed', 'preparing', 'onTheWay') then return null; end if;

  select count(*) into v_offers
  from public.order_offers where order_id = p_order_id and kind = 'assign';

  -- Three drivers had their chance. Tell the merchant once and stop.
  if v_offers >= 3 then
    if not exists (
      select 1 from public.notifications n
      where n.order_id = p_order_id and n.title = 'محدش قبل الطلب ⏰'
    ) then
      insert into public.notifications (user_id, title, body, kind, order_id)
      select p.id, 'محدش قبل الطلب ⏰',
             'طلب ' || coalesce(v_order.code, '') || ' اتعرض على 3 كباتن ومحدش قبله',
             'order', p_order_id
      from public.profiles p where p.role = 'merchant' and p.phone is not null;
    end if;
    return null;
  end if;

  -- Eligible: a driver with a delivery token, never offered this order, and not
  -- already riding another one.
  select p.id into v_driver
  from public.profiles p
  join public.device_tokens d on d.phone = p.phone and d.app = 'delivery'
  where p.role = 'driver'
    and not exists (
      select 1 from public.order_offers o
      where o.order_id = p_order_id and o.driver_id = p.id and o.kind = 'assign'
    )
    and not exists (
      select 1 from public.orders a
      where a.driver_id = p.id and a.status = 'onTheWay'
        and coalesce(a.dispatched_at, a.updated_at, a.created_at) > now() - interval '3 hours'
    )
  order by random()
  limit 1;

  -- Nobody can take it right now (every driver is riding or has no token).
  -- The merchant hears about it once instead of the order sitting silent.
  if v_driver is null then
    if not exists (
      select 1 from public.notifications n
      where n.order_id = p_order_id and n.title = 'محدش قبل الطلب ⏰'
    ) then
      insert into public.notifications (user_id, title, body, kind, order_id)
      select p.id, 'محدش قبل الطلب ⏰',
             'طلب ' || coalesce(v_order.code, '') || ' ومفيش كابتن متاح دلوقتي',
             'order', p_order_id
      from public.profiles p where p.role = 'merchant' and p.phone is not null;
    end if;
    return null;
  end if;

  insert into public.order_offers (order_id, driver_id, kind, expires_at)
  values (p_order_id, v_driver, 'assign', now() + make_interval(secs => v_seconds))
  returning id into v_offer;

  v_body := 'طلب ' || coalesce(v_order.code, '') || ' مستني ردك خلال دقيقة';

  insert into public.notifications (user_id, title, body, kind, order_id)
  values (v_driver, v_title, v_body, 'order', p_order_id);

  select decrypted_secret into v_key
  from vault.decrypted_secrets where name = 'send_push_service_key' limit 1;

  if v_key is not null then
    perform net.http_post(
      url := v_url,
      headers := jsonb_build_object(
        'Content-Type', 'application/json',
        'Authorization', 'Bearer ' || v_key
      ),
      body := jsonb_build_object(
        'app', 'delivery',
        'user_ids', jsonb_build_array(v_driver),
        'title', v_title,
        'body', v_body,
        'channel_id', 'osman_delivery_orders_v2',
        'data', jsonb_build_object(
          'type', 'order_offer',
          'order_id', p_order_id,
          'offer_id', v_offer,
          'expires_at', (now() + make_interval(secs => v_seconds))
        )
      ),
      timeout_milliseconds := 5000
    );
  end if;

  return v_offer;
end $$;

-- Expires the offers nobody answered and passes the order on. Run this every
-- 30 seconds (pg_cron) or from a scheduled caller.
create or replace function public.expire_order_offers()
returns integer
language plpgsql
security definer
set search_path = public
as $$
declare
  v_row record;
  v_count int := 0;
begin
  for v_row in
    update public.order_offers o
    set answered_at = now(), answer = 'expired'
    where o.answered_at is null
      and o.expires_at < now()
      and o.kind = 'assign'
    returning o.order_id
  loop
    v_count := v_count + 1;
    perform public.offer_next_driver(v_row.order_id);
  end loop;
  return v_count;
end $$;

revoke all on function public.offer_next_driver(uuid) from anon, authenticated;
revoke all on function public.expire_order_offers() from anon, authenticated;

-- A new claimable order starts the cascade. This replaces the broadcast
-- trigger from 20261213_push_new_order_driver.sql.
create or replace function public.on_order_offerable()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if new.status not in ('confirmed', 'preparing', 'onTheWay') then return new; end if;
  if new.driver_id is not null then return new; end if;
  if tg_op = 'UPDATE' and old.status = new.status then return new; end if;
  perform public.offer_next_driver(new.id);
  return new;
end $$;

drop trigger if exists push_new_order_driver on public.orders;
drop trigger if exists order_offer_new on public.orders;
create trigger order_offer_new
after insert or update of status on public.orders
for each row
execute function public.on_order_offerable();


-- The driver's two answers. Accepting is done by the existing claim call, which
-- is where the atomic guard lives; this only records what happened afterwards.
create or replace function public.decline_offer(p_offer_id uuid)
returns jsonb
language plpgsql security definer
set search_path = public
as $$
declare v_offer record;
begin
  select id, order_id, driver_id, answered_at into v_offer
  from public.order_offers where id = p_offer_id;
  if v_offer.id is null or v_offer.driver_id is distinct from auth.uid() then
    return jsonb_build_object('ok', false, 'error', 'العرض ده مش ليك');
  end if;
  if v_offer.answered_at is not null then
    return jsonb_build_object('ok', false, 'error', 'ردك اتسجل قبل كده');
  end if;
  update public.order_offers set answered_at = now(), answer = 'rejected'
  where id = p_offer_id and answered_at is null;
  perform public.offer_next_driver(v_offer.order_id);
  return jsonb_build_object('ok', true);
end $$;

create or replace function public.settle_offer(p_offer_id uuid, p_answer text)
returns jsonb
language plpgsql security definer
set search_path = public
as $$
declare v_offer record;
begin
  if p_answer not in ('accepted', 'superseded') then
    return jsonb_build_object('ok', false, 'error', 'answer غلط');
  end if;
  select id, order_id, driver_id, answered_at into v_offer
  from public.order_offers where id = p_offer_id;
  if v_offer.id is null or v_offer.driver_id is distinct from auth.uid() then
    return jsonb_build_object('ok', false, 'error', 'العرض ده مش ليك');
  end if;
  update public.order_offers set answered_at = now(), answer = p_answer
  where id = p_offer_id and answered_at is null;
  if p_answer = 'accepted' then
    update public.order_offers set answered_at = now(), answer = 'superseded'
    where order_id = v_offer.order_id and id <> p_offer_id and answered_at is null;
  end if;
  return jsonb_build_object('ok', true);
end $$;

grant execute on function public.decline_offer(uuid) to authenticated;
grant execute on function public.settle_offer(uuid, text) to authenticated;

-- The sweep. Scheduled with pg_cron:
--   select cron.schedule('expire_order_offers', '30 seconds',
--                        'select public.expire_order_offers()');
