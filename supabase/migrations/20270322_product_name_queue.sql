-- 20270322_product_name_queue.sql
--
-- The queue behind «أسماء ناقصة»: one row per product that still needs an
-- English or French name, so the number on the merchant's stats tab is a depth
-- rather than a count over 8,000 rows, and so the daily naming run knows what
-- is waiting without guessing.
--
-- Why a queue and not a count: a count tells you how many are missing but not
-- which ones arrived since the last run, and a broken naming run looks exactly
-- like a quiet week. A queue that only shrinks when a name is actually written
-- makes a broken run visible: it grows.
--
-- The queue maintains itself. A trigger enqueues on insert, and on an update
-- that fills both names it dequeues. It does not matter who writes the name:
-- the daily batch, the merchant typing in the names tab, or a person fixing one
-- row by hand. The row leaves the queue the moment both columns are non-empty.
--
-- Inactive products are not queued. The catalogue carries 4,171 inactive rows
-- with no names, none of them on the customer's menu; counting them would turn
-- a useful number into a wall. A row that is switched on later is enqueued by
-- the update trigger.
--
-- Nothing here translates anything. The writing is done by the daily run in the
-- same guarded batches as the 141 before it, and it writes only where the name
-- is still null at write time.
--
-- Reversible:
--   drop trigger if exists product_name_enqueue on public.products;
--   drop trigger if exists product_name_enqueue_on_activate on public.products;
--   drop trigger if exists product_name_dequeue on public.products;
--   drop function if exists public.enqueue_product_name();
--   drop function if exists public.dequeue_product_name();
--   drop function if exists public.merchant_missing_names();
--   drop table if exists public.product_name_queue;

create table if not exists public.product_name_queue (
  product_id text primary key references public.products (id) on delete cascade,
  queued_at timestamptz not null default now(),
  -- How many times the daily run has looked at this row and refused it. A row
  -- that keeps being refused is a name for a person, not for the run.
  tries integer not null default 0,
  last_tried_at timestamptz,
  note text
);

-- Closed on purpose. The only door is merchant_missing_names(), which carries
-- the merchant guard; the daily run reads the pending rows with the database
-- credentials it already applies batches with, not with an app key.
alter table public.product_name_queue enable row level security;
revoke all privileges on table public.product_name_queue from public, anon, authenticated, service_role;

-- Enqueue: a new product, or one switched back on, that has no name in both
-- languages.
create or replace function public.enqueue_product_name()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if nullif(btrim(coalesce(new.name_en, '')), '') is null
     or nullif(btrim(coalesce(new.name_fr, '')), '') is null then
    insert into public.product_name_queue (product_id) values (new.id)
    on conflict (product_id) do nothing;
  end if;
  return new;
end $$;

-- Dequeue: both names are filled, so there is nothing left to do here. This is
-- the only thing that shortens the queue, whoever did the writing.
create or replace function public.dequeue_product_name()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if nullif(btrim(coalesce(new.name_en, '')), '') is not null
     and nullif(btrim(coalesce(new.name_fr, '')), '') is not null then
    delete from public.product_name_queue where product_id = new.id;
  end if;
  return new;
end $$;

revoke all privileges on function public.enqueue_product_name() from public, anon, authenticated, service_role;
revoke all privileges on function public.dequeue_product_name() from public, anon, authenticated, service_role;

-- Active only, on every path. The sync inserts a hidden product as inactive,
-- and a hidden import is not on the customer's menu: queueing it would inflate
-- the merchant's card with rows nobody is waiting to read.
drop trigger if exists product_name_enqueue on public.products;
create trigger product_name_enqueue
after insert on public.products
for each row
when (coalesce(new.is_active, true))
execute function public.enqueue_product_name();

drop trigger if exists product_name_enqueue_on_activate on public.products;
create trigger product_name_enqueue_on_activate
after update of is_active on public.products
for each row
when (coalesce(new.is_active, true))
execute function public.enqueue_product_name();

drop trigger if exists product_name_dequeue on public.products;
create trigger product_name_dequeue
after update of name_en, name_fr on public.products
for each row
execute function public.dequeue_product_name();

-- What is waiting now: the active rows that already had no name before this
-- migration existed. Today that is a single row, the one named «test».
insert into public.product_name_queue (product_id)
select p.id
from public.products p
where coalesce(p.is_active, true)
  and (nullif(btrim(coalesce(p.name_en, '')), '') is null
       or nullif(btrim(coalesce(p.name_fr, '')), '') is null)
on conflict (product_id) do nothing;

-- The number the merchant's stats tab shows, and the alarm when the daily run
-- stops doing its job.
create or replace function public.merchant_missing_names()
returns integer
language plpgsql
security definer
set search_path = public
as $$
declare
  v_total integer := 0;
begin
  if not exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.role = 'merchant'
  ) then
    raise exception 'merchant_missing_names is for merchant accounts only';
  end if;

  select count(*)::integer into v_total from public.product_name_queue;
  return v_total;
end;
$$;

revoke all privileges on function public.merchant_missing_names() from public, anon, authenticated, service_role;
grant execute on function public.merchant_missing_names() to authenticated;
