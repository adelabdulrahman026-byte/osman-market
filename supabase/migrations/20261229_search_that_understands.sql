-- 20261229_search_that_understands.sql
--
-- «اسأل عثمان» and the search box could only find the exact letters. Three
-- real misses from the shop owner:
--
--   سنمه  → nothing, while the row is «سمنه روابى بطعم القشطة 1.5كجم»
--            (the م and the ن are swapped)
--   روابي → nothing, while the row is «روابى» (ى against ي)
--   «اي سنة اللي موجودة» → nothing, because it was read as four words that
--            must all appear in one product name
--
-- Three layers fix it, and this migration is the first two:
--
--   1. a normalised copy of every name, so ى/ي، ة/ه، أإآ/ا، harakat and
--      tatweel stop mattering on both sides of the comparison;
--   2. search_products(q, lang): it drops the question words, then ranks
--      instead of filtering — an exact word beats a letter-similar one — and
--      a transposition like سنمه/سمنه still scores because the two words hold
--      the same letters.
--
-- No language model and no extension: the letter comparison is plain SQL, so
-- the result is deterministic and can be tested with his three pairs.
--
-- Safe to re-run.

-- ── 1. one spelling for every name ──────────────────────────────────────────

create or replace function public.arabic_norm(input text)
returns text
language sql
immutable
as $$
  select btrim(
    regexp_replace(
      translate(
        translate(lower(coalesce(input, '')), 'ًٌٍَُِّْـ', ''),
        'ىأإآة',
        'ياااه'
      ),
      '\s+', ' ', 'g'
    )
  );
$$;

comment on function public.arabic_norm(text) is
  'The folding the app does before comparing names: ى→ي، أإآ→ا، ة→ه، no harakat, no tatweel, one space.';

alter table public.products   add column if not exists name_norm text;
alter table public.categories add column if not exists name_norm text;
alter table public.brands     add column if not exists name_norm text;

create or replace function public.set_name_norm()
returns trigger
language plpgsql
as $$
begin
  new.name_norm := public.arabic_norm(new.name);
  return new;
end;
$$;

drop trigger if exists products_name_norm on public.products;
create trigger products_name_norm
  before insert or update of name on public.products
  for each row execute function public.set_name_norm();

drop trigger if exists categories_name_norm on public.categories;
create trigger categories_name_norm
  before insert or update of name on public.categories
  for each row execute function public.set_name_norm();

drop trigger if exists brands_name_norm on public.brands;
create trigger brands_name_norm
  before insert or update of name on public.brands
  for each row execute function public.set_name_norm();

-- Fill the rows that already exist. One pass; the trigger keeps them right.
update public.products   set name_norm = public.arabic_norm(name) where name_norm is null;
update public.categories set name_norm = public.arabic_norm(name) where name_norm is null;
update public.brands     set name_norm = public.arabic_norm(name) where name_norm is null;

create index if not exists products_name_norm_idx on public.products using btree (name_norm);
create index if not exists categories_name_norm_idx on public.categories using btree (name_norm);
create index if not exists brands_name_norm_idx on public.brands using btree (name_norm);

-- ── 2. how alike two words are, without an extension ────────────────────────
--
-- The share of letters the two words have in common, counting each letter as
-- often as it appears in the shorter word. «سنمه» and «سمنه» hold the same
-- letters, so they score 1.0 even though the order differs; «سنة» and «سمنه»
-- score 0.75. A short word can score high by accident, so the caller only
-- trusts this for words of three letters or more.

create or replace function public.letter_overlap(a text, b text)
returns numeric
language sql
immutable
as $$
  with aa as (
    select ch, count(*) as n from regexp_split_to_table(coalesce(a, ''), '') ch group by ch
  ), bb as (
    select ch, count(*) as n from regexp_split_to_table(coalesce(b, ''), '') ch group by ch
  )
  select case
           when greatest(length(coalesce(a, '')), length(coalesce(b, ''))) = 0 then 0::numeric
           else (
             select coalesce(sum(least(aa.n, bb.n)), 0)
               from aa join bb using (ch)
           )::numeric
           / greatest(length(coalesce(a, '')), length(coalesce(b, '')))
         end;
$$;

-- ── 3. the search itself ────────────────────────────────────────────────────

create or replace function public.search_products(
  q text,
  lang text default 'ar',
  max_rows int default 20
)
returns table (
  id text,
  name text,
  display_name text,
  score numeric
)
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  folded text := public.arabic_norm(q);
  words text[];
  keep text[] := array[]::text[];
  stop text[] := array['اي','ايه','اى','اللي','اللى','موجوده','موجود','في','فيه',
                       'عندكم','عندك','عايز','عايزه','من','على','عن','هل','كام',
                       'اكون','اجيب','محتاج','محتاجه','لو','سمحت','بليز'];
  w text;
begin
  if folded is null or folded = '' then
    return;
  end if;

  words := string_to_array(folded, ' ');
  foreach w in array words loop
    if length(w) > 0 and not (w = any(stop)) then
      keep := keep || w;
    end if;
  end loop;

  -- Nothing but question words: ask for the whole phrase instead of giving up.
  if coalesce(array_length(keep, 1), 0) = 0 then
    keep := array[folded];
  end if;

  return query
  with candidates as (
    select p.id::text as id,
           p.name,
           case
             when lang = 'en' and nullif(btrim(coalesce(p.name_en, '')), '') is not null
               then p.name_en
             when lang = 'fr' and nullif(btrim(coalesce(p.name_fr, '')), '') is not null
               then p.name_fr
             else p.name
           end as display_name,
           coalesce(p.name_norm, public.arabic_norm(p.name)) as norm,
           coalesce(p.stock, 0)::numeric as stock
      from public.products p
     where coalesce(p.is_active, true)
  ), scored as (
    select c.id,
           c.name,
           c.display_name,
           c.stock,
           (
             case when c.norm like '%' || folded || '%' then 100 else 0 end
             + case when (select bool_and(c.norm like '%' || k || '%')
                           from unnest(keep) k) then 60 else 0 end
             + coalesce((select max(40) from unnest(keep) k
                          where c.norm like '%' || k || '%'), 0)
             + coalesce((
                 select max(case when length(k) >= 3
                                 then public.letter_overlap(k, b.word) * 60
                                 else 0 end)
                   from unnest(keep) k
                   cross join lateral (
                     select ww as word
                       from unnest(string_to_array(c.norm, ' ')) ww
                      order by public.letter_overlap(k, ww) desc
                      limit 1
                   ) b
               ), 0)
           )::numeric as score
      from candidates c
  ), top as (
    -- Qualify the column: the function has an OUT parameter called score, so
    -- a bare max(score) is ambiguous at run time.
    select max(s.score) as best from scored s
  )
  select s.id, s.name, s.display_name, s.score
    from scored s, top t
   -- Half the best score keeps the row he meant and drops the noise the
   -- letter comparison lets in: «روابي» should answer with the ghee, not with
   -- every name that shares three letters with it.
   where s.score >= 45
     and s.score >= coalesce(t.best, 0) * 0.5
   -- Equal scores are the common case (every ghee ties on «سنمه»), so the
   -- shorter name wins: it is the plain product, not the one carrying four
   -- extra words.
   order by s.score desc,
            length(coalesce(s.display_name, s.name)) asc,
            s.stock desc,
            s.name
   limit greatest(1, least(coalesce(max_rows, 20), 50));
end;
$$;

comment on function public.search_products(text, text, int) is
  'Ranked product search for «اسأل عثمان» and the search box: normalised names, question words dropped, exact beats letter-similar. Returns the name in the asked language with the Arabic name as the fallback.';

grant execute on function public.search_products(text, text, int) to anon, authenticated;
