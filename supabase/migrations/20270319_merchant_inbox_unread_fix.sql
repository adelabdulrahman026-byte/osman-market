-- 20270319_merchant_inbox_unread_fix.sql
--
-- The badge and the list were two definitions of "unread" written side by
-- side, and they drifted: on the live database the badge said 6 while the list
-- summed to 5.
--
-- The cause was a complaint with no phone and no order code. It cannot be put
-- in any thread, so merchant_inbox() drops it and it never appears in the list,
-- while merchant_inbox_unread() counted it anyway. The merchant would tap a
-- badge of 6 and find 5 messages.
--
-- Two changes, and the second is the one that matters:
--
--   1. merchant_inbox() no longer builds a thread for a message whose order has
--      no customer account. Its key would be null, no read mark could ever be
--      written for it, and it would stay unread forever. A complaint with no
--      phone and no order code is already dropped the same way; it stays on
--      شكاوى العملاء, where the merchant sees the whole table.
--
--   2. merchant_inbox_unread() is now the list, summed. It calls
--      merchant_inbox(null) and adds up its unread_count, so there is one
--      definition of unread instead of two and they cannot drift again. The
--      badge is exactly the number of unread messages behind the rows the
--      merchant can see.
--
-- The 200-row cap stays where it is, inside the list. Because the badge sums
-- the list, the cap cannot make the badge lie: it reports what the list shows.
-- Above 200 threads the cap, not the badge, is what needs raising.
--
-- 20270318 is already applied on live and is left untouched.
--
-- Safe to re-run: create or replace. Same hardened grants as the two inbox
-- migrations: no default-ACL rights for anon or service_role, execute only for
-- a signed-in caller.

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
    -- A message on an order with no customer account has no thread key, so it
    -- could never be marked read and would sit unread forever. It is not a
    -- thread here, and the badge, which sums this list, does not count it.
    where o.user_id is not null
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

-- The number the orders header shows beside «الرسائل».
--
-- It is the list, summed. Not a second query: a second query is what went
-- wrong here, and any parallel definition can drift from the list again.
create or replace function public.merchant_inbox_unread()
returns integer
language plpgsql
security definer set search_path = public
as $$
declare
  v_total integer := 0;
begin
  if not exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.role = 'merchant'
  ) then
    raise exception 'merchant_inbox_unread is for merchant accounts only';
  end if;

  select coalesce(sum(t.unread_count), 0)::integer into v_total
  from public.merchant_inbox(null) t;

  return v_total;
end;
$$;

-- Same hardening as the inbox migration. Both functions are re-stated here so
-- a fresh deploy gets the same grants the live database has.
revoke all privileges on function public.merchant_inbox(text) from public, anon, authenticated, service_role;
grant execute on function public.merchant_inbox(text) to authenticated;

revoke all privileges on function public.merchant_inbox_unread() from public, anon, authenticated, service_role;
grant execute on function public.merchant_inbox_unread() to authenticated;
