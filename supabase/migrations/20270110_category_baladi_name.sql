-- 20270110_category_baladi_name.sql
--
-- «لحوم بلدي» was created by 20270101, after 20261230_category_and_brand_names
-- had already run, so it is the one category of 99 left without an English or
-- French name. It is the Hany department and it appears on the customer screen,
-- so it needs both.
--
-- Categories only. Product names live in their own batch files.
-- Guarded with "and name_en is null", so a name the owner sets by hand from the
-- merchant app is never overwritten.
--
-- Safe to re-run.

update public.categories set name_en = 'Local meat', name_fr = 'Viande locale' where id = 'pos-cat-baladi' and name_en is null;

-- What the run should leave behind: 99 categories with both names.
select kind, total, with_english, with_french from public.name_translation_counts();
