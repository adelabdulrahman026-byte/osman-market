-- 20270340_one_chat_both_sides.sql
--
-- One conversation on each side, holding everything the customer and the shop
-- ever said to each other.
--
-- Customer: `my_messages_timeline` — his «اسأل عثمان» thread, every order chat
-- he has, and his complaints, in one list in time order. The card that offers a
-- substitute travels with its payload and its line id, so the customer's own
-- screen can draw it and answer it instead of showing a sentence about it.
--
-- Shop: `merchant_customer_timeline` now carries the same three things with the
-- message's real kind, its payload and its line id. Until now every order
-- message came back as kind 'text', which is why the substitution card — the
-- one thing the shop was looking at in the order chat — arrived in the merged
-- conversation as a plain sentence with no alternatives, no prices and no
-- answer. `merchant_customer_inbox` carries the real kind too, so a row can say
-- what the newest thing was.
--
-- Nothing here writes, and every function refuses a caller it is not for.

-- ── the customer's one conversation ────────────────────────────────────────

create or replace function public.my_messages_timeline(p_limit integer default 300)
returns table (
  source text,
  message_id uuid,
  order_id uuid,
  order_code text,
  sender_role text,
  kind text,
  body text,
  media_path text,
  duration_ms integer,
  product_id text,
  payload jsonb,
  line_id uuid,
  created_at timestamptz
)
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  v_me uuid := auth.uid();
  v_phone text;
begin
  if v_me is null then
    return;
  end if;

  -- A complaint has no user id: it is filed with the number the customer typed,
  -- so ownership is the profile's phone, which is the same rule the two select
  -- policies on complaints use.
  select nullif(btrim(p.phone), '') into v_phone
    from public.profiles p where p.id = v_me;

  return query
  with ask as (
    select 'ask'::text        as source,
           m.id               as message_id,
           null::uuid         as order_id,
           null::text         as order_code,
           m.sender_role      as sender_role,
           m.kind             as kind,
           m.body             as body,
           m.media_path       as media_path,
           m.duration_ms      as duration_ms,
           m.product_id       as product_id,
           null::jsonb        as payload,
           null::uuid         as line_id,
           m.created_at       as created_at
      from public.customer_thread_messages m
      left join public.customer_threads t on t.id = m.thread_id
     -- The same line the shop's side draws: what was written after the thread
     -- was closed is history the customer can no longer see.
     where m.customer_id = v_me
       and m.created_at > coalesce(t.visible_from, '-infinity'::timestamptz)
  ),
  ord as (
    select 'order'::text      as source,
           om.id              as message_id,
           o.id               as order_id,
           coalesce(o.code, '') as order_code,
           om.sender_role     as sender_role,
           om.kind            as kind,
           coalesce(om.body, '') as body,
           null::text         as media_path,
           null::integer      as duration_ms,
           null::text         as product_id,
           om.payload         as payload,
           om.line_id         as line_id,
           om.created_at      as created_at
      from public.order_messages om
      join public.orders o on o.id = om.order_id
     where o.user_id = v_me
       -- A split check is the app talking to the shop about how the delivery
       -- was priced. The customer cannot act on it and never saw it.
       and om.kind is distinct from 'split_check'
  ),
  cmp as (
    select 'complaint'::text  as source,
           c.id               as message_id,
           o.id               as order_id,
           coalesce(o.code, c.order_code, '') as order_code,
           'complaint'::text  as sender_role,
           'text'::text       as kind,
           concat_ws(' — ', nullif(btrim(c.reason), ''), nullif(btrim(c.note), '')) as body,
           null::text         as media_path,
           null::integer      as duration_ms,
           null::text         as product_id,
           null::jsonb        as payload,
           null::uuid         as line_id,
           c.created_at       as created_at
      from public.complaints c
      left join public.orders o
        on nullif(btrim(c.order_code), '') is not null
       and o.code = btrim(c.order_code)
     where (v_phone is not null and btrim(c.phone) = v_phone)
        or o.user_id = v_me
  )
  select x.source, x.message_id, x.order_id, x.order_code, x.sender_role,
         x.kind, x.body, x.media_path, x.duration_ms, x.product_id,
         x.payload, x.line_id, x.created_at
    from (select * from ask union all select * from ord union all select * from cmp) x
   order by x.created_at asc
   limit greatest(1, least(coalesce(p_limit, 300), 500));
end;
$$;

comment on function public.my_messages_timeline(integer) is
  'The customer''s one conversation: his «اسأل عثمان» thread, every order chat, and his complaints in time order, with the card payloads so a substitute can be answered from it.';

revoke all privileges on function public.my_messages_timeline(integer)
  from public, anon, authenticated, service_role;
grant execute on function public.my_messages_timeline(integer) to authenticated;

-- ── the shop's side of the same conversation ───────────────────────────────
--
-- The return type grows two columns, and a returns-table change is not a
-- create-or-replace: drop first, then create with the same name and argument
-- list, then grant again. Nothing else calls it.

drop function if exists public.merchant_customer_timeline(text, integer);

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
  payload jsonb,
  line_id uuid,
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
    -- What was written on an order, with the order it belongs to. The kind is
    -- the row's own: a substitution card has to arrive as a card, and the
    -- payload is what it draws from.
    select om.id            as message_id,
           'order'::text    as source,
           om.sender_role   as sender_role,
           om.kind          as kind,
           coalesce(om.body, '') as body,
           null::text       as media_path,
           null::integer    as duration_ms,
           null::text       as product_id,
           o.id             as order_id,
           coalesce(o.code, '') as order_code,
           om.payload       as payload,
           om.line_id       as line_id,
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
           null::jsonb,
           null::uuid,
           c.created_at
      from public.complaints c
      left join public.orders o
        on nullif(btrim(c.order_code), '') is not null
       and o.code = btrim(c.order_code)
     where (v_customer is not null and o.user_id = v_customer)
        or (v_phone is not null and btrim(c.phone) = v_phone)
    union all
    -- The general conversation, with its voice notes, photos and products.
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
           null::jsonb,
           null::uuid,
           m.created_at
      from public.customer_thread_messages m
     where v_customer is not null
       and m.customer_id = v_customer
  )
  select a.message_id, a.source, a.sender_role, a.kind, a.body, a.media_path,
         a.duration_ms, a.product_id, a.order_id, a.order_code, a.payload,
         a.line_id, a.created_at
    from all_rows a
   order by a.created_at asc
   limit greatest(1, least(coalesce(p_limit, 300), 500));
end;
$$;

comment on function public.merchant_customer_timeline(text, integer) is
  'One customer''s whole conversation in time order: the general chat with its media, the order chats with their real kind and card payload, and the complaints.';

revoke all privileges on function public.merchant_customer_timeline(text, integer)
  from public, anon, authenticated, service_role;
grant execute on function public.merchant_customer_timeline(text, integer) to authenticated;

-- ── the list, saying what the newest thing was ─────────────────────────────
--
-- Same function as 20270330, with one change: an order message's kind is the
-- row's own instead of the literal 'text', so a row whose newest message is a
-- substitution card can say so. The return columns do not change.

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
           om.kind                        as kind,
           om.sender_role                 as role,
           'order'::text                  as source
      from public.order_messages om
      join public.orders o on o.id = om.order_id
     where o.user_id is not null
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
           'complaint'::text               as source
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
   where a.t_key is not null
     and (v_search is null
      or p.name ilike '%' || v_search || '%'
      or p.phone ilike '%' || v_search || '%'
      or coalesce(l.t_code, '') ilike '%' || v_search || '%'
      or coalesce(l.body, '') ilike '%' || v_search || '%'
      or a.t_key ilike '%' || v_search || '%')
   order by a.at desc
   limit 200;
end;
$$;

comment on function public.merchant_customer_inbox(text) is
  'One row per customer for the shop''s inbox: the general conversation, the order chats with their real kind, and the complaints in one list, the newest message as the preview, and the unread count across all of them.';

revoke all privileges on function public.merchant_customer_inbox(text)
  from public, anon, authenticated, service_role;
grant execute on function public.merchant_customer_inbox(text) to authenticated;
