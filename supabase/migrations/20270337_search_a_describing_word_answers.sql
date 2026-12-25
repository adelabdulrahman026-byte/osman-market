-- 20270337_search_a_describing_word_answers.sql
--
-- «تركي» on its own has to bring the Turkish cheese, and «بيضاء» the white
-- one. The customer is not going to type «جبنة» first, and he is happy for
-- them to arrive at the end of the answer rather than the top.
--
-- The map already answers a word with the shelf's word for it («تركي» beside a
-- cheese word is «رومي»). What it never did was answer a describing word
-- standing alone: تركي was left unmapped on purpose, because 13 names carry it
-- and most of them are «تركيبة», so mapping it would have been wrong for
-- ranking. Wrong for ranking is not the same as nothing to show.
--
-- So the describing word now maps to its family, and the members are added to
-- the word the shelf actually uses rather than replacing it: «تركي» answers
-- رومي and also the rows whose own name says تركي, because both are the thing
-- he asked for. The category tier still decides the order, so the real cheese
-- sits above anything that merely carries the word.
--
-- This is the general rule, not a cheese special case: one row per describing
-- word, and the same machinery answers it. The words here are the ones he
-- named; more are one insert each.
--
-- Safe to re-run: the inserts upsert on the term.

insert into public.search_family (term, members) values
  -- «تركي» is رومي, and the rows named تركي stay too.
  ('تركي',  array['رومي','تركي']),
  ('تركى',  array['رومي','تركي']),
  -- «بيضاء» is the shelf's «ابيض»: white cheese, not white vinegar alone.
  ('بيضاء', array['ابيض','بيضاء']),
  ('بيضا',  array['ابيض','بيضاء'])
on conflict (term) do update set members = excluded.members;
