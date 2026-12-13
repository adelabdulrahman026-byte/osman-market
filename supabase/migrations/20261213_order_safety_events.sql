-- Driver safety check-ins.
--
-- One row per check-in the driver answered, and per check-in nobody answered
-- (that is the escalation the merchant sees on the order). Written only by the
-- delivery-safety-checkin edge function, which runs as service role; clients
-- never insert here. Readable by the assigned driver, the order's customer and
-- the market staff.
--
-- Nothing here changes an existing table, so it can be applied on its own.
create table if not exists public.order_safety_events (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders (id) on delete cascade,
  driver_id uuid not null references public.profiles (id),
  trigger text not null check (trigger in ('impact', 'stationary')),
  outcome text not null check (outcome in ('no_answer', 'accident_ok', 'emergency_call')),
  lat double precision check (lat is null or lat between -90 and 90),
  lng double precision check (lng is null or lng between -180 and 180),
  occurred_at timestamptz not null default now(),
  created_at timestamptz not null default now()
);

create index if not exists order_safety_events_order_idx
  on public.order_safety_events (order_id, created_at desc);

alter table public.order_safety_events enable row level security;
revoke all on public.order_safety_events from anon, authenticated;
grant select on public.order_safety_events to authenticated;

drop policy if exists "safety_events_read" on public.order_safety_events;
create policy "safety_events_read" on public.order_safety_events
  for select to authenticated using (
    driver_id = auth.uid()
    or exists (
      select 1 from public.orders o
      where o.id = order_safety_events.order_id and o.user_id = auth.uid()
    )
    or exists (
      select 1 from public.profiles p
      where p.id = auth.uid() and p.role = 'merchant'
    )
  );

-- FCM device tokens. The app has always written here (PushService), but the
-- table itself was never created, so push registration failed silently. The
-- safety escalation is the first feature that needs to reach a phone that is
-- not in the app, so the table comes with it.
create table if not exists public.device_tokens (
  token text primary key,
  phone text not null,
  app text not null default 'customer' check (app in ('customer', 'merchant', 'delivery')),
  platform text not null default 'android',
  updated_at timestamptz not null default now()
);

create index if not exists device_tokens_phone_idx on public.device_tokens (phone);

alter table public.device_tokens enable row level security;
revoke all on public.device_tokens from anon, authenticated;
grant insert, update on public.device_tokens to authenticated;

drop policy if exists "device_tokens_insert_own" on public.device_tokens;
create policy "device_tokens_insert_own" on public.device_tokens
  for insert to authenticated with check (
    phone = (select p.phone from public.profiles p where p.id = auth.uid())
  );

drop policy if exists "device_tokens_update_own" on public.device_tokens;
create policy "device_tokens_update_own" on public.device_tokens
  for update to authenticated using (
    phone = (select p.phone from public.profiles p where p.id = auth.uid())
  ) with check (
    phone = (select p.phone from public.profiles p where p.id = auth.uid())
  );
