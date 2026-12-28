-- 20270352_walking_product_image.sql
--
-- «عايز ارفع صورة من عندي بمية شفافة»: the shop can walk its own transparent
-- PNG instead of a catalogue product's photo.
--
-- The picture is uploaded from the merchant app to a public-read bucket and the
-- object's URL is stored on the one walking_product row. The customer app draws
-- that picture as it is (it is already transparent), and falls back to the
-- product photo when the row has no image. The product picker stays, so a shop
-- that never uploads anything keeps working exactly as before.
--
-- Reversible: drop the column, drop the function and recreate the three-arg
-- one, drop the bucket's policies and the bucket.

-- ── storage ────────────────────────────────────────────────────────────────
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('walking', 'walking', true, 2097152, array['image/png'])
on conflict (id) do nothing;

drop policy if exists "walking_read" on storage.objects;
create policy "walking_read" on storage.objects
  for select using (bucket_id = 'walking');

-- Only the shop writes here, under one folder, and only PNG: the picture has to
-- keep its transparent background or it walks as a white rectangle.
drop policy if exists "walking_insert_shop" on storage.objects;
create policy "walking_insert_shop" on storage.objects
  for insert to authenticated
  with check (
    bucket_id = 'walking'
    and name ~ '^walking/walk-[0-9]+\.png$'
    and exists (
      select 1 from public.profiles p
      where p.id = auth.uid() and p.role in ('merchant', 'staff', 'admin')
    )
  );

drop policy if exists "walking_update_shop" on storage.objects;
create policy "walking_update_shop" on storage.objects
  for update to authenticated
  using (
    bucket_id = 'walking'
    and exists (
      select 1 from public.profiles p
      where p.id = auth.uid() and p.role in ('merchant', 'staff', 'admin')
    )
  );

-- ── the setting ────────────────────────────────────────────────────────────
alter table public.walking_product
  add column if not exists image_url text;

comment on column public.walking_product.image_url is
  'A transparent PNG the shop uploaded; wins over product_id when set.';

-- The write function gains the image. The old signature is dropped first: a
-- default argument would otherwise leave two functions that PostgREST cannot
-- tell apart.
drop function if exists public.merchant_set_walking_product(boolean, text, text);

create or replace function public.merchant_set_walking_product(
  p_enabled boolean,
  p_product_id text default null,
  p_pill text default 'عرض',
  p_image_url text default null
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  -- This project's own public object URL for the walking bucket, and nothing
  -- else. Pinned here so a row can never point the customer's home screen at
  -- another host, another bucket, or a path that only looks like ours.
  c_prefix constant text :=
    'https://jswandwvasileehciyyt.supabase.co/storage/v1/object/public/walking/';
  v_role text;
  v_id text := nullif(btrim(coalesce(p_product_id, '')), '');
  v_pill text := btrim(coalesce(p_pill, ''));
  v_image text := nullif(btrim(coalesce(p_image_url, '')), '');
  v_object text;
begin
  select p.role into v_role from public.profiles p where p.id = auth.uid();
  if v_role is null or v_role not in ('merchant', 'staff', 'admin') then
    return jsonb_build_object('ok', false, 'error', 'not_the_shop');
  end if;

  -- An uploaded picture has to be exactly one of ours: our host, our bucket,
  -- at the start of the value, one object name, ending .png, nothing appended.
  if v_image is not null then
    if left(v_image, length(c_prefix)) <> c_prefix then
      return jsonb_build_object('ok', false, 'error', 'bad_image');
    end if;
    v_object := substr(v_image, length(c_prefix) + 1);
    if v_object !~ '^walking/walk-[0-9]+\.png$' or length(v_object) > 64 then
      return jsonb_build_object('ok', false, 'error', 'bad_image');
    end if;
  end if;

  -- On with nothing to walk is off, not a switch that looks on and does
  -- nothing. An uploaded picture is something to walk on its own.
  if coalesce(p_enabled, false) then
    if v_image is null and (v_id is null
        or not exists (select 1 from public.products pr where pr.id = v_id)) then
      return jsonb_build_object('ok', false, 'error', 'no_product');
    end if;
  end if;

  -- A product that is gone cannot be walked; drop the reference, keep the row.
  if v_id is not null
     and not exists (select 1 from public.products pr where pr.id = v_id) then
    v_id := null;
  end if;

  if v_pill = '' then
    v_pill := 'عرض';
  end if;
  -- A pill longer than this covers the product and the strip's own text.
  if length(v_pill) > 12 then
    v_pill := left(v_pill, 12);
  end if;

  insert into public.walking_product
    (id, enabled, product_id, pill, image_url, updated_at, updated_by)
  values
    (1, coalesce(p_enabled, false), v_id, v_pill, v_image, now(), auth.uid())
  on conflict (id) do update set
    enabled = excluded.enabled,
    product_id = excluded.product_id,
    pill = excluded.pill,
    image_url = excluded.image_url,
    updated_at = excluded.updated_at,
    updated_by = excluded.updated_by;

  return jsonb_build_object(
    'ok', true,
    'enabled', coalesce(p_enabled, false),
    'product_id', v_id,
    'pill', v_pill,
    'image_url', v_image
  );
end;
$$;

revoke all on function public.merchant_set_walking_product(boolean, text, text, text)
  from public, anon;
grant execute on function public.merchant_set_walking_product(boolean, text, text, text)
  to authenticated;
