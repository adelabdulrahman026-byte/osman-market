-- 20270268_product_names_92.sql
--
-- Product names, batch 92: the last 2 unnamed rows of «حفاضات» (rows 81 and 82).
-- With this file «حفاضات» is complete: 82 rows in batches 91 and 92.
--
-- Same rules as batch 91. Safe to re-run.

-- pos-9839 | بانتس بيبي جوي مقاس 3 48 حفاضة)
update public.products set name_en = 'BabyJoy pants size 3, 48 nappies', name_fr = 'BabyJoy culottes taille 3, 48 couches' where id = 'pos-9839' and name_en is null;
