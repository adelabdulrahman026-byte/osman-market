-- 20270247_product_names_71_fix_ids.sql
--
-- Correction to batches 62, 67 and 68: 29 statements were written against the
-- wrong id, because the id was typed from the row number instead of the row's
-- own id. The wrong statements matched no row and changed nothing, so this file
-- applies the same names to the right rows.
--
--   pos-19232 -> pos-19244   Schweppes strawberry can
--   pos-454 to pos-480 -> the 27 herb rows pos-4636 to pos-4681
--   pos-4813 -> pos-4808     mastic
--
-- Every statement is guarded with "and name_en is null", so a row that already
-- has a name is left alone. Safe to re-run.

-- was written against pos-19232
update public.products set name_en = 'Schweppes strawberry can 240 ml', name_fr = 'Schweppes fraise canette 240 ml' where id = 'pos-19244' and name_en is null;
-- was written against pos-454
update public.products set name_en = 'Cotton seed', name_fr = 'Graines de coton' where id = 'pos-4636' and name_en is null;
-- was written against pos-455
update public.products set name_en = 'Garden cress seed', name_fr = 'Graines de cresson alénois' where id = 'pos-4637' and name_en is null;
-- was written against pos-456
update public.products set name_en = 'Whole sumac', name_fr = 'Sumac en grains' where id = 'pos-4643' and name_en is null;
-- was written against pos-457
update public.products set name_en = 'Celery seed', name_fr = 'Graines de céleri' where id = 'pos-4644' and name_en is null;
-- was written against pos-458
update public.products set name_en = 'Parsley seed', name_fr = 'Graines de persil' where id = 'pos-4645' and name_en is null;
-- was written against pos-459
update public.products set name_en = 'Harmal seed', name_fr = 'Graines de harmal' where id = 'pos-4646' and name_en is null;
-- was written against pos-460
update public.products set name_en = 'Quinoa seed', name_fr = 'Graines de quinoa' where id = 'pos-4647' and name_en is null;
-- was written against pos-461
update public.products set name_en = 'Whole cardamom', name_fr = 'Cardamome en grains' where id = 'pos-4654' and name_en is null;
-- was written against pos-462
update public.products set name_en = 'Ground garlic', name_fr = 'Ail moulu' where id = 'pos-4655' and name_en is null;
-- was written against pos-463
update public.products set name_en = 'Ground onion', name_fr = 'Oignon moulu' where id = 'pos-4656' and name_en is null;
-- was written against pos-464
update public.products set name_en = 'Ground cardamom', name_fr = 'Cardamome moulue' where id = 'pos-4657' and name_en is null;
-- was written against pos-465
update public.products set name_en = 'Maghat fine', name_fr = 'Maghat fin' where id = 'pos-4659' and name_en is null;
-- was written against pos-466
update public.products set name_en = 'Halfa bar', name_fr = 'Halfa bar' where id = 'pos-4660' and name_en is null;
-- was written against pos-467
update public.products set name_en = 'Sidr leaves', name_fr = 'Feuilles de sidr' where id = 'pos-4661' and name_en is null;
-- was written against pos-468
update public.products set name_en = 'Mastic', name_fr = 'Mastic' where id = 'pos-4664' and name_en is null;
-- was written against pos-469
update public.products set name_en = 'Alum, whole', name_fr = 'Alun en morceaux' where id = 'pos-4665' and name_en is null;
-- was written against pos-470
update public.products set name_en = 'Alum, ground', name_fr = 'Alun moulu' where id = 'pos-4666' and name_en is null;
-- was written against pos-471
update public.products set name_en = 'Fankoush plain', name_fr = 'Fankoush nature' where id = 'pos-4667' and name_en is null;
-- was written against pos-472
update public.products set name_en = 'Fankoush coloured', name_fr = 'Fankoush coloré' where id = 'pos-4668' and name_en is null;
-- was written against pos-473
update public.products set name_en = 'Black seed', name_fr = 'Graines de nigelle' where id = 'pos-4669' and name_en is null;
-- was written against pos-474
update public.products set name_en = 'Caraway', name_fr = 'Carvi' where id = 'pos-4672' and name_en is null;
-- was written against pos-475
update public.products set name_en = 'Local fenugreek', name_fr = 'Fenugrec local' where id = 'pos-4673' and name_en is null;
-- was written against pos-476
update public.products set name_en = 'Rosemary', name_fr = 'Romarin' where id = 'pos-4674' and name_en is null;
-- was written against pos-477
update public.products set name_en = 'Sage', name_fr = 'Sauge' where id = 'pos-4678' and name_en is null;
-- was written against pos-478
update public.products set name_en = 'Chamomile flowers', name_fr = 'Fleurs de camomille' where id = 'pos-4679' and name_en is null;
-- was written against pos-479
update public.products set name_en = 'Marjoram', name_fr = 'Marjolaine' where id = 'pos-4680' and name_en is null;
-- was written against pos-480
update public.products set name_en = 'Safflower grade 1', name_fr = 'Carthame qualité 1' where id = 'pos-4681' and name_en is null;
-- was written against pos-4813
update public.products set name_en = 'Mastic', name_fr = 'Mastic' where id = 'pos-4808' and name_en is null;
