-- pos_sync_apply: the till's unit spelling normalised, and its online price kept.
--
-- Two changes that went live on 2026-12-23, in the same function:
--   * unit, u2name and u3name go through osman_unit_norm, so كرتوتة and كرتونه
--     land as كرتونة, بالته as بالتة and قطعه as قطعة;
--   * the sync stages the till's onlineprice and onlinediscount, inserts and
--     updates online_price / online_discount, and treats a change in either as
--     a change worth writing.
--
-- The definition below is the live one, verbatim from
-- pg_get_functiondef('public.pos_sync_apply'::regproc), so the tree carries what
-- is actually running.

CREATE OR REPLACE FUNCTION public.pos_sync_apply(p_token text, p_groups jsonb DEFAULT NULL::jsonb, p_items jsonb DEFAULT NULL::jsonb, p_active_ids text[] DEFAULT NULL::text[], p_gone text[] DEFAULT NULL::text[])
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare v_token text; g_n int := 0; ins_n int := 0; upd_n int := 0; off_n int := 0; pos_n int := 0; gone_n int := 0;
begin
  select token into v_token from public.pos_sync_config where id;
  if v_token is null or p_token is null or p_token <> v_token then
    raise exception 'unauthorized' using errcode = '42501';
  end if;

  if p_groups is not null then
    drop table if exists pg_temp._pos_grp;
    create temp table _pos_grp on commit drop as
    select 'pos-cat-' || (g->>'id') as gid,
           btrim(g->>'name') as gname,
           coalesce((g->>'sort')::int, 500) as gsort,
           public.pos_norm(btrim(g->>'name')) as nkey,
           null::text as tgt
      from jsonb_array_elements(p_groups) g
     where coalesce(btrim(g->>'name'), '') <> '';
    update _pos_grp g set tgt = a.category_id from public.pos_cat_alias a
     where a.group_id = g.gid and exists (select 1 from public.categories c where c.id = a.category_id);
    update _pos_grp g set tgt = m.id from (
      select distinct on (public.pos_norm(c.name)) public.pos_norm(c.name) as nkey, c.id
        from public.categories c
       order by public.pos_norm(c.name),
                (select count(*) from public.products p where p.category_id = c.id) desc, c.sort, c.id) m
     where g.tgt is null and m.nkey = g.nkey;
    update _pos_grp g set tgt = c.id from public.categories c where g.tgt is null and c.id = g.gid;
    insert into public.categories (id, name, emoji, sort)
    select x.gid, x.gname, '', x.gsort from (
      select distinct on (nkey) gid, gname, gsort, nkey from _pos_grp where tgt is null order by nkey, gsort, gid) x
     where not exists (select 1 from public.categories c where public.pos_norm(c.name) = x.nkey)
    on conflict (id) do nothing;
    update _pos_grp g set tgt = c.id from public.categories c
     where g.tgt is null and (c.id = g.gid or public.pos_norm(c.name) = g.nkey);
    insert into public.pos_cat_alias (group_id, category_id, updated_at)
    select g.gid, g.tgt, now() from _pos_grp g where g.tgt is not null
    on conflict (group_id) do update set category_id = excluded.category_id, updated_at = now()
     where public.pos_cat_alias.category_id is distinct from excluded.category_id;
    get diagnostics g_n = row_count;
  end if;

  if p_items is not null then
    drop table if exists pg_temp._pos_src;
    create temp table _pos_src on commit drop as
    select 'pos-' || (i->>'id') as id,
           nullif(btrim(i->>'name'), '') as name,
           coalesce(nullif(i->>'price', '')::numeric, 0) as price,
           coalesce(nullif(i->>'barcode', ''), i->>'id') as barcode,
           coalesce(
             (select a.category_id from public.pos_cat_alias a
               where a.group_id = 'pos-cat-' || coalesce(nullif(i->>'group', ''), 'other')
                 and exists (select 1 from public.categories c where c.id = a.category_id)),
             'pos-cat-' || coalesce(nullif(i->>'group', ''), 'other')) as cat_id,
           case when coalesce(btrim(i->>'unit'), '') = '' or btrim(i->>'unit') ~ '^[0-9]+$'
                then 'قطعة' else public.osman_unit_norm(i->>'unit') end as unit,
           coalesce((i->>'stock')::numeric, -1) as stock_qty,
           coalesce((i->>'hidden')::boolean, false) as hidden,
           nullif(public.osman_unit_norm(i->>'u2name'), '') as u2name,
           nullif(i->>'u2barcode', '') as u2barcode,
           nullif(i->>'u2price', '')::numeric as u2price,
           case when coalesce(nullif(i->>'u2c', '')::numeric, 0) > 0
                 and coalesce(nullif(i->>'u2cby', '')::numeric, 0) > 0
                then round(nullif(i->>'u2c', '')::numeric / nullif(i->>'u2cby', '')::numeric, 3) end as u2factor,
           nullif(public.osman_unit_norm(i->>'u3name'), '') as u3name,
           nullif(i->>'u3barcode', '') as u3barcode,
           nullif(i->>'u3price', '')::numeric as u3price,
           case when coalesce(nullif(i->>'onlineprice', '')::numeric, 0) > 0
                 then round(nullif(i->>'onlineprice', '')::numeric, 2) end as online_p,
           case when coalesce(nullif(i->>'onlinediscount', '')::numeric, 0) > 0
                 then round(nullif(i->>'onlinediscount', '')::numeric, 2) end as online_d
      from jsonb_array_elements(p_items) i;

    insert into public.categories (id, name, emoji, sort)
    select 'pos-cat-other', 'غير مصنف', '', 900
     where exists (select 1 from _pos_src s where not exists (select 1 from public.categories c where c.id = s.cat_id))
       and not exists (select 1 from public.categories where id = 'pos-cat-other')
    on conflict (id) do nothing;

    update _pos_src s set cat_id = 'pos-cat-other'
     where not exists (select 1 from public.categories c where c.id = s.cat_id);

    insert into public.products (id, category_id, shop_id, name, subtitle, barcode,
                                 image_url, emoji, unit, vat_percent, vat_included,
                                 price, description, is_popular, low_stock_threshold,
                                 stock, brand_id, is_active,
                                 unit2_label, unit2_barcode, unit2_price, unit2_factor,
                                 unit3_label, unit3_barcode, unit3_price,
                                 online_price, online_discount)
    select s.id, s.cat_id, 's1', s.name, '', s.barcode,
           coalesce((select p2.image_url from public.products p2 where p2.id like 'osm-%' and p2.barcode = s.barcode and coalesce(p2.image_url, '') <> '' limit 1), ''),
           '', s.unit, 0, true, s.price,
           coalesce((select p2.description from public.products p2 where p2.id like 'osm-%' and p2.barcode = s.barcode and coalesce(p2.description, '') <> '' limit 1), ''),
           false, 5,
           case when s.stock_qty >= 0 then s.stock_qty else 100 end,
           null, not s.hidden,
           s.u2name, s.u2barcode,
           case when coalesce(s.u2price, 0) > 0
                 and coalesce(s.u2name, '') not like '%عرض%'
                 and coalesce(s.u2name, '') not like '%كيلو%'
                 and coalesce(s.u2name, '') not like '%جرام%'
                then s.u2price end,
           s.u2factor,
           s.u3name, s.u3barcode, nullif(s.u3price, 0),
           s.online_p, s.online_d
      from _pos_src s
     where s.name is not null and s.price > 0
       and not exists (select 1 from public.products p where p.id = s.id)
       and not exists (select 1 from public.pos_sync_known_ids k where k.id = s.id)
    on conflict (id) do nothing;
    get diagnostics ins_n = row_count;

    insert into public.pos_sync_known_ids (id)
    select s.id from _pos_src s join public.products p on p.id = s.id
    on conflict (id) do nothing;

    update public.products p
       set price         = s.price,
           name          = s.name,
           category_id   = s.cat_id,
           barcode       = s.barcode,
           unit          = s.unit,
           stock         = case when s.stock_qty >= 0 then s.stock_qty else 100 end,
           is_active     = not s.hidden,
           unit2_label   = s.u2name,
           unit2_barcode = s.u2barcode,
           unit2_price   = case when coalesce(s.u2price, 0) > 0
                                 and coalesce(s.u2name, '') not like '%عرض%'
                                 and coalesce(s.u2name, '') not like '%كيلو%'
                                 and coalesce(s.u2name, '') not like '%جرام%'
                                then s.u2price end,
           unit2_factor  = s.u2factor,
           unit3_label   = s.u3name,
           unit3_barcode = s.u3barcode,
           unit3_price   = nullif(s.u3price, 0),
           online_price  = s.online_p,
           online_discount = s.online_d
      from _pos_src s
     where p.id = s.id and s.name is not null and s.price > 0
       and (p.price is distinct from s.price
         or p.name is distinct from s.name
         or p.category_id is distinct from s.cat_id
         or p.barcode is distinct from s.barcode
         or p.unit is distinct from s.unit
         or p.is_active is distinct from (not s.hidden)
         or p.stock is distinct from case when s.stock_qty >= 0 then s.stock_qty else 100 end
         or p.unit2_label is distinct from s.u2name
         or p.unit2_barcode is distinct from s.u2barcode
         or p.unit2_price is distinct from case when coalesce(s.u2price, 0) > 0
                                 and coalesce(s.u2name, '') not like '%عرض%'
                                 and coalesce(s.u2name, '') not like '%كيلو%'
                                 and coalesce(s.u2name, '') not like '%جرام%'
                                then s.u2price end
         or p.unit2_factor is distinct from s.u2factor
         or p.unit3_label is distinct from s.u3name
         or p.unit3_barcode is distinct from s.u3barcode
         or p.unit3_price is distinct from nullif(s.u3price, 0)
         or p.online_price is distinct from s.online_p
         or p.online_discount is distinct from s.online_d);
    get diagnostics upd_n = row_count;
  end if;

  if p_gone is not null and array_length(p_gone, 1) is not null then
    update public.products p set is_active = false
     where p.id = any (p_gone) and p.id like 'pos-%' and p.is_active;
    get diagnostics gone_n = row_count;
    off_n := off_n + gone_n;
  end if;

  if p_active_ids is not null then
    update public.products p set is_active = false
     where p.id like 'pos-%' and p.is_active and not (p.id = any (p_active_ids));
    get diagnostics off_n = row_count;
  end if;

  select count(*) into pos_n from public.products where id like 'pos-%';
  return jsonb_build_object('ok', true, 'groups', g_n, 'inserted', ins_n, 'updated', upd_n,
                            'deactivated', off_n, 'pos_products', pos_n);
end $function$
