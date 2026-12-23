-- The plan the owner confirmed: the card is charged in full when the order is
-- placed, the market weighs and packs, and then the difference is charged if
-- the price went up or refunded if it went down. The unpaid-order rule from
-- 20261224 still decides when an order becomes the market's business; this
-- migration is the rest of what that plan needs in the database:
--
--   1. the unpaid clock runs from the moment the payment page was created, and
--      a customer with a page open gets 30 minutes instead of 15 — a slow
--      payment must not be cancelled while they are still typing;
--   2. money that comes back is counted, so a refund of the difference is not
--      mistaken for a refund of the whole order;
--   3. the card the customer saved for the difference charge has somewhere to
--      live, with no client access to it at all.

-- ── 1. the clock starts at the payment page ─────────────────────────────────
alter table public.orders
  add column if not exists payment_started_at timestamptz;

-- ── 2. how much of the order has already gone back ──────────────────────────
alter table public.orders
  add column if not exists refunded_amount numeric(10,2) not null default 0;

-- ── 3. the saved card, service role only ────────────────────────────────────
-- Written by payment-webhook from PayMob's card-token callback and read by the
-- difference charge. A client never sees a token: RLS is on with no policy, and
-- the table is revoked from both client roles.
create table if not exists public.saved_cards (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  token text not null unique,
  masked_pan text,
  brand text,
  order_id uuid references public.orders (id) on delete set null,
  created_at timestamptz not null default now()
);

alter table public.saved_cards enable row level security;
revoke all on table public.saved_cards from anon, authenticated;

-- ── 4. the unpaid clock, measured from the payment page ─────────────────────
-- p_minutes is the window for an order that never opened a payment page. Once
-- a page exists the customer gets at least 30 minutes from that moment, because
-- that is the part of the wait they are actually spending at the keyboard.
create or replace function public.expire_unpaid_orders(p_minutes int default 15)
returns int
language plpgsql
security definer
set search_path = public
as $$
declare
  killed int;
  v_base int := greatest(coalesce(p_minutes, 15), 1);
begin
  with dead as (
    update public.orders
       set status = 'cancelled',
           expired_at = now()
     where status = 'awaitingPayment'
       and coalesce(payment_started_at, created_at)
           < now() - make_interval(
               mins => case
                 when payment_started_at is not null then greatest(v_base, 30)
                 else v_base
               end)
    returning 1
  )
  select count(*) into killed from dead;
  return killed;
end;
$$;

revoke all on function public.expire_unpaid_orders(int) from public;
grant execute on function public.expire_unpaid_orders(int) to service_role;

-- ── 5. the client still cannot write any of the money columns ───────────────
-- Same rule as 20261224 §3b, with the two new columns added: a modified build
-- must not be able to restart its own unpaid clock or claim a refund happened.
create or replace function public.orders_guard_client_writes()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if coalesce(auth.role(), '') in ('authenticated', 'anon') then
    new.payment_state := old.payment_state;
    new.is_test_payment := old.is_test_payment;
    new.captured_at := old.captured_at;
    new.merchant_confirmed := old.merchant_confirmed;
    new.payment_reference := old.payment_reference;
    new.needs_review := old.needs_review;
    new.review_reason := old.review_reason;
    new.expired_at := old.expired_at;
    new.payment_started_at := old.payment_started_at;
    new.refunded_amount := old.refunded_amount;
    -- The one status change a customer owns: cancelling their own order.
    if new.status is distinct from old.status and new.status <> 'cancelled' then
      new.status := old.status;
    end if;
  end if;

  -- Nobody, whatever they are, can move an unpaid order into fulfilment.
  if old.status = 'awaitingPayment'
     and new.status not in ('awaitingPayment', 'awaitingMerchant', 'cancelled')
  then
    new.status := old.status;
  end if;
  return new;
end;
$$;

drop trigger if exists orders_guard_client_writes on public.orders;
create trigger orders_guard_client_writes
  before update on public.orders
  for each row execute function public.orders_guard_client_writes();
