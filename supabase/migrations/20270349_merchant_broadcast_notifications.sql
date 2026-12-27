-- 20270349_merchant_broadcast_notifications.sql
--
-- The shop sends its own notifications: «عايز يبقى في أبلكيشن تاجر جزء أبعت منه
-- الإشعارات». One message, a choice of who receives it, and a destination the
-- customer lands on when he taps it.
--
-- What this adds:
--
-- 1. notifications gains the destination it opens (home / product / category /
--    offer / chat / link) and who sent it. Until now a notification could only
--    be about an order, so there was nothing to open.
-- 2. merchant_broadcasts: one row per send, with the audience, the zones, the
--    destination, how many people it reached and when — the history screen.
-- 3. merchant_send_notification(): the only way to write one. It checks the
--    caller is the shop, resolves the audience, refuses a link that is not
--    http(s), falls back to «الرئيسية» when the chosen product or category no
--    longer exists, writes one notification per customer, and drops the same
--    words into that customer's thread with the shop so it survives the
--    notification shade.
--
-- Reversible: drop function merchant_send_notification, drop table
-- merchant_broadcasts, drop the four added columns.

-- ── 1. what a notification opens ───────────────────────────────────────────
alter table public.notifications
  add column if not exists destination_kind text,
  add column if not exists destination_id text,
  add column if not exists sent_by uuid,
  add column if not exists broadcast_id uuid;

comment on column public.notifications.destination_kind is
  'Where tapping it lands: home, product, category, offer, chat or link.';
comment on column public.notifications.destination_id is
  'The product or category id, or the offer id. Null for home, chat and link.';

-- ── 2. the history ─────────────────────────────────────────────────────────
create table if not exists public.merchant_broadcasts (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  body text not null default '',
  audience text not null default 'all' check (audience in ('all', 'zones')),
  zones text[] not null default '{}',
  destination_kind text not null default 'home'
    check (destination_kind in ('home', 'product', 'category', 'offer', 'chat', 'link')),
  destination_id text,
  link_url text,
  reach integer not null default 0,
  sent_by uuid references public.profiles (id) on delete set null,
  created_at timestamptz not null default now()
);

create index if not exists merchant_broadcasts_created_idx
  on public.merchant_broadcasts (created_at desc);

alter table public.merchant_broadcasts enable row level security;

revoke all privileges on table public.merchant_broadcasts
  from public, anon, authenticated, service_role;
grant select on table public.merchant_broadcasts to authenticated;

-- The shop reads the history; nobody writes it by hand, only through the
-- function below.
drop policy if exists "merchant_broadcasts_read_shop" on public.merchant_broadcasts;
create policy "merchant_broadcasts_read_shop" on public.merchant_broadcasts
  for select
  using (
    exists (
      select 1 from public.profiles p
       where p.id = auth.uid()
         and p.role in ('merchant', 'staff', 'admin')
    )
  );

-- ── 3. sending ─────────────────────────────────────────────────────────────
drop function if exists
  public.merchant_send_notification(text, text, text, text[], text, text, text);

create or replace function public.merchant_send_notification(
  p_title text,
  p_body text,
  p_audience text default 'all',
  p_zones text[] default '{}',
  p_destination_kind text default 'home',
  p_destination_id text default null,
  p_link text default null
)
returns jsonb
language plpgsql
security definer
set search_path = public, extensions, net, vault
as $$
declare
  v_role text;
  v_me uuid := auth.uid();
  v_title text := btrim(coalesce(p_title, ''));
  v_body text := btrim(coalesce(p_body, ''));
  v_audience text := lower(btrim(coalesce(p_audience, 'all')));
  v_kind text := lower(btrim(coalesce(p_destination_kind, 'home')));
  v_id text := nullif(btrim(coalesce(p_destination_id, '')), '');
  v_link text := nullif(btrim(coalesce(p_link, '')), '');
  v_reach integer := 0;
  v_targets uuid[] := '{}';
  v_broadcast uuid;
  v_push_key text;
  v_row record;
begin
  select p.role into v_role from public.profiles p where p.id = v_me;
  if v_role is null or v_role not in ('merchant', 'staff', 'admin') then
    return jsonb_build_object('ok', false, 'error', 'not_the_shop');
  end if;

  if length(v_title) < 3 then
    return jsonb_build_object('ok', false, 'error', 'title_too_short');
  end if;
  if length(v_body) < 3 then
    return jsonb_build_object('ok', false, 'error', 'body_too_short');
  end if;

  if v_audience not in ('all', 'zones') then
    v_audience := 'all';
  end if;
  if v_audience = 'zones' then
    -- Empty or blank zone names would send to nobody, which reads as a broken
    -- send. Treat it as "everyone" only when nothing usable was picked.
    p_zones := coalesce((
      select array_agg(btrim(z)) from unnest(coalesce(p_zones, '{}')) z
       where nullif(btrim(z), '') is not null
    ), '{}');
    if array_length(p_zones, 1) is null then
      return jsonb_build_object('ok', false, 'error', 'no_zones');
    end if;
  end if;

  -- The destination has to be something that opens. A product or category the
  -- shop deleted between picking it and pressing send falls back to the home
  -- screen instead of a notification that opens nothing.
  if v_kind not in ('home', 'product', 'category', 'offer', 'chat', 'link') then
    v_kind := 'home';
  end if;
  if v_kind = 'product' then
    if v_id is null or not exists (select 1 from public.products p where p.id = v_id) then
      v_kind := 'home';
      v_id := null;
    end if;
  elsif v_kind = 'category' then
    if v_id is null or not exists (select 1 from public.categories c where c.id = v_id) then
      v_kind := 'home';
      v_id := null;
    end if;
  elsif v_kind = 'offer' then
    if v_id is null or not exists (select 1 from public.offers o where o.id::text = v_id) then
      v_kind := 'home';
      v_id := null;
    end if;
  elsif v_kind = 'link' then
    -- Only a real http(s) address with a host. Anything else is refused with a
    -- reason, never sent as a notification that opens nothing.
    if v_link is null
       or v_link !~* '^https?://[^\s/$.?#].[^\s]*$'
       or split_part(split_part(v_link, '://', 2), '/', 1) = '' then
      return jsonb_build_object('ok', false, 'error', 'bad_link');
    end if;
  else
    v_id := null;
  end if;
  if v_kind <> 'link' then
    v_link := null;
  end if;

  insert into public.merchant_broadcasts
    (title, body, audience, zones, destination_kind, destination_id, link_url, sent_by)
  values
    (v_title, v_body, v_audience,
     case when v_audience = 'zones' then p_zones else '{}'::text[] end,
     v_kind, v_id, v_link, v_me)
  returning id into v_broadcast;

  -- Who receives it. «All» is every customer account; a zone set is the
  -- customers whose last order was in one of those zones, because a profile
  -- carries no zone of its own and the order is where the zone is real.
  --
  -- An array, not a temporary table: the pooler this runs behind hands each
  -- statement its own session, and a temp table would not survive the trip.
  if v_audience = 'all' then
    select array_agg(p.id) into v_targets
      from public.profiles p where p.role = 'customer';
  else
    select array_agg(x.user_id) into v_targets
      from (
        select distinct on (o.user_id) o.user_id
          from public.orders o
         where o.user_id is not null
           and btrim(coalesce(o.zone_name, '')) = any (p_zones)
         order by o.user_id, o.created_at desc
      ) x;
  end if;
  v_targets := coalesce(v_targets, '{}'::uuid[]);
  v_reach := coalesce(array_length(v_targets, 1), 0);

  if v_reach > 0 then
    -- The phone notification, on top of the row: without it the shop's message
    -- only appears when the customer opens the app, which is not what «ابعت
    -- إشعار» means. A push that fails never fails the send — the row and the
    -- chat message are already written, and the shop is told the reach.
    begin
      select decrypted_secret into v_push_key
        from vault.decrypted_secrets
       where name = 'send_push_service_key'
       limit 1;
    exception when others then
      v_push_key := null;
    end;

    for v_row in
      insert into public.notifications
        (user_id, title, body, kind, destination_kind, destination_id, sent_by, broadcast_id)
      select t, v_title, v_body, 'system', v_kind, v_id, v_me, v_broadcast
        from unnest(v_targets) t
      returning id, user_id
    loop
      if v_push_key is not null then
        begin
          perform net.http_post(
            url := 'https://jswandwvasileehciyyt.supabase.co/functions/v1/send-push',
            headers := jsonb_build_object(
              'Content-Type', 'application/json',
              'Authorization', 'Bearer ' || v_push_key
            ),
            body := jsonb_build_object(
              'app', 'customer',
              'user_ids', jsonb_build_array(v_row.user_id),
              'title', v_title,
              'body', v_body,
              'channel_id', 'osman_alerts_v4',
              'notification_id', v_row.id,
              'data', jsonb_build_object(
                'type', 'broadcast',
                'notification_id', v_row.id,
                'destination_kind', v_kind,
                'destination_id', coalesce(v_id, ''),
                'link_url', coalesce(v_link, '')
              )
            ),
            timeout_milliseconds := 5000
          );
        exception when others then
          raise warning 'broadcast push skipped for %: %', v_row.user_id, sqlerrm;
        end;
      end if;
    end loop;

    -- The same words land in the customer's conversation with the shop, so a
    -- customer who opens the app tomorrow still sees what was said.
    insert into public.customer_threads (customer_id)
    select t from unnest(v_targets) t
    on conflict (customer_id) do nothing;

    insert into public.customer_thread_messages
      (thread_id, customer_id, sender_id, sender_role, kind, body)
    select th.id, th.customer_id, v_me, 'merchant', 'text',
           v_title || E'\n' || v_body
      from public.customer_threads th
     where th.customer_id = any (v_targets);
  end if;

  update public.merchant_broadcasts set reach = v_reach where id = v_broadcast;

  return jsonb_build_object(
    'ok', true,
    'reach', v_reach,
    'broadcast_id', v_broadcast,
    'destination_kind', v_kind,
    'link', v_link
  );
end;
$$;

comment on function public.merchant_send_notification(text, text, text, text[], text, text, text) is
  'The shop sends a notification to all customers or to the zones it picks, with the screen it opens; one row per customer plus the same words in that customer''s thread.';

revoke all privileges on function
  public.merchant_send_notification(text, text, text, text[], text, text, text)
  from public, anon, authenticated, service_role;
grant execute on function
  public.merchant_send_notification(text, text, text, text[], text, text, text)
  to authenticated;

-- ── 4. how many people it will reach, before he presses send ───────────────
--
-- The same rule the send uses, so the number on the confirmation is the number
-- that actually receives it. It reads only; it writes nothing.
drop function if exists public.merchant_broadcast_reach(text, text[]);

create or replace function public.merchant_broadcast_reach(
  p_audience text default 'all',
  p_zones text[] default '{}'
)
returns jsonb
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  v_role text;
  v_audience text := lower(btrim(coalesce(p_audience, 'all')));
  v_count integer := 0;
begin
  -- jsonb, not a bare integer: the app's rpc() helper answers with an object,
  -- and a scalar would reach it as "nothing came back".
  select p.role into v_role from public.profiles p where p.id = auth.uid();
  if v_role is null or v_role not in ('merchant', 'staff', 'admin') then
    return jsonb_build_object('reach', 0);
  end if;

  if v_audience = 'all' then
    select count(*)::integer into v_count
      from public.profiles p where p.role = 'customer';
  else
    select count(distinct o.user_id)::integer into v_count
      from public.orders o
     where o.user_id is not null
       and btrim(coalesce(o.zone_name, '')) = any (coalesce(p_zones, '{}'));
  end if;
  return jsonb_build_object('reach', v_count);
end;
$$;

revoke all privileges on function public.merchant_broadcast_reach(text, text[])
  from public, anon, authenticated, service_role;
grant execute on function public.merchant_broadcast_reach(text, text[]) to authenticated;
