-- 20270227_product_names_51.sql
--
-- Product names, batch 51: the last 2 unnamed rows of «ورقيات وأكياس» (rows 161 and 162).
-- With this file «ورقيات وأكياس» is complete: 162 rows in batches 49 to 51.
--
-- Same rules as batches 1 to 50. Every statement is guarded with
-- "and name_en is null".
--
-- Safe to re-run.

update public.products set name_en = 'Zeina compressed kitchen towels, 3+1 free', name_fr = 'Essuie-tout compressé Zeina, 3+1 gratuits' where id = 'pos-9621' and name_en is null;
update public.products set name_en = 'White tissues 210 sheets, pack of 5', name_fr = 'Mouchoirs White 210 feuilles, lot de 5' where id = 'pos-9818' and name_en is null;
