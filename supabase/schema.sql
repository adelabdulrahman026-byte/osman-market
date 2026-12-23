-- ═══════════════════════════════════════════════════════════════════════════
-- عثمان ماركت — Supabase schema
-- Run once in the Supabase SQL editor (or `supabase db push`).
--
-- Payment rule enforced here: money is only captured AFTER the merchant
-- confirms the order. `payments.state` moves authorized → captured, and the
-- capture edge function refuses to run while merchant_confirmed = false.
-- ═══════════════════════════════════════════════════════════════════════════

create extension if not exists "pgcrypto";

-- ── Profiles ────────────────────────────────────────────────────────────────
create table if not exists public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  name text not null default '',
  phone text unique not null,
  whatsapp_verified boolean not null default false,
  pin_hash text,
  biometrics_enabled boolean not null default false,
  points integer not null default 0,
  push_token text,
  role text not null default 'customer'
    check (role in ('customer', 'merchant', 'driver')),
  merchant_code text,
  created_at timestamptz not null default now()
);

create unique index if not exists profiles_merchant_code_idx on public.profiles (merchant_code);

-- Auto-create a profile whenever the OTP function creates an auth user.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer set search_path = public
as $$
begin
  insert into public.profiles (id, phone, name)
  values (
    new.id,
    coalesce(new.phone, new.raw_user_meta_data ->> 'phone', ''),
    coalesce(new.raw_user_meta_data ->> 'name', '')
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- ── Zones & voting ──────────────────────────────────────────────────────────
create table if not exists public.zones (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  delivery_fee numeric(10,2) not null default 12 check (delivery_fee >= 0),
  lat double precision not null,
  lng double precision not null,
  radius_km double precision not null default 3,
  polygon jsonb not null default '[]'::jsonb,
  eta_minutes integer not null default 30,
  active boolean not null default true,
  votes integer not null default 0,
  created_at timestamptz not null default now()
);

create table if not exists public.zone_votes (
  id uuid primary key default gen_random_uuid(),
  zone_id uuid not null references public.zones (id) on delete cascade,
  user_id uuid not null references auth.users (id) on delete cascade,
  created_at timestamptz not null default now(),
  unique (zone_id, user_id)
);

create table if not exists public.zone_requests (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users (id) on delete set null,
  name text not null,
  landmark text not null default '',
  lat double precision,
  lng double precision,
  created_at timestamptz not null default now()
);

-- One vote per user per zone; bumps the counter atomically.
create or replace function public.vote_zone(p_zone_id uuid)
returns json
language plpgsql
security definer set search_path = public
as $$
declare
  uid uuid := auth.uid();
begin
  if uid is null then
    return json_build_object('ok', false, 'error', 'not_authenticated');
  end if;

  insert into public.zone_votes (zone_id, user_id)
  values (p_zone_id, uid)
  on conflict (zone_id, user_id) do nothing;

  if not found then
    return json_build_object('ok', false, 'error', 'already_voted');
  end if;

  update public.zones set votes = votes + 1 where id = p_zone_id;
  return json_build_object('ok', true);
end;
$$;

create or replace function public.request_zone(p_name text, p_landmark text default '')
returns json
language plpgsql
security definer set search_path = public
as $$
begin
  insert into public.zone_requests (user_id, name, landmark)
  values (auth.uid(), p_name, p_landmark);
  return json_build_object('ok', true);
end;
$$;

-- ── Catalog (optional: app falls back to bundled demo data) ────────────────
create table if not exists public.categories (
  id text primary key,
  name text not null,
  image_url text not null default '',
  emoji text not null default '🛒',
  sort integer not null default 0
);

create table if not exists public.shops (
  id text primary key,
  name text not null,
  emoji text not null default '🏪',
  rating numeric(2,1) not null default 4.8,
  eta_minutes integer not null default 30
);

create table if not exists public.products (
  id text primary key,
  category_id text references public.categories (id),
  shop_id text references public.shops (id),
  name text not null,
  subtitle text not null default '',
  barcode text not null default '',   -- الكود/الباركود الممسوح عند التحقق
  image_url text not null default '', -- صورة المنتج (storage bucket: product-images)
  emoji text not null default '🛒',
  unit text not null default '',
  vat_percent numeric(5,2) not null default 0 check (vat_percent >= 0 and vat_percent <= 100),
  vat_included boolean not null default true,
  price numeric(10,2) not null,
  old_price numeric(10,2),
  rating numeric(2,1) not null default 4.7,
  description text not null default '',
  is_popular boolean not null default false,
  low_stock_threshold integer not null default 5 check (low_stock_threshold >= 0),
  stock integer not null default 100
);

create table if not exists public.banners (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  subtitle text not null default '',
  emoji text not null default '🎉',
  slot text not null default 'top' check (slot in ('top', 'middle', 'bottom')),
  cta text not null default 'اطلب دلوقتي',
  gradient_from text not null default '#1F5EFF',
  gradient_to text not null default '#6FD4FF',
  active boolean not null default true,
  sort integer not null default 0
);

-- ── Orders & payments ───────────────────────────────────────────────────────
create table if not exists public.orders (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  code text not null,
  status text not null default 'awaitingMerchant'
    check (status in ('awaitingMerchant','confirmed','preparing','onTheWay','delivered','cancelled')),
  merchant_confirmed boolean not null default false,
  merchant_confirmed_at timestamptz,
  vat_amount numeric(10,2) not null default 0,
  vat_added numeric(10,2) not null default 0,
  subtotal numeric(10,2) not null,
  discount numeric(10,2) not null default 0,
  delivery_fee numeric(10,2) not null default 0,
  total numeric(10,2) not null,
  promo_code text,
  payment_method text not null check (payment_method in ('cash','card','fawry','wallet')),
  payment_state text not null default 'none'
    check (payment_state in ('none','authorized','captured','cashOnDelivery','refunded','failed')),
  payment_reference text,
  fawry_code text,
  captured_at timestamptz,
  zone_name text not null default '',
  address jsonb not null default '{}'::jsonb,
  note text not null default '',
  eta_minutes integer not null default 30,
  driver_id uuid references public.profiles (id),
  driver_name text,
  driver_phone text,
  pickup_photo_url text,
  dispatched_at timestamptz,
  delivered_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.order_lines (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders (id) on delete cascade,
  product_id text not null references public.products (id),
  product_name text not null,
  image_url text not null default '',
  barcode text not null default '',
  emoji text not null default '🛒',
  unit text not null default '',
  vat_percent numeric(5,2) not null default 0 check (vat_percent >= 0 and vat_percent <= 100),
  vat_included boolean not null default true,
  price numeric(10,2) not null,
  quantity integer not null check (quantity > 0),
  -- Substitution flow: الماركت يقترح بديل والعميل يوافق أو يرفض
  status text not null default 'ok'
    check (status in ('ok','substitute_offered','substituted','removed')),
  substitute_product_id text references public.products (id),
  substitute_name text not null default '',
  substitute_price numeric(10,2),
  substitute_image_url text not null default '',
  created_at timestamptz not null default now()
);

create unique index if not exists order_lines_order_product_idx
  on public.order_lines (order_id, product_id);

create table if not exists public.payments (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders (id) on delete cascade,
  user_id uuid not null references auth.users (id) on delete cascade,
  method text not null,
  amount numeric(10,2) not null,
  currency text not null default 'EGP',
  state text not null default 'authorized'
    check (state in ('authorized','captured','voided','failed')),
  reference text,
  fawry_code text,
  authorized_at timestamptz not null default now(),
  captured_at timestamptz,
  voided_at timestamptz,
  gateway_payload jsonb
);

-- ── Notifications ───────────────────────────────────────────────────────────
create table if not exists public.notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  title text not null,
  body text not null default '',
  kind text not null default 'order' check (kind in ('order','offer','account','zone','payment','promo','system','substitution')),
  order_id uuid references public.orders (id) on delete set null,
  read boolean not null default false,
  created_at timestamptz not null default now()
);

-- Every order status change creates an in-app notification. A database
-- webhook / edge function can read this table and fan out to FCM using
-- profiles.push_token (see NotificationService.registerPushToken in the app).
-- The merchant «طلب جديد» push. Its trigger is created by
-- migrations/20261224_unpaid_card_orders.sql, which makes it fire only once the
-- order's money has landed. Lives here too so a from-scratch build matches the
-- live project.
create extension if not exists pg_net;

create or replace function public.push_new_order()
returns trigger
language plpgsql
security definer
set search_path = public, extensions, net, vault
as $$
declare
  v_key text;
  v_url text := 'https://jswandwvasileehciyyt.supabase.co/functions/v1/send-push';
  v_body text;
  v_title text := 'طلب جديد 🛒';
  v_row record;
begin
  begin
    v_body := 'طلب ' || coalesce(new.code, '') || ' بقيمة ' ||
      coalesce(to_char(new.total, 'FM999999990.00'), '') || ' ج.م';

    select decrypted_secret into v_key
    from vault.decrypted_secrets
    where name = 'send_push_service_key'
    limit 1;

    for v_row in
      insert into public.notifications (user_id, title, body, kind, order_id)
      select p.id, v_title, v_body, 'order', new.id
      from public.profiles p
      where p.role = 'merchant' and p.phone is not null
      returning id, user_id
    loop
      if v_key is not null then
        perform net.http_post(
          url := v_url,
          headers := jsonb_build_object(
            'Content-Type', 'application/json',
            'Authorization', 'Bearer ' || v_key
          ),
          body := jsonb_build_object(
            'app', 'merchant',
            'user_ids', jsonb_build_array(v_row.user_id),
            'title', v_title,
            'body', v_body,
            'channel_id', 'osman_alerts_v4',
            'notification_id', v_row.id,
            'data', jsonb_build_object(
              'type', 'new_order',
              'order_id', new.id
            )
          ),
          timeout_milliseconds := 5000
        );
      end if;
    end loop;
  exception when others then
    raise warning 'push_new_order skipped for order %: %', new.id, sqlerrm;
  end;

  return new;
end;
$$;

create or replace function public.notify_order_change()
returns trigger
language plpgsql
security definer set search_path = public
as $$
declare
  msg text;
begin
  if new.status is distinct from old.status then
    msg := case new.status
      when 'confirmed' then 'المتجر أكد طلبك ✅'
      when 'preparing' then 'بنجهز طلبك دلوقتي 👨‍🍳'
      when 'onTheWay' then 'الكابتن خرج يوصلك 🛵'
      when 'delivered' then 'طلبك وصل، بالهنا والشفا 🎉'
      when 'cancelled' then 'تم إلغاء الطلب وتحرير أي مبلغ محجوز'
      else 'تم استلام طلبك وبانتظار تأكيد المتجر'
    end;
    insert into public.notifications (user_id, title, body, kind, order_id)
    values (new.user_id, msg, 'طلب ' || new.code, 'order', new.id);
  end if;
  new.updated_at := now();
  return new;
end;
$$;

drop trigger if exists on_order_status_change on public.orders;
create trigger on_order_status_change
  before update on public.orders
  for each row execute function public.notify_order_change();

-- ── OTP challenges (server-only, never readable by clients) ────────────────
create table if not exists public.otp_challenges (
  id uuid primary key default gen_random_uuid(),
  phone text not null,
  code_hash text not null,
  name text not null default '',
  attempts integer not null default 0,
  expires_at timestamptz not null,
  consumed boolean not null default false,
  created_at timestamptz not null default now()
);
create index if not exists otp_challenges_phone_idx on public.otp_challenges (phone, created_at desc);

-- ═══════════════════════════════════════════════════════════════════════════
-- Row Level Security
-- ═══════════════════════════════════════════════════════════════════════════
alter table public.profiles enable row level security;
alter table public.zones enable row level security;
alter table public.zone_votes enable row level security;
alter table public.zone_requests enable row level security;
alter table public.categories enable row level security;
alter table public.shops enable row level security;
alter table public.products enable row level security;
alter table public.banners enable row level security;
alter table public.orders enable row level security;
alter table public.order_messages enable row level security;
alter table public.order_lines enable row level security;
alter table public.payments enable row level security;
alter table public.notifications enable row level security;
alter table public.otp_challenges enable row level security;

-- Profiles: own row only.
create policy "profiles_select_own" on public.profiles for select using (auth.uid() = id);
create policy "profiles_update_own" on public.profiles for update using (auth.uid() = id);
revoke insert,update,delete on public.profiles from anon,authenticated;
grant select on public.profiles to authenticated;
grant update(name) on public.profiles to authenticated;

-- Catalog & zones: public read.
create policy "zones_read" on public.zones for select using (true);

-- ── Popup offers (market-controlled) ───────────────────────────────────────
-- The merchant curates these; the customer app pops the newest active one
-- on launch until dismissed.
create table if not exists public.offers (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  body text not null default '',
  emoji text not null default '🎁',
  image_url text,
  promo_code text,
  cta text not null default 'اطلب دلوقتي',
  gradient_from text not null default '#8B5CF6',
  gradient_to text not null default '#FF5470',
  active boolean not null default true,
  sort integer not null default 0,
  created_at timestamptz not null default now()
);
alter table public.offers enable row level security;
create policy "offers_read" on public.offers for select using (active);

-- Market control center: merchants manage banners, zones and offers from
-- their app. Products already have their own merchant surface (Stage 1).
create policy "banners_write_merchant" on public.banners for all
  using (exists (select 1 from public.profiles where id = auth.uid() and role = 'merchant'))
  with check (exists (select 1 from public.profiles where id = auth.uid() and role = 'merchant'));
create policy "zones_write_merchant" on public.zones for all
  using (exists (select 1 from public.profiles where id = auth.uid() and role = 'merchant'))
  with check (exists (select 1 from public.profiles where id = auth.uid() and role = 'merchant'));
create policy "offers_write_merchant" on public.offers for all
  using (exists (select 1 from public.profiles where id = auth.uid() and role = 'merchant'))
  with check (exists (select 1 from public.profiles where id = auth.uid() and role = 'merchant'));
create policy "categories_read" on public.categories for select using (true);
create policy "shops_read" on public.shops for select using (true);
create policy "products_read" on public.products for select using (true);
create policy "banners_read" on public.banners for select using (active);

-- Votes/requests: insert own, read own. Counters change only via vote_zone().
create policy "zone_votes_read_own" on public.zone_votes for select using (auth.uid() = user_id);
create policy "zone_votes_insert_own" on public.zone_votes for insert with check (auth.uid() = user_id);
create policy "zone_requests_insert_own" on public.zone_requests for insert with check (auth.uid() = user_id);

-- ── Order chat (customer ↔ driver ↔ merchant) ────────────────────────────
create table if not exists public.order_messages (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders (id) on delete cascade,
  sender_id uuid not null references public.profiles (id),
  sender_role text not null check (sender_role in ('customer','merchant','driver')),
  body text not null,
  -- A substitute offer is a card, not a sentence: kind says which, payload
  -- carries the options, and line_id ties the card to the order line it is
  -- about so the customer's answer can close it.
  kind text not null default 'text',
  payload jsonb,
  line_id uuid references public.order_lines (id) on delete cascade,
  created_at timestamptz not null default now()
);
create index if not exists order_messages_order_idx on public.order_messages (order_id, created_at);

-- Orders: customers see/create their own. Merchants update via service role
-- or a `merchant` claim; capture is enforced inside the edge function.
create policy "orders_select_own" on public.orders for select using (auth.uid() = user_id);
create policy "orders_insert_own" on public.orders for insert with check (auth.uid() = user_id);
create policy "orders_update_own" on public.orders for update
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

create policy "order_lines_select_own" on public.order_lines for select
  using (exists (select 1 from public.orders o where o.id = order_id and o.user_id = auth.uid()));
create policy "order_lines_insert_own" on public.order_lines for insert
  with check (exists (select 1 from public.orders o where o.id = order_id and o.user_id = auth.uid()));

create policy "payments_select_own" on public.payments for select using (auth.uid() = user_id);

-- Drivers see orders assigned to them, plus unassigned orders ready for
-- pickup (so they can claim one).
create policy "orders_select_driver" on public.orders for select
  using (
    auth.uid() = driver_id
    or (
      driver_id is null
      and status = 'onTheWay'
      and exists (
        select 1 from public.profiles
        where id = auth.uid() and role = 'driver'
      )
    )
  );

-- Order chat: participants only (the customer, the assigned driver, any
-- merchant account).
create policy "order_messages_select_participants" on public.order_messages for select
  using (
    exists (
      select 1 from public.orders o
      where o.id = order_id
        and (
          o.user_id = auth.uid()
          or o.driver_id = auth.uid()
          or exists (
            select 1 from public.profiles p
            where p.id = auth.uid() and p.role = 'merchant'
          )
        )
    )
  );
create policy "order_messages_insert_participants" on public.order_messages for insert
  with check (
    sender_id = auth.uid()
    and exists (
      select 1 from public.orders o
      where o.id = order_id
        and (
          (o.user_id = auth.uid() and sender_role = 'customer')
          or (o.driver_id = auth.uid() and sender_role = 'driver')
          or (
            sender_role = 'merchant'
            and exists (
              select 1 from public.profiles p
              where p.id = auth.uid() and p.role = 'merchant'
            )
          )
        )
    )
  );

create policy "notifications_select_own" on public.notifications for select using (auth.uid() = user_id);
create policy "notifications_update_own" on public.notifications for update using (auth.uid() = user_id);

-- otp_challenges: no client policies at all → only the service role (edge
-- functions) can read/write it.

-- Realtime for the in-app notification inbox.
alter publication supabase_realtime add table public.notifications;
alter publication supabase_realtime add table public.order_messages;

-- ── Product images storage ─────────────────────────────────────────────────
-- Public bucket for product photos. Only signed-in merchants can write.
insert into storage.buckets (id, name, public)
values ('product-images', 'product-images', true)
on conflict (id) do nothing;

drop policy if exists "product_images_read" on storage.objects;
create policy "product_images_read" on storage.objects for select
  using (bucket_id = 'product-images');

drop policy if exists "product_images_write" on storage.objects;
create policy "product_images_write" on storage.objects for insert
  with check (
    bucket_id = 'product-images'
    and exists (
      select 1 from public.profiles
      where id = auth.uid() and role = 'merchant'
    )
  );

drop policy if exists "product_images_update" on storage.objects;
create policy "product_images_update" on storage.objects for update
  using (
    bucket_id = 'product-images'
    and exists (
      select 1 from public.profiles
      where id = auth.uid() and role = 'merchant'
    )
  );

-- ── Order pickup photos storage ───────────────────────────────────────────
-- Public bucket for the driver's proof-of-pickup photo, shown to the
-- customer in the order page. Only signed-in drivers can write.
insert into storage.buckets (id, name, public)
values ('order-photos', 'order-photos', true)
on conflict (id) do nothing;

drop policy if exists "order_photos_read" on storage.objects;
create policy "order_photos_read" on storage.objects for select
  using (bucket_id = 'order-photos');

drop policy if exists "order_photos_write" on storage.objects;
create policy "order_photos_write" on storage.objects for insert
  with check (
    bucket_id = 'order-photos'
    and exists (
      select 1 from public.profiles
      where id = auth.uid() and role in ('driver', 'merchant')
    )
  );


-- ════════════════════════════════════════════════════════════════════════════
-- merchant_staff — the merchant's own staff accounts, restored from production
-- on 2026-12-23 (see migrations/20261223_merchant_staff.sql). The staff edge
-- functions read it; "owner" means a merchant profile that is NOT in this table.
-- ════════════════════════════════════════════════════════════════════════════
-- public.merchant_staff — the live definition.
--
-- Dumped from project jswandwvasileehciyyt on 2026-12-23 (catalog queries, not
-- pg_dump: the server is 17.12 and the client available here is 14). Nothing in
-- the repo defines this table. It holds 0 rows today.
--
-- What is here: columns with types and defaults, every constraint, the RLS
-- state, both policies. What is not: the standard Supabase table grants (anon,
-- authenticated and service_role hold the usual INSERT/SELECT/UPDATE/DELETE on
-- every public table; RLS is what actually restricts them) and ownership. There
-- are NO triggers on this table, and the two indexes are the ones the primary
-- key and the unique constraint create by themselves — nothing extra.

create table if not exists public.merchant_staff (
  id          uuid        primary key default gen_random_uuid(),
  user_id     uuid        not null
                          references auth.users (id) on delete cascade,
  staff_role  text        not null default 'cashier'
                          check (staff_role in ('cashier', 'order_manager', 'catalog_manager')),
  permissions jsonb       not null default '{}'::jsonb,
  active      boolean     not null default true,
  added_by    uuid        references auth.users (id),
  created_at  timestamptz not null default now(),
  constraint merchant_staff_user_id_key unique (user_id)
);

alter table public.merchant_staff enable row level security;

-- A staff member may read their own row (the app uses it to know its role and
-- permissions).
create policy merchant_staff_select_own on public.merchant_staff
  for select
  to public
  using (user_id = auth.uid());

-- The owner may do anything — and the second half of the condition is what
-- stops a staff member who is themselves in this table from acting as the
-- owner, even though their profile role is 'merchant'.
create policy merchant_staff_owner_all on public.merchant_staff
  for all
  to public
  using (
    exists (
      select 1 from public.profiles p
       where p.id = auth.uid() and p.role = 'merchant'
    )
    and not exists (
      select 1 from public.merchant_staff s
       where s.user_id = auth.uid()
    )
  )
  with check (
    exists (
      select 1 from public.profiles p
       where p.id = auth.uid() and p.role = 'merchant'
    )
    and not exists (
      select 1 from public.merchant_staff s
       where s.user_id = auth.uid()
    )
  );


-- ════════════════════════════════════════════════════════════════════════════
-- The live-only functions, restored from the production database on 2026-12-23
-- (see migrations/20261223_live_functions_restored.sql). They are here so this
-- file alone rebuilds what is running; no behaviour was changed.
-- ════════════════════════════════════════════════════════════════════════════

-- ── The helpers the rest call ─────────────────────────────────────────────


-- osman_driver_bonus_progress.sql
-- public.osman_driver_bonus_progress(p_driver uuid, p_week_start date)
CREATE OR REPLACE FUNCTION public.osman_driver_bonus_progress(p_driver uuid, p_week_start date DEFAULT NULL::date)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  m jsonb;
  sc jsonb;
  v_batch int;
  v_rules jsonb := '[]'::jsonb;
  r record;
  st jsonb;
begin
  m := public.osman_driver_metrics(p_driver, p_week_start, null);
  sc := public.osman_score_metrics(m);
  v_batch := (sc->>'batch_no')::int;

  for r in
    select * from public.driver_bonus_rules b
     where b.active
       and (b.starts_on is null or b.starts_on <= coalesce(p_week_start, public.osman_week_start(now())))
       and (b.ends_on is null or b.ends_on >= coalesce(p_week_start, public.osman_week_start(now())))
       and (b.batch_scope is null or v_batch = any(b.batch_scope))
     order by b.reward_egp desc, b.created_at
  loop
    st := public.osman_bonus_state(to_jsonb(r), m, sc);
    v_rules := v_rules || jsonb_build_array(jsonb_build_object(
      'rule_id', r.id,
      'title', r.title,
      'metric', r.metric,
      'period', r.period,
      'reward_egp', r.reward_egp,
      'state', st
    ));
  end loop;

  return v_rules;
end $function$


-- osman_driver_earnings.sql
-- public.osman_driver_earnings(p_driver uuid)
CREATE OR REPLACE FUNCTION public.osman_driver_earnings(p_driver uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_balance numeric;
  v_paid numeric;
  v_period text;
  v_entries jsonb;
  v_payouts jsonb;
begin
  perform public.osman_ledger_sync(p_driver);

  select coalesce(sum(amount_egp), 0) into v_balance
    from public.driver_earnings where driver_id = p_driver and payout_id is null;
  select coalesce(sum(amount_egp), 0) into v_paid
    from public.driver_earnings where driver_id = p_driver and payout_id is not null;
  select period into v_period from public.driver_payout_settings where driver_id = p_driver;

  select coalesce(jsonb_agg(jsonb_build_object(
           'id', e.id, 'kind', e.kind, 'amount_egp', e.amount_egp,
           'note', e.note, 'earned_at', e.earned_at, 'paid', e.payout_id is not null)
           order by e.earned_at desc), '[]'::jsonb)
    into v_entries
    from (select * from public.driver_earnings where driver_id = p_driver order by earned_at desc limit 60) e;

  select coalesce(jsonb_agg(jsonb_build_object(
           'id', p.id, 'period_start', p.period_start, 'period_end', p.period_end,
           'amount_egp', p.amount_egp, 'paid_at', p.paid_at, 'note', p.note)
           order by p.paid_at desc), '[]'::jsonb)
    into v_payouts
    from (select * from public.driver_payouts where driver_id = p_driver order by paid_at desc limit 24) p;

  return jsonb_build_object(
    'driver_id', p_driver,
    'balance_egp', v_balance,
    'paid_total_egp', v_paid,
    'payout_period', coalesce(v_period, 'weekly'),
    'entries', v_entries,
    'payouts', v_payouts
  );
end $function$


-- osman_driver_score.sql
-- public.osman_driver_score(p_driver uuid, p_week_start date, p_window_days integer)
CREATE OR REPLACE FUNCTION public.osman_driver_score(p_driver uuid, p_week_start date DEFAULT NULL::date, p_window_days integer DEFAULT NULL::integer)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  m jsonb;
  sc jsonb;
begin
  m := public.osman_driver_metrics(p_driver, p_week_start, p_window_days);
  sc := public.osman_score_metrics(m);
  return sc || jsonb_build_object('metrics', m, 'week_start', m->'week_start');
end $function$


-- osman_week_start.sql
-- public.osman_week_start(p_ts timestamp with time zone)
CREATE OR REPLACE FUNCTION public.osman_week_start(p_ts timestamp with time zone DEFAULT now())
 RETURNS date
 LANGUAGE sql
 IMMUTABLE
AS $function$
  select (date_trunc('week', p_ts at time zone 'Africa/Cairo'))::date
$function$


-- ── The rest of the live-only functions ─────────────────────────────────────────────


-- apply_cat_name_override.sql
-- public.apply_cat_name_override()
CREATE OR REPLACE FUNCTION public.apply_cat_name_override()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare v text;
begin
  select n.name into v from public.pos_cat_name n where n.group_id = new.id;
  if v is not null and v <> '' then
    new.name := v;
  end if;
  return new;
end;
$function$


-- apply_promo_on_order.sql
-- public.apply_promo_on_order()
CREATE OR REPLACE FUNCTION public.apply_promo_on_order()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  priced record;
  previous numeric := coalesce(old.discount, 0);
begin
  if new.promo_code is null or btrim(new.promo_code) = '' then
    new.promo_code := null;
    if tg_op = 'UPDATE' and previous <> 0 then
      new.discount := 0;
      new.total := new.total + previous;
    end if;
    return new;
  end if;

  select * into priced from public.price_promo(new.promo_code, new.subtotal, coalesce(new.delivery_fee, 0));
  if not priced.ok then
    raise exception '%', priced.message using errcode = 'P0001';
  end if;

  new.promo_code := priced.code;
  new.discount := priced.discount;
  new.total := greatest(0, new.total - (priced.discount - previous));
  return new;
end;
$function$


-- apply_stock_on_order_change.sql
-- public.apply_stock_on_order_change()
CREATE OR REPLACE FUNCTION public.apply_stock_on_order_change()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  if new.merchant_confirmed and not coalesce(old.merchant_confirmed, false) then
    update public.products p
       set stock = greatest(0, p.stock - l.quantity)
      from public.order_lines l
     where l.order_id = new.id
       and l.status in ('ok', 'substituted')
       and p.id = l.product_id;
  elsif new.status = 'cancelled'
        and old.status is distinct from 'cancelled'
        and coalesce(old.merchant_confirmed, false) then
    update public.products p
       set stock = p.stock + l.quantity
      from public.order_lines l
     where l.order_id = new.id
       and l.status in ('ok', 'substituted')
       and p.id = l.product_id;
  end if;
  return new;
end;
$function$


-- award_instore_points.sql
-- public.award_instore_points(p_phone text, p_amount numeric)
CREATE OR REPLACE FUNCTION public.award_instore_points(p_phone text, p_amount numeric)
 RETURNS integer
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare cid uuid; earned integer; rate integer;
begin
  if not exists(select 1 from public.profiles where id=auth.uid() and role='merchant') then raise exception 'merchant only'; end if;
  if p_amount is null or p_amount<=0 or p_amount>100000 then raise exception 'bad amount'; end if;
  select id into cid from public.profiles where phone=p_phone and role='customer';
  if cid is null then raise exception 'customer not found'; end if;
  select egp_per_point into rate from public.loyalty_settings where id = true;
  rate := greatest(coalesce(rate, 10), 1);
  earned=greatest(1,floor(p_amount/rate)::integer);
  insert into public.instore_awards(customer_id,merchant_id,amount,points) values(cid,auth.uid(),p_amount,earned);
  update public.profiles set points=points+earned where id=cid;
  return earned;
end $function$


-- catalog_price_claim.sql
-- public.catalog_price_claim(p_slot_key text)
CREATE OR REPLACE FUNCTION public.catalog_price_claim(p_slot_key text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public'
AS $function$
declare r public.catalog_price_runs%rowtype;
begin
  perform pg_advisory_xact_lock(hashtextextended('osman_catalog_sync_claim',0));
  -- the nightly full crawl owns the site rate while it runs
  if exists(select 1 from public.catalog_sync_runs where status in ('running','ready')) then return jsonb_build_object('status','idle'); end if;
  select * into r from public.catalog_price_runs where status in ('running','ready') order by started_at limit 1 for update;
  if not found then
    -- inside the nightly window, let the full crawl start first
    if p_slot_key is not null and not exists(select 1 from public.catalog_sync_runs where slot_key=p_slot_key) then return jsonb_build_object('status','idle'); end if;
    -- start a new pass only 10 minutes after the previous one started
    -- after a blocked pass wait 20 minutes instead of 10: being throttled means we are asking too hard
    if exists(select 1 from public.catalog_price_runs where started_at > now()-interval '570 seconds') then return jsonb_build_object('status','idle'); end if;
    if (select status from public.catalog_price_runs order by started_at desc limit 1)='blocked'
       and exists(select 1 from public.catalog_price_runs where started_at > now()-interval '1170 seconds') then return jsonb_build_object('status','idle'); end if;
    insert into public.catalog_price_runs(run_id,status) values('p-'||to_char(now() at time zone 'UTC','YYYYMMDDHH24MISS'),'running') returning * into r;
  end if;
  if r.status='ready' then return jsonb_build_object('status','ready','run_id',r.run_id); end if;
  if r.lease_until is not null and r.lease_until>clock_timestamp() then return jsonb_build_object('status','busy','run_id',r.run_id); end if;
  -- a pass that has been open for over 30 minutes is abandoned
  if r.started_at < now()-interval '30 minutes' then
    update public.catalog_price_runs set status='blocked',error_detail='pass abandoned after 30 minutes',lease_until=null,finished_at=now() where run_id=r.run_id;
    return jsonb_build_object('status','idle');
  end if;
  update public.catalog_price_runs set lease_until=clock_timestamp()+interval '100 seconds' where run_id=r.run_id;
  return jsonb_build_object('status','chunk','run_id',r.run_id,'offset',r.next_offset);
end; $function$


-- catalog_price_finalize.sql
-- public.catalog_price_finalize(p_run_id text)
CREATE OR REPLACE FUNCTION public.catalog_price_finalize(p_run_id text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public'
AS $function$
declare r public.catalog_price_runs%rowtype; staged integer; changed integer; upd_n integer; queued integer; zero_n integer; known integer;
begin
  perform pg_advisory_xact_lock(hashtextextended('osman_catalog_sync_finalize',0));
  select * into r from public.catalog_price_runs where run_id=p_run_id for update;
  if not found or r.status<>'ready' then raise exception 'price run is not ready'; end if;
  select count(*) into staged from public.catalog_price_stage where run_id=p_run_id;
  select count(*) into known from public.catalog_sync_known_ids;
  -- a short listing means the site or the read went wrong: write nothing
  if staged < greatest(2000, (known*0.8)::integer) then
    update public.catalog_price_runs set status='blocked',error_detail='listing too short: '||staged||' items; nothing written',finished_at=now() where run_id=p_run_id;
    return jsonb_build_object('status','blocked','staged',staged);
  end if;
  select count(*) into changed from public.catalog_price_stage s join public.products p on p.id='osm-'||s.site_id where s.run_id=p_run_id and s.price>0 and p.price is distinct from s.price and not coalesce('price' = any(p.merchant_locked), false);
  -- a mass change looks like a listing fault, not a real day of price edits: write nothing
  if changed > greatest(300, (staged*0.4)::integer) then
    update public.catalog_price_runs set status='blocked',error_detail='too many price changes in one pass ('||changed||'); nothing written',finished_at=now() where run_id=p_run_id;
    return jsonb_build_object('status','blocked','changed',changed);
  end if;
  update public.products p set price=s.price from public.catalog_price_stage s
    where s.run_id=p_run_id and p.id='osm-'||s.site_id and s.price>0 and p.price is distinct from s.price and not coalesce('price' = any(p.merchant_locked), false);
  get diagnostics upd_n=row_count;
  select count(*) into zero_n from public.catalog_price_stage where run_id=p_run_id and price<=0;
  -- ids the app has never seen: queue for a page-level read (insert happens in the normal finalize)
  insert into public.catalog_new_queue(site_id)
    select s.site_id from public.catalog_price_stage s
    left join public.products p on p.id='osm-'||s.site_id
    left join public.catalog_sync_known_ids k on k.id='osm-'||s.site_id
    where s.run_id=p_run_id and s.price>0 and p.id is null and k.id is null
    on conflict(site_id) do nothing;
  get diagnostics queued=row_count;
  update public.catalog_price_runs set status='complete',finished_at=now(),lease_until=null,
    error_detail=jsonb_build_object('listing_items',staged,'price_updates',upd_n,'zero_price_skipped',zero_n,'newly_queued',queued)::text where run_id=p_run_id;
  delete from public.catalog_price_stage where run_id=p_run_id;
  delete from public.catalog_price_runs where status in ('complete','blocked') and finished_at<now()-interval '3 days';
  return jsonb_build_object('status','complete','listing_items',staged,'price_updates',upd_n,'zero_price_skipped',zero_n,'newly_queued',queued);
end; $function$


-- catalog_price_finish_chunk.sql
-- public.catalog_price_finish_chunk(p_run_id text, p_start_offset integer, p_items jsonb, p_next_offset integer, p_done boolean, p_blocked boolean)
CREATE OR REPLACE FUNCTION public.catalog_price_finish_chunk(p_run_id text, p_start_offset integer, p_items jsonb, p_next_offset integer, p_done boolean, p_blocked boolean DEFAULT false)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public'
AS $function$
declare n integer;
begin
  if jsonb_typeof(p_items)<>'array' then raise exception 'items must be a JSON array'; end if;
  if not exists(select 1 from public.catalog_price_runs where run_id=p_run_id and status='running' and next_offset=p_start_offset and lease_until>clock_timestamp()) then raise exception 'price cursor or lease changed'; end if;
  if p_blocked then
    update public.catalog_price_runs set status='blocked',error_detail='site blocking or listing error; pass stopped',lease_until=null,finished_at=now() where run_id=p_run_id;
    return jsonb_build_object('status','blocked');
  end if;
  insert into public.catalog_price_stage(run_id,site_id,price)
    select p_run_id,x->>'id',(x->>'price')::numeric from jsonb_array_elements(p_items) x
    where coalesce(x->>'id','')~'^[0-9]+$' and coalesce(x->>'price','')~'^[0-9]+(\.[0-9]+)?$'
    on conflict(run_id,site_id) do update set price=excluded.price;
  n:=jsonb_array_length(p_items);
  update public.catalog_price_runs set next_offset=p_next_offset,items_seen=items_seen+n,lease_until=null,
    status=case when p_done then 'ready' else 'running' end where run_id=p_run_id;
  return jsonb_build_object('status',case when p_done then 'ready' else 'chunk_saved' end,'next_offset',p_next_offset);
end; $function$


-- catalog_sync_claim.sql
-- public.catalog_sync_claim(p_slot_key text, p_page_ids text[], p_chunk_size integer)
CREATE OR REPLACE FUNCTION public.catalog_sync_claim(p_slot_key text, p_page_ids text[] DEFAULT NULL::text[], p_chunk_size integer DEFAULT 45)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'extensions'
AS $function$
declare r public.catalog_sync_runs%rowtype; s integer; e integer;
begin
  perform pg_advisory_xact_lock(hashtextextended('osman_catalog_sync_claim',0));
  select * into r from public.catalog_sync_runs where status in ('running','ready') order by started_at limit 1 for update;
  if not found then
    -- a blocked crawl resumes where it stopped after 30 minutes, slower each time (fewer pages per call, longer gap between reads), at most 6 times, within 12 hours, and only in the Cairo night (before 06:00) so daytime prices are never held up
    if not exists(select 1 from public.catalog_price_runs where status in ('running','ready')) then
      select * into r from public.catalog_sync_runs where status='blocked' and next_index<cardinality(page_ids) and finished_at<now()-interval '30 minutes' and started_at>now()-interval '12 hours' and resumes<6 and extract(hour from now() at time zone 'Africa/Cairo') < 6 order by started_at desc limit 1 for update;
      if found then
        update public.catalog_sync_runs set status='running',resumes=resumes+1,backoff=least(backoff+1,3),fail_count=0,error_detail=null,finished_at=null,lease_until=null where slot_key=r.slot_key returning * into r;
      end if;
    end if;
  end if;
  if not found then
    if p_slot_key is null then return jsonb_build_object('status','idle'); end if;
    -- a price pass is in progress: the slot waits for it (passes are one at a time, one request per second)
    if exists(select 1 from public.catalog_price_runs where status in ('running','ready')) then return jsonb_build_object('status','idle'); end if;
    select * into r from public.catalog_sync_runs where slot_key=p_slot_key;
    if found then
      if r.status='blocked' then return jsonb_build_object('status','blocked','slot_key',p_slot_key,'detail',r.error_detail); end if;
      if r.status='complete' then return jsonb_build_object('status','complete','slot_key',p_slot_key,'summary',r.error_detail); end if;
      return jsonb_build_object('status','idle');
    end if;
    if p_page_ids is null then return jsonb_build_object('status','need_sitemap','slot_key',p_slot_key); end if;
    insert into public.catalog_sync_runs(slot_key,status,page_ids,next_index) values(p_slot_key,'running',p_page_ids,0) returning * into r;
  end if;
  if r.status='ready' then return jsonb_build_object('status','ready','slot_key',r.slot_key); end if;
  if r.lease_until is not null and r.lease_until>clock_timestamp() then return jsonb_build_object('status','busy','slot_key',r.slot_key,'next_index',r.next_index); end if;
  if r.next_index>=cardinality(r.page_ids) then
    update public.catalog_sync_runs set status='ready',lease_until=null where slot_key=r.slot_key;
    return jsonb_build_object('status','ready','slot_key',r.slot_key);
  end if;
  s:=r.next_index;e:=least(s+greatest(10,least(p_chunk_size,45)/(1<<r.backoff)),cardinality(r.page_ids));
  update public.catalog_sync_runs set lease_until=clock_timestamp()+interval '100 seconds' where slot_key=r.slot_key;
  return jsonb_build_object('status','chunk','slot_key',r.slot_key,'start_index',s,'page_ids',to_jsonb(r.page_ids[s+1:e]),'gap_ms',1000*(1+r.backoff));
end; $function$


-- catalog_sync_department_id.sql
-- public.catalog_sync_department_id(p_name text)
CREATE OR REPLACE FUNCTION public.catalog_sync_department_id(p_name text)
 RETURNS text
 LANGUAGE sql
 IMMUTABLE
 SET search_path TO 'pg_catalog', 'public'
AS $function$
  select 'osm-dep-' || public.catalog_sync_slug(
    case when p_name='معلبات Canned Food' then 'معلبات Canned food' else coalesce(nullif(p_name,''),'غير مصنف') end);
$function$


-- catalog_sync_finalize.sql
-- public.catalog_sync_finalize(p_slot_key text)
CREATE OR REPLACE FUNCTION public.catalog_sync_finalize(p_slot_key text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'extensions'
AS $function$
declare r public.catalog_sync_runs%rowtype; new_n integer; upd_n integer; cat_n integer; prod_n integer; gone_n integer; fail_n integer; no_desc_n integer; silent_n integer; zero_n integer; summary jsonb;
begin
  perform pg_advisory_xact_lock(hashtextextended('osman_catalog_sync_finalize',0));
  select * into r from public.catalog_sync_runs where slot_key=p_slot_key for update;
  if not found or r.status<>'ready' then raise exception 'run is not ready'; end if;

  -- one row per staged product with its app category: site department, else site category, else unclassified
  create temp table _cs_src on commit drop as
  select 'osm-'||site_id as id, record,
    coalesce(nullif(record->>'sku',''),site_id) barcode,
    coalesce(nullif(record->>'price','')::numeric,0) price,
    case when nullif(record->>'department','') is not null then case when record->>'department'='معلبات Canned Food' then 'معلبات Canned food' else record->>'department' end
         when nullif(record->>'category','') is not null then record->>'category'
         else 'غير مصنف' end cat_name,
    case when nullif(record->>'department','') is not null then 'osm-dep-'||public.catalog_sync_slug(case when record->>'department'='معلبات Canned Food' then 'معلبات Canned food' else record->>'department' end)
         when nullif(record->>'category','') is not null then 'osm-cat-'||substr(encode(extensions.digest(convert_to(record->>'category','UTF8'),'sha1'),'hex'),1,8)
         else 'osm-dep-unclassified' end cat_id
  from public.catalog_sync_stage where slot_key=p_slot_key and coalesce(record->>'error','')='';

  -- insert-only categories; an existing category with the identical Arabic name is reused, never duplicated
  insert into public.categories(id,name,emoji,sort)
  select d.cat_id,d.cat_name,'',100+(row_number() over(order by d.cat_name collate "C"))::integer
  from (select distinct on(cat_id) cat_id,cat_name from _cs_src order by cat_id,cat_name collate "C") d
  where not exists(select 1 from public.categories c where c.id=d.cat_id or c.name=d.cat_name)
  on conflict(id) do nothing;
  get diagnostics cat_n=row_count;

  -- new products only: not in the app, not in the ledger (so a product deleted in the app stays deleted), price above 0
  insert into public.products(id,category_id,shop_id,name,subtitle,barcode,image_url,emoji,unit,vat_percent,vat_included,price,description,is_popular,low_stock_threshold,stock,brand_id)
  select s.id,
    coalesce((select c.id from public.categories c where c.id=s.cat_id),(select c.id from public.categories c where c.name=s.cat_name order by c.id limit 1)),
    's1',coalesce(s.record->>'name',''),coalesce(s.record->>'brand',''),s.barcode,coalesce(s.record->>'image_url',''),'','',0,true,s.price,
    coalesce(s.record->>'description',''),false,5,
    case when s.record->>'availability'='InStock' then 100 else 0 end,
    case when coalesce(s.record->>'name','') ~ 'عثمان(?![ىيی])' then 'osm-b-45' else null end
  from _cs_src s left join public.products p on p.id=s.id left join public.catalog_sync_known_ids k on k.id=s.id
  where p.id is null and k.id is null and s.price>0
    and exists(select 1 from public.categories c where c.id=s.cat_id or c.name=s.cat_name)
  on conflict(id) do nothing;
  get diagnostics new_n=row_count;

  -- ledger: remember every product that exists in the app, so a later delete in the app is respected
  insert into public.catalog_sync_known_ids(id) select s.id from _cs_src s join public.products p on p.id=s.id on conflict(id) do nothing;

  -- existing rows: price only, and never to 0
  update public.products p set price=s.price from _cs_src s where p.id=s.id and s.price>0 and p.price is distinct from s.price and not coalesce('price' = any(p.merchant_locked), false);
  get diagnostics upd_n=row_count;

  select count(*) filter(where coalesce(record->>'error','')='gone'),
    count(*) filter(where coalesce(record->>'error','')<>'' and record->>'error'<>'gone')
  into gone_n,fail_n from public.catalog_sync_stage where slot_key=p_slot_key;
  select count(*), count(*) filter(where coalesce(record->>'description','')=''), count(*) filter(where price=0)
  into prod_n,no_desc_n,zero_n from _cs_src;
  select count(*) into silent_n from _cs_src s join public.catalog_sync_known_ids k on k.id=s.id left join public.products p on p.id=s.id where p.id is null and s.price>0;

  summary:=jsonb_build_object('discovered_ids',cardinality(r.page_ids),'products_count',prod_n,'new_products',new_n,'price_updates',upd_n,'gone_count',gone_n,'failed_count',fail_n,'no_description_count',no_desc_n,'zero_price_held_back',zero_n,'deleted_in_app_left_alone',silent_n,'categories_inserted',cat_n,'removals_skipped',true);
  update public.catalog_sync_runs set status='complete',finished_at=now(),lease_until=null,error_detail=summary::text where slot_key=p_slot_key;
  delete from public.catalog_new_queue where site_id = any(r.page_ids);
  -- retention: drop stage data of runs finished more than 14 days ago
  delete from public.catalog_sync_runs where status in ('complete','blocked') and finished_at<now()-interval '14 days';
  return summary;
end; $function$


-- catalog_sync_finish_chunk.sql
-- public.catalog_sync_finish_chunk(p_slot_key text, p_start_index integer, p_records jsonb, p_blocked boolean)
CREATE OR REPLACE FUNCTION public.catalog_sync_finish_chunk(p_slot_key text, p_start_index integer, p_records jsonb, p_blocked boolean DEFAULT false)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public'
AS $function$
declare n integer; failures integer; next_pos integer; total integer;
begin
  if jsonb_typeof(p_records)<>'array' then raise exception 'records must be a JSON array'; end if;
  if not exists(select 1 from public.catalog_sync_runs where slot_key=p_slot_key and status='running' and next_index=p_start_index and lease_until>clock_timestamp()) then raise exception 'run cursor or lease changed'; end if;
  n:=jsonb_array_length(p_records);
  select count(*) into failures from jsonb_array_elements(p_records) x where coalesce(x->>'error','')<>'' and x->>'error'<>'gone';
  if p_blocked or failures>=5 then
    update public.catalog_sync_runs set status='blocked',error_detail='site blocking or repeated failures; pass stopped',lease_until=null,finished_at=now() where slot_key=p_slot_key;
    return jsonb_build_object('status','blocked','next_index',p_start_index,'failures',failures);
  end if;
  insert into public.catalog_sync_stage(slot_key,site_id,record)
    select p_slot_key,x->>'id',x from jsonb_array_elements(p_records) x where coalesce(x->>'id','')<>''
    on conflict(slot_key,site_id) do update set record=excluded.record;
  update public.catalog_sync_runs set next_index=next_index+n,fail_count=fail_count+failures,
    status=case when next_index+n>=cardinality(page_ids) then 'ready' else 'running' end,
    error_detail=null,lease_until=null,finished_at=case when next_index+n>=cardinality(page_ids) then now() else null end
    where slot_key=p_slot_key returning next_index,cardinality(page_ids) into next_pos,total;
  return jsonb_build_object('status',case when next_pos>=total then 'ready' else 'chunk_saved' end,'next_index',next_pos,'total',total);
end; $function$


-- catalog_sync_slug.sql
-- public.catalog_sync_slug(p_name text)
CREATE OR REPLACE FUNCTION public.catalog_sync_slug(p_name text)
 RETURNS text
 LANGUAGE sql
 IMMUTABLE
 SET search_path TO 'pg_catalog'
AS $function$
  select case when p_name = 'موازين' then 'misc'
              when p_name = 'غير مصنف' then 'unclassified'
              else coalesce(nullif(trim(both '-' from regexp_replace(lower(coalesce(p_name,'')), '[^a-z0-9]+', '-', 'g')), ''), 'misc') end;
$function$


-- catalog_sync_start.sql
-- public.catalog_sync_start(p_slot_key text, p_page_ids text[])
CREATE OR REPLACE FUNCTION public.catalog_sync_start(p_slot_key text, p_page_ids text[])
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public'
AS $function$
begin
  perform pg_advisory_xact_lock(hashtextextended('osman_catalog_sync_claim',0));
  -- never overlap: if any pass is still running/ready, or this slot already ran, do nothing
  if exists(select 1 from public.catalog_sync_runs where status in ('running','ready')) then return jsonb_build_object('status','skipped_active_run'); end if;
  if exists(select 1 from public.catalog_price_runs where status in ('running','ready')) then return jsonb_build_object('status','skipped_price_run'); end if;
  if exists(select 1 from public.catalog_sync_runs where slot_key=p_slot_key) then return jsonb_build_object('status','skipped_slot_seen'); end if;
  -- nightly page list: the sitemap ids plus every product the app or the ledger already knows (the price pass queues new ids itself)
  select array_agg(x order by x::bigint) into p_page_ids from (
    select unnest(coalesce(p_page_ids,'{}'::text[])) x
    union select substr(id,5) from public.catalog_sync_known_ids
    union select substr(id,5) from public.products where id like 'osm-%') u where x ~ '^[0-9]+$';
  if p_page_ids is null or cardinality(p_page_ids)<2000 then raise exception 'too few product ids'; end if;
  insert into public.catalog_sync_runs(slot_key,status,page_ids,next_index) values(p_slot_key,'running',p_page_ids,0);
  return jsonb_build_object('status','started','total',cardinality(p_page_ids));
end; $function$


-- catalog_sync_start_queue.sql
-- public.catalog_sync_start_queue()
CREATE OR REPLACE FUNCTION public.catalog_sync_start_queue()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public'
AS $function$
declare ids text[];
begin
  perform pg_advisory_xact_lock(hashtextextended('osman_catalog_sync_claim',0));
  if exists(select 1 from public.catalog_sync_runs where status in ('running','ready')) then return jsonb_build_object('status','skipped_active_run'); end if;
  if exists(select 1 from public.catalog_price_runs where status in ('running','ready')) then return jsonb_build_object('status','skipped_price_run'); end if;
  select array_agg(site_id order by queued_at,site_id) into ids from (select site_id,queued_at from public.catalog_new_queue where attempts<3 order by queued_at,site_id limit 45) q;
  if ids is null then return jsonb_build_object('status','empty'); end if;
  update public.catalog_new_queue set attempts=attempts+1 where site_id=any(ids);
  insert into public.catalog_sync_runs(slot_key,status,page_ids,next_index) values('new-'||to_char(now() at time zone 'UTC','YYYYMMDDHH24MISS'),'running',ids,0);
  return jsonb_build_object('status','started','total',cardinality(ids));
end; $function$


-- count_promo_redemption.sql
-- public.count_promo_redemption()
CREATE OR REPLACE FUNCTION public.count_promo_redemption()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  cid uuid;
begin
  if new.promo_code is null then return new; end if;
  select id into cid from public.promo_codes where code = new.promo_code;
  if cid is null then return new; end if;

  if new.merchant_confirmed and not coalesce(old.merchant_confirmed, false) then
    insert into public.promo_redemptions (promo_code_id, order_id, user_id, amount)
    values (cid, new.id, new.user_id, coalesce(new.discount, 0))
    on conflict (order_id) do nothing;
    update public.promo_codes set used_count = used_count + 1 where id = cid;
  elsif new.status = 'cancelled' and coalesce(old.merchant_confirmed, false) then
    delete from public.promo_redemptions where order_id = new.id;
    update public.promo_codes set used_count = greatest(0, used_count - 1) where id = cid;
  end if;
  return new;
end;
$function$


-- driver_bonus_me.sql
-- public.driver_bonus_me()
CREATE OR REPLACE FUNCTION public.driver_bonus_me()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_driver uuid := auth.uid();
  v_due numeric := 0;
  v_paid numeric := 0;
begin
  if v_driver is null then raise exception 'unauthorized' using errcode = 'P0001'; end if;
  perform public.osman_ledger_sync(v_driver);

  select coalesce(sum(amount_egp), 0) into v_due
    from public.driver_earnings
   where driver_id = v_driver and kind = 'bonus' and payout_id is null;
  select coalesce(sum(amount_egp), 0) into v_paid
    from public.driver_earnings
   where driver_id = v_driver and kind = 'bonus' and payout_id is not null;

  return jsonb_build_object(
    'rules', public.osman_driver_bonus_progress(v_driver, null),
    'due_egp', v_due,
    'paid_egp', v_paid,
    'awards', coalesce((select jsonb_agg(jsonb_build_object(
                 'id', a.id, 'rule_id', a.rule_id, 'title', b.title,
                 'period_start', a.period_start, 'amount_egp', a.amount_egp,
                 'achieved', a.achieved,
                 'paid', exists (select 1 from public.driver_earnings e
                                  where e.bonus_award_id = a.id and e.payout_id is not null))
                 order by a.period_start desc)
               from public.driver_bonus_awards a
               join public.driver_bonus_rules b on b.id = a.rule_id
              where a.driver_id = v_driver), '[]'::jsonb)
  );
end $function$


-- driver_documents_guard.sql
-- public.driver_documents_guard()
CREATE OR REPLACE FUNCTION public.driver_documents_guard()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  if auth.uid() is not null and not public.osman_is_merchant() then
    new.status := 'pending';
    new.reviewed_at := null;
    new.reviewed_by := null;
    new.note := old.note;
    new.driver_id := old.driver_id;
  end if;
  new.updated_at := now();
  return new;
end
$function$


-- driver_earnings_me.sql
-- public.driver_earnings_me()
CREATE OR REPLACE FUNCTION public.driver_earnings_me()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_driver uuid := auth.uid();
begin
  if v_driver is null then raise exception 'unauthorized' using errcode = 'P0001'; end if;
  return public.osman_driver_earnings(v_driver);
end $function$


-- driver_gate.sql
-- public.driver_gate(p_driver_id uuid)
CREATE OR REPLACE FUNCTION public.driver_gate(p_driver_id uuid)
 RETURNS text
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  p public.profiles;
begin
  select * into p from public.profiles where id = p_driver_id;
  if p.id is null or p.role is distinct from 'driver' then return 'not_driver'; end if;
  if p.driver_suspended then return 'suspended'; end if;
  if p.driver_account_state = 'rejected' then return 'rejected'; end if;
  if p.driver_account_state = 'approved' then return null; end if;
  return 'pending';
end $function$


-- driver_papers_expiry_touch.sql
-- public.driver_papers_expiry_touch()
CREATE OR REPLACE FUNCTION public.driver_papers_expiry_touch()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
begin
  if new.licence_expiry      is distinct from old.licence_expiry
  or new.moto_licence_expiry is distinct from old.moto_licence_expiry
  or new.insurance_expiry    is distinct from old.insurance_expiry then
    new.driver_papers_version := coalesce(old.driver_papers_version, 1) + 1;
  end if;
  return new;
end $function$


-- driver_papers_touch.sql
-- public.driver_papers_touch()
CREATE OR REPLACE FUNCTION public.driver_papers_touch()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_driver uuid;
  v_replaced boolean;
begin
  v_driver := coalesce(new.driver_id, old.driver_id);
  if tg_op = 'INSERT' then
    v_replaced := true;
  else
    v_replaced := (new.storage_path is distinct from old.storage_path);
  end if;
  if not v_replaced then return null; end if;

  update public.profiles
     set driver_papers_version = driver_papers_version + 1,
         driver_account_state = case when driver_account_state = 'approved' then 'pending' else driver_account_state end,
         driver_account_state_at = case when driver_account_state = 'approved' then now() else driver_account_state_at end
   where id = v_driver and role = 'driver';
  return null;
end $function$


-- driver_score_me.sql
-- public.driver_score_me()
CREATE OR REPLACE FUNCTION public.driver_score_me()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_driver uuid := auth.uid();
  v_score jsonb;
  v_batch int;
  v_rules int;
  v_earned numeric;
  v_unpaid numeric;
  v_paid numeric;
  v_avail int;
  v_pending numeric;
  v_incentive numeric;
begin
  if v_driver is null then
    raise exception 'unauthorized' using errcode = 'P0001';
  end if;
  v_score := public.osman_driver_score(v_driver, null, null);
  v_batch := (v_score->>'batch_no')::int;

  -- How many bonus rules are configured and in force today. Zero means the
  -- bonus feature is not set up at all, and every bonus figure below is null
  -- rather than 0 so the app can say «مش متاح» instead of «0 ج.م».
  select count(*) into v_rules
    from public.driver_bonus_rules b
   where b.active
     and (b.starts_on is null or b.starts_on <= current_date)
     and (b.ends_on is null or b.ends_on >= current_date);

  if v_rules = 0 then
    v_earned := null; v_unpaid := null; v_paid := null; v_pending := null;
  else
    -- What he has actually been awarded in the period that covers today.
    -- Paid vs unpaid comes from the earning row the award produced: it is
    -- paid once that earning has a payout_id.
    select coalesce(sum(a.amount_egp), 0),
           coalesce(sum(a.amount_egp) filter (where not exists (
             select 1 from public.driver_earnings e
              where e.bonus_award_id = a.id and e.payout_id is not null)), 0),
           coalesce(sum(a.amount_egp) filter (where exists (
             select 1 from public.driver_earnings e
              where e.bonus_award_id = a.id and e.payout_id is not null)), 0)
      into v_earned, v_unpaid, v_paid
      from public.driver_bonus_awards a
     where a.driver_id = v_driver
       and a.achieved
       and a.period_start <= current_date
       and a.period_end >= current_date;

    -- What he is close to but has not reached: the reward_egp of each rule
    -- whose progress the engine can measure and which he has not achieved.
    -- Null when no rule is measurable for him at all.
    select count(*) filter (where coalesce((p->'state'->>'available')::boolean, false)),
           coalesce(sum((p->>'reward_egp')::numeric) filter (
             where coalesce((p->'state'->>'available')::boolean, false)
               and not coalesce((p->'state'->>'achieved')::boolean, false)), 0)
      into v_avail, v_pending
      from jsonb_array_elements(public.osman_driver_bonus_progress(v_driver, null)) p;
    if coalesce(v_avail, 0) = 0 then
      v_pending := null;
    end if;
  end if;

  -- What his current batch tier pays, from the tier row itself. Null when he
  -- has no batch yet (no score).
  select t.incentive_egp into v_incentive
    from public.driver_batch_tiers t
   where v_batch is not null and t.batch_no = v_batch
   limit 1;

  return v_score || jsonb_build_object(
    'tiers', (select coalesce(jsonb_agg(to_jsonb(t) order by t.batch_no), '[]'::jsonb) from public.driver_batch_tiers t where t.active),
    'bonus_earned_egp', v_earned,
    'bonus_earned_unpaid_egp', v_unpaid,
    'bonus_earned_paid_egp', v_paid,
    'bonus_pending_egp', v_pending,
    'tier_incentive_egp', v_incentive
  );
end
$function$


-- driver_shift_end.sql
-- public.driver_shift_end()
CREATE OR REPLACE FUNCTION public.driver_shift_end()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_driver uuid := auth.uid();
  v_row public.driver_shifts;
  v_minutes int;
begin
  if v_driver is null then raise exception 'unauthorized' using errcode = 'P0001'; end if;

  select * into v_row from public.driver_shifts where driver_id = v_driver and ended_at is null limit 1;
  if v_row.id is null then
    return jsonb_build_object('ended', false, 'no_open_shift', true);
  end if;

  update public.driver_shifts set ended_at = now() where id = v_row.id returning * into v_row;
  v_minutes := extract(epoch from (v_row.ended_at - v_row.started_at))::int / 60;

  return jsonb_build_object('ended', true, 'shift', to_jsonb(v_row), 'minutes', v_minutes);
end $function$


-- driver_shift_start.sql
-- public.driver_shift_start(p_note text)
CREATE OR REPLACE FUNCTION public.driver_shift_start(p_note text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_driver uuid := auth.uid();
  v_row public.driver_shifts;
begin
  if v_driver is null then raise exception 'unauthorized' using errcode = 'P0001'; end if;
  if not exists (select 1 from public.profiles where id = v_driver and role = 'driver') then
    raise exception 'unauthorized' using errcode = 'P0001';
  end if;
  if public.driver_gate(v_driver) is not null then
    raise exception 'حسابك مش معتمد' using errcode = 'P0001', hint = 'driver_not_approved';
  end if;

  select * into v_row from public.driver_shifts where driver_id = v_driver and ended_at is null limit 1;
  if v_row.id is not null then
    return jsonb_build_object('started', false, 'already_open', true, 'shift', to_jsonb(v_row));
  end if;

  insert into public.driver_shifts (driver_id, started_at, source, note)
  values (v_driver, now(), 'app', p_note)
  returning * into v_row;

  return jsonb_build_object('started', true, 'shift', to_jsonb(v_row));
end $function$


-- driver_shift_status.sql
-- public.driver_shift_status()
CREATE OR REPLACE FUNCTION public.driver_shift_status()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_driver uuid := auth.uid();
  v_row public.driver_shifts;
begin
  if v_driver is null then raise exception 'unauthorized' using errcode = 'P0001'; end if;
  select * into v_row from public.driver_shifts where driver_id = v_driver and ended_at is null limit 1;
  return jsonb_build_object(
    'on_shift', v_row.id is not null,
    'shift', case when v_row.id is null then null else to_jsonb(v_row) end
  );
end $function$


-- driver_work_status.sql
-- public.driver_work_status()
CREATE OR REPLACE FUNCTION public.driver_work_status()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v uuid := auth.uid();
  p public.profiles;
  g text;
begin
  if v is null then raise exception 'unauthorized' using errcode = 'P0001'; end if;
  select * into p from public.profiles where id = v;
  if p.id is null or p.role is distinct from 'driver' then
    raise exception 'not_driver' using errcode = 'P0001';
  end if;
  g := public.driver_gate(v);
  return jsonb_build_object(
    'status', p.driver_account_state,
    'reason', coalesce(p.driver_account_state_reason, ''),
    'suspended', p.driver_suspended,
    'can_take_work', g is null,
    'papers_version', p.driver_papers_version);
end $function$


-- mark_stock_counted.sql
-- public.mark_stock_counted()
CREATE OR REPLACE FUNCTION public.mark_stock_counted()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
begin
  if new.stock is distinct from old.stock
     and (coalesce(current_setting('osman.merchant_edit', true), '') = 'on'
          or new.stock > old.stock) then
    new.stock_counted_at := now();
  end if;
  return new;
end;
$function$


-- mark_test_payment_if_not_live.sql
-- public.mark_test_payment_if_not_live()
CREATE OR REPLACE FUNCTION public.mark_test_payment_if_not_live()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_live boolean := false;
begin
  if coalesce(new.payment_method, 'cash') = 'cash' then
    return new;
  end if;
  if new.is_test_payment is true then
    return new;
  end if;

  select coalesce((value ->> 'enabled')::boolean, false)
    into v_live
    from public.delivery_settings
   where key = 'payments_gateway_live';

  if not coalesce(v_live, false) then
    new.is_test_payment := true;
  end if;
  return new;
end;
$function$


-- merchant_archive_week.sql
-- public.merchant_archive_week(p_week_start date)
CREATE OR REPLACE FUNCTION public.merchant_archive_week(p_week_start date DEFAULT NULL::date)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_week date;
  r record;
  m jsonb;
  sc jsonb;
  v_count int := 0;
begin
  if not coalesce(public.osman_is_merchant(), false) then
    raise exception 'unauthorized' using errcode = 'P0001';
  end if;
  v_week := coalesce(p_week_start, public.osman_week_start(now()));

  for r in select id from public.profiles where role = 'driver' loop
    m := public.osman_driver_metrics(r.id, v_week, null);
    sc := public.osman_score_metrics(m);
    insert into public.driver_weekly_scores (
      driver_id, week_start, window_start, window_end, score, batch_no,
      acceptance_rate, on_time_rate, rating_avg, completion_rate, attendance_rate, productivity,
      metrics_available, orders_count, delivered_count, on_time_count, ratings_count, shifts_count, worked_minutes, computed_at
    ) values (
      r.id, v_week, (m->>'window_start')::timestamptz, (m->>'window_end')::timestamptz,
      (sc->>'score')::numeric, (sc->>'batch_no')::int,
      (m->>'acceptance')::numeric, (m->>'on_time')::numeric, (m->>'rating_avg')::numeric,
      (m->>'completion')::numeric, (m->>'attendance')::numeric, (m->>'productivity')::numeric,
      coalesce(array(select jsonb_array_elements_text(sc->'available')), '{}'),
      coalesce((m->>'orders_count')::int,0), coalesce((m->>'delivered_count')::int,0),
      coalesce((m->>'on_time_count')::int,0), coalesce((m->>'ratings_count')::int,0),
      coalesce((m->>'shifts_count')::int,0), coalesce((m->>'worked_minutes')::int,0), now()
    )
    on conflict (driver_id, week_start) do update set
      window_start = excluded.window_start, window_end = excluded.window_end,
      score = excluded.score, batch_no = excluded.batch_no,
      acceptance_rate = excluded.acceptance_rate, on_time_rate = excluded.on_time_rate,
      rating_avg = excluded.rating_avg, completion_rate = excluded.completion_rate,
      attendance_rate = excluded.attendance_rate, productivity = excluded.productivity,
      metrics_available = excluded.metrics_available, orders_count = excluded.orders_count,
      delivered_count = excluded.delivered_count, on_time_count = excluded.on_time_count,
      ratings_count = excluded.ratings_count, shifts_count = excluded.shifts_count,
      worked_minutes = excluded.worked_minutes, computed_at = now();
    v_count := v_count + 1;
  end loop;

  return jsonb_build_object('archived', v_count, 'week_start', v_week);
end $function$


-- merchant_bonus_report.sql
-- public.merchant_bonus_report(p_week_start date)
CREATE OR REPLACE FUNCTION public.merchant_bonus_report(p_week_start date DEFAULT NULL::date)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_week date := coalesce(p_week_start, public.osman_week_start(now()));
  v_drivers jsonb;
begin
  if not coalesce(public.osman_is_merchant(), false) then
    raise exception 'unauthorized' using errcode = 'P0001';
  end if;

  select coalesce(jsonb_agg(jsonb_build_object(
           'driver_id', q.id,
           'name', q.name,
           'phone', q.phone,
           'batch_no', q.sc->'batch_no',
           'rules', public.osman_driver_bonus_progress(q.id, v_week),
           'due_egp', coalesce((select sum(e.amount_egp) from public.driver_earnings e
                                 where e.driver_id = q.id and e.kind = 'bonus'
                                   and e.payout_id is null), 0),
           'paid_egp', coalesce((select sum(e.amount_egp) from public.driver_earnings e
                                 where e.driver_id = q.id and e.kind = 'bonus'
                                   and e.payout_id is not null), 0)
         ) order by q.name), '[]'::jsonb)
    into v_drivers
    from (
      select p.id, p.name, p.phone, public.osman_driver_score(p.id, v_week, null) as sc
        from public.profiles p where p.role = 'driver'
    ) q;

  return jsonb_build_object('week_start', v_week, 'drivers', v_drivers);
end $function$


-- merchant_bonus_rules_list.sql
-- public.merchant_bonus_rules_list()
CREATE OR REPLACE FUNCTION public.merchant_bonus_rules_list()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  if not coalesce(public.osman_is_merchant(), false) then
    raise exception 'unauthorized' using errcode = 'P0001';
  end if;
  return coalesce((select jsonb_agg(to_jsonb(r) order by r.active desc, r.created_at desc)
                     from public.driver_bonus_rules r), '[]'::jsonb);
end $function$


-- merchant_close_shift.sql
-- public.merchant_close_shift(p_shift_id uuid)
CREATE OR REPLACE FUNCTION public.merchant_close_shift(p_shift_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_row public.driver_shifts;
begin
  if not coalesce(public.osman_is_merchant(), false) then
    raise exception 'unauthorized' using errcode = 'P0001';
  end if;
  update public.driver_shifts
     set ended_at = greatest(now(), started_at), source = 'merchant'
   where id = p_shift_id and ended_at is null
   returning * into v_row;
  if v_row.id is null then
    return jsonb_build_object('closed', false, 'reason', 'not_open');
  end if;
  return jsonb_build_object('closed', true, 'shift', to_jsonb(v_row));
end $function$


-- merchant_driver_account.sql
-- public.merchant_driver_account(p_driver_id uuid)
CREATE OR REPLACE FUNCTION public.merchant_driver_account(p_driver_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  p public.profiles;
  vh public.driver_vehicles;
  s public.driver_shifts;
  v_docs jsonb;
begin
  if not coalesce(public.osman_is_merchant(), false) then
    raise exception 'not_merchant' using errcode = '42501';
  end if;

  select * into p from public.profiles where id = p_driver_id;
  if p.id is null or p.role is distinct from 'driver' then
    raise exception 'driver_not_found' using errcode = 'P0002';
  end if;

  select * into vh from public.driver_vehicles where driver_id = p_driver_id;
  select * into s  from public.driver_shifts   where driver_id = p_driver_id and ended_at is null
   order by started_at desc limit 1;

  select coalesce(jsonb_agg(jsonb_build_object(
           'id', d.id, 'kind', d.kind, 'storage_path', d.storage_path, 'status', d.status,
           'uploaded_at', d.uploaded_at, 'reviewed_at', d.reviewed_at, 'note', d.note
         ) order by d.kind), '[]'::jsonb)
    into v_docs
    from public.driver_documents d
   where d.driver_id = p_driver_id;

  return jsonb_build_object(
    'driver', jsonb_build_object(
      'id', p.id, 'name', coalesce(p.name, ''), 'phone', coalesce(p.phone, ''),
      'photo_url', coalesce(p.photo_url, ''),
      'status', p.driver_account_state,
      'status_reason', coalesce(p.driver_account_state_reason, ''),
      'status_at', p.driver_account_state_at,
      'status_by', p.driver_account_state_by,
      'suspended', p.driver_suspended,
      'papers_version', p.driver_papers_version,
      'created_at', p.created_at),
    'vehicle', jsonb_build_object(
      'vehicle_type', coalesce(vh.vehicle_type, ''), 'model', coalesce(vh.model, ''),
      'plate_number', coalesce(vh.plate_number, ''),
      'chassis_number', coalesce(vh.chassis_number, ''), 'driver_active', coalesce(vh.driver_active, true)),
    'papers', jsonb_build_object(
      'licence_expiry', p.licence_expiry,
      'moto_licence_expiry', p.moto_licence_expiry,
      'insurance_expiry', p.insurance_expiry),
    'documents', v_docs,
    'papers_version', p.driver_papers_version,
    'can_take_work', public.driver_gate(p_driver_id) is null,
    'open_shift', case when s.id is null then null
                       else jsonb_build_object('id', s.id, 'started_at', s.started_at) end,
    'active_orders', (select count(*) from public.orders o
                       where o.driver_id = p_driver_id and o.status = 'onTheWay'));
end $function$


-- merchant_driver_accounts.sql
-- public.merchant_driver_accounts()
CREATE OR REPLACE FUNCTION public.merchant_driver_accounts()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_drivers jsonb;
begin
  if not coalesce(public.osman_is_merchant(), false) then
    raise exception 'not_merchant' using errcode = '42501';
  end if;

  select coalesce(jsonb_agg(jsonb_build_object(
           'driver_id', x.id,
           'name', coalesce(x.name, ''),
           'phone', coalesce(x.phone, ''),
           'status', x.driver_account_state,
           'status_reason', coalesce(x.driver_account_state_reason, ''),
           'status_at', x.driver_account_state_at,
           'status_by', x.driver_account_state_by,
           'suspended', x.driver_suspended,
           'papers_version', x.driver_papers_version,
           'documents_pending', x.doc_pending,
           'documents_approved', x.doc_approved,
           'documents_total', x.doc_total,
           'licence_expiry', x.licence_expiry,
           'moto_licence_expiry', x.moto_licence_expiry,
           'insurance_expiry', x.insurance_expiry,
           'vehicle_type', coalesce(x.vehicle_type, ''),
           'plate_number', coalesce(x.plate_number, ''),
           'open_shift', x.open_shift,
           'active_orders', x.active_orders
         ) order by x.driver_account_state, x.name), '[]'::jsonb)
    into v_drivers
    from (
      select p.id, p.name, p.phone, p.driver_account_state, p.driver_account_state_reason,
             p.driver_account_state_at, p.driver_account_state_by, p.driver_suspended,
             p.driver_papers_version, p.licence_expiry, p.moto_licence_expiry, p.insurance_expiry,
             v.vehicle_type, v.plate_number,
             (select count(*) from public.driver_documents d where d.driver_id = p.id and d.status = 'pending')  as doc_pending,
             (select count(*) from public.driver_documents d where d.driver_id = p.id and d.status = 'approved') as doc_approved,
             (select count(*) from public.driver_documents d where d.driver_id = p.id)                          as doc_total,
             exists (select 1 from public.driver_shifts s where s.driver_id = p.id and s.ended_at is null)      as open_shift,
             (select count(*) from public.orders o where o.driver_id = p.id and o.status = 'onTheWay')          as active_orders
        from public.profiles p
        left join public.driver_vehicles v on v.driver_id = p.id
       where p.role = 'driver'
    ) x;

  return jsonb_build_object('drivers', v_drivers);
end $function$


-- merchant_driver_earnings.sql
-- public.merchant_driver_earnings(p_driver uuid)
CREATE OR REPLACE FUNCTION public.merchant_driver_earnings(p_driver uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  if not coalesce(public.osman_is_merchant(), false) then
    raise exception 'unauthorized' using errcode = 'P0001';
  end if;
  return public.osman_driver_earnings(p_driver);
end $function$


-- merchant_driver_scoreboard.sql
-- public.merchant_driver_scoreboard(p_week_start date)
CREATE OR REPLACE FUNCTION public.merchant_driver_scoreboard(p_week_start date DEFAULT NULL::date)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  s public.driver_score_settings;
  v_drivers jsonb;
  v_tiers jsonb;
begin
  if not coalesce(public.osman_is_merchant(), false) then
    raise exception 'unauthorized' using errcode = 'P0001';
  end if;

  select * into s from public.driver_score_settings where id = 1;

  select coalesce(jsonb_agg(
           jsonb_build_object(
             'driver_id', q.id,
             'name', q.name,
             'phone', q.phone,
             'blocked', q.blocked,
             'active', q.active,
             'score', q.sc->'score',
             'batch_no', q.sc->'batch_no',
             'batch_label', q.sc->'batch_label',
             'needs_more_orders', q.sc->'needs_more_orders',
             'available', q.sc->'available',
             'components', q.sc->'components',
             'metrics', q.sc->'metrics'
           )
           order by (q.sc->>'score')::numeric desc nulls last, q.name
         ), '[]'::jsonb)
    into v_drivers
    from (
      select p.id, p.name, p.phone, p.blocked, coalesce(v.driver_active, true) as active,
             public.osman_driver_score(p.id, p_week_start, null) as sc
        from public.profiles p
        left join public.driver_vehicles v on v.driver_id = p.id
       where p.role = 'driver'
    ) q;

  select coalesce(jsonb_agg(to_jsonb(t) order by t.batch_no), '[]'::jsonb)
    into v_tiers
    from public.driver_batch_tiers t;

  return jsonb_build_object(
    'week_start', coalesce(p_week_start, public.osman_week_start(now())),
    'settings', to_jsonb(s),
    'tiers', v_tiers,
    'drivers', v_drivers
  );
end $function$


-- merchant_earnings_report.sql
-- public.merchant_earnings_report()
CREATE OR REPLACE FUNCTION public.merchant_earnings_report()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_rows jsonb;
begin
  if not coalesce(public.osman_is_merchant(), false) then
    raise exception 'unauthorized' using errcode = 'P0001';
  end if;

  select coalesce(jsonb_agg(jsonb_build_object(
           'driver_id', q.id,
           'name', q.name,
           'phone', q.phone,
           'payout_period', coalesce(q.period, 'weekly'),
           'balance_egp', q.balance,
           'paid_total_egp', q.paid,
           'last_payout_at', q.last_payout_at,
           'open_since', q.open_since
         ) order by q.balance desc, q.name), '[]'::jsonb)
    into v_rows
    from (
      select p.id, p.name, p.phone,
             (select period from public.driver_payout_settings s where s.driver_id = p.id) as period,
             (select coalesce(sum(e.amount_egp), 0) from public.driver_earnings e
               where e.driver_id = p.id and e.payout_id is null) as balance,
             (select coalesce(sum(e.amount_egp), 0) from public.driver_earnings e
               where e.driver_id = p.id and e.payout_id is not null) as paid,
             (select max(y.paid_at) from public.driver_payouts y where y.driver_id = p.id) as last_payout_at,
             (select min(s.started_at) from public.driver_shifts s
               where s.driver_id = p.id and s.ended_at is null) as open_since
        from public.profiles p
       where p.role = 'driver'
    ) q;

  return jsonb_build_object('drivers', v_rows);
end $function$


-- merchant_mark_payout_paid.sql
-- public.merchant_mark_payout_paid(p_driver uuid, p_period_start date, p_period_end date, p_note text)
CREATE OR REPLACE FUNCTION public.merchant_mark_payout_paid(p_driver uuid, p_period_start date, p_period_end date, p_note text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_payout public.driver_payouts;
  v_total numeric;
  v_count int;
  v_cut timestamptz;
begin
  if not coalesce(public.osman_is_merchant(), false) then
    raise exception 'unauthorized' using errcode = 'P0001';
  end if;
  if p_period_end < p_period_start then
    raise exception 'period_end before period_start' using errcode = 'P0001';
  end if;

  perform public.osman_ledger_sync(p_driver);
  v_cut := (p_period_end + 1)::timestamp at time zone 'Africa/Cairo';

  select coalesce(sum(amount_egp), 0), count(*) into v_total, v_count
    from public.driver_earnings
   where driver_id = p_driver and payout_id is null and earned_at < v_cut;

  if v_count = 0 then
    return jsonb_build_object('paid', false, 'reason', 'nothing_due', 'amount_egp', 0);
  end if;

  insert into public.driver_payouts (driver_id, period_start, period_end, amount_egp, entries_count, paid_by, note)
  values (p_driver, p_period_start, p_period_end, v_total, v_count, auth.uid(), p_note)
  returning * into v_payout;

  update public.driver_earnings set payout_id = v_payout.id
   where driver_id = p_driver and payout_id is null and earned_at < v_cut;

  return jsonb_build_object('paid', true, 'payout', to_jsonb(v_payout));
end $function$


-- merchant_record_bonus_awards.sql
-- public.merchant_record_bonus_awards(p_week_start date)
CREATE OR REPLACE FUNCTION public.merchant_record_bonus_awards(p_week_start date DEFAULT NULL::date)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_week date := coalesce(p_week_start, public.osman_week_start(now()));
  v_end date := (coalesce(p_week_start, public.osman_week_start(now())) + 6);
  r record;
  rule record;
  m jsonb;
  sc jsonb;
  st jsonb;
  v_count int := 0;
  v_total numeric := 0;
begin
  if not coalesce(public.osman_is_merchant(), false) then
    raise exception 'unauthorized' using errcode = 'P0001';
  end if;

  for r in select id from public.profiles where role = 'driver' loop
    m := public.osman_driver_metrics(r.id, v_week, null);
    sc := public.osman_score_metrics(m);
    for rule in
      select * from public.driver_bonus_rules b
       where b.active
         and (b.batch_scope is null or (sc->>'batch_no')::int = any(b.batch_scope))
    loop
      st := public.osman_bonus_state(to_jsonb(rule), m, sc);
      if coalesce((st->>'achieved')::boolean, false) then
        insert into public.driver_bonus_awards (driver_id, rule_id, period_start, period_end, amount_egp, progress_value, achieved)
        values (r.id, rule.id, v_week, v_end, rule.reward_egp, (st->>'value')::numeric, true)
        on conflict (driver_id, rule_id, period_start) do update set
          amount_egp = excluded.amount_egp,
          progress_value = excluded.progress_value,
          achieved = true;
        v_count := v_count + 1;
        v_total := v_total + rule.reward_egp;
      end if;
    end loop;
  end loop;

  return jsonb_build_object('week_start', v_week, 'awards', v_count, 'total_egp', v_total);
end $function$


-- merchant_save_bonus_rule.sql
-- public.merchant_save_bonus_rule(p_rule jsonb)
CREATE OR REPLACE FUNCTION public.merchant_save_bonus_rule(p_rule jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_id uuid;
  v_scope int[];
begin
  if not coalesce(public.osman_is_merchant(), false) then
    raise exception 'unauthorized' using errcode = 'P0001';
  end if;

  if p_rule ? 'batch_scope' and jsonb_typeof(p_rule->'batch_scope') = 'array' then
    select array_agg(v::int) into v_scope
      from jsonb_array_elements_text(p_rule->'batch_scope') as t(v);
  end if;

  if coalesce((p_rule->>'deleted')::boolean, false) and (p_rule->>'id') is not null then
    delete from public.driver_bonus_rules where id = (p_rule->>'id')::uuid;
    return jsonb_build_object('deleted', true, 'id', p_rule->>'id');
  end if;

  if (p_rule->>'id') is not null then
    update public.driver_bonus_rules set
      title      = coalesce(p_rule->>'title', title),
      metric     = coalesce(p_rule->>'metric', metric),
      threshold  = coalesce((p_rule->>'threshold')::numeric, threshold),
      period     = coalesce(p_rule->>'period', period),
      reward_egp = coalesce((p_rule->>'reward_egp')::numeric, reward_egp),
      batch_scope = case when p_rule ? 'batch_scope' then v_scope else batch_scope end,
      active     = coalesce((p_rule->>'active')::boolean, active),
      starts_on  = coalesce((p_rule->>'starts_on')::date, starts_on),
      ends_on    = coalesce((p_rule->>'ends_on')::date, ends_on),
      updated_at = now()
    where id = (p_rule->>'id')::uuid
    returning id into v_id;
  else
    insert into public.driver_bonus_rules (title, metric, threshold, period, reward_egp, batch_scope, active, starts_on, ends_on, created_by)
    values (
      coalesce(p_rule->>'title', 'بونص'),
      coalesce(p_rule->>'metric', 'orders_count'),
      coalesce((p_rule->>'threshold')::numeric, 0),
      coalesce(p_rule->>'period', 'week'),
      coalesce((p_rule->>'reward_egp')::numeric, 0),
      v_scope,
      coalesce((p_rule->>'active')::boolean, true),
      (p_rule->>'starts_on')::date,
      (p_rule->>'ends_on')::date,
      auth.uid()
    )
    returning id into v_id;
  end if;

  return jsonb_build_object('saved', true, 'id', v_id,
    'rule', (select to_jsonb(r) from public.driver_bonus_rules r where r.id = v_id));
end $function$


-- merchant_save_score_settings.sql
-- public.merchant_save_score_settings(p_payload jsonb)
CREATE OR REPLACE FUNCTION public.merchant_save_score_settings(p_payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_tier jsonb;
  v_sum numeric;
  v_settings jsonb;
  v_tiers jsonb;
begin
  if not coalesce(public.osman_is_merchant(), false) then
    raise exception 'unauthorized' using errcode = 'P0001';
  end if;

  if p_payload ? 'settings' then
    update public.driver_score_settings set
      w_acceptance         = coalesce((p_payload->'settings'->>'w_acceptance')::numeric, w_acceptance),
      w_on_time            = coalesce((p_payload->'settings'->>'w_on_time')::numeric, w_on_time),
      w_rating             = coalesce((p_payload->'settings'->>'w_rating')::numeric, w_rating),
      w_completion         = coalesce((p_payload->'settings'->>'w_completion')::numeric, w_completion),
      w_attendance         = coalesce((p_payload->'settings'->>'w_attendance')::numeric, w_attendance),
      w_productivity       = coalesce((p_payload->'settings'->>'w_productivity')::numeric, w_productivity),
      window_days          = coalesce((p_payload->'settings'->>'window_days')::int, window_days),
      min_orders_for_score = coalesce((p_payload->'settings'->>'min_orders_for_score')::int, min_orders_for_score),
      attendance_target_days = coalesce((p_payload->'settings'->>'attendance_target_days')::int, attendance_target_days),
      productivity_target  = coalesce((p_payload->'settings'->>'productivity_target')::numeric, productivity_target),
      min_shift_minutes    = coalesce((p_payload->'settings'->>'min_shift_minutes')::int, min_shift_minutes),
      max_shift_hours      = coalesce((p_payload->'settings'->>'max_shift_hours')::numeric, max_shift_hours),
      on_time_grace_minutes = coalesce((p_payload->'settings'->>'on_time_grace_minutes')::int, on_time_grace_minutes),
      default_eta_minutes  = coalesce((p_payload->'settings'->>'default_eta_minutes')::int, default_eta_minutes),
      updated_at = now(),
      updated_by = auth.uid()
    where id = 1;
  end if;

  if p_payload ? 'tiers' then
    for v_tier in select * from jsonb_array_elements(p_payload->'tiers') loop
      update public.driver_batch_tiers set
        label             = coalesce(v_tier->>'label', label),
        min_score         = coalesce((v_tier->>'min_score')::numeric, min_score),
        max_score         = coalesce((v_tier->>'max_score')::numeric, max_score),
        priority          = coalesce((v_tier->>'priority')::int, priority),
        incentive_egp     = coalesce((v_tier->>'incentive_egp')::numeric, incentive_egp),
        delivery_fee_delta= coalesce((v_tier->>'delivery_fee_delta')::numeric, delivery_fee_delta),
        active            = coalesce((v_tier->>'active')::boolean, active),
        updated_at        = now()
      where batch_no = (v_tier->>'batch_no')::int;
    end loop;
  end if;

  select w_acceptance + w_on_time + w_rating + w_completion + w_attendance + w_productivity
    into v_sum from public.driver_score_settings where id = 1;

  select to_jsonb(x) into v_settings from public.driver_score_settings x where x.id = 1;
  select coalesce(jsonb_agg(to_jsonb(y) order by y.batch_no), '[]'::jsonb)
    into v_tiers from public.driver_batch_tiers y;

  return jsonb_build_object(
    'saved', true,
    'weights_total', v_sum,
    'settings', v_settings,
    'tiers', v_tiers
  );
end $function$


-- merchant_set_driver_status.sql
-- public.merchant_set_driver_status(p_driver_id uuid, p_status text, p_reason text, p_expected_papers_version integer)
CREATE OR REPLACE FUNCTION public.merchant_set_driver_status(p_driver_id uuid, p_status text, p_reason text DEFAULT NULL::text, p_expected_papers_version integer DEFAULT NULL::integer)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  p public.profiles;
  v_status text;
  v_reason text;
begin
  if not coalesce(public.osman_is_merchant(), false) then
    raise exception 'not_merchant' using errcode = '42501';
  end if;

  v_status := lower(btrim(coalesce(p_status, '')));
  if v_status not in ('approved', 'rejected', 'pending') then
    raise exception 'bad_status' using errcode = '22023';
  end if;

  v_reason := nullif(btrim(coalesce(p_reason, '')), '');
  if v_status = 'rejected' and v_reason is null then
    raise exception 'reason_required' using errcode = '22023';
  end if;

  select * into p from public.profiles where id = p_driver_id for update;
  if p.id is null or p.role is distinct from 'driver' then
    raise exception 'driver_not_found' using errcode = 'P0002';
  end if;

  if p_expected_papers_version is not null
     and p_expected_papers_version <> p.driver_papers_version then
    raise exception 'papers_changed' using errcode = '40001',
      detail = p.driver_papers_version::text;
  end if;

  update public.profiles
     set driver_account_state = v_status,
         driver_account_state_reason = case when v_status = 'rejected' then v_reason else null end,
         driver_account_state_at = now(),
         driver_account_state_by = auth.uid()
   where id = p_driver_id
   returning * into p;

  return jsonb_build_object(
    'ok', true,
    'driver_id', p.id,
    'status', p.driver_account_state,
    'status_reason', p.driver_account_state_reason,
    'status_at', p.driver_account_state_at,
    'papers_version', p.driver_papers_version);
end $function$


-- merchant_set_driver_suspended.sql
-- public.merchant_set_driver_suspended(p_driver_id uuid, p_suspended boolean)
CREATE OR REPLACE FUNCTION public.merchant_set_driver_suspended(p_driver_id uuid, p_suspended boolean)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  p public.profiles;
begin
  if not coalesce(public.osman_is_merchant(), false) then
    raise exception 'not_merchant' using errcode = '42501';
  end if;

  select * into p from public.profiles where id = p_driver_id for update;
  if p.id is null or p.role is distinct from 'driver' then
    raise exception 'driver_not_found' using errcode = 'P0002';
  end if;

  update public.profiles
     set driver_suspended = coalesce(p_suspended, false)
   where id = p_driver_id
   returning * into p;

  return jsonb_build_object(
    'ok', true,
    'driver_id', p.id,
    'driver_suspended', p.driver_suspended);
end $function$


-- merchant_set_payout_period.sql
-- public.merchant_set_payout_period(p_driver uuid, p_period text)
CREATE OR REPLACE FUNCTION public.merchant_set_payout_period(p_driver uuid, p_period text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  if not coalesce(public.osman_is_merchant(), false) then
    raise exception 'unauthorized' using errcode = 'P0001';
  end if;
  if p_period not in ('weekly','monthly') then
    raise exception 'period must be weekly or monthly' using errcode = 'P0001';
  end if;
  insert into public.driver_payout_settings (driver_id, period, updated_at)
  values (p_driver, p_period, now())
  on conflict (driver_id) do update set period = excluded.period, updated_at = now();
  return jsonb_build_object('saved', true, 'driver_id', p_driver, 'period', p_period);
end $function$


-- merchant_shifts_report.sql
-- public.merchant_shifts_report(p_week_start date)
CREATE OR REPLACE FUNCTION public.merchant_shifts_report(p_week_start date DEFAULT NULL::date)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_week date := coalesce(p_week_start, public.osman_week_start(now()));
  v_start timestamptz;
  v_end timestamptz;
  v_rows jsonb;
begin
  if not coalesce(public.osman_is_merchant(), false) then
    raise exception 'unauthorized' using errcode = 'P0001';
  end if;

  v_start := v_week::timestamp at time zone 'Africa/Cairo';
  v_end := (v_week + 7)::timestamp at time zone 'Africa/Cairo';

  select coalesce(jsonb_agg(jsonb_build_object(
           'driver_id', q.id,
           'name', q.name,
           'phone', q.phone,
           'shifts_count', q.shifts_count,
           'attended_days', q.days,
           'worked_minutes', q.minutes,
           'open_since', q.open_since,
           'open_shift_id', q.open_shift_id,
           'last_shift', q.last_shift
         ) order by q.name), '[]'::jsonb)
    into v_rows
    from (
      select p.id, p.name, p.phone,
             (select count(*) from public.driver_shifts s
               where s.driver_id = p.id and s.started_at >= v_start and s.started_at < v_end) as shifts_count,
             (select count(distinct (s.started_at at time zone 'Africa/Cairo')::date)
                from public.driver_shifts s
               where s.driver_id = p.id and s.started_at >= v_start and s.started_at < v_end
                 and least(coalesce(s.ended_at, now()), now()) - s.started_at >= interval '30 minutes') as days,
             (select coalesce(sum(extract(epoch from (least(coalesce(s.ended_at, now()), now()) - s.started_at)) / 60)::int, 0)
                from public.driver_shifts s
               where s.driver_id = p.id and s.started_at >= v_start and s.started_at < v_end) as minutes,
             (select min(s.started_at) from public.driver_shifts s
               where s.driver_id = p.id and s.ended_at is null) as open_since,
             (select (array_agg(s.id order by s.started_at))[1] from public.driver_shifts s
               where s.driver_id = p.id and s.ended_at is null) as open_shift_id,
             (select max(s.started_at) from public.driver_shifts s
               where s.driver_id = p.id) as last_shift
        from public.profiles p
       where p.role = 'driver'
    ) q;

  return jsonb_build_object('week_start', v_week, 'drivers', v_rows);
end $function$


-- order_line_holds.sql
-- public.order_line_holds(p_order_id uuid, p_product_id text)
CREATE OR REPLACE FUNCTION public.order_line_holds(p_order_id uuid, p_product_id text)
 RETURNS boolean
 LANGUAGE sql
 STABLE
 SET search_path TO 'public'
AS $function$
  select exists (
    select 1
    from public.orders o
    join public.products p on p.id = p_product_id
    where o.id = p_order_id
      and o.status <> 'cancelled'
      and (o.status <> 'delivered'
           or coalesce(o.delivered_at, o.updated_at)
              > coalesce(p.stock_counted_at, '-infinity'::timestamptz))
  );
$function$


-- order_lines_driver_from_order.sql
-- public.order_lines_driver_from_order()
CREATE OR REPLACE FUNCTION public.order_lines_driver_from_order()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare v_driver uuid;
begin
  if new.split_slot is not null or new.driver_id is not null then
    return new;
  end if;
  select o.driver_id into v_driver from public.orders o where o.id = new.order_id;
  if v_driver is not null then new.driver_id := v_driver; end if;
  return new;
end $function$


-- orders_block_resurrect.sql
-- public.orders_block_resurrect()
CREATE OR REPLACE FUNCTION public.orders_block_resurrect()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  if exists (select 1 from public.orders_deleted d where d.id = new.id) then
    return null;   -- drop this row: the order was deleted on purpose
  end if;
  return new;
end $function$


-- orders_default_store.sql
-- public.orders_default_store()
CREATE OR REPLACE FUNCTION public.orders_default_store()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  if new.store_id is null then
    select s.id into new.store_id
      from public.stores s where s.active order by s.created_at limit 1;
  end if;
  return new;
end $function$


-- orders_driver_to_lines.sql
-- public.orders_driver_to_lines()
CREATE OR REPLACE FUNCTION public.orders_driver_to_lines()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
begin
  -- When this driver got the order, stamped again on every reassignment and
  -- cleared when the order loses its driver. Never backfilled: a guessed
  -- assignment time would be a fact that never happened.
  new.driver_assigned_at := case when new.driver_id is null then null else now() end;
  if new.driver_id is null then
    update public.order_lines set driver_id = null
     where order_id = new.id and split_slot is null and driver_id is not null;
  else
    update public.order_lines set driver_id = new.driver_id
     where order_id = new.id and split_slot is null and driver_id is distinct from new.driver_id;
  end if;
  return new;
end $function$


-- orders_write_tombstone.sql
-- public.orders_write_tombstone()
CREATE OR REPLACE FUNCTION public.orders_write_tombstone()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  insert into public.orders_deleted (id, code, user_id, deleted_at)
  values (old.id, old.code, old.user_id, now())
  on conflict (id) do nothing;
  return null;
end $function$


-- osman_batch_for_score.sql
-- public.osman_batch_for_score(p_score numeric)
CREATE OR REPLACE FUNCTION public.osman_batch_for_score(p_score numeric)
 RETURNS integer
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select t.batch_no
    from public.driver_batch_tiers t
   where t.active and p_score is not null and p_score >= t.min_score
   order by t.min_score desc
   limit 1
$function$


-- osman_bonus_state.sql
-- public.osman_bonus_state(p_rule jsonb, p_metrics jsonb, p_score jsonb)
CREATE OR REPLACE FUNCTION public.osman_bonus_state(p_rule jsonb, p_metrics jsonb, p_score jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 IMMUTABLE
AS $function$
declare
  v_metric text := p_rule->>'metric';
  v_target numeric := (p_rule->>'threshold')::numeric;
  v_value numeric;
  v_achieved boolean := false;
  v_percent numeric;
begin
  v_value := case v_metric
    when 'orders_count'    then (p_metrics->>'delivered_count')::numeric
    when 'on_time_rate'    then (p_metrics->>'on_time')::numeric
    when 'rating'          then (p_metrics->>'rating_avg')::numeric
    when 'completion_rate' then (p_metrics->>'completion')::numeric
    when 'attendance'      then (p_metrics->>'attendance')::numeric
    when 'productivity'    then (p_metrics->>'productivity')::numeric
    when 'batch'           then (p_score->>'batch_no')::numeric
  end;

  if v_value is null then
    return jsonb_build_object('value', null, 'target', v_target, 'achieved', false, 'percent', 0, 'available', false);
  end if;

  if v_metric = 'batch' then
    v_achieved := v_value <= v_target;
    v_percent := case when v_target > 0 then round(least(100, 100.0 * v_target / greatest(v_value, 1)), 0) else 100 end;
  else
    v_achieved := v_value >= v_target;
    v_percent := case when v_target > 0 then round(least(100, 100.0 * v_value / v_target), 0) else 100 end;
  end if;

  return jsonb_build_object(
    'value', round(v_value, 2),
    'target', v_target,
    'achieved', v_achieved,
    'percent', v_percent,
    'available', true
  );
end $function$


-- osman_driver_metrics.sql
-- public.osman_driver_metrics(p_driver uuid, p_week_start date, p_window_days integer)
CREATE OR REPLACE FUNCTION public.osman_driver_metrics(p_driver uuid, p_week_start date DEFAULT NULL::date, p_window_days integer DEFAULT NULL::integer)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$ declare m jsonb; s public.driver_score_settings; a timestamptz; b timestamptz; d int := 0; n int := 0; r numeric; begin m := public.osman_driver_metrics_raw(p_driver, p_week_start, p_window_days); select * into s from public.driver_score_settings where id = 1; a := coalesce((m->>'window_start')::timestamptz, now() - interval '28 days'); b := coalesce((m->>'window_end')::timestamptz, now()); select count(*) filter (where x not in ('expired','superseded') or (x = 'expired' and sh)), count(*) filter (where x = 'accepted') into d, n from (select lower(coalesce(o.answer::text,'')) as x, exists (select 1 from public.driver_shifts sh where sh.driver_id = o.driver_id and o.offered_at >= sh.started_at and o.offered_at < coalesce(sh.ended_at, sh.started_at + make_interval(mins => s.min_shift_minutes))) as sh from public.order_offers o where o.driver_id = p_driver and o.offered_at >= a and o.offered_at < b) q; r := case when d > 0 then round(100.0 * n / d, 1) end; return m || jsonb_build_object('acceptance', r, 'offers_count', d, 'accepted_count', n); end $function$


-- osman_driver_metrics_raw.sql
-- public.osman_driver_metrics_raw(p_driver uuid, p_week_start date, p_window_days integer)
CREATE OR REPLACE FUNCTION public.osman_driver_metrics_raw(p_driver uuid, p_week_start date DEFAULT NULL::date, p_window_days integer DEFAULT NULL::integer)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  s public.driver_score_settings;
  v_week date;
  w_start timestamptz;
  w_end timestamptz;
  v_assigned int := 0;
  v_resolved int := 0;
  v_delivered int := 0; v_closed int := 0;
  v_ontime int := 0;
  v_ontime_eligible int := 0;
  v_ratings int := 0;
  v_rating_avg numeric;
  v_shifts int := 0;
  v_days int := 0;
  v_minutes int := 0;
  v_shifts_feature boolean := false;
  v_offers int := 0;
  v_accepted int := 0;
  v_acceptance numeric;
  v_completion numeric;
  v_ontime_rate numeric;
  v_rating_score numeric;
  v_attendance numeric;
  v_productivity numeric;
  v_complaints int := 0;
  v_complaints_penalty numeric := 0;
  v_complaints_available boolean := false;
begin
  select * into s from public.driver_score_settings where id = 1;
  if s.id is null then
    raise exception 'driver_score_settings row missing';
  end if;

  v_week := coalesce(p_week_start, public.osman_week_start(now()));
  w_end := (v_week + 7)::timestamp at time zone 'Africa/Cairo';
  if w_end > now() then w_end := now(); end if;
  w_start := w_end - make_interval(days => coalesce(p_window_days, s.window_days));

  select count(*), count(*) filter (where status = 'delivered'), count(*) filter (where status = 'delivered'), count(*) filter (where status = 'delivered' and delivered_at is not null), count(*) filter (where status in ('delivered','cancelled')) into v_assigned, v_resolved, v_delivered, v_ontime_eligible, v_closed
    from public.orders
   where driver_id = p_driver and created_at >= w_start and created_at < w_end;

  select count(*) into v_ontime
    from public.orders
   where driver_id = p_driver
     and status = 'delivered' and delivered_at is not null
     and created_at >= w_start and created_at < w_end
     and delivered_at <= created_at
         + make_interval(mins => coalesce(eta_minutes, s.default_eta_minutes) + s.on_time_grace_minutes);

  select count(*), avg(stars) into v_ratings, v_rating_avg
    from public.driver_ratings
   where driver_id = p_driver and created_at >= w_start and created_at < w_end;

  select exists(select 1 from public.driver_shifts where started_at >= w_start and started_at <= w_end)
    into v_shifts_feature;

  select count(*),
         coalesce(sum(extract(epoch from (
             least(coalesce(ended_at, now()), now(), started_at + make_interval(hours => s.max_shift_hours::int)) - started_at
         )) / 60)::int, 0),
         count(distinct ((started_at at time zone 'Africa/Cairo')::date))
           filter (where least(coalesce(ended_at, now()), now(), started_at + make_interval(hours => s.max_shift_hours::int)) - started_at
                         >= make_interval(mins => s.min_shift_minutes))
    into v_shifts, v_minutes, v_days
    from public.driver_shifts
   where driver_id = p_driver and started_at >= w_start and started_at <= w_end;

  begin
    if to_regclass('public.order_offers') is not null
       and exists (select 1 from information_schema.columns
                    where table_schema = 'public' and table_name = 'order_offers' and column_name = 'answer') then
      execute $q$select count(*), count(*) filter (where lower(answer::text) = 'accepted')
                   from public.order_offers
                  where driver_id = $1 and offered_at >= $2 and offered_at < $3$q$
        into v_offers, v_accepted using p_driver, w_start, w_end;
    end if;
  exception when others then
    v_offers := 0; v_accepted := 0;
  end;

  select count(distinct c.id) into v_complaints
    from public.complaints c
    join public.orders o on o.code = c.order_code
   where o.driver_id = p_driver
     and o.status = 'delivered' and o.delivered_at is not null
     and o.delivered_at >= w_start and o.delivered_at < w_end;

  v_complaints_available := v_delivered > 0;
  if v_complaints_available and v_complaints > 0 then
    v_complaints_penalty := 10;
  end if;

  v_acceptance   := case when v_offers > 0 then round(100.0 * v_accepted / v_offers, 1) end;
  v_completion := case when v_closed > 0 then round(100.0 * v_delivered / v_closed, 1) end;
  v_ontime_rate  := case when v_ontime_eligible > 0 then round(100.0 * v_ontime / v_ontime_eligible, 1) end;
  v_rating_score := case when v_ratings > 0 and v_rating_avg is not null
                         then round(greatest(0, least(100, 100.0 * (v_rating_avg - 1) / 4)), 1) end;
  v_attendance   := case when not v_shifts_feature then null
                         when s.attendance_target_days > 0
                         then round(least(100.0, 100.0 * v_days / s.attendance_target_days), 1) end;
  v_productivity := case when not v_shifts_feature then null
                         when v_minutes > 0
                         then round(least(100.0, 100.0 * (v_delivered::numeric * 60 / v_minutes) / s.productivity_target), 1) end;

  return jsonb_build_object(
    'driver_id', p_driver,
    'week_start', v_week,
    'window_start', w_start,
    'window_end', w_end,
    'acceptance', v_acceptance,
    'on_time', v_ontime_rate,
    'rating', v_rating_score,
    'completion', v_completion,
    'attendance', v_attendance,
    'productivity', v_productivity,
    'orders_count', v_assigned,
    'resolved_count', v_resolved,
    'delivered_count', v_delivered,
    'on_time_count', v_ontime,
    'on_time_eligible', v_ontime_eligible,
    'ratings_count', v_ratings,
    'rating_avg', case when v_ratings > 0 then round(v_rating_avg, 2) end,
    'offers_count', v_offers,
    'accepted_count', v_accepted,
    'shifts_count', v_shifts,
    'shifts_feature', v_shifts_feature,
    'attended_days', v_days,
    'worked_minutes', v_minutes,
    'complaints_count', v_complaints,
    'complaints_penalty', v_complaints_penalty,
    'complaints_available', v_complaints_available
  );
end $function$


-- osman_ledger_sync.sql
-- public.osman_ledger_sync(p_driver uuid)
CREATE OR REPLACE FUNCTION public.osman_ledger_sync(p_driver uuid)
 RETURNS integer
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare
  v_added int := 0;
  v_n int := 0;
  v_cfg jsonb;
  v_enabled boolean;
  v_default jsonb := '{"enabled": true, "tiers": [{"min_order_value": 0, "amount_egp": 10}]}'::jsonb;
  v_tiers jsonb;
  o record;
  l record;
  v_amount numeric;
  v_tier numeric;
  v_loads text;
  v_note text;
begin
  select value into v_cfg from public.delivery_settings where key = 'driver_pay';
  if v_cfg is null
     or jsonb_typeof(v_cfg -> 'tiers') is distinct from 'array'
     or jsonb_array_length(coalesce(v_cfg -> 'tiers', '[]'::jsonb)) = 0 then
    v_cfg := v_default;
  end if;
  v_tiers := v_cfg -> 'tiers';
  v_enabled := coalesce((v_cfg ->> 'enabled')::boolean, true);

  if v_enabled then
    for o in
      select ord.id as order_id, ord.code, ord.driver_id,
             coalesce(ord.delivered_at, ord.created_at) as earned_at
        from public.orders ord
       where ord.status = 'delivered' and ord.delivered_at is not null
         and (ord.driver_id = p_driver
              or exists (select 1 from public.order_lines ol
                          where ol.order_id = ord.id and ol.status <> 'removed'
                            and ol.driver_id = p_driver))
    loop
      v_amount := 0;
      v_loads := '';
      for l in
        select coalesce(ol.split_slot, 1) as load,
               sum(ol.price * ol.quantity) as value
          from public.order_lines ol
         where ol.order_id = o.order_id and ol.status <> 'removed'
           and coalesce(ol.driver_id, o.driver_id) = p_driver
         group by 1 order by 1
      loop
        v_tier := null;
        select t.amt into v_tier from (
          select (x ->> 'min_order_value')::numeric as mv,
                 (x ->> 'amount_egp')::numeric as amt
            from jsonb_array_elements(v_tiers) x
        ) t where t.mv <= coalesce(l.value, 0) order by t.mv desc, t.amt desc limit 1;
        if v_tier is null then
          select t.amt into v_tier from (
            select (x ->> 'min_order_value')::numeric as mv,
                   (x ->> 'amount_egp')::numeric as amt
              from jsonb_array_elements(v_tiers) x
          ) t order by t.mv asc, t.amt desc limit 1;
        end if;
        v_amount := v_amount + coalesce(v_tier, 0);
        v_loads := case when v_loads = '' then l.load::text else v_loads || '+' || l.load::text end;
      end loop;
      if v_loads = '' then
        continue;
      end if;
      v_note := 'أوردر ' || coalesce(o.code, '') ||
        case when position('+' in v_loads) > 0 then ' لود ' || v_loads else '' end;

      insert into public.driver_earnings (driver_id, kind, order_id, amount_egp, earned_at, note)
      select p_driver, 'delivery', o.order_id, v_amount, o.earned_at, v_note
       where not exists (select 1 from public.driver_earnings e
                          where e.order_id = o.order_id and e.driver_id = p_driver
                            and e.kind = 'delivery');
      v_added := v_added + 1;
    end loop;

    -- A delivered load with no captain pays nobody. Record it where a human
    -- sees it instead of dropping it silently.
    insert into public.notifications (user_id, title, body, kind, order_id)
    select p.id, 'لود اتسلم من غير كابتن',
           'الطلب ' || coalesce(r2.code, '') || ' اتسلم ومحدش اتسجل عليه',
           'order', r2.order_id
      from (
        select o2.id as order_id, o2.code,
               coalesce(ol2.driver_id, o2.driver_id) as drv
          from public.orders o2
          join public.order_lines ol2 on ol2.order_id = o2.id and ol2.status <> 'removed'
         where o2.status = 'delivered' and o2.delivered_at is not null
         group by o2.id, o2.code, coalesce(ol2.driver_id, o2.driver_id)
      ) r2
      join public.profiles p on p.role = 'merchant'
     where r2.drv is null
       and not exists (
         select 1 from public.notifications n
          where n.order_id = r2.order_id and n.user_id = p.id
            and n.title = 'لود اتسلم من غير كابتن'
       );
  end if;

  insert into public.driver_earnings (driver_id, kind, bonus_award_id, amount_egp, earned_at, note)
  select a.driver_id, 'bonus', a.id, a.amount_egp, coalesce(a.recorded_at, now()), 'بونص'
    from public.driver_bonus_awards a
   where a.driver_id = p_driver and a.achieved
     and not exists (select 1 from public.driver_earnings e where e.bonus_award_id = a.id);
  get diagnostics v_n = row_count;
  v_added := v_added + v_n;
  return v_added;
end $function$


-- osman_score_metrics.sql
-- public.osman_score_metrics(p_metrics jsonb)
CREATE OR REPLACE FUNCTION public.osman_score_metrics(p_metrics jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  s public.driver_score_settings;
  v_sum numeric := 0;
  v_weight numeric := 0;
  v_avail text[] := '{}';
  v_parts jsonb := '{}'::jsonb;
  v_score numeric;
  v_batch int;
  v_label text;
  v_resolved int;
  v_penalty numeric := 0;
  v_complaints_available boolean := false;
  w record;
begin
  select * into s from public.driver_score_settings where id = 1;
  v_resolved := coalesce((p_metrics->>'resolved_count')::int, 0);

  for w in
    select * from (values
      ('acceptance',   s.w_acceptance,   (p_metrics->>'acceptance')),
      ('on_time',      s.w_on_time,      (p_metrics->>'on_time')),
      ('rating',       s.w_rating,       (p_metrics->>'rating')),
      ('completion',   s.w_completion,   (p_metrics->>'completion')),
      ('attendance',   s.w_attendance,   (p_metrics->>'attendance')),
      ('productivity', s.w_productivity, (p_metrics->>'productivity'))
    ) as t(metric, weight, value)
  loop
    v_parts := v_parts || jsonb_build_object(w.metric,
      jsonb_build_object('weight', w.weight,
                         'value', case when w.value is null then null else round(w.value::numeric, 1) end,
                         'available', w.value is not null and w.weight > 0));
    if w.value is not null and w.weight > 0 then
      v_sum := v_sum + w.weight * w.value::numeric;
      v_weight := v_weight + w.weight;
      v_avail := array_append(v_avail, w.metric);
    end if;
  end loop;

  v_complaints_available := coalesce((p_metrics->>'complaints_available')::boolean, false);
  v_penalty := case when v_complaints_available
                    then greatest(0, least(10, coalesce((p_metrics->>'complaints_penalty')::numeric, 0)))
                    else 0 end;
  v_parts := v_parts || jsonb_build_object('complaints',
    jsonb_build_object('weight', s.w_complaints,
                       'value', v_penalty,
                       'available', v_complaints_available));
  if v_complaints_available then
    v_avail := array_append(v_avail, 'complaints');
  end if;

  if v_weight > 0 and v_resolved >= s.min_orders_for_score then
    v_score := greatest(0, least(100, round(v_sum / v_weight, 1) - v_penalty));
    v_batch := public.osman_batch_for_score(v_score);
    select label into v_label from public.driver_batch_tiers where batch_no = v_batch;
  end if;

  return jsonb_build_object(
    'score', v_score,
    'batch_no', v_batch,
    'batch_label', v_label,
    'available', to_jsonb(v_avail),
    'components', v_parts,
    'min_orders_for_score', s.min_orders_for_score,
    'resolved_count', v_resolved,
    'needs_more_orders', v_resolved < s.min_orders_for_score
  );
end $function$


-- pos_norm.sql
-- public.pos_norm(t text)
CREATE OR REPLACE FUNCTION public.pos_norm(t text)
 RETURNS text
 LANGUAGE sql
 IMMUTABLE
AS $function$ select lower(btrim(regexp_replace(translate(regexp_replace(coalesce(t,''), '[\u064B-\u065F\u0670\u0640\u200B-\u200F\uFEFF\u00A0]', '', 'g'), 'أإآٱىةؤئکیھ', 'اااايهويكيه'), '\s+', ' ', 'g'))) $function$


-- pos_sync_apply.sql
-- public.pos_sync_apply(p_token text, p_groups jsonb, p_items jsonb, p_active_ids text[], p_gone text[])
CREATE OR REPLACE FUNCTION public.pos_sync_apply(p_token text, p_groups jsonb DEFAULT NULL::jsonb, p_items jsonb DEFAULT NULL::jsonb, p_active_ids text[] DEFAULT NULL::text[], p_gone text[] DEFAULT NULL::text[])
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare v_token text; g_n int := 0; ins_n int := 0; upd_n int := 0; off_n int := 0; pos_n int := 0; gone_n int := 0;
begin
  select token into v_token from public.pos_sync_config where id;
  if v_token is null or p_token is null or p_token <> v_token then
    raise exception 'unauthorized' using errcode = '42501';
  end if;

  if p_groups is not null then
    drop table if exists pg_temp._pos_grp;
    create temp table _pos_grp on commit drop as
    select 'pos-cat-' || (g->>'id') as gid,
           btrim(g->>'name') as gname,
           coalesce((g->>'sort')::int, 500) as gsort,
           public.pos_norm(btrim(g->>'name')) as nkey,
           null::text as tgt
      from jsonb_array_elements(p_groups) g
     where coalesce(btrim(g->>'name'), '') <> '';
    update _pos_grp g set tgt = a.category_id from public.pos_cat_alias a
     where a.group_id = g.gid and exists (select 1 from public.categories c where c.id = a.category_id);
    update _pos_grp g set tgt = m.id from (
      select distinct on (public.pos_norm(c.name)) public.pos_norm(c.name) as nkey, c.id
        from public.categories c
       order by public.pos_norm(c.name),
                (select count(*) from public.products p where p.category_id = c.id) desc, c.sort, c.id) m
     where g.tgt is null and m.nkey = g.nkey;
    update _pos_grp g set tgt = c.id from public.categories c where g.tgt is null and c.id = g.gid;
    insert into public.categories (id, name, emoji, sort)
    select x.gid, x.gname, '', x.gsort from (
      select distinct on (nkey) gid, gname, gsort, nkey from _pos_grp where tgt is null order by nkey, gsort, gid) x
     where not exists (select 1 from public.categories c where public.pos_norm(c.name) = x.nkey)
    on conflict (id) do nothing;
    update _pos_grp g set tgt = c.id from public.categories c
     where g.tgt is null and (c.id = g.gid or public.pos_norm(c.name) = g.nkey);
    insert into public.pos_cat_alias (group_id, category_id, updated_at)
    select g.gid, g.tgt, now() from _pos_grp g where g.tgt is not null
    on conflict (group_id) do update set category_id = excluded.category_id, updated_at = now()
     where public.pos_cat_alias.category_id is distinct from excluded.category_id;
    get diagnostics g_n = row_count;
  end if;

  if p_items is not null then
    drop table if exists pg_temp._pos_src;
    create temp table _pos_src on commit drop as
    select 'pos-' || (i->>'id') as id,
           nullif(btrim(i->>'name'), '') as name,
           coalesce(nullif(i->>'price', '')::numeric, 0) as price,
           coalesce(nullif(i->>'barcode', ''), i->>'id') as barcode,
           coalesce(
             (select a.category_id from public.pos_cat_alias a
               where a.group_id = 'pos-cat-' || coalesce(nullif(i->>'group', ''), 'other')
                 and exists (select 1 from public.categories c where c.id = a.category_id)),
             'pos-cat-' || coalesce(nullif(i->>'group', ''), 'other')) as cat_id,
           case when coalesce(btrim(i->>'unit'), '') = '' or btrim(i->>'unit') ~ '^[0-9]+$'
                then 'قطعة' else btrim(i->>'unit') end as unit,
           coalesce((i->>'stock')::numeric, -1) as stock_qty,
           coalesce((i->>'hidden')::boolean, false) as hidden,
           nullif(btrim(i->>'u2name'), '') as u2name,
           nullif(i->>'u2barcode', '') as u2barcode,
           nullif(i->>'u2price', '')::numeric as u2price,
           case when coalesce(nullif(i->>'u2c', '')::numeric, 0) > 0
                 and coalesce(nullif(i->>'u2cby', '')::numeric, 0) > 0
                then round(nullif(i->>'u2c', '')::numeric / nullif(i->>'u2cby', '')::numeric, 3) end as u2factor,
           nullif(btrim(i->>'u3name'), '') as u3name,
           nullif(i->>'u3barcode', '') as u3barcode,
           nullif(i->>'u3price', '')::numeric as u3price
      from jsonb_array_elements(p_items) i;

    insert into public.categories (id, name, emoji, sort)
    select 'pos-cat-other', 'غير مصنف', '', 900
     where exists (select 1 from _pos_src s where not exists (select 1 from public.categories c where c.id = s.cat_id))
       and not exists (select 1 from public.categories where id = 'pos-cat-other')
    on conflict (id) do nothing;

    update _pos_src s set cat_id = 'pos-cat-other'
     where not exists (select 1 from public.categories c where c.id = s.cat_id);

    insert into public.products (id, category_id, shop_id, name, subtitle, barcode,
                                 image_url, emoji, unit, vat_percent, vat_included,
                                 price, description, is_popular, low_stock_threshold,
                                 stock, brand_id, is_active,
                                 unit2_label, unit2_barcode, unit2_price, unit2_factor,
                                 unit3_label, unit3_barcode, unit3_price)
    select s.id, s.cat_id, 's1', s.name, '', s.barcode,
           coalesce((select p2.image_url from public.products p2 where p2.id like 'osm-%' and p2.barcode = s.barcode and coalesce(p2.image_url, '') <> '' limit 1), ''),
           '', s.unit, 0, true, s.price,
           coalesce((select p2.description from public.products p2 where p2.id like 'osm-%' and p2.barcode = s.barcode and coalesce(p2.description, '') <> '' limit 1), ''),
           false, 5,
           case when s.stock_qty >= 0 then s.stock_qty else 100 end,
           null, not s.hidden,
           s.u2name, s.u2barcode,
           case when coalesce(s.u2price, 0) > 0
                 and coalesce(s.u2name, '') not like '%عرض%'
                 and coalesce(s.u2name, '') not like '%كيلو%'
                 and coalesce(s.u2name, '') not like '%جرام%'
                then s.u2price end,
           s.u2factor,
           s.u3name, s.u3barcode, nullif(s.u3price, 0)
      from _pos_src s
     where s.name is not null and s.price > 0
       and not exists (select 1 from public.products p where p.id = s.id)
       and not exists (select 1 from public.pos_sync_known_ids k where k.id = s.id)
    on conflict (id) do nothing;
    get diagnostics ins_n = row_count;

    insert into public.pos_sync_known_ids (id)
    select s.id from _pos_src s join public.products p on p.id = s.id
    on conflict (id) do nothing;

    update public.products p
       set price         = s.price,
           name          = s.name,
           category_id   = s.cat_id,
           barcode       = s.barcode,
           unit          = s.unit,
           stock         = case when s.stock_qty >= 0 then s.stock_qty else 100 end,
           is_active     = not s.hidden,
           unit2_label   = s.u2name,
           unit2_barcode = s.u2barcode,
           unit2_price   = case when coalesce(s.u2price, 0) > 0
                                 and coalesce(s.u2name, '') not like '%عرض%'
                                 and coalesce(s.u2name, '') not like '%كيلو%'
                                 and coalesce(s.u2name, '') not like '%جرام%'
                                then s.u2price end,
           unit2_factor  = s.u2factor,
           unit3_label   = s.u3name,
           unit3_barcode = s.u3barcode,
           unit3_price   = nullif(s.u3price, 0)
      from _pos_src s
     where p.id = s.id and s.name is not null and s.price > 0
       and (p.price is distinct from s.price
         or p.name is distinct from s.name
         or p.category_id is distinct from s.cat_id
         or p.barcode is distinct from s.barcode
         or p.unit is distinct from s.unit
         or p.is_active is distinct from (not s.hidden)
         or p.stock is distinct from case when s.stock_qty >= 0 then s.stock_qty else 100 end
         or p.unit2_label is distinct from s.u2name
         or p.unit2_barcode is distinct from s.u2barcode
         or p.unit2_price is distinct from case when coalesce(s.u2price, 0) > 0
                                 and coalesce(s.u2name, '') not like '%عرض%'
                                 and coalesce(s.u2name, '') not like '%كيلو%'
                                 and coalesce(s.u2name, '') not like '%جرام%'
                                then s.u2price end
         or p.unit2_factor is distinct from s.u2factor
         or p.unit3_label is distinct from s.u3name
         or p.unit3_barcode is distinct from s.u3barcode
         or p.unit3_price is distinct from nullif(s.u3price, 0));
    get diagnostics upd_n = row_count;
  end if;

  if p_gone is not null and array_length(p_gone, 1) is not null then
    update public.products p set is_active = false
     where p.id = any (p_gone) and p.id like 'pos-%' and p.is_active;
    get diagnostics gone_n = row_count;
    off_n := off_n + gone_n;
  end if;

  if p_active_ids is not null then
    update public.products p set is_active = false
     where p.id like 'pos-%' and p.is_active and not (p.id = any (p_active_ids));
    get diagnostics off_n = row_count;
  end if;

  select count(*) into pos_n from public.products where id like 'pos-%';
  return jsonb_build_object('ok', true, 'groups', g_n, 'inserted', ins_n, 'updated', upd_n,
                            'deactivated', off_n, 'pos_products', pos_n);
end $function$


-- price_promo.sql
-- public.price_promo(p_code text, p_subtotal numeric, p_delivery_fee numeric)
CREATE OR REPLACE FUNCTION public.price_promo(p_code text, p_subtotal numeric, p_delivery_fee numeric DEFAULT 0)
 RETURNS TABLE(ok boolean, code text, discount numeric, kind text, value numeric, message text)
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  c public.promo_codes;
  computed numeric := 0;
  wanted text := upper(btrim(coalesce(p_code, '')));
begin
  if wanted = '' then
    return query select false, null::text, 0::numeric, null::text, 0::numeric, 'اكتب كود الخصم'::text;
    return;
  end if;

  select * into c from public.promo_codes where promo_codes.code = wanted;
  if not found then
    return query select false, wanted, 0::numeric, null::text, 0::numeric, 'كود الخصم مش موجود'::text;
    return;
  end if;
  if not c.active then
    return query select false, c.code, 0::numeric, c.kind, c.value, 'كود الخصم مقفول'::text;
    return;
  end if;
  if c.ends_at is not null and c.ends_at < now() then
    return query select false, c.code, 0::numeric, c.kind, c.value, 'كود الخصم انتهى'::text;
    return;
  end if;
  if c.usage_limit is not null and c.used_count >= c.usage_limit then
    return query select false, c.code, 0::numeric, c.kind, c.value, 'كود الخصم خلص عدد مراته'::text;
    return;
  end if;
  if coalesce(p_subtotal, 0) < c.min_order then
    return query select false, c.code, 0::numeric, c.kind, c.value,
      format('الكود ده لأوردرات من %s ج.م وطالع', trim(to_char(c.min_order, 'FM999999990.##')));
    return;
  end if;

  computed := case c.kind
    when 'percent' then round(coalesce(p_subtotal, 0) * c.value / 100.0, 2)
    when 'amount' then least(c.value, coalesce(p_subtotal, 0))
    else coalesce(p_delivery_fee, 0)
  end;
  computed := greatest(0, least(computed, coalesce(p_subtotal, 0) + coalesce(p_delivery_fee, 0)));

  return query select true, c.code, computed, c.kind, c.value, ''::text;
end;
$function$


-- profiles_guard_protected_columns.sql
-- public.profiles_guard_protected_columns()
CREATE OR REPLACE FUNCTION public.profiles_guard_protected_columns()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
begin
  if current_role = 'authenticated' then
    if new.id is distinct from old.id
       or new.role is distinct from old.role
       or new.phone is distinct from old.phone
       or new.points is distinct from old.points
       or new.pin_hash is distinct from old.pin_hash
       or new.merchant_code is distinct from old.merchant_code
       or new.whatsapp_verified is distinct from old.whatsapp_verified then
      raise exception 'profiles: protected columns can only change through server functions';
    end if;
  end if;
  return new;
end
$function$


-- setting_bool.sql
-- public.setting_bool(p_key text, p_default boolean)
CREATE OR REPLACE FUNCTION public.setting_bool(p_key text, p_default boolean)
 RETURNS boolean
 LANGUAGE sql
 STABLE
AS $function$
  select coalesce((select (value #>> '{}')::boolean from public.delivery_settings where key = p_key), p_default);
$function$


-- setting_int.sql
-- public.setting_int(p_key text, p_default integer)
CREATE OR REPLACE FUNCTION public.setting_int(p_key text, p_default integer)
 RETURNS integer
 LANGUAGE sql
 STABLE
AS $function$
  select coalesce((select (value #>> '{}')::int from public.delivery_settings where key = p_key), p_default);
$function$


-- sync_driver_suspended.sql
-- public.sync_driver_suspended()
CREATE OR REPLACE FUNCTION public.sync_driver_suspended()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  -- mirror only: no row is created here (driver_vehicles requires a real
  -- vehicle_type). Readers of driver_active keep working for the captains who
  -- have a vehicle row; suspension itself lives on profiles.driver_suspended.
  update public.driver_vehicles set driver_active = not new.driver_suspended where driver_id = new.id;
  return null;
end $function$


-- touch_substitute_offered_at.sql
-- public.touch_substitute_offered_at()
CREATE OR REPLACE FUNCTION public.touch_substitute_offered_at()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
begin
  if new.status = 'substitute_offered' then
    if tg_op = 'INSERT' or old.status is distinct from 'substitute_offered'
       or old.substitute_product_id is distinct from new.substitute_product_id
       or new.substitute_offered_at is null then
      new.substitute_offered_at = now();
    end if;
  else
    new.substitute_offered_at = null;
  end if;
  return new;
end $function$
