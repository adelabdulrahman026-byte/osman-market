-- 20261228_names_in_three_languages.sql
--
-- Category, brand and product names in English and French.
--
-- The app was translated but the catalogue was not: names are database rows
-- with one Arabic value, so switching the app to English still showed Arabic
-- product names. These two nullable columns per table let a name be written in
-- each language; an empty column means "not translated yet", and the app falls
-- back to the Arabic name for that row, so a half-translated catalogue never
-- shows a blank tile.
--
-- Why columns and not a translations table: the catalogue page already fetches
-- 60 products in one request, so the translated name arrives with the row — no
-- join, no second round trip. A translations table is the better shape if a
-- fourth language is ever wanted; that migration can move these values.
--
-- Safe to re-run: every statement is guarded.

alter table public.products   add column if not exists name_en text;
alter table public.products   add column if not exists name_fr text;
alter table public.categories add column if not exists name_en text;
alter table public.categories add column if not exists name_fr text;
alter table public.brands     add column if not exists name_en text;
alter table public.brands     add column if not exists name_fr text;

comment on column public.products.name_en is
  'English name. Empty means not translated: the app shows name (Arabic).';
comment on column public.products.name_fr is
  'French name. Empty means not translated: the app shows name (Arabic).';
comment on column public.categories.name_en is
  'English name. Empty falls back to name (Arabic).';
comment on column public.categories.name_fr is
  'French name. Empty falls back to name (Arabic).';
comment on column public.brands.name_en is
  'English name. Empty falls back to name (Arabic).';
comment on column public.brands.name_fr is
  'French name. Empty falls back to name (Arabic).';

-- Nothing else changes: no policy, no trigger, no default. A merchant who never
-- fills these columns keeps exactly the behaviour the app has today.

-- How much of the catalogue is translated, so the merchant screen can show it
-- and so a run can report progress without counting rows by hand.
create or replace function public.name_translation_counts()
returns table (
  kind text,
  total bigint,
  with_english bigint,
  with_french bigint
)
language sql
stable
security definer
set search_path = public
as $$
  select 'products'::text,
         count(*),
         count(*) filter (where nullif(btrim(coalesce(name_en, '')), '') is not null),
         count(*) filter (where nullif(btrim(coalesce(name_fr, '')), '') is not null)
    from public.products
   where coalesce(is_active, true)
  union all
  select 'categories'::text,
         count(*),
         count(*) filter (where nullif(btrim(coalesce(name_en, '')), '') is not null),
         count(*) filter (where nullif(btrim(coalesce(name_fr, '')), '') is not null)
    from public.categories
  union all
  select 'brands'::text,
         count(*),
         count(*) filter (where nullif(btrim(coalesce(name_en, '')), '') is not null),
         count(*) filter (where nullif(btrim(coalesce(name_fr, '')), '') is not null)
    from public.brands;
$$;

grant execute on function public.name_translation_counts() to authenticated;
