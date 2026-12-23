-- The merchant names the second unit himself, and the till stops overwriting it.
--
-- products.unit2_label comes from the till's u2name and pos_sync_apply rewrites
-- it on every pass, so a hand edit was lost within ten minutes. The lock
-- machinery from 20261204_merchant_edit_lock.sql already does exactly this for
-- any field name a merchant edits: the column is added to products
-- .merchant_locked and osman_enforce_merchant_lock puts it back on every write
-- that is not a merchant edit. All that was missing was the field being allowed
-- through merchant_edit_product and written by it.
--
-- An empty value clears the label and leaves it unlocked, so the next sync puts
-- the till's name back: that is how the merchant hands the field back.
--
-- The single unit works the same way, through products.unit_label_override
-- rather than products.unit: the till owns products.unit, so a hand edit there
-- would be gone on the next pass no matter what the lock says.

create or replace function public.merchant_edit_product(p_id text, p_patch jsonb, p_unlock text[] default '{}')
returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  k text;
  keys text[];
  allowed text[] := array['name','price','stock','category_id','image_url','is_active','unit2_label','unit_label_override'];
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

  perform set_config('osman.merchant_edit', 'on', true);
  update public.products set
    name        = coalesce(new_name, name),
    price       = coalesce(new_price, price),
    stock       = coalesce(new_stock, stock),
    category_id = case when p_patch ? 'category_id' then nullif(p_patch->>'category_id', '') else category_id end,
    image_url   = case when p_patch ? 'image_url' then coalesce(p_patch->>'image_url', '') else image_url end,
    is_active   = case when p_patch ? 'is_active' then (p_patch->>'is_active')::boolean else is_active end,
    -- The merchant's own names for the two units. The lock list below keeps
    -- pos_sync_apply from putting the till's u2name, or its unit, back on the
    -- next pass. unit_label_override is where the single unit's own word lives:
    -- products.unit itself is rewritten from the till every cycle.
    unit2_label = case when p_patch ? 'unit2_label' then nullif(btrim(coalesce(p_patch->>'unit2_label','')), '') else unit2_label end,
    unit_label_override = case when p_patch ? 'unit_label_override' then nullif(btrim(coalesce(p_patch->>'unit_label_override','')), '') else unit_label_override end,
    merchant_locked = array(
      select distinct x from unnest(merchant_locked || keys) x
      where not (x = any (coalesce(p_unlock, '{}')))
      order by x)
  where id = p_id;
  perform set_config('osman.merchant_edit', 'off', true);
  return jsonb_build_object('ok', true);
end;
$$;
