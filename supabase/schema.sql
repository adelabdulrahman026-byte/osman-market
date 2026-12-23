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
