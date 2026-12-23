-- 20270224_product_names_48.sql
--
-- Product names, batch 48: the last 3 unnamed rows of «مشروبات قهوة» (rows 161 to 163).
-- With this file «مشروبات قهوة» is complete: 163 rows in batches 46 to 48.
--
-- Same rules as batches 1 to 47. Every statement is guarded with
-- "and name_en is null".
--
-- Safe to re-run.

update public.products set name_en = 'Gourmet black drink 240 ml', name_fr = 'Boisson Gourmet black 240 ml' where id = 'pos-9877' and name_en is null;
update public.products set name_en = 'Nescafé Classic jar 100 g', name_fr = 'Nescafé Classique bocal 100 g' where id = 'pos-9892' and name_en is null;
update public.products set name_en = 'Nescafé Gold 95 g', name_fr = 'Nescafé Gold 95 g' where id = 'pos-9989' and name_en is null;
