-- 20270329_search_families.sql
--
-- A customer asks for a product by the word he uses; the catalogue was written
-- by whoever put the shelf together. The two are often different words for the
-- same thing, and no amount of letter matching bridges that: «رز» is in the
-- catalogue as rosemary, rice is «ارز».
--
-- So: a small map from the customer's word to the words the catalogue actually
-- uses, and the search treats every member of a family as the same word. It
-- also holds two-word phrases, so «جبنة رومي» can be read as the cheese that
-- is named «رومي» and not as a pie that happens to carry both words.
--
-- Seeded from this catalogue, not a generic list: every row below was counted
-- against the 7,992 live names before it was written, and the count is in the
-- comment. Terms and members are stored in arabic_norm form (ة→ه، ى→ي،
-- أإآ→ا), because that is what the search compares against.
--
-- Four things here are not the map, and each was measured on the 66 questions:
--
--   * «خلة بذر» used to answer «خل», because a word is matched where a word
--     starts. A name carrying the word whole now outranks one that only
--     carries it at the start of a longer word.
--   * «بالملح» is how the customer says it and «الملح» is how the shelf says
--     it. The article is now taken off both sides, not just the query's.
--   * His own word beats the catalogue's word for it: asking for فراخ puts
--     «فراخ بهارات» above «دجاج مرقه» even though the map says both are
--     chicken.
--   * The letter comparison is a rescue for a row that matched nothing, not a
--     second opinion on a row that already holds half the question. Half an
--     answer still beats nothing: «عسل ابيض» finds the honey by the word it
--     begins with even when no jar says ابيض.
--
-- Everything else is 20270328: the stems, the lead bonus, the gate, the unit
-- words, floor 60, the half-of-best cut, the shorter-name tie-break. Safe to
-- re-run, and it must land after 20270328.

-- ── the map ────────────────────────────────────────────────────────────────

create table if not exists public.search_family (
  term    text primary key,   -- what the customer types, in arabic_norm form
  members text[] not null     -- what the catalogue calls it
);

comment on table public.search_family is
  'Customer word -> the words this catalogue uses for it. Read by search_products only; never written by a client.';

insert into public.search_family (term, members) values
  -- الأرز مكتوب «ارز» (49) — و«رز» وحدها في الكتالوج ورق شجر (2)، فمش عضو هنا.
  ('رز',       array['ارز']),
  -- المكرونة مكتوبة «مكرونه» (99).
  ('معكرونه',  array['معكرونه', 'مكرونه']),
  -- الباذنجان مكتوب «باذنجان» (4).
  ('بتنجان',   array['بتنجان', 'باذنجان']),
  -- الدقيق مكتوب «دقيق» (36) و«طحين» لا يوجد.
  ('طحين',     array['طحين', 'دقيق']),
  -- المياه مكتوبة «مياه» (33).
  ('ميه',      array['ميه', 'مياه']),
  -- الطماطم مكتوبة «طماطم» (42).
  ('طماطه',    array['طماطه', 'طماطم']),
  -- الكوسة مكتوبة «كوسه» (1).
  ('كوسا',     array['كوسا', 'كوسه']),
  -- البرتقال مكتوب «برتقال» (68).
  ('برتقان',   array['برتقان', 'برتقال']),
  -- المانجا مكتوبة «مانجا» (9).
  ('مانجو',    array['مانجو', 'مانجا']),
  -- الزبادي مكتوب «زبادي» (122) و«روب» لا يوجد.
  ('روب',      array['روب', 'زبادي']),
  -- التمر مكتوب «تمر» (56) و«بلح» (15) في الكتالوج للصنفين.
  ('بلح',      array['بلح', 'تمر']),
  ('تمر',      array['تمر', 'بلح']),
  -- الفراخ مكتوبة «فراخ» (47) و«دجاج» (39) للصنفين.
  ('فراخ',     array['فراخ', 'دجاج']),
  ('دجاج',     array['دجاج', 'فراخ']),
  -- العيش مكتوب «عيش» (9) و«خبز» (29).
  ('عيش',      array['عيش', 'خبز']),
  ('خبز',      array['خبز', 'عيش']),
  -- الشيبسي مكتوب «شيبسي» (106) و«شيبس» (58).
  ('شيبسي',    array['شيبسي', 'شيبس']),
  -- اللبن مكتوب «لبن» (53) و«حليب» (64).
  ('لبن',      array['لبن', 'حليب']),
  ('حليب',     array['حليب', 'لبن']),
  -- اللبنة مكتوبة «لبنه» — و«لبن» وحدها لا تصل إليها لأن الكلمة أطول.
  ('لبنه',     array['لبنه', 'لبن']),
  -- اللحمة مكتوبة «لحمه» (21) و«لحم» (17).
  ('لحمه',     array['لحمه', 'لحم']),
  -- البيض في الكتالوج اسمين بس: «بالعدد بيض أحمر» و«بالعدد بيض بلدي».
  -- كل اللي فيه «بيض» غيره شيكولاتة وبيض تيكا (٢١ صنف)، فالكلمة لوحدها
  -- مش عضو هنا — الدكان بيسمي البيض «بالعدد».
  ('بيض',      array['بالعدد بيض']),
  ('بيضه',     array['بالعدد بيض']),
  -- البطاطس مكتوبة «بطاطس» (23) و«بطاطا» (5).
  ('بطاطا',    array['بطاطا', 'بطاطس']),
  -- الجبنة الرومي: مفيش صنف اسمه «جبنة رومي»، الجبنة اسمها «رومي» (28).
  -- العبارة كلها كلمة واحدة، فالاسم اللي بيبدأ بـ«رومي» هو الجبنة نفسها.
  ('جبنه رومي', array['رومي']),
  -- اللحمة المفرومة مكتوبة «مفروم» (9) — مفيش صنف فيه «لحمه مفرومه».
  ('لحمه مفرومه', array['مفروم']),
  -- العسل مكتوب «عسل» (53)؛ «ابيض» وصف من عند العميل.
  ('عسل ابيض', array['عسل']),
  -- الحلاوة الطحينية مكتوبة «حلاوه» (50).
  ('حلاوه طحينيه', array['حلاوه'])
on conflict (term) do update set members = excluded.members;

revoke all on table public.search_family from public, anon, authenticated, service_role;

-- ── the article, from either side ──────────────────────────────────────────

-- «البيض» → «بيض» is 20270324. This adds the preposition that carries it,
-- because «بالملح» is how a customer says it and «الملح» is how the shelf says
-- it, and neither is a prefix of the other.
create or replace function public.strip_al(word text)
returns text
language sql
immutable
as $$
  select case
           when coalesce(word, '') = '' then ''
           when length(word) >= 5 and left(word, 2) = 'ال' then substr(word, 3)
           when length(word) >= 6 and left(word, 3) in ('بال', 'وال', 'كال') then substr(word, 4)
           when length(word) >= 5 and left(word, 2) = 'لل' then substr(word, 3)
           else coalesce(word, '')
         end;
$$;

comment on function public.strip_al(text) is
  '«البيض» → «بيض» and «بالملح» → «ملح», so a customer typing the article or the preposition still finds the row. Short words are left alone.';

-- ── the two word tests, in one place ───────────────────────────────────────

-- A word is hit where a word starts: «ابيض» must not answer «بيض». The two
-- fallbacks are the ال prefix and the family ending (جاموسي / جاموسى / جاموسة).
create or replace function public.search_word_hit(pnorm text, w text)
returns boolean
language sql
immutable
as $$
  select coalesce(pnorm, '') like '% ' || w || '%'
      or coalesce(pnorm, '') like '% ' || public.strip_al(w) || '%'
      or (length(w) >= 4 and right(w, 1) in ('ه', 'ي')
          and coalesce(pnorm, '') like '% ' || left(w, length(w) - 1) || '%')
$$;

-- The same word, whole: the name carries «خل», not «خلة». It is the same
-- word the match used, so «البيض» is tested as «بيض» here too — otherwise the
-- eggs that carry بيض whole never earn the whole-word bonus and a toy named
-- «بيضة» wins on the lead instead.
create or replace function public.search_word_exact(pnorm text, w text)
returns boolean
language sql
immutable
as $$
  select coalesce(pnorm, '') like '% ' || w || ' %'
      or right(coalesce(pnorm, ''), length(w) + 1) = ' ' || w
      or coalesce(pnorm, '') like '% ' || public.strip_al(w) || ' %'
      or right(coalesce(pnorm, ''), length(public.strip_al(w)) + 1) = ' ' || public.strip_al(w)
      or (length(w) >= 4 and right(w, 1) in ('ه', 'ي')
          and (   coalesce(pnorm, '') like '% ' || left(w, length(w) - 1) || ' %'
               or right(coalesce(pnorm, ''), length(left(w, length(w) - 1)) + 1)
                    = ' ' || left(w, length(w) - 1)))
$$;

-- Does the name begin with this word? 2 when it begins with the word itself,
-- 1 when it begins with the same word in another ending (جاموسي / جاموسة),
-- 0 when it only begins with a longer word that starts the same way: a toy
-- called «بيضة» is not eggs, so «بيض» cannot take the lead there.
create or replace function public.search_word_lead(pnorm text, w text)
returns int
language sql
immutable
as $$
  with f as (select split_part(ltrim(coalesce(pnorm, '')), ' ', 1) as fw)
  select case
           when f.fw = w or f.fw = public.strip_al(w) then 2
           when length(w) >= 4 and right(w, 1) in ('ه', 'ي')
                and (   f.fw = left(w, length(w) - 1)
                     or (length(f.fw) >= 4 and right(f.fw, 1) in ('ه', 'ي')
                         and left(f.fw, length(f.fw) - 1) = left(w, length(w) - 1)))
             then 1
           else 0
         end
    from f
$$;

-- ── the search itself ──────────────────────────────────────────────────────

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
  -- One requirement per thing the customer asked for; each requirement is a
  -- set of words, any one of which satisfies it.
  v_req_ix int[] := array[]::int[];
  v_mem text[] := array[]::text[];
  v_nreq int := 0;
  v_phrase_mapped boolean := false;
  v_lead text;
  v_i int;
  v_phrase text;
  v_members text[];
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

  -- Requirements. A two-word phrase the map knows is one requirement, not two
  -- words that both have to appear; anything else is a word plus its family.
  v_i := 1;
  while v_i <= coalesce(array_length(v_content, 1), 0) loop
    v_phrase := null;
    v_members := null;
    if v_i < coalesce(array_length(v_content, 1), 0) then
      v_phrase := v_content[v_i] || ' ' || v_content[v_i + 1];
      select f.members into v_members
        from public.search_family f where f.term = v_phrase;
    end if;
    if v_members is not null then
      v_nreq := v_nreq + 1;
      foreach v_w in array v_members loop
        v_req_ix := v_req_ix || v_nreq;
        v_mem := v_mem || v_w;
      end loop;
      -- Both words of the phrase belong to this one requirement.
      -- The catalogue does not call it by this phrase, so a name carrying the
      -- phrase is not more exact than the name that is the thing: «فطيره
      -- برانش جبنه رومى» must not outrank «رومى جبنة وسط».
      v_phrase_mapped := true;
      v_i := v_i + 2;
    else
      v_nreq := v_nreq + 1;
      v_members := null;
      -- The map replaces the word, it does not add to it: when the catalogue
      -- does not call the thing by this word, a row carrying the word is
      -- something else. «رز» is rosemary here, so rice must come from «ارز»
      -- alone; a family that should still match its own word lists it.
      select f.members into v_members
        from public.search_family f
       where f.term = v_content[v_i]
          or f.term = public.strip_al(v_content[v_i])
       limit 1;
      if v_members is null then
        v_req_ix := v_req_ix || v_nreq;
        v_mem := v_mem || v_content[v_i];
      else
        foreach v_w in array v_members loop
          v_req_ix := v_req_ix || v_nreq;
          v_mem := v_mem || v_w;
        end loop;
      end if;
      v_i := v_i + 1;
    end if;
  end loop;

  -- What the name should begin with: the first thing he asked for.
  v_lead := v_mem[1];

  return query
  with reqs as (
    select * from unnest(v_req_ix, v_mem) as t(req_ix, member)
  ), normed as (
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
           ' ' || coalesce(p.name_norm, public.arabic_norm(p.name)) as pnorm,
           coalesce(p.name_sig, public.word_sig(coalesce(p.name_norm, public.arabic_norm(p.name)))) as sig,
           coalesce(p.stock, 0)::numeric as stock
      from public.products p
     where coalesce(p.is_active, true)
  ), candidates as (
    select n.id,
           n.name,
           n.display_name,
           n.norm,
           n.pnorm,
           n.stock,
           -- The name as it is, and the same name with its ال taken off, so
           -- «بالملح» reaches «الملح» without a second pass over the table.
           n.pnorm || replace(n.pnorm, ' ال', ' ') as pboth
      from normed n
     -- The gate: plain string tests, no function call per pair. A row is worth
     -- the letter comparison only if a word starts in it, or its letters are
     -- the same in another order.
     where exists (
             select 1 from reqs r
              where r.member <> ''
                and (   (n.pnorm || replace(n.pnorm, ' ال', ' ')) like '% ' || r.member || '%'
                     or (n.pnorm || replace(n.pnorm, ' ال', ' ')) like '% ' || public.strip_al(r.member) || '%'
                     or (length(r.member) >= 4 and right(r.member, 1) in ('ه', 'ي')
                         and (n.pnorm || replace(n.pnorm, ' ال', ' '))
                               like '% ' || left(r.member, length(r.member) - 1) || '%')
                     or (length(r.member) >= 3
                         and n.sig like '%' || public.word_sig(r.member) || '%')
                    )
           )
        or exists (
             select 1 from unnest(v_units) u
              where u <> '' and n.pnorm like '% ' || u || '%'
           )
  ), scored as (
    select c.id,
           c.name,
           c.display_name,
           c.stock,
           c.norm,
           c.pnorm,
           c.pboth,
           (select count(distinct r.req_ix) from reqs r
             where public.search_word_hit(c.pboth, r.member)) as hit,
           (select count(distinct r.req_ix) from reqs r
             where public.search_word_exact(c.pboth, r.member)) as hit_exact,
           -- How strongly the name begins with the first thing he asked for:
           -- the word itself, the same word in another ending, or not at all.
           greatest(public.search_word_lead(c.pnorm, v_lead),
                    coalesce((select max(public.search_word_lead(c.pnorm, r.member))
                                from reqs r where r.req_ix = 1), 0)) as lead_lvl
      from candidates c
  ), ranked as (
    select s.id,
           s.name,
           s.display_name,
           s.stock,
           (
             case when not v_phrase_mapped
                   and s.pnorm like '% ' || v_folded || '%' then 100 else 0 end
             -- Every word present is 60; every word present AND the name
             -- beginning with the first of them is 100, because that is the
             -- product rather than a product with it inside. The bonus rides
             -- on a full match only, so a row that starts with one word and
             -- misses the others cannot climb over the row he meant.
             + case when s.hit >= v_nreq
                    then case s.lead_lvl when 2 then 100 when 1 then 80 else 60 end
                    else 0 end
             + case when s.hit > 0 then 40 else 0 end
             -- Half an answer still beats nothing: «عسل ابيض» finds the honey
             -- by the word it begins with even when no jar says ابيض.
             + case when s.hit < v_nreq and s.lead_lvl >= 1 then 20 else 0 end
             -- His own word beats the catalogue's word for it: «فراخ بهارات»
             -- over «دجاج مرقه» when he asked for فراخ, even though the map
             -- says both mean chicken.
             + case when exists (select 1 from reqs r
                                  where r.member = any(v_content)
                                    and public.search_word_hit(s.pboth, r.member))
                    then 10 else 0 end
             -- Every word whole, not just at the start of a longer word:
             -- «خل هاينز» over «خلة بذر». Heavy enough that a name carrying
             -- the word whole beats a name that merely begins with a longer
             -- word built on it.
             + case when s.hit >= v_nreq and s.hit_exact >= v_nreq then 40 else 0 end
             -- A unit word says how much, not what: it can add to a row that
             -- already matched, and on its own it stays far under the floor.
             + coalesce((select max(10) from unnest(v_units) u
                          where s.pboth like '% ' || u || '%'), 0)
             + coalesce((select max(10) from unnest(v_units) u
                          where s.pboth like '% ' || public.strip_al(u) || '%'), 0)
             -- The letter comparison is a fallback for a word that did not
             -- match at all (a swapped letter), not a bonus on top of a match,
             -- and not a second opinion on a row that already holds half the
             -- question.
             + coalesce((
                 select max(case when length(k) >= 3
                                 then public.letter_overlap(k, b.word) * 60
                                 else 0 end)
                   from unnest(v_content) k
                   cross join lateral (
                     select ww as word
                       from unnest(string_to_array(s.norm, ' ')) ww
                      order by public.letter_overlap(k, ww) desc
                      limit 1
                   ) b
                  where s.hit = 0
               ), 0)
           )::numeric as score
      from scored s
  ), top as (
    -- Qualified: the function has an OUT parameter called score, so a bare
    -- max(score) is ambiguous at run time.
    select max(r.score) as best from ranked r
  )
  select r.id, r.name, r.display_name, r.score
    from ranked r, top t
   -- Half the best score keeps the row he meant and drops the noise the
   -- letter comparison lets in.
   where r.score >= v_floor
     and r.score >= coalesce(t.best, 0) * 0.5
   -- Equal scores are the common case (every ghee ties on «سنمه»), so the
   -- shorter name wins: it is the plain product, not the one carrying four
   -- extra words.
   order by r.score desc,
            length(coalesce(r.display_name, r.name)) asc,
            r.stock desc,
            r.name
   limit greatest(1, least(coalesce(max_rows, 20), 50));

end;
$$;

comment on function public.search_products(text, text, int) is
  'Ranked product search for «اسأل عثمان» and the search box: the customer''s word is read through search_family, then normalised names with digits folded, question words dropped, unit words kept out of the name match, word starts rather than raw substrings, whole words over word starts, exact beats letter-similar, and the expensive comparison runs only on the rows the cheap gate admits. Every variable is v_-prefixed so no column can shadow one.';

revoke all privileges on function public.search_products(text, text, int)
  from public;
grant execute on function public.search_products(text, text, int) to anon, authenticated;
