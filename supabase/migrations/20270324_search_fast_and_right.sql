-- 20270324_search_fast_and_right.sql
--
-- Two defects in the search behind «اسأل عثمان», both seen on the live shop:
--
-- 1. It is too slow to answer. Calling search_products on the live project with
--    the app's own anon key returns 57014 (statement timeout) for every
--    question. The cause is in the shape of the old query, not in the data:
--    the letter comparison ran once per (product × question word × product
--    word) — up to ~300k calls of letter_overlap, each of which splits a string
--    twice — over all 7,992 active rows. Nothing there can use an index:
--    `like '%…%'` never touches a btree, so the plan is a full scan with the
--    expensive work inside it.
--
--    The fix keeps the same ranking but makes the expensive part small: a
--    cheap gate first (plain substring and letter-signature comparisons, no
--    function calls per pair), then the letter comparison only on the rows
--    that survived the gate.
--
-- 2. It ranks the wrong row first. «جاموسي ٩٠٠ جرام» answered with
--    «17 جرام ماندولين», and «البيض بكام» answered with shampoo, because
--    a single matched word scored 40 and one letter-overlap of 1.0 added 60 —
--    the same 100 an exact phrase gets. So «جرام» alone tied with the product
--    name he asked for, and the shorter-name tie-break then handed first place
--    to the shortest junk row.
--
--    Three changes: Arabic-Indic digits fold to Western (he types «٩٠٠», the
--    catalog says «900»); the question words he actually types are dropped
--    («بكام» was not in the list, only «كام»); and a bare unit word («جرام»,
--    «كيلو») can no longer score as a word match — it adds a small bonus and
--    nothing else. A row matching every content word now always outranks a row
--    matching one.
--
-- Safe to re-run.

-- ── 1. one spelling for every name, digits included ────────────────────────

create or replace function public.arabic_norm(input text)
returns text
language sql
immutable
as $$
  select btrim(
    regexp_replace(
      translate(
        translate(
          lower(coalesce(input, '')),
          'ًٌٍَُِّْـ',
          ''
        ),
        'ىأإآة٠١٢٣٤٥٦٧٨٩',
        'ياااه0123456789'
      ),
      '\s+', ' ', 'g'
    )
  );
$$;

comment on function public.arabic_norm(text) is
  'The folding the app does before comparing names: ى→ي، أإآ→ا، ة→ه، ٠-٩→0-9، no harakat, no tatweel, one space.';

-- ── 2. a letter signature, so a swapped letter still finds the row ─────────
--
-- The old query caught «سنمه» against «سمنه» by comparing letters word by word
-- inside every row. Sorting each word's letters once, and storing that, gives
-- the same tolerance from a plain substring test: the two words have the same
-- letters, so the same signature.

create or replace function public.word_sig(input text)
returns text
language sql
immutable
as $$
  select coalesce(
    string_agg(
      (select string_agg(ch, '' order by ch)
         from regexp_split_to_table(w, '') ch),
      ' ' order by ord
    ),
    ''
  )
  from unnest(string_to_array(coalesce(input, ''), ' ')) with ordinality as t(w, ord);
$$;

comment on function public.word_sig(text) is
  'Each word of a normalised name with its letters sorted: «سنمه» and «سمنه» share one signature.';

alter table public.products add column if not exists name_sig text;

create or replace function public.set_name_norm()
returns trigger
language plpgsql
as $$
begin
  new.name_norm := public.arabic_norm(new.name);
  if tg_table_name = 'products' then
    new.name_sig := public.word_sig(new.name_norm);
  end if;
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

-- The digits rule changed the normalised form of every row that carries a
-- number, so every row is rewritten, not only the ones with a null norm.
update public.products set name_norm = public.arabic_norm(name);
update public.products set name_sig = public.word_sig(name_norm);
update public.categories set name_norm = public.arabic_norm(name);
update public.brands set name_norm = public.arabic_norm(name);

-- ── 3. the definite article is not part of the word ────────────────────────

create or replace function public.strip_al(word text)
returns text
language sql
immutable
as $$
  select case
           when length(coalesce(word, '')) >= 5 and left(word, 2) = 'ال'
             then substr(word, 3)
           else coalesce(word, '')
         end;
$$;

comment on function public.strip_al(text) is
  '«البيض» → «بيض», so a customer typing the article still finds the row. Short words are left alone.';

-- ── 4. the search itself ────────────────────────────────────────────────────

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
  content text[] := array[]::text[];
  units text[] := array[]::text[];
  stop text[] := array['اي','ايه','اى','اللي','اللى','موجوده','موجود','في','فيه',
                       'عندكم','عندك','عايز','عايزه','من','على','عن','هل','كام',
                       'بكام','بكم','بكامه','بسعر','سعر','سعره','السعر','ممكن',
                       'اكون','اجيب','محتاج','محتاجه','لو','سمحت','بليز','بعد'];
  unit_words text[] := array['جرام','جم','كيلو','ك','كجم','كيلوجرام','مل','ملل',
                            'لتر','علبه','عبوه','باكت','باكيت','قطعه','عدد','كيس',
                            'شريط','برطمان','زجاجه','عرض'];
  w text;
  v_floor numeric := 60;
begin
  if folded is null or folded = '' then
    return;
  end if;

  words := string_to_array(folded, ' ');
  foreach w in array words loop
    if length(w) > 0 and not (w = any(stop)) then
      if w = any(unit_words) then
        units := units || w;
      else
        content := content || w;
      end if;
    end if;
  end loop;

  -- Nothing but question words: ask for the whole phrase instead of giving up.
  if coalesce(array_length(content, 1), 0) = 0 then
    content := array[folded];
  end if;

  return query
  with q as (
    select content as content, units as units, folded as folded
  ), candidates as (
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
           -- Padded, so a word is matched where a word starts and «ابيض» no
           -- longer answers a question about «بيض».
           ' ' || coalesce(p.name_norm, public.arabic_norm(p.name)) as pnorm,
           coalesce(p.name_sig, public.word_sig(coalesce(p.name_norm, public.arabic_norm(p.name)))) as sig,
           coalesce(p.stock, 0)::numeric as stock
      from public.products p, q
     where coalesce(p.is_active, true)
       -- The gate: plain string tests, no function call per pair. A row is
       -- worth the letter comparison only if a word starts in it, or its
       -- letters are the same in another order.
       and (
         exists (
           select 1 from unnest(q.content) k
            where k <> ''
              and (   (' ' || coalesce(p.name_norm, public.arabic_norm(p.name))) like '% ' || k || '%'
                   or (' ' || coalesce(p.name_norm, public.arabic_norm(p.name))) like '% ' || public.strip_al(k) || '%'
                   or (length(k) >= 3
                       and coalesce(p.name_sig, public.word_sig(coalesce(p.name_norm, public.arabic_norm(p.name))))
                             like '%' || public.word_sig(k) || '%')
                  )
         )
         or exists (
           select 1 from unnest(q.units) u where u <> ''
            and (' ' || coalesce(p.name_norm, public.arabic_norm(p.name))) like '% ' || u || '%'
         )
       )
  ), scored as (
    select c.id,
           c.name,
           c.display_name,
           c.stock,
           (
             case when c.pnorm like '% ' || (select folded from q) || '%' then 100 else 0 end
             + case when (select bool_and(c.pnorm like '% ' || k || '%'
                                          or c.pnorm like '% ' || public.strip_al(k) || '%')
                           from unnest((select content from q)) k) then 60 else 0 end
             + coalesce((select max(40) from unnest((select content from q)) k
                          where c.pnorm like '% ' || k || '%'
                             or c.pnorm like '% ' || public.strip_al(k) || '%'), 0)
             -- A unit word says how much, not what: it can add to a row that
             -- already matched, and on its own it stays far under the floor.
             + coalesce((select max(10) from unnest((select units from q)) u
                          where c.pnorm like '% ' || u || '%'), 0)
             + coalesce((select max(10) from unnest((select units from q)) u
                          where c.pnorm like '% ' || public.strip_al(u) || '%'), 0)
             -- The letter comparison is a fallback for a word that did not
             -- match at all (a swapped letter), not a bonus on top of a match:
             -- otherwise «بالبيض» outscored «بيض» and the shampoo beat the eggs.
             -- It runs only on the rows the gate admitted.
             + coalesce((
                 select max(case when length(k) >= 3
                                 then public.letter_overlap(k, b.word) * 60
                                 else 0 end)
                   from unnest((select content from q)) k
                   cross join lateral (
                     select ww as word
                       from unnest(string_to_array(c.norm, ' ')) ww
                      order by public.letter_overlap(k, ww) desc
                      limit 1
                   ) b
                  where not (c.pnorm like '% ' || k || '%'
                             or c.pnorm like '% ' || public.strip_al(k) || '%')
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
   -- letter comparison lets in.
   where s.score >= v_floor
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
  'Ranked product search for «اسأل عثمان» and the search box: normalised names with digits folded, question words dropped, unit words kept out of the name match, word starts rather than raw substrings, exact beats letter-similar, and the expensive comparison runs only on the rows the cheap gate admits.';

revoke all privileges on function public.search_products(text, text, int)
  from public;
grant execute on function public.search_products(text, text, int) to anon, authenticated;
