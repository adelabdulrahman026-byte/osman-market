-- 20261225_merchant_unit2_label.sql
--
-- The merchant's product editor can save two more fields: the shop's own word
-- for a single unit (`unit_label_override`) and the second-unit label
-- (`unit2_label`). Both go through merchant_edit_product, which keeps the
-- merchant_locked trigger exactly as it is: a field the merchant edited is
-- locked against the POS sync the same way price already is.
--
-- Additive only: no column is added or dropped here, and nothing else in the
-- function changes.

CREATE OR REPLACE FUNCTION public.merchant_edit_product(p_id text, p_patch jsonb, p_unlock text[] DEFAULT '{}'::text[])
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  k text;
  keys text[];
  allowed text[] := array['name','price','stock','category_id','image_url','is_active','brand_id','unit_label_override','unit2_label'];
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
  if p_patch ? 'brand_id' and coalesce(p_patch->>'brand_id', '') <> ''
     and not exists (select 1 from public.brands where id = p_patch->>'brand_id') then
    return jsonb_build_object('ok', false, 'error', 'الماركة مش موجودة');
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
    unit_label_override = case when p_patch ? 'unit_label_override'
      then nullif(btrim(p_patch->>'unit_label_override'), '') else unit_label_override end,
    unit2_label = case when p_patch ? 'unit2_label'
      then nullif(btrim(p_patch->>'unit2_label'), '') else unit2_label end,
    merchant_locked = array(
      select distinct x from unnest(merchant_locked || keys) x
      where not (x = any (coalesce(p_unlock, '{}')))
      order by x)
  where id = p_id;
  perform set_config('osman.merchant_edit', 'off', true);
  return jsonb_build_object('ok', true);
end;
$function$

