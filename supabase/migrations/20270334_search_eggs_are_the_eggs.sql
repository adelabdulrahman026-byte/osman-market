-- 20270334_search_eggs_are_the_eggs.sql
--
-- «بيض أبيض» answered with chocolate and toy eggs. The cause is the map entry
-- written in 20270333: it mapped the phrase to the single word «بيض», so every
-- name that merely carries that word competed on equal terms, and the ones that
-- BEGIN with it («بيض ماكس تويز مشرشر», «بيض أوزمو شيكولاته») took the lead
-- bonus and outranked the shop's own eggs at «بالعدد بيض بلدي».
--
-- The shelf does not name its eggs «بيض» and stop there: it names them by the
-- pair, «بيض بلدي» and «بيض أحمر», and those pairs are already rows in
-- product_search_terms. So the phrase now maps to the two pairs, which is what
-- he means by white eggs and its red sibling, and the toys drop out entirely
-- because they never carry either pair.
--
-- Measured on the scratch database with all 7,992 live names loaded:
--   «بيض أبيض»  before: بيض ماكس تويز 190, chocolate 190, … بالعدد بيض أحمر 150
--               after:  بالعدد بيض أحمر 140, بالعدد بيض بلدي 140   (two rows)
--   «بيض»       unchanged: بالعدد بيض أحمر 240, بالعدد بيض بلدي 240
--   «جبنة تركي» unchanged: رومى جبنة وسط 180 …
--   «رز» / «بتنجان» / «معكرونة» untouched by this file (different terms).
--
-- Safe to re-run: one upsert, no function change.

insert into public.search_family (term, members) values
  -- Both pairs, because he asked for white eggs and the shop also sells red
  -- ones under the same shape of name. A toy or a chocolate egg carries
  -- neither pair, so it can no longer answer this question at all.
  ('بيض ابيض', array['بيض بلدي', 'بيض احمر'])
on conflict (term) do update set members = excluded.members;
