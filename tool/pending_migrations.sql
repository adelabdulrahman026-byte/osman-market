-- 20270345_merchant_stats_cairo_days.sql

-- 20270345_merchant_stats_cairo_days.sql
--
-- SUPERSEDES 20270342, 20270343 and 20270344. Apply this one file; the other
-- three can be skipped. It creates both functions in their final form, so
-- running the earlier three first and this one after also ends correct.
--
-- The bug this fixes: the live session runs in UTC while the shop lives in
-- Alexandria. "Today" was therefore the UTC day, so between midnight and 2 AM
-- Cairo the screen showed yesterday's orders — four orders where the shop's own
-- day had none — and the shop's day rolled over at 2 AM instead of midnight.
--
-- Every day boundary here is now written as a Cairo wall-clock time turned into
-- an instant explicitly (`at time zone 'Africa/Cairo'`), never as a
-- session-relative today:
--
-- the quick periods (النهارده، يومين، ٣ أيام، أسبوع، شهر، سنة)
-- the picked range, both ends as whole Cairo days
-- the seven-day series under the hero number
-- which Cairo day an order belongs to
-- the customers sheet, which must cover the same days as the screen
--
-- The payload now also says which days it covered: first_day, last_day and the
-- timezone, so the screen never has to guess.
--
-- Reversible: drop both functions; nothing else in the schema changes.

-- 20270344_merchant_stats_date_range.sql
--
-- The owner wants to choose the period himself: «أنا اللي أختار المدة».
--
-- merchant_stats takes an optional from/to on top of the quick periods. Both
-- ends are whole days — from 3 December to 9 December includes the 9th — and a
-- range that is set wins over p_days, so the screen, the week chart and the
-- Excel sheet all read the same window.
--
-- The old one-argument function is dropped rather than overloaded: two
-- functions of the same name with defaults are ambiguous at the call site, and
-- the app always sends what it means.
--
-- The customers sheet takes the same range, so the two exports never disagree
-- about which days they cover.
--
-- Reversible: re-run 20270343_merchant_stats_visual.sql and 20270342_merchant_stats.sql.

drop function if exists public.merchant_stats(integer);
drop function if exists public.merchant_customers_export(integer);

create or replace function public.merchant_stats(
  p_days integer default 1,
  p_from date default null,
  p_to date default null
)
returns jsonb
language plpgsql
stable
security definer
set search_path = public
as $$
declare
 -- The shop's day is Alexandria's day. The database session may be in UTC (it
 -- is), so every boundary here is written as a Cairo wall-clock time turned
 -- into an instant explicitly, never as a session-relative "today".
  c_tz constant text := 'Africa/Cairo';
  v_role text;
  v_days integer;
  v_first_day date;
  v_last_day date;
  v_from timestamptz;
  v_to timestamptz;
begin
  select p.role into v_role from public.profiles p where p.id = auth.uid();
  if v_role is null or v_role not in ('merchant', 'staff', 'admin') then
    raise exception 'the shop stats are for the shop';
  end if;

 -- A range the owner picked wins over the chips, and both ends are whole
 -- Cairo days: "from 3 December to 9 December" means all of the 9th, up to
 -- midnight in Alexandria at the end of it.
  if p_from is not null and p_to is not null and p_to >= p_from then
    v_first_day := p_from;
    v_last_day := p_to;
  else
    v_days := greatest(1, least(coalesce(p_days, 1), 3650));
    v_last_day := (now() at time zone c_tz)::date;
    v_first_day := v_last_day - (v_days - 1);
  end if;

  v_days := greatest(1, (v_last_day - v_first_day) + 1);
 -- Midnight at the start of the first Cairo day, and midnight at the end of
 -- the last one, as instants. Written this way they are correct whatever the
 -- session's TimeZone is, including the hour when UTC and Cairo disagree
 -- about the date.
  v_from := (v_first_day::timestamp at time zone c_tz);
  v_to := ((v_last_day + 1)::timestamp at time zone c_tz);

  return (
    with o as (
      select * from public.orders
       where created_at >= v_from
         and created_at < v_to
         and upper(btrim(coalesce(zone_name, ''))) not in ('QA', 'TEST')
         and upper(coalesce(code, '')) not like '%QA%'
    ),
    d as (select * from o where status = 'delivered'),
    sold as (
      select ol.product_id,
             coalesce(nullif(btrim(max(p.name)), ''), max(ol.product_name)) as name,
             coalesce(max(p.image_url), '') as image_url,
             sum(ol.quantity)::numeric as qty
        from public.order_lines ol
        join d on d.id = ol.order_id
        left join public.products p on p.id = ol.product_id
       group by ol.product_id
      having sum(ol.quantity) > 0
    ),
    r as (
      select s.*,
             row_number() over (order by s.qty desc, s.name) as rn,
             count(*) over () as sold_count
        from sold s
    ),
    methods as (values ('cash'), ('card'), ('fawry'), ('wallet')),
    pay as (
      select m.column1 as method,
             count(d.id)::integer as orders,
             coalesce(sum(d.total), 0)::numeric as total
        from methods m
        left join d on d.payment_method = m.column1
       group by m.column1
    ),
 -- The last seven days whatever the period is: the hero chart is about the
 -- rhythm of the week, so a 30-day view still shows seven bars.
    days as (
      select generate_series(
               v_last_day - 6,
               v_last_day,
               interval '1 day')::date as day
    ),
    daily as (
      select d.day,
             coalesce(count(o.id), 0)::integer as delivered,
             coalesce(sum(o.total), 0)::numeric as revenue
        from days d
        left join public.orders o
 -- An order belongs to the Cairo day it was placed on.
          on (o.created_at at time zone c_tz)::date = d.day
         and o.status = 'delivered'
         and upper(btrim(coalesce(o.zone_name, ''))) not in ('QA', 'TEST')
         and upper(coalesce(o.code, '')) not like '%QA%'
       group by d.day
    ),
    zone_orders as (
      select btrim(o.zone_name) as name,
             count(*)::integer as orders,
             coalesce(sum(o.total), 0)::numeric as total
        from o
       where nullif(btrim(o.zone_name), '') is not null
       group by btrim(o.zone_name)
    )
    select jsonb_build_object(
      'days', v_days,
      'from', v_from,
      'to', v_to,
      'first_day', v_first_day,
      'last_day', v_last_day,
      'timezone', c_tz,
      'orders', jsonb_build_object(
        'total', (select count(*) from o),
        'delivered', (select count(*) from d),
        'cancelled', (select count(*) from o where status = 'cancelled'),
        'awaiting', (select count(*) from o where status = 'awaitingMerchant'),
        'active', (select count(*) from o where status not in ('delivered', 'cancelled'))
      ),
      'money', jsonb_build_object(
        'revenue', (select coalesce(sum(total), 0) from d),
        'average', (select case when count(*) = 0 then 0
                                else round(coalesce(sum(total), 0) / count(*), 2) end
                      from d),
 -- Delivered is what the shop earned; the two other sums are shown next
 -- to it so the difference is visible instead of guessed.
        'delivery_fees', (select coalesce(sum(delivery_fee), 0) from d),
        'discounts', (select coalesce(sum(discount), 0) from d)
      ),
      'products', jsonb_build_object(
        'sold_products', (select count(*) from sold),
        'never_sold', (select greatest((select count(*) from public.products)
                                       - (select count(*) from sold), 0)),
        'top', coalesce((
          select jsonb_agg(jsonb_build_object('id', x.product_id, 'name', x.name, 'qty', x.qty, 'image_url', x.image_url)
                           order by x.rn)
            from (select * from r where rn <= 10) x), '[]'::jsonb),
        'mid', coalesce((
          select jsonb_agg(jsonb_build_object('id', x.product_id, 'name', x.name, 'qty', x.qty, 'image_url', x.image_url)
                           order by x.rn)
            from (select * from r
                   where rn > 10 and rn <= greatest(sold_count - 10, 10)
                   order by rn limit 10) x), '[]'::jsonb),
        'mid_count', (select count(*) from r
                       where rn > 10 and rn <= greatest(sold_count - 10, 10)),
        'low', coalesce((
          select jsonb_agg(jsonb_build_object('id', x.product_id, 'name', x.name, 'qty', x.qty, 'image_url', x.image_url)
                           order by x.qty, x.name)
            from (select * from r
                   where rn > 10 and rn > sold_count - 10
                   order by qty, name limit 10) x), '[]'::jsonb)
      ),
      'daily', coalesce((
        select jsonb_agg(jsonb_build_object(
                 'day', daily.day,
                 'delivered', daily.delivered,
                 'revenue', daily.revenue) order by daily.day)
          from daily), '[]'::jsonb),
      'payments', coalesce((
        select jsonb_agg(jsonb_build_object('method', p.method, 'orders', p.orders, 'total', p.total)
                         order by p.orders desc, p.method)
          from pay p), '[]'::jsonb),
      'payments_total', jsonb_build_object(
        'orders', (select coalesce(sum(orders), 0) from pay),
        'total', (select coalesce(sum(total), 0) from pay)
      ),
 -- Votes come from the zones table and are shown for every zone that has
 -- any, open or closed: the screen used to drop the open ones, which is
 -- exactly the zones the owner could not find.
      'zones', jsonb_build_object(
        'voted', coalesce((
          select jsonb_agg(jsonb_build_object(
                   'name', z.name,
                   'votes', z.votes,
                   'active', z.active,
                   'orders', coalesce(zo.orders, 0),
                   'total', coalesce(zo.total, 0))
                 order by z.votes desc, z.name)
            from (select name, coalesce(votes, 0) as votes, active
                    from public.zones
                   where coalesce(votes, 0) > 0
                   order by votes desc, name
                   limit 30) z
            left join zone_orders zo on zo.name = z.name), '[]'::jsonb),
        'by_orders', coalesce((
          select jsonb_agg(jsonb_build_object('name', z.name, 'orders', z.orders, 'total', z.total)
                           order by z.orders desc, z.name)
            from (select * from zone_orders order by orders desc, name limit 5) z), '[]'::jsonb),
        'least_orders', coalesce((
          select jsonb_agg(jsonb_build_object('name', z.name, 'orders', z.orders, 'total', z.total)
                           order by z.orders, z.name)
            from (select * from zone_orders order by orders asc, name limit 5) z), '[]'::jsonb)
      )
    )
  );
end;
$$;

comment on function public.merchant_stats(integer, date, date) is
  'Every number on the shop''s stats screen for the last p_days days, from the live tables: orders, money, products by sold quantity, payments by method with totals, and zones by votes and by orders.';

revoke all privileges on function public.merchant_stats(integer, date, date)
  from public, anon, authenticated, service_role;
grant execute on function public.merchant_stats(integer, date, date) to authenticated;

create or replace function public.merchant_customers_export(
  p_days integer default 3650,
  p_from date default null,
  p_to date default null
)
returns table (
  customer_name text,
  phone text,
  zone text,
  orders integer,
  delivered integer,
  total_spent numeric,
  last_order_at timestamptz
)
language plpgsql
stable
security definer
set search_path = public
as $$
declare
 -- The shop's day is Alexandria's day. The database session may be in UTC (it
 -- is), so every boundary here is written as a Cairo wall-clock time turned
 -- into an instant explicitly, never as a session-relative "today".
  c_tz constant text := 'Africa/Cairo';
  v_role text;
  v_days integer;
  v_first_day date;
  v_last_day date;
  v_from timestamptz;
  v_to timestamptz;
begin
  select p.role into v_role from public.profiles p where p.id = auth.uid();
  if v_role is null or v_role not in ('merchant', 'staff', 'admin') then
    raise exception 'the customers list is for the shop';
  end if;

 -- Same rule as merchant_stats, down to the day boundary: a picked range
 -- wins, and both ends are whole Cairo days, so the sheet covers exactly what
 -- the screen covered.
  if p_from is not null and p_to is not null and p_to >= p_from then
    v_first_day := p_from;
    v_last_day := p_to;
  else
    v_days := greatest(1, least(coalesce(p_days, 3650), 3650));
    v_last_day := (now() at time zone c_tz)::date;
    v_first_day := v_last_day - (v_days - 1);
  end if;

  v_from := (v_first_day::timestamp at time zone c_tz);
  v_to := ((v_last_day + 1)::timestamp at time zone c_tz);

  return query
  with o as (
    select * from public.orders
     where created_at >= v_from
       and created_at < v_to
       and upper(btrim(coalesce(zone_name, ''))) not in ('QA', 'TEST')
       and upper(coalesce(code, '')) not like '%QA%'
       and user_id is not null
  )
  select coalesce(nullif(btrim(p.name), ''), '') as customer_name,
         coalesce(nullif(btrim(p.phone), ''), '') as phone,
         coalesce((
           select btrim(x.zone_name)
             from o x
            where x.user_id = p.id and nullif(btrim(x.zone_name), '') is not null
            group by btrim(x.zone_name)
            order by count(*) desc, btrim(x.zone_name)
            limit 1), '') as zone,
         count(*)::integer as orders,
         count(*) filter (where o.status = 'delivered')::integer as delivered,
         coalesce(sum(o.total) filter (where o.status = 'delivered'), 0)::numeric as total_spent,
         max(o.created_at) as last_order_at
    from o
    join public.profiles p on p.id = o.user_id
   group by p.id, p.name, p.phone
   order by count(*) desc, max(o.created_at) desc;
end;
$$;

comment on function public.merchant_customers_export(integer, date, date) is
  'One row per customer for the shop''s Excel sheet: name, phone, the area they order to, their orders and delivered count, what they spent, and when they last ordered.';

revoke all privileges on function public.merchant_customers_export(integer, date, date)
  from public, anon, authenticated, service_role;
grant execute on function public.merchant_customers_export(integer, date, date) to authenticated;

-- 20270346_merchant_stats_requested_areas.sql

-- 20270346_merchant_stats_requested_areas.sql
--
-- SUPERSEDES 20270345. Apply this one; 45 can be skipped. It creates
-- merchant_stats in its final form: the same figures, the Cairo day boundaries,
-- the date range, and one addition — the areas customers asked for.
--
-- Why: a customer who asks for a new area is not voting for a zone. There is no
-- zone row, so no vote can be counted and nothing the shop looks at could ever
-- show it. The requests were being written to zone_requests and read by nobody.
-- They now come back with the stats, with how many people asked and when the
-- last one was, so «جربت أصوّت لمنطقة ومش ظاهرة» has somewhere to appear.
--
-- merchant_customers_export is unchanged from 45 and is included so this file
-- is the only one needed.
--
-- Reversible: re-run 20270345_merchant_stats_cairo_days.sql.

-- 20270345_merchant_stats_cairo_days.sql
--
-- SUPERSEDES 20270342, 20270343 and 20270344. Apply this one file; the other
-- three can be skipped. It creates both functions in their final form, so
-- running the earlier three first and this one after also ends correct.
--
-- The bug this fixes: the live session runs in UTC while the shop lives in
-- Alexandria. "Today" was therefore the UTC day, so between midnight and 2 AM
-- Cairo the screen showed yesterday's orders — four orders where the shop's own
-- day had none — and the shop's day rolled over at 2 AM instead of midnight.
--
-- Every day boundary here is now written as a Cairo wall-clock time turned into
-- an instant explicitly (`at time zone 'Africa/Cairo'`), never as a
-- session-relative today:
--
-- the quick periods (النهارده، يومين، ٣ أيام، أسبوع، شهر، سنة)
-- the picked range, both ends as whole Cairo days
-- the seven-day series under the hero number
-- which Cairo day an order belongs to
-- the customers sheet, which must cover the same days as the screen
--
-- The payload now also says which days it covered: first_day, last_day and the
-- timezone, so the screen never has to guess.
--
-- Reversible: drop both functions; nothing else in the schema changes.

-- 20270344_merchant_stats_date_range.sql
--
-- The owner wants to choose the period himself: «أنا اللي أختار المدة».
--
-- merchant_stats takes an optional from/to on top of the quick periods. Both
-- ends are whole days — from 3 December to 9 December includes the 9th — and a
-- range that is set wins over p_days, so the screen, the week chart and the
-- Excel sheet all read the same window.
--
-- The old one-argument function is dropped rather than overloaded: two
-- functions of the same name with defaults are ambiguous at the call site, and
-- the app always sends what it means.
--
-- The customers sheet takes the same range, so the two exports never disagree
-- about which days they cover.
--
-- Reversible: re-run 20270343_merchant_stats_visual.sql and 20270342_merchant_stats.sql.

drop function if exists public.merchant_stats(integer);
drop function if exists public.merchant_customers_export(integer);

create or replace function public.merchant_stats(
  p_days integer default 1,
  p_from date default null,
  p_to date default null
)
returns jsonb
language plpgsql
stable
security definer
set search_path = public
as $$
declare
 -- The shop's day is Alexandria's day. The database session may be in UTC (it
 -- is), so every boundary here is written as a Cairo wall-clock time turned
 -- into an instant explicitly, never as a session-relative "today".
  c_tz constant text := 'Africa/Cairo';
  v_role text;
  v_days integer;
  v_first_day date;
  v_last_day date;
  v_from timestamptz;
  v_to timestamptz;
begin
  select p.role into v_role from public.profiles p where p.id = auth.uid();
  if v_role is null or v_role not in ('merchant', 'staff', 'admin') then
    raise exception 'the shop stats are for the shop';
  end if;

 -- A range the owner picked wins over the chips, and both ends are whole
 -- Cairo days: "from 3 December to 9 December" means all of the 9th, up to
 -- midnight in Alexandria at the end of it.
  if p_from is not null and p_to is not null and p_to >= p_from then
    v_first_day := p_from;
    v_last_day := p_to;
  else
    v_days := greatest(1, least(coalesce(p_days, 1), 3650));
    v_last_day := (now() at time zone c_tz)::date;
    v_first_day := v_last_day - (v_days - 1);
  end if;

  v_days := greatest(1, (v_last_day - v_first_day) + 1);
 -- Midnight at the start of the first Cairo day, and midnight at the end of
 -- the last one, as instants. Written this way they are correct whatever the
 -- session's TimeZone is, including the hour when UTC and Cairo disagree
 -- about the date.
  v_from := (v_first_day::timestamp at time zone c_tz);
  v_to := ((v_last_day + 1)::timestamp at time zone c_tz);

  return (
    with o as (
      select * from public.orders
       where created_at >= v_from
         and created_at < v_to
         and upper(btrim(coalesce(zone_name, ''))) not in ('QA', 'TEST')
         and upper(coalesce(code, '')) not like '%QA%'
    ),
    d as (select * from o where status = 'delivered'),
    sold as (
      select ol.product_id,
             coalesce(nullif(btrim(max(p.name)), ''), max(ol.product_name)) as name,
             coalesce(max(p.image_url), '') as image_url,
             sum(ol.quantity)::numeric as qty
        from public.order_lines ol
        join d on d.id = ol.order_id
        left join public.products p on p.id = ol.product_id
       group by ol.product_id
      having sum(ol.quantity) > 0
    ),
    r as (
      select s.*,
             row_number() over (order by s.qty desc, s.name) as rn,
             count(*) over () as sold_count
        from sold s
    ),
    methods as (values ('cash'), ('card'), ('fawry'), ('wallet')),
    pay as (
      select m.column1 as method,
             count(d.id)::integer as orders,
             coalesce(sum(d.total), 0)::numeric as total
        from methods m
        left join d on d.payment_method = m.column1
       group by m.column1
    ),
 -- The last seven days whatever the period is: the hero chart is about the
 -- rhythm of the week, so a 30-day view still shows seven bars.
    days as (
      select generate_series(
               v_last_day - 6,
               v_last_day,
               interval '1 day')::date as day
    ),
    daily as (
      select d.day,
             coalesce(count(o.id), 0)::integer as delivered,
             coalesce(sum(o.total), 0)::numeric as revenue
        from days d
        left join public.orders o
 -- An order belongs to the Cairo day it was placed on.
          on (o.created_at at time zone c_tz)::date = d.day
         and o.status = 'delivered'
         and upper(btrim(coalesce(o.zone_name, ''))) not in ('QA', 'TEST')
         and upper(coalesce(o.code, '')) not like '%QA%'
       group by d.day
    ),
    zone_orders as (
      select btrim(o.zone_name) as name,
             count(*)::integer as orders,
             coalesce(sum(o.total), 0)::numeric as total
        from o
       where nullif(btrim(o.zone_name), '') is not null
       group by btrim(o.zone_name)
    )
    select jsonb_build_object(
      'days', v_days,
      'from', v_from,
      'to', v_to,
      'first_day', v_first_day,
      'last_day', v_last_day,
      'timezone', c_tz,
      'orders', jsonb_build_object(
        'total', (select count(*) from o),
        'delivered', (select count(*) from d),
        'cancelled', (select count(*) from o where status = 'cancelled'),
        'awaiting', (select count(*) from o where status = 'awaitingMerchant'),
        'active', (select count(*) from o where status not in ('delivered', 'cancelled'))
      ),
      'money', jsonb_build_object(
        'revenue', (select coalesce(sum(total), 0) from d),
        'average', (select case when count(*) = 0 then 0
                                else round(coalesce(sum(total), 0) / count(*), 2) end
                      from d),
 -- Delivered is what the shop earned; the two other sums are shown next
 -- to it so the difference is visible instead of guessed.
        'delivery_fees', (select coalesce(sum(delivery_fee), 0) from d),
        'discounts', (select coalesce(sum(discount), 0) from d)
      ),
      'products', jsonb_build_object(
        'sold_products', (select count(*) from sold),
        'never_sold', (select greatest((select count(*) from public.products)
                                       - (select count(*) from sold), 0)),
        'top', coalesce((
          select jsonb_agg(jsonb_build_object('id', x.product_id, 'name', x.name, 'qty', x.qty, 'image_url', x.image_url)
                           order by x.rn)
            from (select * from r where rn <= 10) x), '[]'::jsonb),
        'mid', coalesce((
          select jsonb_agg(jsonb_build_object('id', x.product_id, 'name', x.name, 'qty', x.qty, 'image_url', x.image_url)
                           order by x.rn)
            from (select * from r
                   where rn > 10 and rn <= greatest(sold_count - 10, 10)
                   order by rn limit 10) x), '[]'::jsonb),
        'mid_count', (select count(*) from r
                       where rn > 10 and rn <= greatest(sold_count - 10, 10)),
        'low', coalesce((
          select jsonb_agg(jsonb_build_object('id', x.product_id, 'name', x.name, 'qty', x.qty, 'image_url', x.image_url)
                           order by x.qty, x.name)
            from (select * from r
                   where rn > 10 and rn > sold_count - 10
                   order by qty, name limit 10) x), '[]'::jsonb)
      ),
      'daily', coalesce((
        select jsonb_agg(jsonb_build_object(
                 'day', daily.day,
                 'delivered', daily.delivered,
                 'revenue', daily.revenue) order by daily.day)
          from daily), '[]'::jsonb),
      'payments', coalesce((
        select jsonb_agg(jsonb_build_object('method', p.method, 'orders', p.orders, 'total', p.total)
                         order by p.orders desc, p.method)
          from pay p), '[]'::jsonb),
      'payments_total', jsonb_build_object(
        'orders', (select coalesce(sum(orders), 0) from pay),
        'total', (select coalesce(sum(total), 0) from pay)
      ),
 -- Votes come from the zones table and are shown for every zone that has
 -- any, open or closed: the screen used to drop the open ones, which is
 -- exactly the zones the owner could not find.
      'zones', jsonb_build_object(
        'voted', coalesce((
          select jsonb_agg(jsonb_build_object(
                   'name', z.name,
                   'votes', z.votes,
                   'active', z.active,
                   'orders', coalesce(zo.orders, 0),
                   'total', coalesce(zo.total, 0))
                 order by z.votes desc, z.name)
            from (select name, coalesce(votes, 0) as votes, active
                    from public.zones
                   where coalesce(votes, 0) > 0
                   order by votes desc, name
                   limit 30) z
            left join zone_orders zo on zo.name = z.name), '[]'::jsonb),
        'by_orders', coalesce((
          select jsonb_agg(jsonb_build_object('name', z.name, 'orders', z.orders, 'total', z.total)
                           order by z.orders desc, z.name)
            from (select * from zone_orders order by orders desc, name limit 5) z), '[]'::jsonb),
        'least_orders', coalesce((
          select jsonb_agg(jsonb_build_object('name', z.name, 'orders', z.orders, 'total', z.total)
                           order by z.orders, z.name)
            from (select * from zone_orders order by orders asc, name limit 5) z), '[]'::jsonb),
 -- Areas customers asked for that the shop does not deliver to yet. They
 -- are not zones, so they can never appear as a voted zone; without this
 -- the shop never sees the request at all.
        'requested', coalesce((
          select jsonb_agg(jsonb_build_object(
                   'name', r.name,
                   'count', r.n,
                   'last_at', r.last_at) order by r.n desc, r.name)
            from (select btrim(name) as name,
                         count(*)::integer as n,
                         max(created_at) as last_at
                    from public.zone_requests
                   where nullif(btrim(name), '') is not null
                   group by btrim(name)
                   order by count(*) desc, btrim(name)
                   limit 20) r), '[]'::jsonb)
      )
    )
  );
end;
$$;

comment on function public.merchant_stats(integer, date, date) is
  'Every number on the shop''s stats screen for the last p_days days, from the live tables: orders, money, products by sold quantity, payments by method with totals, and zones by votes and by orders.';

revoke all privileges on function public.merchant_stats(integer, date, date)
  from public, anon, authenticated, service_role;
grant execute on function public.merchant_stats(integer, date, date) to authenticated;

create or replace function public.merchant_customers_export(
  p_days integer default 3650,
  p_from date default null,
  p_to date default null
)
returns table (
  customer_name text,
  phone text,
  zone text,
  orders integer,
  delivered integer,
  total_spent numeric,
  last_order_at timestamptz
)
language plpgsql
stable
security definer
set search_path = public
as $$
declare
 -- The shop's day is Alexandria's day. The database session may be in UTC (it
 -- is), so every boundary here is written as a Cairo wall-clock time turned
 -- into an instant explicitly, never as a session-relative "today".
  c_tz constant text := 'Africa/Cairo';
  v_role text;
  v_days integer;
  v_first_day date;
  v_last_day date;
  v_from timestamptz;
  v_to timestamptz;
begin
  select p.role into v_role from public.profiles p where p.id = auth.uid();
  if v_role is null or v_role not in ('merchant', 'staff', 'admin') then
    raise exception 'the customers list is for the shop';
  end if;

 -- Same rule as merchant_stats, down to the day boundary: a picked range
 -- wins, and both ends are whole Cairo days, so the sheet covers exactly what
 -- the screen covered.
  if p_from is not null and p_to is not null and p_to >= p_from then
    v_first_day := p_from;
    v_last_day := p_to;
  else
    v_days := greatest(1, least(coalesce(p_days, 3650), 3650));
    v_last_day := (now() at time zone c_tz)::date;
    v_first_day := v_last_day - (v_days - 1);
  end if;

  v_from := (v_first_day::timestamp at time zone c_tz);
  v_to := ((v_last_day + 1)::timestamp at time zone c_tz);

  return query
  with o as (
    select * from public.orders
     where created_at >= v_from
       and created_at < v_to
       and upper(btrim(coalesce(zone_name, ''))) not in ('QA', 'TEST')
       and upper(coalesce(code, '')) not like '%QA%'
       and user_id is not null
  )
  select coalesce(nullif(btrim(p.name), ''), '') as customer_name,
         coalesce(nullif(btrim(p.phone), ''), '') as phone,
         coalesce((
           select btrim(x.zone_name)
             from o x
            where x.user_id = p.id and nullif(btrim(x.zone_name), '') is not null
            group by btrim(x.zone_name)
            order by count(*) desc, btrim(x.zone_name)
            limit 1), '') as zone,
         count(*)::integer as orders,
         count(*) filter (where o.status = 'delivered')::integer as delivered,
         coalesce(sum(o.total) filter (where o.status = 'delivered'), 0)::numeric as total_spent,
         max(o.created_at) as last_order_at
    from o
    join public.profiles p on p.id = o.user_id
   group by p.id, p.name, p.phone
   order by count(*) desc, max(o.created_at) desc;
end;
$$;

comment on function public.merchant_customers_export(integer, date, date) is
  'One row per customer for the shop''s Excel sheet: name, phone, the area they order to, their orders and delivered count, what they spent, and when they last ordered.';

revoke all privileges on function public.merchant_customers_export(integer, date, date)
  from public, anon, authenticated, service_role;
grant execute on function public.merchant_customers_export(integer, date, date) to authenticated;

-- 20270347_merchant_stats_zones_products_watchlist.sql

-- 20270347_merchant_stats_zones_products_watchlist.sql
--
-- SUPERSEDES 20270346 (and 45 and 44 and 43 and 42). Apply this one file only.
--
-- What changed, all of it from what the shop owner found on the screen:
--
-- 1. Zones are the areas the shop worked, every one of them, each with its
-- share of the period's orders. The card used to show votes only, which said
-- nothing about where the work happened.
-- 2. «uncovered»: the areas customers asked for and the shop does not cover —
-- votes on a zone that is not open, and requests for an area with no zone.
-- 3. «watchlist»: the products customers asked to be told about («بلّغني»),
-- with how many people are waiting and the stock right now. That demand had
-- no screen anywhere.
-- 4. last_order_day: the day of the shop's last order, so a screen showing
-- zeros can say which day the shop actually traded.
-- 5. The customers sheet lists every customer account, not only those who
-- ordered inside the window. It was built from orders, so with «النهارده»
-- selected it exported an empty file while the accounts existed.
-- 6. The products list counts every product in every order that was not
-- cancelled, not only the delivered ones. It read delivered alone, so the
-- block showed one product next to «كل الطلبات ٨», which the owner saw as
-- wrong numbers. Money is still delivered-only and says so.
--
-- Everything else is as it was: Cairo day boundaries, the picked range, the
-- payment split, the product groups, and the seven-day series.

-- 20270346_merchant_stats_requested_areas.sql
--
-- SUPERSEDES 20270345. Apply this one; 45 can be skipped. It creates
-- merchant_stats in its final form: the same figures, the Cairo day boundaries,
-- the date range, and one addition — the areas customers asked for.
--
-- Why: a customer who asks for a new area is not voting for a zone. There is no
-- zone row, so no vote can be counted and nothing the shop looks at could ever
-- show it. The requests were being written to zone_requests and read by nobody.
-- They now come back with the stats, with how many people asked and when the
-- last one was, so «جربت أصوّت لمنطقة ومش ظاهرة» has somewhere to appear.
--
-- merchant_customers_export is unchanged from 45 and is included so this file
-- is the only one needed.
--
-- Reversible: re-run 20270345_merchant_stats_cairo_days.sql.

-- 20270345_merchant_stats_cairo_days.sql
--
-- SUPERSEDES 20270342, 20270343 and 20270344. Apply this one file; the other
-- three can be skipped. It creates both functions in their final form, so
-- running the earlier three first and this one after also ends correct.
--
-- The bug this fixes: the live session runs in UTC while the shop lives in
-- Alexandria. "Today" was therefore the UTC day, so between midnight and 2 AM
-- Cairo the screen showed yesterday's orders — four orders where the shop's own
-- day had none — and the shop's day rolled over at 2 AM instead of midnight.
--
-- Every day boundary here is now written as a Cairo wall-clock time turned into
-- an instant explicitly (`at time zone 'Africa/Cairo'`), never as a
-- session-relative today:
--
-- the quick periods (النهارده، يومين، ٣ أيام، أسبوع، شهر، سنة)
-- the picked range, both ends as whole Cairo days
-- the seven-day series under the hero number
-- which Cairo day an order belongs to
-- the customers sheet, which must cover the same days as the screen
--
-- The payload now also says which days it covered: first_day, last_day and the
-- timezone, so the screen never has to guess.
--
-- Reversible: drop both functions; nothing else in the schema changes.

-- 20270344_merchant_stats_date_range.sql
--
-- The owner wants to choose the period himself: «أنا اللي أختار المدة».
--
-- merchant_stats takes an optional from/to on top of the quick periods. Both
-- ends are whole days — from 3 December to 9 December includes the 9th — and a
-- range that is set wins over p_days, so the screen, the week chart and the
-- Excel sheet all read the same window.
--
-- The old one-argument function is dropped rather than overloaded: two
-- functions of the same name with defaults are ambiguous at the call site, and
-- the app always sends what it means.
--
-- The customers sheet takes the same range, so the two exports never disagree
-- about which days they cover.
--
-- Reversible: re-run 20270343_merchant_stats_visual.sql and 20270342_merchant_stats.sql.

drop function if exists public.merchant_stats(integer);
drop function if exists public.merchant_customers_export(integer);

create or replace function public.merchant_stats(
  p_days integer default 1,
  p_from date default null,
  p_to date default null
)
returns jsonb
language plpgsql
stable
security definer
set search_path = public
as $$
declare
 -- The shop's day is Alexandria's day. The database session may be in UTC (it
 -- is), so every boundary here is written as a Cairo wall-clock time turned
 -- into an instant explicitly, never as a session-relative "today".
  c_tz constant text := 'Africa/Cairo';
  v_role text;
  v_days integer;
  v_first_day date;
  v_last_day date;
  v_from timestamptz;
  v_to timestamptz;
begin
  select p.role into v_role from public.profiles p where p.id = auth.uid();
  if v_role is null or v_role not in ('merchant', 'staff', 'admin') then
    raise exception 'the shop stats are for the shop';
  end if;

 -- A range the owner picked wins over the chips, and both ends are whole
 -- Cairo days: "from 3 December to 9 December" means all of the 9th, up to
 -- midnight in Alexandria at the end of it.
  if p_from is not null and p_to is not null and p_to >= p_from then
    v_first_day := p_from;
    v_last_day := p_to;
  else
    v_days := greatest(1, least(coalesce(p_days, 1), 3650));
    v_last_day := (now() at time zone c_tz)::date;
    v_first_day := v_last_day - (v_days - 1);
  end if;

  v_days := greatest(1, (v_last_day - v_first_day) + 1);
 -- Midnight at the start of the first Cairo day, and midnight at the end of
 -- the last one, as instants. Written this way they are correct whatever the
 -- session's TimeZone is, including the hour when UTC and Cairo disagree
 -- about the date.
  v_from := (v_first_day::timestamp at time zone c_tz);
  v_to := ((v_last_day + 1)::timestamp at time zone c_tz);

  return (
    with o as (
      select * from public.orders
       where created_at >= v_from
         and created_at < v_to
         and upper(btrim(coalesce(zone_name, ''))) not in ('QA', 'TEST')
         and upper(coalesce(code, '')) not like '%QA%'
    ),
    d as (select * from o where status = 'delivered'),
 -- What the shop sold in the period is every product in every order that was
 -- not cancelled — not only the delivered ones. Built from delivered alone,
 -- the products block showed one product while «كل الطلبات» said eight, and
 -- the owner read that as broken figures. Money stays delivered-only; the
 -- products list is what customers took.
    sold as (
      select ol.product_id,
             coalesce(nullif(btrim(max(p.name)), ''), max(ol.product_name)) as name,
             coalesce(max(p.image_url), '') as image_url,
             sum(ol.quantity)::numeric as qty
        from public.order_lines ol
        join o on o.id = ol.order_id and o.status <> 'cancelled'
        left join public.products p on p.id = ol.product_id
       group by ol.product_id
      having sum(ol.quantity) > 0
    ),
    r as (
      select s.*,
             row_number() over (order by s.qty desc, s.name) as rn,
             count(*) over () as sold_count
        from sold s
    ),
    methods as (values ('cash'), ('card'), ('fawry'), ('wallet')),
    pay as (
      select m.column1 as method,
             count(d.id)::integer as orders,
             coalesce(sum(d.total), 0)::numeric as total
        from methods m
        left join d on d.payment_method = m.column1
       group by m.column1
    ),
 -- The last seven days whatever the period is: the hero chart is about the
 -- rhythm of the week, so a 30-day view still shows seven bars.
    days as (
      select generate_series(
               v_last_day - 6,
               v_last_day,
               interval '1 day')::date as day
    ),
    daily as (
      select d.day,
             coalesce(count(o.id), 0)::integer as delivered,
             coalesce(sum(o.total), 0)::numeric as revenue
        from days d
        left join public.orders o
 -- An order belongs to the Cairo day it was placed on.
          on (o.created_at at time zone c_tz)::date = d.day
         and o.status = 'delivered'
         and upper(btrim(coalesce(o.zone_name, ''))) not in ('QA', 'TEST')
         and upper(coalesce(o.code, '')) not like '%QA%'
       group by d.day
    ),
    zone_orders as (
      select btrim(o.zone_name) as name,
             count(*)::integer as orders,
             coalesce(sum(o.total), 0)::numeric as total
        from o
       where nullif(btrim(o.zone_name), '') is not null
       group by btrim(o.zone_name)
    )
    select jsonb_build_object(
      'days', v_days,
      'from', v_from,
      'to', v_to,
      'first_day', v_first_day,
      'last_day', v_last_day,
      'timezone', c_tz,
      'orders', jsonb_build_object(
        'total', (select count(*) from o),
        'delivered', (select count(*) from d),
        'cancelled', (select count(*) from o where status = 'cancelled'),
        'awaiting', (select count(*) from o where status = 'awaitingMerchant'),
        'active', (select count(*) from o where status not in ('delivered', 'cancelled'))
      ),
      'money', jsonb_build_object(
        'revenue', (select coalesce(sum(total), 0) from d),
        'average', (select case when count(*) = 0 then 0
                                else round(coalesce(sum(total), 0) / count(*), 2) end
                      from d),
 -- Delivered is what the shop earned; the two other sums are shown next
 -- to it so the difference is visible instead of guessed.
        'delivery_fees', (select coalesce(sum(delivery_fee), 0) from d),
        'discounts', (select coalesce(sum(discount), 0) from d)
      ),
      'products', jsonb_build_object(
        'sold_products', (select count(*) from sold),
        'never_sold', (select greatest((select count(*) from public.products)
                                       - (select count(*) from sold), 0)),
        'top', coalesce((
          select jsonb_agg(jsonb_build_object('id', x.product_id, 'name', x.name, 'qty', x.qty, 'image_url', x.image_url)
                           order by x.rn)
            from (select * from r where rn <= 10) x), '[]'::jsonb),
        'mid', coalesce((
          select jsonb_agg(jsonb_build_object('id', x.product_id, 'name', x.name, 'qty', x.qty, 'image_url', x.image_url)
                           order by x.rn)
            from (select * from r
                   where rn > 10 and rn <= greatest(sold_count - 10, 10)
                   order by rn limit 10) x), '[]'::jsonb),
        'mid_count', (select count(*) from r
                       where rn > 10 and rn <= greatest(sold_count - 10, 10)),
        'low', coalesce((
          select jsonb_agg(jsonb_build_object('id', x.product_id, 'name', x.name, 'qty', x.qty, 'image_url', x.image_url)
                           order by x.qty, x.name)
            from (select * from r
                   where rn > 10 and rn > sold_count - 10
                   order by qty, name limit 10) x), '[]'::jsonb)
      ),
      'daily', coalesce((
        select jsonb_agg(jsonb_build_object(
                 'day', daily.day,
                 'delivered', daily.delivered,
                 'revenue', daily.revenue) order by daily.day)
          from daily), '[]'::jsonb),
      'payments', coalesce((
        select jsonb_agg(jsonb_build_object('method', p.method, 'orders', p.orders, 'total', p.total)
                         order by p.orders desc, p.method)
          from pay p), '[]'::jsonb),
      'payments_total', jsonb_build_object(
        'orders', (select coalesce(sum(orders), 0) from pay),
        'total', (select coalesce(sum(total), 0) from pay)
      ),
 -- The areas the shop actually worked, every one of them, with its share of
 -- the period's orders. The old card listed only votes, which said nothing
 -- about where the work was.
      'zones', jsonb_build_object(
        'by_orders', coalesce((
          select jsonb_agg(jsonb_build_object(
                   'name', z.name,
                   'orders', z.orders,
                   'total', z.total,
                   'share', case when (select coalesce(sum(orders), 0) from zone_orders) = 0
                                 then 0
                                 else round(100.0 * z.orders
                                            / (select sum(orders) from zone_orders), 1) end)
                 order by z.orders desc, z.name)
            from zone_orders z), '[]'::jsonb),
        'orders_total', (select coalesce(sum(orders), 0) from zone_orders),
 -- Areas customers asked for that the shop does not cover: votes on a
 -- zone that is not open, and requests for an area with no zone at all.
        'uncovered', coalesce((
          select jsonb_agg(jsonb_build_object(
                   'name', u.name, 'votes', u.votes, 'requests', u.requests)
                 order by u.votes desc, u.requests desc, u.name)
            from (
 -- A closed zone that still took orders in the period is not
 -- "uncovered": it is in the worked list above, and listing it in
 -- both places reads as a bug.
              select z.name,
                     coalesce(z.votes, 0) as votes,
                     0 as requests
                from public.zones z
               where z.active = false and coalesce(z.votes, 0) > 0
                 and not exists (select 1 from zone_orders zo
                                  where upper(btrim(zo.name)) = upper(btrim(z.name)))
              union all
              select btrim(r.name) as name,
                     0 as votes,
                     count(*)::integer as requests
                from public.zone_requests r
               where nullif(btrim(r.name), '') is not null
               group by btrim(r.name)
            ) u), '[]'::jsonb)
      ),
 -- «بلّغني»: what customers asked to be told about. A watch is a demand the
 -- shop can act on, and it had no screen anywhere.
      'watchlist', coalesce((
        select jsonb_agg(jsonb_build_object(
                 'id', w.product_id,
                 'name', w.name,
                 'image_url', w.image_url,
                 'watchers', w.watchers,
                 'stock', w.stock)
               order by w.watchers desc, w.name)
          from (select sw.product_id,
                       coalesce(nullif(btrim(p.name), ''), sw.product_id) as name,
                       coalesce(p.image_url, '') as image_url,
                       coalesce(p.stock, 0) as stock,
                       count(*)::integer as watchers
                  from public.stock_watch sw
                  left join public.products p on p.id = sw.product_id
                 group by sw.product_id, p.name, p.image_url, p.stock
                 order by count(*) desc, p.name
                 limit 30) w), '[]'::jsonb),
      'last_order_day', (select max((created_at at time zone c_tz)::date)
                           from public.orders)
    )
  );
end;
$$;

comment on function public.merchant_stats(integer, date, date) is
  'Every number on the shop''s stats screen for the last p_days days, from the live tables: orders, money, products by sold quantity, payments by method with totals, and zones by votes and by orders.';

revoke all privileges on function public.merchant_stats(integer, date, date)
  from public, anon, authenticated, service_role;
grant execute on function public.merchant_stats(integer, date, date) to authenticated;

create or replace function public.merchant_customers_export(
  p_days integer default 3650,
  p_from date default null,
  p_to date default null
)
returns table (
  customer_name text,
  phone text,
  zone text,
  orders integer,
  delivered integer,
  total_spent numeric,
  last_order_at timestamptz
)
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  c_tz constant text := 'Africa/Cairo';
  v_role text;
  v_days integer;
  v_first_day date;
  v_last_day date;
  v_from timestamptz;
  v_to timestamptz;
begin
  select p.role into v_role from public.profiles p where p.id = auth.uid();
  if v_role is null or v_role not in ('merchant', 'staff', 'admin') then
    raise exception 'the customers list is for the shop';
  end if;

 -- Every customer the shop has, not only the ones who ordered inside the
 -- window: the sheet used to be built from orders alone, so a shop with no
 -- orders today exported an empty file while its customer accounts existed.
 -- The period now only scopes the money and the counts.
  if p_from is not null and p_to is not null and p_to >= p_from then
    v_first_day := p_from;
    v_last_day := p_to;
  else
    v_days := greatest(1, least(coalesce(p_days, 3650), 3650));
    v_last_day := (now() at time zone c_tz)::date;
    v_first_day := v_last_day - (v_days - 1);
  end if;

  v_from := (v_first_day::timestamp at time zone c_tz);
  v_to := ((v_last_day + 1)::timestamp at time zone c_tz);

  return query
  with o as (
    select * from public.orders
     where created_at >= v_from
       and created_at < v_to
       and upper(btrim(coalesce(zone_name, ''))) not in ('QA', 'TEST')
       and upper(coalesce(code, '')) not like '%QA%'
       and user_id is not null
  ),
  mine as (
 -- A cancelled order is not a purchase: it does not count towards «عدد
 -- الطلبات» nor towards what the customer spent.
    select o.user_id,
           count(*) filter (where o.status <> 'cancelled')::integer as orders,
           count(*) filter (where o.status = 'delivered')::integer as delivered,
           coalesce(sum(o.total) filter (where o.status = 'delivered'), 0)::numeric as spent,
           max(o.created_at) as last_at
      from o group by o.user_id
  ),
  last_zone as (
    select distinct on (o.user_id) o.user_id, btrim(o.zone_name) as zone
      from o
     where nullif(btrim(o.zone_name), '') is not null
     order by o.user_id, o.created_at desc
  )
  select coalesce(nullif(btrim(p.name), ''), '') as customer_name,
         coalesce(nullif(btrim(p.phone), ''), '') as phone,
         coalesce(lz.zone, '') as zone,
         coalesce(m.orders, 0) as orders,
         coalesce(m.delivered, 0) as delivered,
         coalesce(m.spent, 0) as total_spent,
         m.last_at as last_order_at
    from public.profiles p
    left join mine m on m.user_id = p.id
    left join last_zone lz on lz.user_id = p.id
   where p.role = 'customer'
   order by coalesce(m.orders, 0) desc, m.last_at desc nulls last, p.name;
end;
$$;

comment on function public.merchant_customers_export(integer, date, date) is
  'One row per customer for the shop''s Excel sheet: name, phone, the area they order to, their orders and delivered count, what they spent, and when they last ordered.';

revoke all privileges on function public.merchant_customers_export(integer, date, date)
  from public, anon, authenticated, service_role;
grant execute on function public.merchant_customers_export(integer, date, date) to authenticated;

-- 20270348_zone_requests_read_own.sql

-- 20270348_zone_requests_read_own.sql
--
-- The customer app now keeps its vote and request state on the server instead
-- of in local storage. zone_votes already had a read-own policy; zone_requests
-- had none, so a customer could not read back the areas he asked for. Without
-- this the app can record a request and then lose sight of it on the next
-- launch — the same class of bug as the ghost vote, one table over.
--
-- Read own only: a customer sees his own requests, never another customer's.
-- No update or delete policy is added; a request is the shop's to act on.
--
-- Reversible: drop policy "zone_requests_read_own" on public.zone_requests;

drop policy if exists "zone_requests_read_own" on public.zone_requests;

create policy "zone_requests_read_own" on public.zone_requests
  for select
  using (auth.uid() = user_id);

-- 20270349_merchant_broadcast_notifications.sql

-- 20270349_merchant_broadcast_notifications.sql
--
-- The shop sends its own notifications: «عايز يبقى في أبلكيشن تاجر جزء أبعت منه
-- الإشعارات». One message, a choice of who receives it, and a destination the
-- customer lands on when he taps it.
--
-- What this adds:
--
-- 1. notifications gains the destination it opens (home / product / category /
-- offer / chat / link) and who sent it. Until now a notification could only
-- be about an order, so there was nothing to open.
-- 2. merchant_broadcasts: one row per send, with the audience, the zones, the
-- destination, how many people it reached and when — the history screen.
-- 3. merchant_send_notification(): the only way to write one. It checks the
-- caller is the shop, resolves the audience, refuses a link that is not
-- http(s), falls back to «الرئيسية» when the chosen product or category no
-- longer exists, writes one notification per customer, and drops the same
-- words into that customer's thread with the shop so it survives the
-- notification shade.
--
-- Reversible: drop function merchant_send_notification, drop table
-- merchant_broadcasts, drop the four added columns.

-- 1. what a notification opens
alter table public.notifications
  add column if not exists destination_kind text,
  add column if not exists destination_id text,
  add column if not exists sent_by uuid,
  add column if not exists broadcast_id uuid;

comment on column public.notifications.destination_kind is
  'Where tapping it lands: home, product, category, offer, chat or link.';
comment on column public.notifications.destination_id is
  'The product or category id, or the offer id. Null for home, chat and link.';

-- 2. the history
create table if not exists public.merchant_broadcasts (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  body text not null default '',
  audience text not null default 'all' check (audience in ('all', 'zones')),
  zones text[] not null default '{}',
  destination_kind text not null default 'home'
    check (destination_kind in ('home', 'product', 'category', 'offer', 'chat', 'link')),
  destination_id text,
  link_url text,
  reach integer not null default 0,
  sent_by uuid references public.profiles (id) on delete set null,
  created_at timestamptz not null default now()
);

create index if not exists merchant_broadcasts_created_idx
  on public.merchant_broadcasts (created_at desc);

alter table public.merchant_broadcasts enable row level security;

revoke all privileges on table public.merchant_broadcasts
  from public, anon, authenticated, service_role;
grant select on table public.merchant_broadcasts to authenticated;

-- The shop reads the history; nobody writes it by hand, only through the
-- function below.
drop policy if exists "merchant_broadcasts_read_shop" on public.merchant_broadcasts;
create policy "merchant_broadcasts_read_shop" on public.merchant_broadcasts
  for select
  using (
    exists (
      select 1 from public.profiles p
       where p.id = auth.uid()
         and p.role in ('merchant', 'staff', 'admin')
    )
  );

-- 3. sending
drop function if exists
  public.merchant_send_notification(text, text, text, text[], text, text, text);

create or replace function public.merchant_send_notification(
  p_title text,
  p_body text,
  p_audience text default 'all',
  p_zones text[] default '{}',
  p_destination_kind text default 'home',
  p_destination_id text default null,
  p_link text default null
)
returns jsonb
language plpgsql
security definer
set search_path = public, extensions, net, vault
as $$
declare
  v_role text;
  v_me uuid := auth.uid();
  v_title text := btrim(coalesce(p_title, ''));
  v_body text := btrim(coalesce(p_body, ''));
  v_audience text := lower(btrim(coalesce(p_audience, 'all')));
  v_kind text := lower(btrim(coalesce(p_destination_kind, 'home')));
  v_id text := nullif(btrim(coalesce(p_destination_id, '')), '');
  v_link text := nullif(btrim(coalesce(p_link, '')), '');
  v_reach integer := 0;
  v_targets uuid[] := '{}';
  v_broadcast uuid;
  v_push_key text;
  v_row record;
begin
  select p.role into v_role from public.profiles p where p.id = v_me;
  if v_role is null or v_role not in ('merchant', 'staff', 'admin') then
    return jsonb_build_object('ok', false, 'error', 'not_the_shop');
  end if;

  if length(v_title) < 3 then
    return jsonb_build_object('ok', false, 'error', 'title_too_short');
  end if;
  if length(v_body) < 3 then
    return jsonb_build_object('ok', false, 'error', 'body_too_short');
  end if;

  if v_audience not in ('all', 'zones') then
    v_audience := 'all';
  end if;
  if v_audience = 'zones' then
 -- Empty or blank zone names would send to nobody, which reads as a broken
 -- send. Treat it as "everyone" only when nothing usable was picked.
    p_zones := coalesce((
      select array_agg(btrim(z)) from unnest(coalesce(p_zones, '{}')) z
       where nullif(btrim(z), '') is not null
    ), '{}');
    if array_length(p_zones, 1) is null then
      return jsonb_build_object('ok', false, 'error', 'no_zones');
    end if;
  end if;

 -- The destination has to be something that opens. A product or category the
 -- shop deleted between picking it and pressing send falls back to the home
 -- screen instead of a notification that opens nothing.
  if v_kind not in ('home', 'product', 'category', 'offer', 'chat', 'link') then
    v_kind := 'home';
  end if;
  if v_kind = 'product' then
    if v_id is null or not exists (select 1 from public.products p where p.id = v_id) then
      v_kind := 'home';
      v_id := null;
    end if;
  elsif v_kind = 'category' then
    if v_id is null or not exists (select 1 from public.categories c where c.id = v_id) then
      v_kind := 'home';
      v_id := null;
    end if;
  elsif v_kind = 'offer' then
    if v_id is null or not exists (select 1 from public.offers o where o.id::text = v_id) then
      v_kind := 'home';
      v_id := null;
    end if;
  elsif v_kind = 'link' then
 -- Only a real http(s) address with a host. Anything else is refused with a
 -- reason, never sent as a notification that opens nothing.
    if v_link is null
       or v_link !~* '^https?://[^\s/$.?#].[^\s]*$'
       or split_part(split_part(v_link, '://', 2), '/', 1) = '' then
      return jsonb_build_object('ok', false, 'error', 'bad_link');
    end if;
  else
    v_id := null;
  end if;
  if v_kind <> 'link' then
    v_link := null;
  end if;

  insert into public.merchant_broadcasts
    (title, body, audience, zones, destination_kind, destination_id, link_url, sent_by)
  values
    (v_title, v_body, v_audience,
     case when v_audience = 'zones' then p_zones else '{}'::text[] end,
     v_kind, v_id, v_link, v_me)
  returning id into v_broadcast;

 -- Who receives it. «All» is every customer account; a zone set is the
 -- customers whose last order was in one of those zones, because a profile
 -- carries no zone of its own and the order is where the zone is real.
 --
 -- An array, not a temporary table: the pooler this runs behind hands each
 -- statement its own session, and a temp table would not survive the trip.
  if v_audience = 'all' then
    select array_agg(p.id) into v_targets
      from public.profiles p where p.role = 'customer';
  else
    select array_agg(x.user_id) into v_targets
      from (
        select distinct on (o.user_id) o.user_id
          from public.orders o
         where o.user_id is not null
           and btrim(coalesce(o.zone_name, '')) = any (p_zones)
         order by o.user_id, o.created_at desc
      ) x;
  end if;
  v_targets := coalesce(v_targets, '{}'::uuid[]);
  v_reach := coalesce(array_length(v_targets, 1), 0);

  if v_reach > 0 then
 -- The phone notification, on top of the row: without it the shop's message
 -- only appears when the customer opens the app, which is not what «ابعت
 -- إشعار» means. A push that fails never fails the send — the row and the
 -- chat message are already written, and the shop is told the reach.
    begin
      select decrypted_secret into v_push_key
        from vault.decrypted_secrets
       where name = 'send_push_service_key'
       limit 1;
    exception when others then
      v_push_key := null;
    end;

    for v_row in
      insert into public.notifications
        (user_id, title, body, kind, destination_kind, destination_id, sent_by, broadcast_id)
      select t, v_title, v_body, 'system', v_kind, v_id, v_me, v_broadcast
        from unnest(v_targets) t
      returning id, user_id
    loop
      if v_push_key is not null then
        begin
          perform net.http_post(
            url := 'https://jswandwvasileehciyyt.supabase.co/functions/v1/send-push',
            headers := jsonb_build_object(
              'Content-Type', 'application/json',
              'Authorization', 'Bearer ' || v_push_key
            ),
            body := jsonb_build_object(
              'app', 'customer',
              'user_ids', jsonb_build_array(v_row.user_id),
              'title', v_title,
              'body', v_body,
              'channel_id', 'osman_alerts_v4',
              'notification_id', v_row.id,
              'data', jsonb_build_object(
                'type', 'broadcast',
                'notification_id', v_row.id,
                'destination_kind', v_kind,
                'destination_id', coalesce(v_id, ''),
                'link_url', coalesce(v_link, '')
              )
            ),
            timeout_milliseconds := 5000
          );
        exception when others then
          raise warning 'broadcast push skipped for %: %', v_row.user_id, sqlerrm;
        end;
      end if;
    end loop;

 -- The same words land in the customer's conversation with the shop, so a
 -- customer who opens the app tomorrow still sees what was said.
    insert into public.customer_threads (customer_id)
    select t from unnest(v_targets) t
    on conflict (customer_id) do nothing;

    insert into public.customer_thread_messages
      (thread_id, customer_id, sender_id, sender_role, kind, body)
    select th.id, th.customer_id, v_me, 'merchant', 'text',
           v_title || E'\n' || v_body
      from public.customer_threads th
     where th.customer_id = any (v_targets);
  end if;

  update public.merchant_broadcasts set reach = v_reach where id = v_broadcast;

  return jsonb_build_object(
    'ok', true,
    'reach', v_reach,
    'broadcast_id', v_broadcast,
    'destination_kind', v_kind,
    'link', v_link
  );
end;
$$;

comment on function public.merchant_send_notification(text, text, text, text[], text, text, text) is
  'The shop sends a notification to all customers or to the zones it picks, with the screen it opens; one row per customer plus the same words in that customer''s thread.';

revoke all privileges on function
  public.merchant_send_notification(text, text, text, text[], text, text, text)
  from public, anon, authenticated, service_role;
grant execute on function
  public.merchant_send_notification(text, text, text, text[], text, text, text)
  to authenticated;

-- 4. how many people it will reach, before he presses send
--
-- The same rule the send uses, so the number on the confirmation is the number
-- that actually receives it. It reads only; it writes nothing.
drop function if exists public.merchant_broadcast_reach(text, text[]);

create or replace function public.merchant_broadcast_reach(
  p_audience text default 'all',
  p_zones text[] default '{}'
)
returns jsonb
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  v_role text;
  v_audience text := lower(btrim(coalesce(p_audience, 'all')));
  v_count integer := 0;
begin
 -- jsonb, not a bare integer: the app's rpc() helper answers with an object,
 -- and a scalar would reach it as "nothing came back".
  select p.role into v_role from public.profiles p where p.id = auth.uid();
  if v_role is null or v_role not in ('merchant', 'staff', 'admin') then
    return jsonb_build_object('reach', 0);
  end if;

  if v_audience = 'all' then
    select count(*)::integer into v_count
      from public.profiles p where p.role = 'customer';
  else
    select count(distinct o.user_id)::integer into v_count
      from public.orders o
     where o.user_id is not null
       and btrim(coalesce(o.zone_name, '')) = any (coalesce(p_zones, '{}'));
  end if;
  return jsonb_build_object('reach', v_count);
end;
$$;

revoke all privileges on function public.merchant_broadcast_reach(text, text[])
  from public, anon, authenticated, service_role;
grant execute on function public.merchant_broadcast_reach(text, text[]) to authenticated;

-- 20270350_walking_product.sql

-- 20270350_walking_product.sql
--
-- «زي فل اعملي بقي في ابلكيشن تاجر اني اعرف اغيره واظبطه»: one product walks
-- across the home screen when it opens, and the shop controls it from the
-- merchant app.
--
-- The setting is one row: on or off, which product, and the word on the pill.
-- The customer app reads it with the anon key, so the read is a plain select on
-- a public-read table; the write goes through one SECURITY DEFINER function
-- that checks the caller is the shop. Nothing else writes it.
--
-- A deleted product cannot break the customer app: the reference clears itself
-- (on delete set null) and the app falls back to off, which is the same rule the
-- merchant screen follows when it cannot find the product.
--
-- Reversible: drop table public.walking_product; drop function
-- merchant_set_walking_product.

create table if not exists public.walking_product (
  id integer primary key default 1 check (id = 1),
  enabled boolean not null default false,
  product_id text references public.products (id) on delete set null,
  pill text not null default 'عرض',
  updated_at timestamptz not null default now(),
  updated_by uuid references public.profiles (id) on delete set null
);

insert into public.walking_product (id) values (1) on conflict (id) do nothing;

alter table public.walking_product enable row level security;

revoke all privileges on table public.walking_product
  from public, anon, authenticated, service_role;
-- Read for everyone, signed in or not: the home screen is browsable as a guest
-- and the walking product is part of that screen.
grant select on table public.walking_product to anon, authenticated;

drop policy if exists "walking_product_read_all" on public.walking_product;
create policy "walking_product_read_all" on public.walking_product
  for select using (true);

drop function if exists public.merchant_set_walking_product(boolean, text, text);

create or replace function public.merchant_set_walking_product(
  p_enabled boolean,
  p_product_id text default null,
  p_pill text default 'عرض'
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_role text;
  v_id text := nullif(btrim(coalesce(p_product_id, '')), '');
  v_pill text := btrim(coalesce(p_pill, ''));
begin
  select p.role into v_role from public.profiles p where p.id = auth.uid();
  if v_role is null or v_role not in ('merchant', 'staff', 'admin') then
    return jsonb_build_object('ok', false, 'error', 'not_the_shop');
  end if;

 -- On with nothing to walk is off, not a switch that looks on and does nothing.
  if coalesce(p_enabled, false) then
    if v_id is null or not exists (select 1 from public.products pr where pr.id = v_id) then
      return jsonb_build_object('ok', false, 'error', 'no_product');
    end if;
  end if;

  if v_pill = '' then
    v_pill := 'عرض';
  end if;
 -- A pill longer than this covers the product and the strip's own text.
  if length(v_pill) > 12 then
    v_pill := left(v_pill, 12);
  end if;

  insert into public.walking_product (id, enabled, product_id, pill, updated_at, updated_by)
  values (1, coalesce(p_enabled, false), v_id, v_pill, now(), auth.uid())
  on conflict (id) do update
    set enabled = excluded.enabled,
        product_id = excluded.product_id,
        pill = excluded.pill,
        updated_at = now(),
        updated_by = auth.uid();

  return jsonb_build_object(
    'ok', true,
    'enabled', coalesce(p_enabled, false),
    'product_id', v_id,
    'pill', v_pill
  );
end;
$$;

comment on function public.merchant_set_walking_product(boolean, text, text) is
  'The shop turns the walking product on or off, picks its product and sets the word on its pill.';

revoke all privileges on function public.merchant_set_walking_product(boolean, text, text)
  from public, anon, authenticated, service_role;
grant execute on function public.merchant_set_walking_product(boolean, text, text)
  to authenticated;

-- 20270351_social_sign_in.sql

-- Signing up with Google or Facebook.
--
-- A social account arrives from Supabase with an email address and no phone
-- number. Two things were missing for that: the profile had nowhere to keep the
-- email, and the sign-up trigger wrote an empty phone into a column that is
-- unique, so the second social account would have failed to be created.
--
-- The mobile number is still the shop's way of reaching a customer, so a social
-- account gets a placeholder phone (a random id, as the column default already
-- does) and asks the customer for the real number once, through
-- customer_set_phone below.

alter table public.profiles
  add column if not exists email text;

-- One account per email address, case-insensitively. Phone accounts keep a
-- null email and are untouched by this index.
create unique index if not exists profiles_email_key
  on public.profiles (lower(email))
  where email is not null;

-- New accounts
-- Phone accounts keep the number they were verified with. Social accounts get
-- a random placeholder, the name the provider gave us, and their email.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer set search_path = public
as $$
declare
  v_phone text;
  v_name text;
begin
  v_phone := coalesce(
    nullif(new.phone, ''),
    nullif(new.raw_user_meta_data ->> 'phone', '')
  );
  v_name := coalesce(
    nullif(btrim(new.raw_user_meta_data ->> 'name'), ''),
    nullif(btrim(new.raw_user_meta_data ->> 'full_name'), ''),
    ''
  );

  insert into public.profiles (id, phone, name, email, whatsapp_verified)
  values (
    new.id,
    coalesce(v_phone, gen_random_uuid()::text),
    v_name,
    nullif(lower(btrim(new.email)), ''),
    v_phone is not null
  )
  on conflict (id) do nothing;

  return new;
end;
$$;

-- The mobile number a social account is missing
-- Writes the caller's own number, and only while the account still carries the
-- placeholder: a verified number is never replaced through this door.
create or replace function public.customer_set_phone(p_phone text)
returns void
language plpgsql
security definer set search_path = public
as $$
declare
  v_digits text;
  v_uid uuid := auth.uid();
  v_current text;
begin
  if v_uid is null then
    raise exception 'لازم تكون داخل بحسابك';
  end if;

  v_digits := regexp_replace(coalesce(p_phone, ''), '[^0-9]', '', 'g');
  if left(v_digits, 4) = '0020' then
    v_digits := '0' || substring(v_digits from 5);
  elsif left(v_digits, 2) = '20' and length(v_digits) = 12 then
    v_digits := '0' || substring(v_digits from 3);
  end if;

  if v_digits !~ '^01[0125][0-9]{8}$' then
    raise exception 'اكتب رقم موبايل مصري صحيح';
  end if;

  select phone into v_current
    from public.profiles
   where id = v_uid and role = 'customer';

  if v_current is null then
    raise exception 'الحساب مش موجود';
  end if;

  if v_current ~ '^01[0125][0-9]{8}$' then
    return;
  end if;

  if exists (
    select 1 from public.profiles
     where phone = v_digits and id <> v_uid
  ) then
    raise exception 'الرقم ده متسجل على حساب تاني';
  end if;

  update public.profiles set phone = v_digits where id = v_uid;
end;
$$;

revoke all on function public.customer_set_phone(text) from public;
revoke all on function public.customer_set_phone(text) from anon;
grant execute on function public.customer_set_phone(text) to authenticated;

-- 20270352_walking_product_image.sql

-- 20270352_walking_product_image.sql
--
-- «عايز ارفع صورة من عندي بمية شفافة»: the shop can walk its own transparent
-- PNG instead of a catalogue product's photo.
--
-- The picture is uploaded from the merchant app to a public-read bucket and the
-- object's URL is stored on the one walking_product row. The customer app draws
-- that picture as it is (it is already transparent), and falls back to the
-- product photo when the row has no image. The product picker stays, so a shop
-- that never uploads anything keeps working exactly as before.
--
-- Reversible: drop the column, drop the function and recreate the three-arg
-- one, drop the bucket's policies and the bucket.

-- storage
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('walking', 'walking', true, 2097152, array['image/png'])
on conflict (id) do nothing;

drop policy if exists "walking_read" on storage.objects;
create policy "walking_read" on storage.objects
  for select using (bucket_id = 'walking');

-- Only the shop writes here, under one folder, and only PNG: the picture has to
-- keep its transparent background or it walks as a white rectangle.
drop policy if exists "walking_insert_shop" on storage.objects;
create policy "walking_insert_shop" on storage.objects
  for insert to authenticated
  with check (
    bucket_id = 'walking'
    and name ~ '^walking/walk-[0-9]+\.png$'
    and exists (
      select 1 from public.profiles p
      where p.id = auth.uid() and p.role in ('merchant', 'staff', 'admin')
    )
  );

drop policy if exists "walking_update_shop" on storage.objects;
create policy "walking_update_shop" on storage.objects
  for update to authenticated
  using (
    bucket_id = 'walking'
    and exists (
      select 1 from public.profiles p
      where p.id = auth.uid() and p.role in ('merchant', 'staff', 'admin')
    )
  );

-- the setting
alter table public.walking_product
  add column if not exists image_url text;

comment on column public.walking_product.image_url is
  'A transparent PNG the shop uploaded; wins over product_id when set.';

-- The write function gains the image. The old signature is dropped first: a
-- default argument would otherwise leave two functions that PostgREST cannot
-- tell apart.
drop function if exists public.merchant_set_walking_product(boolean, text, text);

create or replace function public.merchant_set_walking_product(
  p_enabled boolean,
  p_product_id text default null,
  p_pill text default 'عرض',
  p_image_url text default null
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
 -- This project's own public object URL for the walking bucket, and nothing
 -- else. Pinned here so a row can never point the customer's home screen at
 -- another host, another bucket, or a path that only looks like ours.
  c_prefix constant text :=
    'https://jswandwvasileehciyyt.supabase.co/storage/v1/object/public/walking/';
  v_role text;
  v_id text := nullif(btrim(coalesce(p_product_id, '')), '');
  v_pill text := btrim(coalesce(p_pill, ''));
  v_image text := nullif(btrim(coalesce(p_image_url, '')), '');
  v_object text;
begin
  select p.role into v_role from public.profiles p where p.id = auth.uid();
  if v_role is null or v_role not in ('merchant', 'staff', 'admin') then
    return jsonb_build_object('ok', false, 'error', 'not_the_shop');
  end if;

 -- An uploaded picture has to be exactly one of ours: our host, our bucket,
 -- at the start of the value, one object name, ending .png, nothing appended.
  if v_image is not null then
    if left(v_image, length(c_prefix)) <> c_prefix then
      return jsonb_build_object('ok', false, 'error', 'bad_image');
    end if;
    v_object := substr(v_image, length(c_prefix) + 1);
    if v_object !~ '^walking/walk-[0-9]+\.png$' or length(v_object) > 64 then
      return jsonb_build_object('ok', false, 'error', 'bad_image');
    end if;
  end if;

 -- On with nothing to walk is off, not a switch that looks on and does
 -- nothing. An uploaded picture is something to walk on its own.
  if coalesce(p_enabled, false) then
    if v_image is null and (v_id is null
        or not exists (select 1 from public.products pr where pr.id = v_id)) then
      return jsonb_build_object('ok', false, 'error', 'no_product');
    end if;
  end if;

 -- A product that is gone cannot be walked; drop the reference, keep the row.
  if v_id is not null
     and not exists (select 1 from public.products pr where pr.id = v_id) then
    v_id := null;
  end if;

  if v_pill = '' then
    v_pill := 'عرض';
  end if;
 -- A pill longer than this covers the product and the strip's own text.
  if length(v_pill) > 12 then
    v_pill := left(v_pill, 12);
  end if;

  insert into public.walking_product
    (id, enabled, product_id, pill, image_url, updated_at, updated_by)
  values
    (1, coalesce(p_enabled, false), v_id, v_pill, v_image, now(), auth.uid())
  on conflict (id) do update set
    enabled = excluded.enabled,
    product_id = excluded.product_id,
    pill = excluded.pill,
    image_url = excluded.image_url,
    updated_at = excluded.updated_at,
    updated_by = excluded.updated_by;

  return jsonb_build_object(
    'ok', true,
    'enabled', coalesce(p_enabled, false),
    'product_id', v_id,
    'pill', v_pill,
    'image_url', v_image
  );
end;
$$;

revoke all on function public.merchant_set_walking_product(boolean, text, text, text)
  from public, anon;
grant execute on function public.merchant_set_walking_product(boolean, text, text, text)
  to authenticated;

-- 20270353_device_tokens_provider.sql

-- 20270353_device_tokens_provider.sql
-- Not applied to the live project yet.
--
-- A Huawei phone sold without Google services cannot reach Firebase at all, so
-- the apps carry a second push channel (Huawei Push Kit) beside the first one.
-- A Huawei token is meaningless to Google and a Firebase token is meaningless
-- to Huawei, so every row has to say which service it belongs to before the
-- sender can choose the right API.
--
-- Everything registered before this migration is Firebase by definition, so the
-- column defaults to 'fcm' and every app already installed keeps working: the
-- three-argument registration it calls still resolves, to the same function
-- with the default applied.

alter table public.device_tokens
  add column if not exists provider text not null default 'fcm';

do $$
begin
  if not exists (
    select 1 from pg_constraint where conname = 'device_tokens_provider_check'
  ) then
    alter table public.device_tokens
      add constraint device_tokens_provider_check
      check (provider in ('fcm', 'hms'));
  end if;
end $$;

-- The four-argument form is the only one left: a three-argument call from an
-- app built before Huawei support finds it through the default. Keeping the old
-- three-argument function alongside it would make every call ambiguous.
drop function if exists public.register_device_token(text, text, text);

create or replace function public.register_device_token(
  p_token text, p_app text, p_platform text, p_provider text default 'fcm'
) returns void language plpgsql security definer set search_path = 'public' as $$
declare
  v_phone text;
  v_old text;
  v_provider text := case when lower(coalesce(p_provider, 'fcm')) = 'hms' then 'hms' else 'fcm' end;
begin
  if auth.uid() is null then
    raise exception 'unauthorized';
  end if;
  select phone into v_phone from public.profiles where id = auth.uid();
  if v_phone is null or length(regexp_replace(v_phone, '\D', '', 'g')) < 10 then
    raise exception 'no phone on this account';
  end if;
  if p_token is null or length(p_token) < 20 then
    raise exception 'invalid token';
  end if;

  select phone into v_old from public.device_tokens where token = p_token;
  if v_old is not null and v_old <> v_phone then
    insert into public.push_diagnostics(user_id, app, stage, detail, platform)
    values (auth.uid(), p_app, 'token_moved',
            'token was held by ' || v_old || ', now ' || v_phone, p_platform);
  end if;

  insert into public.device_tokens (token, phone, app, platform, provider, created_at, updated_at)
  values (p_token, v_phone, p_app, p_platform, v_provider, now(), now())
  on conflict (token) do update set
    phone = v_phone,
    app = excluded.app,
    platform = excluded.platform,
    provider = excluded.provider,
    updated_at = now();
end $$;

revoke all on function public.register_device_token(text, text, text, text) from public, anon;
grant execute on function public.register_device_token(text, text, text, text) to authenticated;
