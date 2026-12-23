-- 20270254_product_names_78_repair.sql
--
-- Repair for one row pair in «غير مصنف», from the id misread in batches 67 and 71.
--
-- In batch 67 the paprika row was read as pos-4812 and the mastic row as
-- pos-4813. The truth is the other way round: pos-4808 is the imported paprika
-- and pos-4812 is the mastic, and pos-4813 does not exist. So batch 67 put
-- "Imported paprika" on the mastic, and batch 71 would put "Mastic" on the
-- paprika. This file corrects both, on the rows that are still unnamed.
--
-- Run this last, after batches 67 and 71.
-- Each statement carries the live Arabic name it was built from.
-- Safe to re-run.

-- pos-4812 | عطارة مستكه   (the mastic row, wrongly named Imported paprika in batch 67)
update public.products set name_en = 'Mastic', name_fr = 'Mastic' where id = 'pos-4812' and name_en is null;

-- pos-4808 | مستورد بابريكا (بقالي)   (the paprika row, which batch 71 would wrongly have named Mastic)
update public.products set name_en = 'Imported paprika', name_fr = 'Paprika importé' where id = 'pos-4808' and name_en is null;
