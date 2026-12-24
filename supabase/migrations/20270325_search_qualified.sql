-- 20270325_search_qualified.sql
--
-- 20270324 put search_products on live and it answered every question with
-- 400 / 42702 «column reference "folded" is ambiguous». The cause is a
-- PL/pgSQL variable sharing its name with a column of the CTE it also reads
-- from: `folded`, `content` and `units` were declared as variables and the
-- scoring subqueries then selected the bare names out of the CTE. Postgres
-- refuses to guess which one was meant.
--
-- The fix is not to rename one of them. Every variable now carries a `v_`
-- prefix so it cannot collide with a column of any table the function reads,
-- the CTE that only existed to carry those three values is gone, and every
-- column in the query is written with its table or alias in front. The
-- function body has no bare identifier left that could resolve to a variable:
--
--   v_folded, v_words, v_content, v_units, v_stop, v_unit_words, v_w, v_floor
--
-- The scoring is unchanged from 20270324, which is what the six questions were
-- designed against: a word match on a word start, a unit word that can only
-- add a little, the letter comparison as a fallback for a word that did not
-- match at all, floor 60, half of the best, shorter name first.
--
-- Safe to re-run. Applies on top of 20270324; it replaces the function only.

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
  v_folded text := public.arabic_norm(q);
  v_words text[];
  v_content text[] := array[]::text[];
  v_units text[] := array[]::text[];
  v_stop text[] := array['اي','ايه','اى','اللي','اللى','موجوده','موجود','في','فيه',
                         'عندكم','عندك','عايز','عايزه','من','على','عن','هل','كام',
                         'بكام','بكم','بكامه','بسعر','سعر','سعره','السعر','ممكن',
                         'اكون','اجيب','محتاج','محتاجه','لو','سمحت','بليز','بعد'];
  v_unit_words text[] := array['جرام','جم','كيلو','ك','كجم','كيلوجرام','مل','ملل',
                              'لتر','علبه','عبوه','باكت','باكيت','قطعه','عدد','كيس',
                              'شريط','برطمان','زجاجه','عرض'];
  v_w text;
  v_floor numeric := 60;
begin
  if v_folded is null or v_folded = '' then
    return;
  end if;

  v_words := string_to_array(v_folded, ' ');
  foreach v_w in array v_words loop
    if length(v_w) > 0 and not (v_w = any(v_stop)) then
      if v_w = any(v_unit_words) then
        v_units := v_units || v_w;
      else
        v_content := v_content || v_w;
      end if;
    end if;
  end loop;

  -- Nothing but question words: ask for the whole phrase instead of giving up.
  if coalesce(array_length(v_content, 1), 0) = 0 then
    v_content := array[v_folded];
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
           -- Padded, so a word is matched where a word starts and «ابيض» no
           -- longer answers a question about «بيض».
           ' ' || coalesce(p.name_norm, public.arabic_norm(p.name)) as pnorm,
           coalesce(p.name_sig, public.word_sig(coalesce(p.name_norm, public.arabic_norm(p.name)))) as sig,
           coalesce(p.stock, 0)::numeric as stock
      from public.products p
     where coalesce(p.is_active, true)
       -- The gate: plain string tests, no function call per pair. A row is
       -- worth the letter comparison only if a word starts in it, or its
       -- letters are the same in another order.
       and (
         exists (
           select 1 from unnest(v_content) k
            where k <> ''
              and (   (' ' || coalesce(p.name_norm, public.arabic_norm(p.name))) like '% ' || k || '%'
                   or (' ' || coalesce(p.name_norm, public.arabic_norm(p.name))) like '% ' || public.strip_al(k) || '%'
                   or (length(k) >= 3
                       and coalesce(p.name_sig, public.word_sig(coalesce(p.name_norm, public.arabic_norm(p.name))))
                             like '%' || public.word_sig(k) || '%')
                  )
         )
         or exists (
           select 1 from unnest(v_units) u
            where u <> ''
              and (' ' || coalesce(p.name_norm, public.arabic_norm(p.name))) like '% ' || u || '%'
         )
       )
  ), scored as (
    select c.id,
           c.name,
           c.display_name,
           c.stock,
           (
             case when c.pnorm like '% ' || v_folded || '%' then 100 else 0 end
             + case when (select bool_and(c.pnorm like '% ' || k || '%'
                                          or c.pnorm like '% ' || public.strip_al(k) || '%')
                           from unnest(v_content) k) then 60 else 0 end
             + coalesce((select max(40) from unnest(v_content) k
                          where c.pnorm like '% ' || k || '%'
                             or c.pnorm like '% ' || public.strip_al(k) || '%'), 0)
             -- A unit word says how much, not what: it can add to a row that
             -- already matched, and on its own it stays far under the floor.
             + coalesce((select max(10) from unnest(v_units) u
                          where c.pnorm like '% ' || u || '%'), 0)
             + coalesce((select max(10) from unnest(v_units) u
                          where c.pnorm like '% ' || public.strip_al(u) || '%'), 0)
             -- The letter comparison is a fallback for a word that did not
             -- match at all (a swapped letter), not a bonus on top of a match.
             -- It runs only on the rows the gate admitted.
             + coalesce((
                 select max(case when length(k) >= 3
                                 then public.letter_overlap(k, b.word) * 60
                                 else 0 end)
                   from unnest(v_content) k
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
    -- Qualified: the function has an OUT parameter called score, so a bare
    -- max(score) is ambiguous at run time.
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
  'Ranked product search for «اسأل عثمان» and the search box: normalised names with digits folded, question words dropped, unit words kept out of the name match, word starts rather than raw substrings, exact beats letter-similar, and the expensive comparison runs only on the rows the cheap gate admits. Every variable is v_-prefixed so no column can shadow one.';

revoke all privileges on function public.search_products(text, text, int)
  from public;
grant execute on function public.search_products(text, text, int) to anon, authenticated;
