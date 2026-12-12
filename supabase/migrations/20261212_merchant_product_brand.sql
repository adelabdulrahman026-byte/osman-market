-- Let the merchant attach a product to a brand from the catalog editor.
--
-- The brand pages in the customer app read products by brand_id, so without
-- this the merchant can create brands but nothing ever appears under them.
-- Everything else about the edit lock stays as it was in
-- 20261204_merchant_edit_lock.sql: only the fields in `allowed` can be sent,
-- and every field the merchant sends becomes locked against the next sync.
create or replace function public.merchant_edit_product(p_id text, p_patch jsonb, p_unlock text[] default '{}')
returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  k text;
  keys text[];
  allowed text[] := array['name','price','stock','category_id','image_url','is_active','brand_id'];
  cur public.products;
  new_price numeric;
  new_stock int;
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
    new_stock := (p_patch->>'stock')::int;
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
    brand_id    = case when p_patch ? 'brand_id' then nullif(p_patch->>'brand_id', '') else brand_id end,
    image_url   = case when p_patch ? 'image_url' then coalesce(p_patch->>'image_url', '') else image_url end,
    is_active   = case when p_patch ? 'is_active' then (p_patch->>'is_active')::boolean else is_active end,
    merchant_locked = array(
      select distinct x from unnest(merchant_locked || keys) x
      where not (x = any (coalesce(p_unlock, '{}')))
      order by x)
  where id = p_id;
  perform set_config('osman.merchant_edit', 'off', true);
  return jsonb_build_object('ok', true);
end;
$$;
