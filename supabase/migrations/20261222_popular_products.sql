-- «المنتجات الأكثر طلب»: the home shelf is ordered by what customers actually
-- order, not by a list someone typed.
--
-- The orders tables are not readable by a customer (RLS keeps every account to
-- its own orders), so the counting has to happen here, on the server, where
-- every order is visible. The function returns product ids and quantities
-- only: no customer, no order, nothing private leaves the database.
--
-- Cancelled orders do not count. Quantities are summed, so a product ordered
-- once with five pieces beats one ordered four times with one piece.
--
-- Apply with the service role:
--   supabase db push            -- or psql "$DATABASE_URL" -f this-file

create or replace function public.popular_products(p_limit integer default 12)
returns table (product_id text, ordered_qty bigint)
language sql
stable
security definer
set search_path = public
as $$
  select ol.product_id::text as product_id,
         sum(greatest(coalesce(ol.quantity, 0), 0))::bigint as ordered_qty
  from public.order_lines ol
  join public.orders o on o.id = ol.order_id
  where ol.product_id is not null
    and coalesce(o.status::text, '') not in ('cancelled', 'canceled', 'rejected')
  group by ol.product_id
  having sum(greatest(coalesce(ol.quantity, 0), 0)) > 0
  order by ordered_qty desc, product_id asc
  limit greatest(1, least(coalesce(p_limit, 12), 50));
$$;

revoke all on function public.popular_products(integer) from public;
grant execute on function public.popular_products(integer) to anon, authenticated;
