-- 20270317_merchant_inbox.sql
--
-- The merchant inbox, data layer. One row per customer thread, the way the
-- store reads it: however many orders a customer has, they are one conversation
-- in the list.
--
-- Two things are new and nothing existing changes:
--   1. public.merchant_thread_reads — where the store got up to in a thread.
--      It has to live on the server: a read mark kept on one phone shows every
--      thread unread again after a reinstall, and two staff phones would
--      disagree with each other.
--   2. public.merchant_inbox(p_search) — the list itself, newest first, with
--      the unread count per thread, the customer's latest order, and any
--      complaint folded into the same thread as a card.
--
-- Complaints have no reply thread in the database and none is invented here:
-- a complaint rides in the customer's thread as a card carrying its reason and
-- its order code, and answering it means opening that order's chat.
--
-- Threads are keyed by text, not by customer id, because a complaint can arrive
-- with a phone number and an order code but no matching account: 'c:<uuid>' for
-- a customer we know, 'p:<phone>' for one we only know by phone.
--
-- Safe to re-run: create table if not exists, create or replace function.
--
-- The privilege statements are part of this file on purpose. They were once run
-- by hand at apply time, which left a fresh deploy from the repo open to anon
-- and service_role while the live database was closed. Anyone applying this
-- file gets the same grants the live database has.

create table if not exists public.merchant_thread_reads (
  thread_key text primary key,
  read_at timestamptz not null default now(),
  read_by uuid references public.profiles (id) on delete set null,
  updated_at timestamptz not null default now()
);

-- Privileges by hand: the public schema's default ACL would otherwise hand
-- anon and service_role broad table rights, and a fresh deploy would come up
-- insecure even though the policy is right.
revoke all privileges on table public.merchant_thread_reads from public, anon, authenticated, service_role;
grant select, insert, update on table public.merchant_thread_reads to authenticated;

alter table public.merchant_thread_reads enable row level security;

-- The store's own accounts are the only ones that touch read marks.
drop policy if exists "merchant_thread_reads_merchant" on public.merchant_thread_reads;
create policy "merchant_thread_reads_merchant" on public.merchant_thread_reads
  for all
  using (
    exists (select 1 from public.profiles p
            where p.id = auth.uid() and p.role = 'merchant')
  )
  with check (
    exists (select 1 from public.profiles p
            where p.id = auth.uid() and p.role = 'merchant')
  );

-- The inbox: one row per thread, newest activity first.
--
-- security definer because the list has to show a customer's name and phone,
-- and profiles are readable only by their owner. The role check at the top is
-- the whole guard: anyone who is not a merchant account gets nothing.
create or replace function public.merchant_inbox(p_search text default null)
returns table (
  thread_key text,
  customer_id uuid,
  customer_name text,
  customer_phone text,
  last_at timestamptz,
  last_body text,
  last_role text,
  last_order_id uuid,
  last_order_code text,
  last_order_status text,
  orders_count integer,
  complaint_count integer,
  last_complaint text,
  last_complaint_order_code text,
  unread_count integer
)
language plpgsql
security definer set search_path = public
as $$
declare
  v_search text := nullif(btrim(coalesce(p_search, '')), '');
begin
  if not exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.role = 'merchant'
  ) then
    raise exception 'merchant_inbox is for merchant accounts only';
  end if;

  return query
  with msg as (
    select
      'c:' || o.user_id::text as t_key,
      o.user_id              as t_customer,
      o.id                   as order_id,
      o.code                 as order_code,
      o.status               as order_status,
      om.created_at          as at,
      om.body                as body,
      om.sender_role         as role
    from public.order_messages om
    join public.orders o on o.id = om.order_id
  ),
  -- Complaints: tied to a customer through the order code when it matches,
  -- otherwise standing on their own by phone.
  cmp as (
    select
      coalesce(
        'c:' || o.user_id::text,
        case when nullif(btrim(c.phone), '') is not null
             then 'p:' || btrim(c.phone) end
      ) as t_key,
      o.user_id           as t_customer,
      o.id                as order_id,
      coalesce(o.code, c.order_code) as order_code,
      o.status            as order_status,
      c.created_at        as at,
      concat_ws(' — ', nullif(btrim(c.reason), ''), nullif(btrim(c.note), ''))
                          as body,
      'complaint'::text   as role
    from public.complaints c
    left join public.orders o
      on nullif(btrim(c.order_code), '') is not null
     and o.code = btrim(c.order_code)
    where coalesce(
            'c:' || o.user_id::text,
            case when nullif(btrim(c.phone), '') is not null
                 then 'p:' || btrim(c.phone) end
          ) is not null
  ),
  all_rows as (
    select * from msg
    union all
    select * from cmp
  ),
  -- The last thing that happened in each thread, and what it was.
  last_row as (
    select distinct on (r.t_key) r.t_key, r.at, r.body, r.role
    from all_rows r
    order by r.t_key, r.at desc
  ),
  agg as (
    select
      r.t_key,
      (array_agg(r.t_customer) filter (where r.t_customer is not null))[1]
                                              as t_customer,
      max(r.at)                               as at,
      count(distinct r.order_id)              as orders_count,
      count(*) filter (where r.role = 'complaint') as complaint_count,
      count(*) filter (
        where r.role in ('customer', 'complaint')
          and r.at > coalesce(rd.read_at, '-infinity'::timestamptz)
      )                                       as unread
    from all_rows r
    left join public.merchant_thread_reads rd on rd.thread_key = r.t_key
    group by r.t_key
  ),
  -- The customer's most recent order, which is the one the row is about.
  last_order as (
    select distinct on (r.t_key) r.t_key, r.order_id, r.order_code, r.order_status
    from all_rows r
    where r.order_id is not null
    order by r.t_key, r.at desc
  ),
  last_complaint as (
    select distinct on (r.t_key) r.t_key, r.body, r.order_code
    from all_rows r
    where r.role = 'complaint'
    order by r.t_key, r.at desc
  )
  select
    a.t_key,
    a.t_customer,
    coalesce(nullif(btrim(p.name), ''), '')                as customer_name,
    coalesce(nullif(btrim(p.phone), ''), '')               as customer_phone,
    a.at,
    coalesce(l.body, '')                                   as last_body,
    coalesce(l.role, '')                                   as last_role,
    lo.order_id,
    coalesce(lo.order_code, '')                            as last_order_code,
    coalesce(lo.order_status, '')                          as last_order_status,
    a.orders_count::integer,
    a.complaint_count::integer,
    coalesce(lc.body, '')                                  as last_complaint,
    coalesce(lc.order_code, '')                            as last_complaint_order_code,
    a.unread::integer
  from agg a
  left join last_row l        on l.t_key = a.t_key
  left join last_order lo     on lo.t_key = a.t_key
  left join last_complaint lc on lc.t_key = a.t_key
  left join public.profiles p on p.id = a.t_customer
  where v_search is null
     or p.name ilike '%' || v_search || '%'
     or p.phone ilike '%' || v_search || '%'
     or coalesce(lo.order_code, '') ilike '%' || v_search || '%'
     or coalesce(l.body, '') ilike '%' || v_search || '%'
     or coalesce(lc.body, '') ilike '%' || v_search || '%'
  order by a.at desc
  limit 200;
end;
$$;

revoke all privileges on function public.merchant_inbox(text) from public, anon, authenticated, service_role;
grant execute on function public.merchant_inbox(text) to authenticated;

-- Mark a thread read up to now. Called when the store opens the thread.
create or replace function public.merchant_mark_thread_read(p_thread_key text)
returns timestamptz
language plpgsql
security definer set search_path = public
as $$
declare
  v_at timestamptz := now();
begin
  if not exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.role = 'merchant'
  ) then
    raise exception 'merchant_mark_thread_read is for merchant accounts only';
  end if;
  if nullif(btrim(coalesce(p_thread_key, '')), '') is null then
    return null;
  end if;

  insert into public.merchant_thread_reads (thread_key, read_at, read_by, updated_at)
  values (btrim(p_thread_key), v_at, auth.uid(), v_at)
  on conflict (thread_key) do update
    set read_at = excluded.read_at,
        read_by = excluded.read_by,
        updated_at = excluded.updated_at;

  return v_at;
end;
$$;

revoke all privileges on function public.merchant_mark_thread_read(text) from public, anon, authenticated, service_role;
grant execute on function public.merchant_mark_thread_read(text) to authenticated;
