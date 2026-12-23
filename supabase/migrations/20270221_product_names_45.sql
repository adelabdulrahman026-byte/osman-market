-- 20270221_product_names_45.sql
--
-- Product names, batch 45: the last 12 unnamed rows of «سناكس» (rows 161 to 172).
-- The department is read as coalesce(category_override, category_id).
-- With this file «سناكس» is complete: 172 rows in batches 43 to 45.
--
-- Same rules as batches 1 to 44. Every statement is guarded with
-- "and name_en is null".
--
-- Safe to re-run.

update public.products set name_en = 'Chipsy Wavy Italian tomato', name_fr = 'Chipsy Wavy tomate italienne' where id = 'pos-20001' and name_en is null;
update public.products set name_en = 'Chipsy Bingo cheddar cheese 40 g', name_fr = 'Chipsy Bingo fromage cheddar 40 g' where id = 'pos-20031' and name_en is null;
update public.products set name_en = 'Sun Chips Greek Break olive and thyme', name_fr = 'Sun Chips Greek Break olive et thym' where id = 'pos-20087' and name_en is null;
update public.products set name_en = 'Sun Chips Break cream and onion', name_fr = 'Sun Chips Break crème et oignon' where id = 'pos-20088' and name_en is null;
update public.products set name_en = 'Chipsy Wavy smoked cheese 65 g', name_fr = 'Chipsy Wavy fromage fumé 65 g' where id = 'pos-20119' and name_en is null;
update public.products set name_en = 'Chipsy Wavy sweet pepper flavour 40 g', name_fr = 'Chipsy Wavy saveur poivron doux 40 g' where id = 'pos-20120' and name_en is null;
update public.products set name_en = 'Rich Bake crispy dry toast', name_fr = 'Rich Bake toast sec croustillant' where id = 'pos-20201' and name_en is null;
update public.products set name_en = 'Chipsy Ro cheddar cheese', name_fr = 'Chipsy Ro fromage cheddar' where id = 'pos-20294' and name_en is null;
update public.products set name_en = 'Pringles cheese 40 g', name_fr = 'Pringles fromage 40 g' where id = 'pos-2877' and name_en is null;
update public.products set name_en = 'Advanced Protein Bar chocolate 70 g', name_fr = 'Barre protéinée Advanced chocolat 70 g' where id = 'pos-5758' and name_en is null;
update public.products set name_en = 'Flamenco snacks sweet pepper', name_fr = 'Snacks Flamenco poivron doux' where id = 'pos-8991' and name_en is null;
update public.products set name_en = 'Chocolate chips', name_fr = 'Chips chocolat' where id = 'pos-9678' and name_en is null;
