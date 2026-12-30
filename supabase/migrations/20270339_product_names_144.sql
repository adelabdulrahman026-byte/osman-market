-- 20270339_product_names_144.sql
--
-- Product names: the two till products that arrived on 29 December with no
-- English or French name, in id order.
--
-- Same rules as the batches before it. Every statement carries the live Arabic
-- name it was built from, and is guarded with "and name_en is null" so a name a
-- person or the shop typed is never overwritten. The Arabic name is never
-- touched. Safe to re-run. Writing both names dequeues the row through
-- product_name_dequeue, which is what the merchant's «أسماء ناقصة» card counts.
--
-- House wording reused: Juhayna pudding ("Flan Juhayna ..."), and Crystal ghee,
-- which the catalogue already calls "white ghee" for «ابيض». «بالقشطه» reads as
-- "with cream", the wording the catalogue uses for cream cheese rows.
--
-- Left out again: pos-20332 «مكس جبن بيك رينجز 50 جم», still waiting on the
-- owner to say what it is.

-- pos-20343 | بودينج شيكولاته جهينه كاكاو 60 جم
update public.products set name_en = 'Juhayna cocoa chocolate pudding 60 g', name_fr = 'Flan Juhayna chocolat cacao 60 g' where id = 'pos-20343' and name_en is null;
-- pos-20344 | سمنة ابيض بالقشطه كريستال 2.5 كجم
update public.products set name_en = 'Crystal white ghee with cream 2.5 kg', name_fr = 'Smen blanc à la crème Crystal 2,5 kg' where id = 'pos-20344' and name_en is null;
