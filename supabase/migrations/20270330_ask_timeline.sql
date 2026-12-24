-- 20270330_ask_timeline.sql
--
-- The shop's inbox has been two lists that looked like one. `merchant_inbox`
-- answers for order chats and complaints, `merchant_ask_threads` answers for
-- the general «اسأل عثمان» conversation, and they key a customer differently —
-- so «abo» appeared twice, once as «الأوردر اتأخر» and once as «شكوى: ...»,
-- with nothing on either row saying which was which.
--
-- The owner's shape is one list, one row per customer, one conversation when
-- you open it, with the order number carried on the message that belongs to an
-- order. That is what these two functions answer:
--
--   merchant_customer_inbox(p_search)     one row per customer, the merged last
--                                         message, and the unread count across
--                                         both sources
--   merchant_customer_timeline(p_key)     that customer's whole conversation in
--                                         time order, each order message
--                                         carrying its order
--
-- A customer is identified by their profile id. A complaint that carries only
-- a phone number is matched to that profile by phone, and stands on its own
-- only when no profile has that number.
--
-- Both functions decide who a row belongs to with the same rule, so a row
-- cannot appear in the list and vanish when the customer is opened. A closed
-- conversation's history is still part of the record the shop can read, but it
-- is not unread: everything at or before `visible_from` is left out of the
-- count, exactly as merchant_ask_threads does.
--
-- Read-only: nothing here writes, and both refuse a caller who is not the shop.

-- ── one row per customer ───────────────────────────────────────────────────

create or replace function public.merchant_customer_inbox(p_search text default null)
returns table (
  customer_key text,
  customer_id uuid,
  customer_name text,
  customer_phone text,
  last_at timestamptz,
  last_body text,
  last_kind text,
  last_role text,
  last_source text,
  last_order_id uuid,
  last_order_code text,
  orders_count integer,
  complaint_count integer,
  has_ask boolean,
  unread_count integer
)
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  v_role text;
  v_search text := nullif(btrim(coalesce(p_search, '')), '');
begin
  select p.role into v_role from public.profiles p where p.id = auth.uid();
  if v_role is null or v_role not in ('merchant', 'staff', 'admin') then
    raise exception 'the inbox is for the shop';
  end if;

  return query
  with msg as (
    select 'c:' || o.user_id::text        as t_key,
           o.user_id                      as t_customer,
           o.id                           as t_order,
           o.code                         as t_code,
           om.created_at                  as at,
           coalesce(om.body, '')          as body,
           'text'::text                   as kind,
           om.sender_role                 as role,
           'order'::text                  as source
      from public.order_messages om
      join public.orders o on o.id = om.order_id
  ),
  -- A complaint rides the order it names; with no order it is matched to the
  -- profile that owns the phone number, so it joins that customer's row
  -- instead of opening a second one.
  cmp as (
    select coalesce('c:' || o.user_id::text,
                    case when pr.id is not null then 'c:' || pr.id::text end,
                    case when nullif(btrim(c.phone), '') is not null
                         then 'p:' || btrim(c.phone) end) as t_key,
           coalesce(o.user_id, pr.id)      as t_customer,
           o.id                            as t_order,
           coalesce(o.code, c.order_code)  as t_code,
           c.created_at                    as at,
           concat_ws(' — ', nullif(btrim(c.reason), ''), nullif(btrim(c.note), '')) as body,
           'text'::text                    as kind,
           'complaint'::text               as role,
           'order'::text                   as source
      from public.complaints c
      left join public.orders o
        on nullif(btrim(c.order_code), '') is not null
       and o.code = btrim(c.order_code)
      left join public.profiles pr
        on o.id is null
       and nullif(btrim(c.phone), '') is not null
       and btrim(pr.phone) = btrim(c.phone)
  ),
  -- The general conversation, which had a list of its own until now.
  --
  -- `visible` is the close: everything written at or before it is history the
  -- customer can no longer see, so it cannot be unread for the shop either.
  -- merchant_ask_threads has always drawn that line; the merged list must draw
  -- the same one or a closed thread with a stale cursor keeps counting.
  ask as (
    select 'c:' || m.customer_id::text     as t_key,
           m.customer_id                   as t_customer,
           null::uuid                      as t_order,
           null::text                      as t_code,
           m.created_at                    as at,
           m.body                          as body,
           m.kind                          as kind,
           m.sender_role                   as role,
           'ask'::text                     as source,
           m.created_at > coalesce(t.visible_from, '-infinity'::timestamptz) as visible
      from public.customer_thread_messages m
      left join public.customer_threads t on t.id = m.thread_id
  ),
  all_rows as (
    select *, true as visible from msg
    union all
    select *, true from cmp
    union all
    select * from ask
  ),
  agg as (
    select r.t_key,
           (array_agg(r.t_customer) filter (where r.t_customer is not null))[1] as t_customer,
           max(r.at)                                          as at,
           count(distinct r.t_order)                          as orders_count,
           count(*) filter (where r.role = 'complaint')       as complaint_count,
           bool_or(r.source = 'ask')                          as has_ask,
           count(*) filter (
             where r.role in ('customer', 'complaint')
               and r.visible
               and r.at > coalesce(rd.read_at, '-infinity'::timestamptz)
           )                                                  as unread
      from all_rows r
      left join public.merchant_thread_reads rd on rd.thread_key = r.t_key
     group by r.t_key
  ),
  last_row as (
    select distinct on (r.t_key)
           r.t_key, r.at, r.body, r.kind, r.role, r.source, r.t_order, r.t_code
      from all_rows r
     order by r.t_key, r.at desc
  )
  select a.t_key,
         a.t_customer,
         coalesce(nullif(btrim(p.name), ''), ''),
         coalesce(nullif(btrim(p.phone), ''), ''),
         a.at,
         coalesce(l.body, ''),
         coalesce(l.kind, 'text'),
         coalesce(l.role, ''),
         coalesce(l.source, ''),
         l.t_order,
         coalesce(l.t_code, ''),
         a.orders_count::integer,
         a.complaint_count::integer,
         coalesce(a.has_ask, false),
         a.unread::integer
    from agg a
    left join last_row l on l.t_key = a.t_key
    left join public.profiles p on p.id = a.t_customer
   where v_search is null
      or p.name ilike '%' || v_search || '%'
      or p.phone ilike '%' || v_search || '%'
      or coalesce(l.t_code, '') ilike '%' || v_search || '%'
      or coalesce(l.body, '') ilike '%' || v_search || '%'
      or a.t_key ilike '%' || v_search || '%'
   order by a.at desc
   limit 200;
end;
$$;

comment on function public.merchant_customer_inbox(text) is
  'One row per customer for the shop''s inbox: the general conversation and the order chats in one list, the newest message as the preview, and the unread count across both.';

revoke all privileges on function public.merchant_customer_inbox(text)
  from public, anon, authenticated, service_role;
grant execute on function public.merchant_customer_inbox(text) to authenticated;

-- ── one customer's whole conversation ──────────────────────────────────────

create or replace function public.merchant_customer_timeline(
  p_key text,
  p_limit integer default 300
)
returns table (
  message_id uuid,
  source text,
  sender_role text,
  kind text,
  body text,
  media_path text,
  duration_ms integer,
  product_id text,
  order_id uuid,
  order_code text,
  created_at timestamptz
)
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  v_role text;
  v_key text := btrim(coalesce(p_key, ''));
  v_customer uuid;
  v_phone text;
begin
  select p.role into v_role from public.profiles p where p.id = auth.uid();
  if v_role is null or v_role not in ('merchant', 'staff', 'admin') then
    raise exception 'the conversation is for the shop';
  end if;
  if v_key = '' then
    return;
  end if;

  -- 'c:<profile id>' is a customer we know; 'p:<phone>' is one we only know by
  -- number, which happens when a complaint carried nothing else.
  if v_key like 'c:%' then
    v_customer := nullif(substr(v_key, 3), '')::uuid;
    select nullif(btrim(pr.phone), '') into v_phone
      from public.profiles pr where pr.id = v_customer;
  elsif v_key like 'p:%' then
    v_phone := btrim(substr(v_key, 3));
    select pr.id into v_customer from public.profiles pr
     where btrim(pr.phone) = v_phone limit 1;
  end if;

  if v_customer is null and v_phone is null then
    return;
  end if;

  return query
  with all_rows as (
    -- What was written on an order, with the order it belongs to.
    select om.id            as message_id,
           'order'::text    as source,
           om.sender_role   as sender_role,
           'text'::text     as kind,
           coalesce(om.body, '') as body,
           null::text       as media_path,
           null::integer    as duration_ms,
           null::text       as product_id,
           o.id             as order_id,
           coalesce(o.code, '') as order_code,
           om.created_at    as created_at
      from public.order_messages om
      join public.orders o on o.id = om.order_id
     -- An order belongs to a customer by id, and the live orders table has no
     -- phone column of its own: the number lives on the profile and on the
     -- complaint. A customer we only know by phone therefore has complaints
     -- but no order chat, which is the truth of that record.
     where v_customer is not null and o.user_id = v_customer
    union all
    -- Complaints, which have no thread of their own.
    select c.id,
           'complaint'::text,
           'complaint'::text,
           'text'::text,
           concat_ws(' — ', nullif(btrim(c.reason), ''), nullif(btrim(c.note), '')),
           null::text,
           null::integer,
           null::text,
           o.id,
           coalesce(o.code, c.order_code, ''),
           c.created_at
      from public.complaints c
      left join public.orders o
        on nullif(btrim(c.order_code), '') is not null
       and o.code = btrim(c.order_code)
     where (v_customer is not null and o.user_id = v_customer)
        or (v_phone is not null and btrim(c.phone) = v_phone)
    union all
    -- The general conversation.
    select m.id,
           'ask'::text,
           m.sender_role,
           m.kind,
           m.body,
           m.media_path,
           m.duration_ms,
           m.product_id,
           null::uuid,
           null::text,
           m.created_at
      from public.customer_thread_messages m
     where v_customer is not null
       and m.customer_id = v_customer
  )
  select a.message_id, a.source, a.sender_role, a.kind, a.body, a.media_path,
         a.duration_ms, a.product_id, a.order_id, a.order_code, a.created_at
    from all_rows a
   order by a.created_at asc
   limit greatest(1, least(coalesce(p_limit, 300), 500));
end;
$$;

comment on function public.merchant_customer_timeline(text, integer) is
  'One customer''s whole conversation in time order: the general chat, the order chats and the complaints, each order message carrying its order number.';

revoke all privileges on function public.merchant_customer_timeline(text, integer)
  from public, anon, authenticated, service_role;
grant execute on function public.merchant_customer_timeline(text, integer) to authenticated;
