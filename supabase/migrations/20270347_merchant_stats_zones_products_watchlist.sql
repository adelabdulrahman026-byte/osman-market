-- 20270347_merchant_stats_zones_products_watchlist.sql
--
-- SUPERSEDES 20270346 (and 45 and 44 and 43 and 42). Apply this one file only.
--
-- What changed, all of it from what the shop owner found on the screen:
--
-- 1. Zones are the areas the shop worked, every one of them, each with its
--    share of the period's orders. The card used to show votes only, which said
--    nothing about where the work happened.
-- 2. «uncovered»: the areas customers asked for and the shop does not cover —
--    votes on a zone that is not open, and requests for an area with no zone.
-- 3. «watchlist»: the products customers asked to be told about («بلّغني»),
--    with how many people are waiting and the stock right now. That demand had
--    no screen anywhere.
-- 4. last_order_day: the day of the shop's last order, so a screen showing
--    zeros can say which day the shop actually traded.
-- 5. The customers sheet lists every customer account, not only those who
--    ordered inside the window. It was built from orders, so with «النهارده»
--    selected it exported an empty file while the accounts existed.
-- 6. The products list counts every product in every order that was not
--    cancelled, not only the delivered ones. It read delivered alone, so the
--    block showed one product next to «كل الطلبات ٨», which the owner saw as
--    wrong numbers. Money is still delivered-only and says so.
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
--   the quick periods (النهارده، يومين، ٣ أيام، أسبوع، شهر، سنة)
--   the picked range, both ends as whole Cairo days
--   the seven-day series under the hero number
--   which Cairo day an order belongs to
--   the customers sheet, which must cover the same days as the screen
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
