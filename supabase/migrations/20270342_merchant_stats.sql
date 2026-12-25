-- 20270342_merchant_stats.sql
--
-- The shop's «نظرة على متجرك» screen was arithmetic on the phone: it summed
-- whatever orders the app happened to have loaded, walked the whole catalogue
-- to show zero-sold products, and never asked the database anything. That is
-- why the numbers read as invented — they were the phone's, not the shop's.
--
-- These two functions are the answer, and the screen draws only what they
-- return:
--
--   merchant_stats(p_days)             every figure on the screen, for a period
--   merchant_customers_export(p_days)  one row per customer, for the Excel sheet
--
-- Both refuse a caller who is not the shop, both are read-only, and both count
-- only what exists: a payment method with no orders comes back with zero, never
-- with a made-up value, and a product that never sold is counted, not listed as
-- if it had a ranking.
--
-- A delivered order is what earns money; a cancelled one is counted and never
-- added. Test orders from the shop's own QA runs (zone QA/TEST or a code
-- containing QA) are left out of every figure, exactly as the screen's own
-- areas card already did.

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
          select jsonb_agg(jsonb_build_object('id', x.product_id, 'name', x.name, 'qty', x.qty)
                           order by x.rn)
            from (select * from r where rn <= 10) x), '[]'::jsonb),
        'mid', coalesce((
          select jsonb_agg(jsonb_build_object('id', x.product_id, 'name', x.name, 'qty', x.qty)
                           order by x.rn)
            from (select * from r
                   where rn > 10 and rn <= greatest(sold_count - 10, 10)
                   order by rn limit 10) x), '[]'::jsonb),
        'mid_count', (select count(*) from r
                       where rn > 10 and rn <= greatest(sold_count - 10, 10)),
        'low', coalesce((
          select jsonb_agg(jsonb_build_object('id', x.product_id, 'name', x.name, 'qty', x.qty)
                           order by x.qty, x.name)
            from (select * from r
                   where rn > 10 and rn > sold_count - 10
                   order by qty, name limit 10) x), '[]'::jsonb)
      ),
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

-- ── the customers sheet ────────────────────────────────────────────────────
--
-- What the shop legitimately holds about a customer, and nothing else: the name
-- and phone from the profile, the area they order to, how many orders they
-- placed, how many arrived, what they spent on those, and when they last
-- ordered. A customer with no profile (an order whose account was removed) is
-- left out rather than exported as an empty row.

create or replace function public.merchant_customers_export(p_days integer default 3650)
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
  v_role text;
  v_days integer;
  v_from timestamptz;
begin
  select p.role into v_role from public.profiles p where p.id = auth.uid();
  if v_role is null or v_role not in ('merchant', 'staff', 'admin') then
    raise exception 'the customers list is for the shop';
  end if;

  v_days := greatest(1, least(coalesce(p_days, 3650), 3650));
  v_from := date_trunc('day', now()) - make_interval(days => v_days - 1);

  return query
  with o as (
    select * from public.orders
     where created_at >= v_from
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

comment on function public.merchant_customers_export(integer) is
  'One row per customer for the shop''s Excel sheet: name, phone, the area they order to, their orders and delivered count, what they spent, and when they last ordered.';

revoke all privileges on function public.merchant_customers_export(integer)
  from public, anon, authenticated, service_role;
grant execute on function public.merchant_customers_export(integer) to authenticated;
