-- 20270103_wallet_and_points.sql
--
-- «محفظة عثمان»: the customer's balance inside Osman Pay, points that turn
-- into money, the merchant's rate, and the merchant QR scan that gives points
-- to a customer who buys inside the shop.
--
-- The whole thing is money-shaped, so every move goes through one function
-- that runs in one transaction:
--   * the profile row is locked before anything is read, so two taps cannot
--     both see the same balance;
--   * points leave and money arrives in the same statement, so there is no
--     moment where one side moved and the other did not;
--   * every move writes one ledger row that carries the rate used, so changing
--     the rate later cannot rewrite history;
--   * the ledger's id is supplied by the app and is unique, so a double tap or
--     a retried request credits once;
--   * the app never computes a balance: it shows what the function returned.
--
-- Defaults: 10 points = 1 pound, editable in the merchant app, any whole
-- number of points can be converted as long as the customer has them.
--
-- Safe to re-run.

-- ── the balance ────────────────────────────────────────────────────────────

alter table public.profiles
  add column if not exists wallet_balance_egp numeric(12, 2) not null default 0;

do $$
begin
  if not exists (
    select 1 from pg_constraint where conname = 'profiles_wallet_balance_non_negative'
  ) then
    alter table public.profiles
      add constraint profiles_wallet_balance_non_negative
      check (wallet_balance_egp >= 0);
  end if;
end;
$$;

comment on column public.profiles.wallet_balance_egp is
  'Osman wallet balance in pounds. Only the wallet functions write it.';

-- The merchant's rate, next to the other store settings he already tunes.
alter table public.store_settings
  add column if not exists points_per_pound integer not null default 10;

comment on column public.store_settings.points_per_pound is
  'How many points make one pound. Read inside the conversion transaction and copied onto every ledger row.';

-- The profile guard has to know the new column, or a signed-in customer could
-- write their own balance straight into the table. Recreated here in full so a
-- re-run of this file cannot reopen it.
create or replace function public.profiles_guard_protected_columns()
 returns trigger
 language plpgsql
as $function$
begin
  if current_role = 'authenticated' then
    if new.id is distinct from old.id
       or new.role is distinct from old.role
       or new.phone is distinct from old.phone
       or new.points is distinct from old.points
       or new.wallet_balance_egp is distinct from old.wallet_balance_egp
       or new.pin_hash is distinct from old.pin_hash
       or new.merchant_code is distinct from old.merchant_code
       or new.whatsapp_verified is distinct from old.whatsapp_verified then
      raise exception 'profiles: protected columns can only change through server functions';
    end if;
  end if;
  return new;
end
$function$;

-- ── the ledger ─────────────────────────────────────────────────────────────

create table if not exists public.wallet_ledger (
  id text primary key,
  customer_id uuid not null references public.profiles (id) on delete cascade,
  kind text not null check (kind in ('convert', 'qr_credit', 'order_payment', 'adjust')),
  points integer not null default 0,
  amount_egp numeric(12, 2) not null default 0,
  rate_points_per_pound integer,
  balance_after numeric(12, 2) not null,
  created_at timestamptz not null default now()
);

create index if not exists wallet_ledger_customer
  on public.wallet_ledger (customer_id, created_at desc);

alter table public.wallet_ledger enable row level security;

drop policy if exists wallet_ledger_read_own on public.wallet_ledger;
create policy wallet_ledger_read_own on public.wallet_ledger
  for select using (auth.uid() = customer_id);

revoke all on public.wallet_ledger from anon, authenticated;
grant select on public.wallet_ledger to authenticated;

-- ── points → money ─────────────────────────────────────────────────────────

create or replace function public.convert_points_to_wallet(
  p_points integer,
  p_request_id text
)
returns table (amount_egp numeric, balance_egp numeric, points_left integer)
language plpgsql
security definer
set search_path = public
as $$
declare
  v_customer uuid := auth.uid();
  v_rate integer;
  v_points integer;
  v_balance numeric(12,2);
  v_amount numeric(12,2);
  v_existing public.wallet_ledger;
begin
  if v_customer is null then
    raise exception 'not signed in';
  end if;
  if p_request_id is null or length(btrim(p_request_id)) < 8 then
    raise exception 'a request id is required';
  end if;
  if p_points is null or p_points <= 0 then
    raise exception 'convert a whole number of points greater than zero';
  end if;

  -- The same request twice (a double tap, a retried call) answers with what
  -- the first one did instead of moving money again.
  select * into v_existing from public.wallet_ledger w where w.id = p_request_id;
  if found then
    select p.points into v_points from public.profiles p where p.id = v_customer;
    return query select v_existing.amount_egp, v_existing.balance_after,
                        coalesce(v_points, 0);
    return;
  end if;

  select coalesce(nullif(s.points_per_pound, 0), 10) into v_rate
    from public.store_settings s where s.id = 1;
  v_rate := coalesce(v_rate, 10);

  -- Lock first, read second: two taps cannot both see the same balance.
  select p.points, p.wallet_balance_egp into v_points, v_balance
    from public.profiles p where p.id = v_customer for update;
  if not found then
    raise exception 'profile not found';
  end if;
  if v_points < p_points then
    raise exception 'not enough points';
  end if;

  v_amount := round(p_points::numeric / v_rate, 2);

  update public.profiles p
     set points = p.points - p_points,
         wallet_balance_egp = p.wallet_balance_egp + v_amount
   where p.id = v_customer
   returning p.points, p.wallet_balance_egp into v_points, v_balance;

  insert into public.wallet_ledger
    (id, customer_id, kind, points, amount_egp, rate_points_per_pound, balance_after)
  values
    (p_request_id, v_customer, 'convert', -p_points, v_amount, v_rate, v_balance);

  return query select v_amount, v_balance, v_points;
end;
$$;

revoke all on function public.convert_points_to_wallet(integer, text) from public, anon;
grant execute on function public.convert_points_to_wallet(integer, text) to authenticated;

-- ── the merchant's QR scan gives a customer points ─────────────────────────

create or replace function public.credit_points_by_qr(
  p_customer uuid,
  p_points integer,
  p_request_id text
)
returns table (points_total integer)
language plpgsql
security definer
set search_path = public
as $$
declare
  v_staff uuid := auth.uid();
  v_role text;
  v_total integer;
begin
  select p.role into v_role from public.profiles p where p.id = v_staff;
  if v_role is null or v_role not in ('merchant', 'staff', 'admin') then
    raise exception 'only the shop can credit points';
  end if;
  if p_points is null or p_points <= 0 then
    raise exception 'credit a whole number of points greater than zero';
  end if;
  if p_request_id is null or length(btrim(p_request_id)) < 8 then
    raise exception 'a request id is required';
  end if;

  if exists (select 1 from public.wallet_ledger w where w.id = p_request_id) then
    select p.points into v_total from public.profiles p where p.id = p_customer;
    return query select coalesce(v_total, 0);
    return;
  end if;

  update public.profiles p
     set points = p.points + p_points
   where p.id = p_customer
   returning p.points into v_total;
  if not found then
    raise exception 'customer not found';
  end if;

  insert into public.wallet_ledger
    (id, customer_id, kind, points, amount_egp, rate_points_per_pound, balance_after)
  select p_request_id, p_customer, 'qr_credit', p_points, 0,
         coalesce((select points_per_pound from public.store_settings where id = 1), 10),
         coalesce(p.wallet_balance_egp, 0)
    from public.profiles p where p.id = p_customer;

  return query select v_total;
end;
$$;

revoke all on function public.credit_points_by_qr(uuid, integer, text) from public, anon;
grant execute on function public.credit_points_by_qr(uuid, integer, text) to authenticated;

-- ── the banner's button gets an action ─────────────────────────────────────

alter table public.banners add column if not exists action text;
alter table public.banners add column if not exists action_value text;

comment on column public.banners.action is
  'What the button does: product, page or link. Empty keeps the old behaviour (close the sheet).';
comment on column public.banners.action_value is
  'The product id, the page name, or the URL that action points at.';
