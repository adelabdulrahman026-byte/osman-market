-- b48: merchant editing that survives the catalog sync.
--
-- 1. products.merchant_locked / categories.merchant_locked: field names a
--    merchant set by hand. A locked field is never changed by anyone except
--    a merchant edit (or the merchant unlocking it).
-- 2. A BEFORE UPDATE trigger enforces the lock in the database itself, so the
--    10-minute price pass and the page crawl cannot overwrite a locked field
--    even before their own code learns to skip it.
-- 3. Merchant-only RPCs (profiles.role = 'merchant', checked inside) do the
--    search and the edits. The customer app is untouched: anon can still only
--    read.

begin;

alter table public.products   add column if not exists merchant_locked text[] not null default '{}';
alter table public.categories add column if not exists merchant_locked text[] not null default '{}';

-- Arabic-tolerant text for matching: drops diacritics and tatweel, folds
-- alef forms, alef maqsura, ta marbuta, hamza-on-waw/ya, lower-cases.
create or replace function public.osman_norm(t text) returns text
language sql immutable as $$
  select lower(translate(
    regexp_replace(coalesce(t, ''), '[\u064B-\u065F\u0670\u0640]', '', 'g'),
    'أإآٱىةؤئ', 'اااايهوي'));
$$;

-- Lock enforcement. A writer that is not a merchant edit gets every locked
-- field put back to its stored value, and cannot change the lock list.
create or replace function public.osman_enforce_merchant_lock() returns trigger
language plpgsql as $$
declare
  f text;
begin
  if coalesce(current_setting('osman.merchant_edit', true), '') = 'on' then
    return new;
  end if;
  new.merchant_locked := old.merchant_locked;
  if coalesce(array_length(old.merchant_locked, 1), 0) > 0 then
    foreach f in array old.merchant_locked loop
      new := jsonb_populate_record(new, jsonb_build_object(f, to_jsonb(old) -> f));
    end loop;
  end if;
  return new;
end;
$$;

drop trigger if exists osman_products_lock on public.products;
create trigger osman_products_lock before update on public.products
  for each row execute function public.osman_enforce_merchant_lock();

drop trigger if exists osman_categories_lock on public.categories;
create trigger osman_categories_lock before update on public.categories
  for each row execute function public.osman_enforce_merchant_lock();

create or replace function public.osman_is_merchant() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.profiles where id = auth.uid() and role = 'merchant');
$$;

-- Search: every word must appear in the name (Arabic-normalized), or the
-- barcode / id starts with the text. Includes hidden products.
create or replace function public.merchant_search_products(q text, lim int default 40, off int default 0)
returns setof public.products
language plpgsql stable security definer set search_path = public as $$
declare
  n text := public.osman_norm(btrim(coalesce(q, '')));
  terms text[];
  raw text := btrim(coalesce(q, ''));
begin
  if not public.osman_is_merchant() then
    raise exception 'not a merchant account' using errcode = '42501';
  end if;
  terms := array(
    select '%' || replace(replace(replace(t, '\', '\\'), '%', '\%'), '_', '\_') || '%'
    from unnest(regexp_split_to_array(n, '\s+')) t where t <> '');
  return query
    select p.* from public.products p
    where (raw = '' or
           (p.barcode <> '' and p.barcode = raw) or
           p.id = raw or
           (coalesce(array_length(terms, 1), 0) > 0
            and public.osman_norm(p.name) like all (terms)))
    order by (p.barcode = raw) desc, p.name
    limit greatest(1, least(lim, 100)) offset greatest(0, off);
end;
$$;

-- Edit one product. p_patch keys: name, price, stock, category_id, image_url,
-- is_active (false = hidden from customers). Every key in the patch becomes
-- locked. p_unlock lists fields to release ("back to site price" sends
-- ['price']); a released field is taken over by the next sync pass.
create or replace function public.merchant_edit_product(p_id text, p_patch jsonb, p_unlock text[] default '{}')
returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  k text;
  keys text[];
  allowed text[] := array['name','price','stock','category_id','image_url','is_active'];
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
    merchant_locked = array(
      select distinct x from unnest(merchant_locked || keys) x
      where not (x = any (coalesce(p_unlock, '{}')))
      order by x)
  where id = p_id;
  perform set_config('osman.merchant_edit', 'off', true);
  return jsonb_build_object('ok', true);
end;
$$;

-- Edit one category. p_patch keys: name, image_url, sort, emoji.
create or replace function public.merchant_edit_category(p_id text, p_patch jsonb, p_unlock text[] default '{}')
returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  k text;
  keys text[];
  allowed text[] := array['name','image_url','sort','emoji'];
  new_name text;
  new_sort int;
begin
  if not public.osman_is_merchant() then
    raise exception 'not a merchant account' using errcode = '42501';
  end if;
  if not exists (select 1 from public.categories where id = p_id) then
    return jsonb_build_object('ok', false, 'error', 'القسم مش موجود');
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
      return jsonb_build_object('ok', false, 'error', 'اكتب اسم القسم');
    end if;
  end if;
  if p_patch ? 'sort' then
    new_sort := (p_patch->>'sort')::int;
  end if;

  perform set_config('osman.merchant_edit', 'on', true);
  update public.categories set
    name      = coalesce(new_name, name),
    sort      = coalesce(new_sort, sort),
    emoji     = case when p_patch ? 'emoji' then coalesce(nullif(p_patch->>'emoji', ''), emoji) else emoji end,
    image_url = case when p_patch ? 'image_url' then coalesce(p_patch->>'image_url', '') else image_url end,
    merchant_locked = array(
      select distinct x from unnest(merchant_locked || keys) x
      where not (x = any (coalesce(p_unlock, '{}')))
      order by x)
  where id = p_id;
  perform set_config('osman.merchant_edit', 'off', true);
  return jsonb_build_object('ok', true);
end;
$$;

revoke all on function public.merchant_search_products(text, int, int) from public, anon;
revoke all on function public.merchant_edit_product(text, jsonb, text[]) from public, anon;
revoke all on function public.merchant_edit_category(text, jsonb, text[]) from public, anon;
revoke all on function public.osman_is_merchant() from public, anon;
grant execute on function public.merchant_search_products(text, int, int) to authenticated;
grant execute on function public.merchant_edit_product(text, jsonb, text[]) to authenticated;
grant execute on function public.merchant_edit_category(text, jsonb, text[]) to authenticated;
grant execute on function public.osman_is_merchant() to authenticated;

commit;
