-- 20261214_order_split.sql
-- Weight-based split of one order across more than one driver.
-- Every number lives in a table or in delivery_settings, nothing hard-coded in app code.
-- Applied to live project jswandwvasileehciyyt on 2026-12-14; body below is byte-identical to what ran.

alter table public.products add column if not exists weight_grams numeric;

create table if not exists public.category_weight_grams (
  category_id text primary key,
  grams integer not null check (grams > 0),
  updated_at timestamptz not null default now()
);

insert into public.category_weight_grams (category_id, grams) values
  ('osm-dep-beverages',   1000),
  ('osm-dep-canned-food',  800),
  ('osm-dep-misc',         800),
  ('osm-dep-cosmetic',     500),
  ('osm-cat-c19ff58e',     500),
  ('osm-cat-ab73a104',     300),
  ('osm-cat-285d9275',     300),
  ('osm-cat-713d2ea9',     300),
  ('osm-dep-candies',      300),
  ('osm-cat-4d734be8',     300)
on conflict (category_id) do nothing;

insert into public.delivery_settings (key, value) values
  ('split', jsonb_build_object(
     'enabled', true,
     'capacity_grams', jsonb_build_object('motorcycle', 30000, 'bicycle', 10000),
     'default_vehicle', 'motorcycle',
     'fallback_item_grams', 800,
     'min_share_grams', 1000
  ))
on conflict (key) do nothing;

alter table public.order_lines add column if not exists driver_id uuid;
alter table public.order_lines add column if not exists split_slot smallint;
create index if not exists order_lines_driver_id_idx on public.order_lines (driver_id);

create or replace function public.order_line_grams(
  p_product_id text,
  p_category_id text,
  p_quantity integer,
  p_fallback numeric
) returns numeric language sql stable as $$
  select round(
    coalesce(
      (select p.weight_grams from public.products p where p.id = p_product_id),
      (select c.grams from public.category_weight_grams c where c.category_id = p_category_id),
      p_fallback
    ) * coalesce(p_quantity, 1)
  );
$$;

create or replace function public.plan_order_split(
  p_order_id uuid,
  p_vehicle text default null
) returns jsonb language plpgsql stable as $$
declare
  s jsonb;
  cap numeric;
  fallback numeric;
  total numeric := 0;
  run numeric := 0;
  slot int := 1;
  r record;
  slots jsonb := '[]'::jsonb;
  bucket jsonb := '[]'::jsonb;
begin
  select value into s from public.delivery_settings where key = 'split';
  if s is null then
    return jsonb_build_object('enabled', false);
  end if;
  cap := coalesce((s->'capacity_grams'->>coalesce(p_vehicle, s->>'default_vehicle'))::numeric, 0);
  fallback := coalesce((s->>'fallback_item_grams')::numeric, 800);
  if cap <= 0 then
    return jsonb_build_object('enabled', (s->>'enabled')::boolean, 'error', 'no capacity for vehicle', 'vehicle', coalesce(p_vehicle, s->>'default_vehicle'));
  end if;

  for r in
    select ol.id, ol.quantity, p.category_id,
           public.order_line_grams(ol.product_id, p.category_id, ol.quantity, fallback) as grams
      from public.order_lines ol
      left join public.products p on p.id = ol.product_id
     where ol.order_id = p_order_id
     order by ol.id
  loop
    total := total + r.grams;
    if run + r.grams > cap and jsonb_array_length(bucket) > 0 then
      slots := slots || jsonb_build_object('slot', slot, 'grams', run, 'line_ids', bucket);
      slot := slot + 1;
      run := 0;
      bucket := '[]'::jsonb;
    end if;
    run := run + r.grams;
    bucket := bucket || to_jsonb(r.id);
  end loop;
  if jsonb_array_length(bucket) > 0 then
    slots := slots || jsonb_build_object('slot', slot, 'grams', run, 'line_ids', bucket);
  end if;

  return jsonb_build_object(
    'enabled', (s->>'enabled')::boolean,
    'vehicle', coalesce(p_vehicle, s->>'default_vehicle'),
    'capacity_grams', cap,
    'total_grams', total,
    'drivers_needed', greatest(1, jsonb_array_length(slots)),
    'slots', slots
  );
end;
$$;

create or replace function public.apply_order_split(
  p_order_id uuid,
  p_vehicle text default null
) returns jsonb language plpgsql as $$
declare
  plan jsonb;
  sl jsonb;
  lid text;
begin
  plan := public.plan_order_split(p_order_id, p_vehicle);
  if not coalesce((plan->>'enabled')::boolean, false) then
    return plan;
  end if;
  if plan ? 'error' then
    return plan;
  end if;
  for sl in select * from jsonb_array_elements(plan->'slots')
  loop
    for lid in select * from jsonb_array_elements_text(sl->'line_ids')
    loop
      update public.order_lines set split_slot = (sl->>'slot')::smallint where id = lid;
    end loop;
  end loop;
  return plan;
end;
$$;
