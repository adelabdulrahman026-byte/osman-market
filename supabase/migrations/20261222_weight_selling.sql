-- Selling by weight.
--
-- A weighed product (cheese, cold cuts, produce, nuts) is priced per kilo and
-- sold in fractions of one: a quarter, a half, or whatever the customer types.
-- Three things follow from that:
--
--   1. an order line's quantity is a weight, not a whole number;
--   2. the customer's requested weight and the scale's real weight are both
--      kept, so the order can show what was asked for and what was weighed;
--   3. stock can be fractional for the same reason.
--
-- Nothing here changes an existing order. An old line with quantity 3 reads as
-- 3.000 and its totals are not recomputed.

begin;

-- ── 1. Quantities become weights ────────────────────────────────────────────
alter table public.order_lines
  drop constraint if exists order_lines_quantity_check;

alter table public.order_lines
  alter column quantity type numeric(10,3) using quantity::numeric(10,3);

alter table public.order_lines
  add constraint order_lines_quantity_check check (quantity > 0);

-- What the customer asked for, and what the market's scale showed. The billed
-- quantity stays in `quantity` so every existing reader keeps working.
alter table public.order_lines
  add column if not exists requested_quantity numeric(10,3);
alter table public.order_lines
  add column if not exists actual_quantity numeric(10,3);

update public.order_lines
   set requested_quantity = quantity
 where requested_quantity is null;

alter table public.order_lines
  alter column requested_quantity set default null;

-- ── 2. Stock can be fractional for a weighed product ────────────────────────
alter table public.products
  alter column stock type numeric(10,3) using stock::numeric(10,3);

-- ── 3. The merchant's product edit takes a fractional stock ─────────────────
-- The function exactly as it runs today, from 20261204_merchant_edit_lock.sql:
-- same permission check (osman_is_merchant), same allowed fields (brand_id
-- included), same merchant_locked bookkeeping, same p_unlock. The only change
-- is the stock parameter: it reads a decimal to three places instead of an int,
-- because a product sold by weight has 2.5 kg on the shelf, not 2 or 3.
create or replace function public.merchant_edit_product(
  p_id text,
  p_patch jsonb,
  p_unlock text[] default '{}'
)
returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  k text;
  keys text[];
  allowed text[] := array['name','price','stock','category_id','image_url','is_active','brand_id'];
  cur public.products;
  new_price numeric;
  new_stock numeric(10,3);
  new_name text;
begin
  if not public.osman_is_merchant() then
    raise exception 'not a merchant account' using errcode = '42501';
  end if;
  select * into cur from public.products where id = p_id for update;
  if not found then
    return jsonb_build_object('ok', false, 'error', 'المنتج مش موجود');
  end if;
  keys := array(select jsonb_object_keys(coalesce(p_patch, '{}'::jsonb)));
  foreach k in array keys loop
    if not (k = any (allowed)) then
      return jsonb_build_object('ok', false, 'error', 'حقل غير مسموح: ' || k);
    end if;
  end loop;
  if p_patch ? 'name' then
    new_name := btrim(p_patch->>'name');
    if new_name is null or new_name = '' then
      return jsonb_build_object('ok', false, 'error', 'اكتب اسم المنتج');
    end if;
  end if;
  if p_patch ? 'price' then
    new_price := (p_patch->>'price')::numeric;
    if new_price is null or new_price <= 0 then
      return jsonb_build_object('ok', false, 'error', 'السعر لازم يكون أكبر من صفر');
    end if;
  end if;
  if p_patch ? 'stock' then
    new_stock := (p_patch->>'stock')::numeric(10,3);
    if new_stock is null or new_stock < 0 then
      return jsonb_build_object('ok', false, 'error', 'الكمية لازم تكون صفر أو أكتر');
    end if;
  end if;
  if p_patch ? 'category_id' and coalesce(p_patch->>'category_id', '') <> ''
     and not exists (select 1 from public.categories where id = p_patch->>'category_id') then
    return jsonb_build_object('ok', false, 'error', 'القسم مش موجود');
  end if;

  perform set_config('osman.merchant_edit', 'on', true);
  update public.products set
    name        = coalesce(new_name, name),
    price       = coalesce(new_price, price),
    stock       = coalesce(new_stock, stock),
    category_id = case when p_patch ? 'category_id' then nullif(p_patch->>'category_id', '') else category_id end,
    image_url   = case when p_patch ? 'image_url' then coalesce(p_patch->>'image_url', '') else image_url end,
    is_active   = case when p_patch ? 'is_active' then (p_patch->>'is_active')::boolean else is_active end,
    brand_id    = case when p_patch ? 'brand_id' then nullif(p_patch->>'brand_id', '') else brand_id end,
    merchant_locked = array(
      select distinct x from unnest(merchant_locked || keys) x
      where not (x = any (coalesce(p_unlock, '{}')))
      order by x)
  where id = p_id;
  perform set_config('osman.merchant_edit', 'off', true);
  return jsonb_build_object('ok', true);
end;
$$;

-- The same grants the function had: callable by a signed-in merchant, never by
-- an anonymous caller.
revoke all on function public.merchant_edit_product(text, jsonb, text[]) from public, anon;
grant execute on function public.merchant_edit_product(text, jsonb, text[]) to authenticated;

-- ── 4. The scale weight, and the money it moves ────────────────────────────
-- The merchant weighs the line and sends the weight; the line's price, the
-- order's subtotal, VAT and total are recomputed here, on the server, so the
-- amount the payment capture charges is the amount stored with the order.
--
-- The recompute mirrors the app's own arithmetic:
--   line total   = price per kilo x weighed kilos, to the piastre
--   subtotal     = sum of the line totals
--   vat_amount   = the VAT already on the order, unchanged by weight
--   total        = subtotal + vat added + delivery - discount
create or replace function public.merchant_set_line_weight(
  p_order_id uuid,
  p_product_id text,
  p_actual_weight numeric
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  line_row public.order_lines;
  order_row public.orders;
  new_line_total numeric(10,2);
  new_subtotal numeric(10,2);
  new_total numeric(10,2);
begin
  if not exists (
    select 1 from public.profiles
     where id = auth.uid() and role in ('merchant','admin')
  ) then
    return jsonb_build_object('ok', false, 'error', 'مش مسموح');
  end if;

  if p_actual_weight is null or p_actual_weight <= 0 then
    return jsonb_build_object('ok', false, 'error', 'الوزن لازم يكون أكبر من صفر');
  end if;

  select * into order_row from public.orders where id = p_order_id;
  if order_row.id is null then
    return jsonb_build_object('ok', false, 'error', 'الطلب مش موجود');
  end if;
  if order_row.status = 'cancelled' then
    return jsonb_build_object('ok', false, 'error', 'الطلب ملغي');
  end if;

  select * into line_row
    from public.order_lines
   where order_id = p_order_id and product_id = p_product_id;
  if line_row.id is null then
    return jsonb_build_object('ok', false, 'error', 'السطر مش موجود في الطلب');
  end if;

  update public.order_lines
     set actual_quantity = round(p_actual_weight, 3),
         quantity = round(p_actual_weight, 3),
         requested_quantity = coalesce(requested_quantity, quantity)
   where id = line_row.id;

  select coalesce(sum(round(price * quantity, 2)), 0)
    into new_subtotal
    from public.order_lines
   where order_id = p_order_id
     and status <> 'removed';

  new_total := round(new_subtotal + coalesce(order_row.vat_added, 0)
                     + coalesce(order_row.delivery_fee, 0)
                     - coalesce(order_row.discount, 0), 2);

  update public.orders
     set subtotal = new_subtotal,
         total = new_total
   where id = p_order_id;

  new_line_total := round(line_row.price * p_actual_weight, 2);

  return jsonb_build_object(
    'ok', true,
    'line_total', new_line_total,
    'subtotal', new_subtotal,
    'total', new_total
  );
end;
$$;

grant execute on function public.merchant_set_line_weight(uuid, text, numeric)
  to authenticated;

commit;
