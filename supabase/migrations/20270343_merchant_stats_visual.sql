-- 20270343_merchant_stats_visual.sql
--
-- Same function as 20270342, with two things the screen needs to be worth
-- looking at, both of them real data rather than decoration:
--
--   'daily'  the last seven days, day by day: how many orders were delivered and
--            what they were worth, so the hero figure can be drawn as a chart of
--            the week instead of a number on a coloured strip.
--
--   'image_url'  the catalogue's own picture for each product in the sold lists,
--            so the product rows can show the product and not only its name.
--
-- Seven days whatever period is chosen: the chart is about the rhythm of the
-- week, and a month view that drew thirty bars on a phone would be a smear.
--
-- Reversible: re-run 20270342_merchant_stats.sql.

create or replace function public.merchant_stats(p_days integer default 1)
returns jsonb
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  v_role text;
  v_days integer;
  v_from timestamptz;
  v_to timestamptz := now();
begin
  select p.role into v_role from public.profiles p where p.id = auth.uid();
  if v_role is null or v_role not in ('merchant', 'staff', 'admin') then
    raise exception 'the shop stats are for the shop';
  end if;

  v_days := greatest(1, least(coalesce(p_days, 1), 3650));
  v_from := date_trunc('day', now()) - make_interval(days => v_days - 1);

  return (
    with o as (
      select * from public.orders
       where created_at >= v_from
         and created_at <= v_to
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
               (date_trunc('day', now()) - interval '6 days')::date,
               date_trunc('day', now())::date,
               interval '1 day')::date as day
    ),
    daily as (
      select d.day,
             coalesce(count(o.id), 0)::integer as delivered,
             coalesce(sum(o.total), 0)::numeric as revenue
        from days d
        left join public.orders o
          on date_trunc('day', o.created_at)::date = d.day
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

comment on function public.merchant_stats(integer) is
  'Every number on the shop''s stats screen for the last p_days days, from the live tables: orders, money, products by sold quantity, payments by method with totals, and zones by votes and by orders.';

revoke all privileges on function public.merchant_stats(integer)
  from public, anon, authenticated, service_role;
grant execute on function public.merchant_stats(integer) to authenticated;

