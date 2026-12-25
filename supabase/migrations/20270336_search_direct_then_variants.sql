-- 20270336_search_direct_then_variants.sql
--
-- The shape the owner asked for, in his own words: the thing itself first, its
-- real variants (the carton, the pack, the other unit) next, and anything that
-- only happens to contain the word last. He was explicit that this is not
-- about eggs: «بتكلم على حاجات كتير قوي».
--
-- What decides "the thing itself" is the shelf, not the name: the product's
-- category carrying his word. «بالعدد بيض بلدي» sits in the eggs category, so
-- it is the eggs; «بيض ماكس تويز» only has the word in its name and sits with
-- the toys, so it can no longer lead the answer. A name that matches every
-- word he said still beats a name that matches half of it, and the tier only
-- decides between rows that already answer the question.
--
-- This file carries the carton work from 20270335 as well, so it can be
-- applied on its own; applied after 20270335 it simply replaces it.
--
-- Safe to re-run: the function is dropped and rebuilt whole.

-- The result gains two columns, so the old signature has to go first.
drop function if exists public.search_products(text, text, int);

-- The result gains two columns, so the old signature has to go first.
drop function if exists public.search_products(text, text, int);

create or replace function public.search_products(
  q text,
  lang text default 'ar',
  max_rows int default 20
)
returns table (
  id text,
  name text,
  display_name text,
  score numeric,
  -- The unit the customer named, when the product is sold in it: the carton
  -- is a unit of this product, not a second catalogue row, so the answer says
  -- which unit answered and what it costs.
  unit_label text,
  unit_price numeric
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
                              'شريط','برطمان','زجاجه','عرض',
                              -- The carton is a real second unit on these
                              -- products (unit2_label), so it says how much,
                              -- not what: it must not become a name
                              -- requirement no product can satisfy.
                              'كرتونه','كرتونة','كرتون','كراتين'];
  -- One requirement per thing the customer asked for; each requirement is a
  -- set of words, any one of which satisfies it.
  v_req_ix int[] := array[]::int[];
  v_mem text[] := array[]::text[];
  v_nreq int := 0;
  v_phrase_mapped boolean := false;
  v_lead text;
  v_i int;
  v_prefix text;
  v_where text;
  v_ids text[] := array[]::text[];
  v_patterns text[] := array[]::text[];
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

  -- ── a word nobody carries must not empty the answer ────────────────────
  -- «بيض ابيض»: no name carries «ابيض» as a word (and it must not, or every
  -- white soap and white vinegar becomes an egg), so requiring both words
  -- answers nothing. A requirement whose words have no hit at all is dropped
  -- and the rest of the question answers, ranked below any full match because
  -- the scoring below is untouched. A question whose words all hit keeps every
  -- requirement, so an exact search is never widened into unrelated rows.
  if v_nreq > 1 then
    declare
      v_rq int;
      v_k int;
      v_hit boolean;
      v_pat text;
      v_alive int[] := '{}';
      v_keep_ix int[] := '{}';
      v_keep_mem text[] := '{}';
      v_new int;
    begin
      for v_rq in 1..v_nreq loop
        v_hit := false;
        v_k := 1;
        while v_k <= coalesce(array_length(v_mem, 1), 0) and not v_hit loop
          if v_req_ix[v_k] = v_rq then
            v_pat := public.strip_al(v_mem[v_k]);
            if length(v_pat) >= 2 then
              execute 'select exists (select 1 from public.product_search_terms t '
                      || 'where t.term like ' || quote_literal(v_pat || '%') || ')'
                into v_hit;
              if not v_hit and length(v_pat) >= 4
                 and right(v_pat, 1) in ('ه', 'ي') then
                execute 'select exists (select 1 from public.product_search_terms t '
                        || 'where t.term like '
                        || quote_literal(left(v_pat, length(v_pat) - 1) || '%') || ')'
                  into v_hit;
              end if;
            end if;
          end if;
          v_k := v_k + 1;
        end loop;
        if v_hit then
          v_alive := v_alive || v_rq;
        end if;
      end loop;

      -- Nothing alive, or everything alive: leave the question exactly as it
      -- was. Only a partial drop changes it.
      if coalesce(array_length(v_alive, 1), 0) > 0
         and array_length(v_alive, 1) < v_nreq then
        v_new := 0;
        for v_rq in 1..v_nreq loop
          if v_rq = any(v_alive) then
            v_new := v_new + 1;
            for v_k in 1..coalesce(array_length(v_mem, 1), 0) loop
              if v_req_ix[v_k] = v_rq then
                v_keep_ix := v_keep_ix || v_new;
                v_keep_mem := v_keep_mem || v_mem[v_k];
              end if;
            end loop;
          end if;
        end loop;
        v_req_ix := v_keep_ix;
        v_mem := v_keep_mem;
        v_nreq := v_new;
      end if;
    end;
  end if;

  -- ── who is worth scoring ────────────────────────────────────────────────
  -- The prefixes the index is asked for: each family word, article taken off,
  -- and its stem when it has a family ending. Literal patterns, because a
  -- parameterised LIKE cannot use a btree.
  foreach v_w in array v_mem loop
    v_prefix := public.strip_al(v_w);
    if length(v_prefix) >= 2 then
      v_patterns := v_patterns || v_prefix;
    end if;
    if length(v_prefix) >= 4 and right(v_prefix, 1) in ('ه', 'ي') then
      v_patterns := v_patterns || left(v_prefix, length(v_prefix) - 1);
    end if;
  end loop;

  if coalesce(array_length(v_patterns, 1), 0) > 0 then
    select string_agg('t.term like ' || quote_literal(p || '%'), ' or ')
      into v_where
      from unnest(v_patterns) p;
    execute 'select array_agg(distinct t.product_id)
               from public.product_search_terms t
              where ' || v_where
      into v_ids;
  end if;

  -- Nothing by name at all: fall back to the letter signature, which is what
  -- rescues a swapped letter («سنمه» → «سمنة»). It scans, so it runs only
  -- when the index found nothing.
  if coalesce(array_length(v_ids, 1), 0) = 0 then
    select string_agg('coalesce(p.name_sig, '''') like '
                      || quote_literal('%' || public.word_sig(k) || '%'), ' or ')
      into v_where
      from unnest(v_content) k
     where length(k) >= 3;
    if v_where is not null then
      execute 'select array_agg(p.id::text) from public.products p where ' || v_where
        into v_ids;
    end if;
  end if;

  if coalesce(array_length(v_ids, 1), 0) = 0 then
    return;
  end if;

  return query
  with reqs as (
    select * from unnest(v_req_ix, v_mem) as t(req_ix, member)
  ), cand as (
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
           -- The name as it is, and the same name with its ال taken off, so
           -- «بالملح» reaches «الملح». Computed for the short list only.
           ' ' || coalesce(p.name_norm, public.arabic_norm(p.name))
               || replace(' ' || coalesce(p.name_norm, public.arabic_norm(p.name)), ' ال', ' ')
             as pboth,
           coalesce(p.stock, 0)::numeric as stock,
           public.arabic_norm(coalesce(c.name, '')) as cat_norm,
           public.arabic_norm(coalesce(p.unit2_label, '')) as u2_norm,
           public.arabic_norm(coalesce(p.unit3_label, '')) as u3_norm,
           p.unit2_label,
           p.unit2_price,
           p.unit3_label,
           p.unit3_price
      from public.products p
      left join public.categories c on c.id = p.category_id
     where p.id = any(v_ids)
       and coalesce(p.is_active, true)
  ), scored as (
    select c.id,
           c.name,
           c.display_name,
           c.stock,
           c.norm,
           c.pnorm,
           c.pboth,
           c.cat_norm,
           c.u2_norm,
           c.u3_norm,
           c.unit2_label,
           c.unit2_price,
           c.unit3_label,
           c.unit3_price,
           (select count(distinct r.req_ix) from reqs r
             where public.search_word_hit(c.pboth, r.member)) as hit,
           (select count(distinct r.req_ix) from reqs r
             where public.search_word_exact(c.pboth, r.member)) as hit_exact,
           -- Does the shelf itself call this the thing he asked for? «بيض» is
           -- a category, so the eggs belong to it; «بيض ماكس تويز» merely has
           -- the word in its name and sits in the toys.
           (select count(distinct r.req_ix) from reqs r
             where public.search_word_hit(' ' || c.cat_norm, r.member)) as cat_hit,
           -- How strongly the name begins with the first thing he asked for:
           -- the word itself, the same word in another ending, or not at all.
           greatest(public.search_word_lead(c.pnorm, v_lead),
                    coalesce((select max(public.search_word_lead(c.pnorm, r.member))
                                from reqs r where r.req_ix = 1), 0)) as lead_lvl
      from cand c
  ), ranked as (
    select
           -- The shape he asked for, for every query and not just eggs:
           -- 1 the thing itself (the shelf's own word for it),
           -- 2 a real variant of it (same word in the name, another unit),
           -- 3 something that only happens to contain the word.
           case
             when s.hit >= v_nreq and s.cat_hit > 0 then 1
             when s.hit >= v_nreq then 2
             else 3
           end as tier,
           s.id,
           s.name,
           s.display_name,
           s.stock,
           s.u2_norm,
           s.u3_norm,
           s.unit2_label,
           s.unit2_price,
           s.unit3_label,
           s.unit3_price,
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
             -- The carton he asked for is a unit on the row, so a product
             -- sold by the carton answers «كرتونة بيض» ahead of the same eggs
             -- sold loose. 35 is enough to lead the loose rows and not enough
             -- to climb over a row whose name carries his words whole.
             + case when exists (
                   select 1 from unnest(v_units) u
                    where length(u) >= 3
                      and (s.u2_norm like '%' || u || '%'
                           or s.u3_norm like '%' || u || '%')
                 ) then 35 else 0 end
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
  select r.id, r.name, r.display_name, r.score,
         case
           when exists (select 1 from unnest(v_units) u
                         where length(u) >= 3
                           and r.u2_norm like '%' || u || '%')
             then r.unit2_label
           when exists (select 1 from unnest(v_units) u
                         where length(u) >= 3
                           and r.u3_norm like '%' || u || '%')
             then r.unit3_label
           else null
         end as unit_label,
         case
           when exists (select 1 from unnest(v_units) u
                         where length(u) >= 3
                           and r.u2_norm like '%' || u || '%')
             then r.unit2_price
           when exists (select 1 from unnest(v_units) u
                         where length(u) >= 3
                           and r.u3_norm like '%' || u || '%')
             then r.unit3_price
           else null
         end as unit_price
    from ranked r, top t
   -- Half the best score keeps the row he meant and drops the noise the
   -- letter comparison lets in.
   where r.score >= v_floor
     and r.score >= coalesce(t.best, 0) * 0.5
   -- Equal scores are the common case (every ghee ties on «سنمه»), so the
   -- shorter name wins: it is the plain product, not the one carrying four
   -- extra words.
   order by r.tier asc,
            r.score desc,
            length(coalesce(r.display_name, r.name)) asc,
            r.stock desc,
            r.name
   limit greatest(1, least(coalesce(max_rows, 20), 50));

end;
$$;

comment on function public.search_products(text, text, int) is
  'Ranked product search for «اسأل عثمان» and the search box: the customer''s word is read through search_family, then normalised names with digits folded, question words dropped, unit words kept out of the name match, a product sold by the unit the customer named ranked ahead of the same product sold loose, word starts rather than raw substrings, whole words over word starts, exact beats letter-similar, and the expensive comparison runs only on the rows the cheap gate admits.';

revoke all privileges on function public.search_products(text, text, int)
  from public;
grant execute on function public.search_products(text, text, int) to anon, authenticated;
