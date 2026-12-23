-- 20270246_product_names_70.sql
--
-- Product names, batch 70: the last 2 unnamed rows of «غير مصنف» (rows 641 and 642).
-- With this file «غير مصنف» is complete: 642 rows in batches 62 to 70, and every
-- department on the office list is named.
--
-- Same rules as batches 1 to 69. Every statement is guarded with
-- "and name_en is null".
--
-- Safe to re-run.

update public.products set name_en = 'Lux hand wash 500 ml lemon verbena freshness', name_fr = 'Savon mains Lux 500 ml fraîcheur verveine' where id = 'pos-9980' and name_en is null;
update public.products set name_en = 'El Abd vanilla cookies, 2 pieces', name_fr = 'Cookies vanille El Abd, 2 pièces' where id = 'pos-9987' and name_en is null;
