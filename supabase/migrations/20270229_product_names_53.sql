-- 20270229_product_names_53.sql
--
-- Product names, batch 53: the last 54 unnamed rows of «البان» (rows 81 to 134).
-- With this file «البان» is complete: 134 rows in batches 52 and 53.
-- The department is read as coalesce(category_override, category_id).
--
-- Same rules as batches 1 to 52. لبن رايب is rayeb milk, ملبن is malban, and a
-- باندل or عرض 6 قطع is a bundle or pack of 6, kept in the name because it is
-- what the customer buys.
-- Every statement is guarded with "and name_en is null".
--
-- Safe to re-run.

update public.products set name_en = 'Mil Pro condensed milk 380 g', name_fr = 'Lait concentré Mil Pro 380 g' where id = 'pos-19267' and name_en is null;
update public.products set name_en = 'Dubela coconut milk pineapple 290 ml', name_fr = 'Lait de coco Dubela ananas 290 ml' where id = 'pos-19301' and name_en is null;
update public.products set name_en = 'Dubela coconut milk plain 290 ml', name_fr = 'Lait de coco Dubela nature 290 ml' where id = 'pos-19302' and name_en is null;
update public.products set name_en = 'Dubela coconut milk strawberry 290 ml', name_fr = 'Lait de coco Dubela fraise 290 ml' where id = 'pos-19303' and name_en is null;
update public.products set name_en = 'Dubela coconut milk with coconut pieces 290 ml', name_fr = 'Lait de coco Dubela avec morceaux de coco 290 ml' where id = 'pos-19304' and name_en is null;
update public.products set name_en = 'Dubela coconut milk cantaloupe 290 ml', name_fr = 'Lait de coco Dubela melon cantaloup 290 ml' where id = 'pos-19305' and name_en is null;
update public.products set name_en = 'Dubela coconut milk mango 290 ml', name_fr = 'Lait de coco Dubela mangue 290 ml' where id = 'pos-19306' and name_en is null;
update public.products set name_en = 'Dubela coconut milk banana 290 ml', name_fr = 'Lait de coco Dubela banane 290 ml' where id = 'pos-19307' and name_en is null;
update public.products set name_en = 'Class A stroop waffle with milk and honey 240 g', name_fr = 'Gaufre stroop Class A au lait et miel 240 g' where id = 'pos-19447' and name_en is null;
update public.products set name_en = 'Juhayna full-fat milk 200 ml', name_fr = 'Lait entier Juhayna 200 ml' where id = 'pos-1946' and name_en is null;
update public.products set name_en = 'Abu Qaws condensed milk 397 g', name_fr = 'Lait concentré Abu Qaws 397 g' where id = 'pos-19474' and name_en is null;
update public.products set name_en = 'Hebba cake with milk', name_fr = 'Cake Hebba au lait' where id = 'pos-19510' and name_en is null;
update public.products set name_en = 'Lamar lactose-free full-fat milk 200 ml', name_fr = 'Lait entier sans lactose Lamar 200 ml' where id = 'pos-19853' and name_en is null;
update public.products set name_en = 'Finoot Dubela coconut milk 330 ml', name_fr = 'Lait de coco Finoot Dubela 330 ml' where id = 'pos-19894' and name_en is null;
update public.products set name_en = 'Finoot Dubela coconut milk strawberry 330 ml', name_fr = 'Lait de coco Finoot Dubela fraise 330 ml' where id = 'pos-19895' and name_en is null;
update public.products set name_en = 'Finoot Dubela coconut milk chocolate 330 ml', name_fr = 'Lait de coco Finoot Dubela chocolat 330 ml' where id = 'pos-19896' and name_en is null;
update public.products set name_en = 'Finoot Dubela coconut milk pineapple 330 ml', name_fr = 'Lait de coco Finoot Dubela ananas 330 ml' where id = 'pos-19897' and name_en is null;
update public.products set name_en = 'Kiri labneh 350 g', name_fr = 'Labneh Kiri 350 g' where id = 'pos-19900' and name_en is null;
update public.products set name_en = 'Mood Tahiti moukhammariya with milk 200 g', name_fr = 'Moukhammariya Mood Tahiti au lait 200 g' where id = 'pos-19929' and name_en is null;
update public.products set name_en = 'Almarai semi-skimmed milk 1 L carton', name_fr = 'Lait demi-écrémé Almarai 1 L carton' where id = 'pos-19945' and name_en is null;
update public.products set name_en = 'Osman milk, half kilo', name_fr = 'Lait Osman, demi-kilo' where id = 'pos-20089' and name_en is null;
update public.products set name_en = 'Dina Farms Rayeb Light milk 850 ml', name_fr = 'Lait Rayeb Light Dina Farms 850 ml' where id = 'pos-20282' and name_en is null;
update public.products set name_en = 'Coast condensed milk 397 g', name_fr = 'Lait concentré Coast 397 g' where id = 'pos-20298' and name_en is null;
update public.products set name_en = 'Almarai skimmed milk 1 L, bundle of 4', name_fr = 'Lait écrémé Almarai 1 L, lot de 4' where id = 'pos-234' and name_en is null;
update public.products set name_en = 'Almarai Treats banana milk 200 ml, pack of 6', name_fr = 'Lait banane Treats Almarai 200 ml, lot de 6' where id = 'pos-251' and name_en is null;
update public.products set name_en = 'Almarai full-fat milk 1.5 L', name_fr = 'Lait entier Almarai 1,5 L' where id = 'pos-253' and name_en is null;
update public.products set name_en = 'Bony unsweetened full-fat evaporated milk 410 g', name_fr = 'Lait évaporé entier non sucré Bony 410 g' where id = 'pos-2770' and name_en is null;
update public.products set name_en = 'Osman milk', name_fr = 'Lait Osman' where id = 'pos-3278' and name_en is null;
update public.products set name_en = 'Dina Farms full-fat milk 850 ml', name_fr = 'Lait entier Dina Farms 850 ml' where id = 'pos-3422' and name_en is null;
update public.products set name_en = 'Dina Farms date milk 850 ml', name_fr = 'Lait aux dattes Dina Farms 850 ml' where id = 'pos-3425' and name_en is null;
update public.products set name_en = 'Dina Farms chocolate milk 850 ml', name_fr = 'Lait chocolaté Dina Farms 850 ml' where id = 'pos-3426' and name_en is null;
update public.products set name_en = 'Dina Farms strawberry milk 850 ml', name_fr = 'Lait fraise Dina Farms 850 ml' where id = 'pos-3427' and name_en is null;
update public.products set name_en = 'Dina Farms strawberry milk 250 ml', name_fr = 'Lait fraise Dina Farms 250 ml' where id = 'pos-3428' and name_en is null;
update public.products set name_en = 'Dina Farms date milk 250 ml', name_fr = 'Lait aux dattes Dina Farms 250 ml' where id = 'pos-3430' and name_en is null;
update public.products set name_en = 'Dina Farms chocolate milk 250 ml', name_fr = 'Lait chocolaté Dina Farms 250 ml' where id = 'pos-3431' and name_en is null;
update public.products set name_en = 'Dina Farms coffee milk 250 ml', name_fr = 'Lait café Dina Farms 250 ml' where id = 'pos-3432' and name_en is null;
update public.products set name_en = 'Almarai full-fat milk 200 ml, pack of 6', name_fr = 'Lait entier Almarai 200 ml, lot de 6' where id = 'pos-366' and name_en is null;
update public.products set name_en = 'Osman large yoghurt', name_fr = 'Yaourt Osman grand' where id = 'pos-3661' and name_en is null;
update public.products set name_en = 'Osman rice pudding', name_fr = 'Riz au lait Osman' where id = 'pos-3662' and name_en is null;
update public.products set name_en = 'Almarai Treats strawberry milk 200 ml, pack of 6', name_fr = 'Lait fraise Treats Almarai 200 ml, lot de 6' where id = 'pos-367' and name_en is null;
update public.products set name_en = 'Almarai full-fat milk 1 L, pack of 4', name_fr = 'Lait entier Almarai 1 L, lot de 4' where id = 'pos-369' and name_en is null;
update public.products set name_en = 'Lamar full-fat milk 200 ml', name_fr = 'Lait entier Lamar 200 ml' where id = 'pos-3897' and name_en is null;
update public.products set name_en = 'Almarai skimmed milk 1.5 L', name_fr = 'Lait écrémé Almarai 1,5 L' where id = 'pos-4363' and name_en is null;
update public.products set name_en = 'Betty full-fat milk 900 ml', name_fr = 'Lait entier Betty 900 ml' where id = 'pos-4878' and name_en is null;
update public.products set name_en = 'Skimmed milk powder', name_fr = 'Lait en poudre écrémé' where id = 'pos-5587' and name_en is null;
update public.products set name_en = 'Full-fat milk powder', name_fr = 'Lait en poudre entier' where id = 'pos-6106' and name_en is null;
update public.products set name_en = 'Almarai Treats chocolate milk 200 ml, pack of 5+1', name_fr = 'Lait chocolaté Treats Almarai 200 ml, lot de 5+1' where id = 'pos-7783' and name_en is null;
update public.products set name_en = 'Nido milk powder 288 g + 1', name_fr = 'Lait en poudre Nido 288 g + 1' where id = 'pos-8095' and name_en is null;
update public.products set name_en = 'Malban by weight', name_fr = 'Malban au poids' where id = 'pos-8177' and name_en is null;
update public.products set name_en = 'Lamar cookies and cream milk 200 ml', name_fr = 'Lait cookies and cream Lamar 200 ml' where id = 'pos-9306' and name_en is null;
update public.products set name_en = 'Almarai labneh 180 g', name_fr = 'Labneh Almarai 180 g' where id = 'pos-9436' and name_en is null;
update public.products set name_en = 'Almarai labneh 400 g', name_fr = 'Labneh Almarai 400 g' where id = 'pos-9486' and name_en is null;
update public.products set name_en = 'Abu Auf protein bar hazelnut 70 g', name_fr = 'Barre protéinée Abu Auf noisette 70 g' where id = 'pos-9487' and name_en is null;
update public.products set name_en = 'Almarai skimmed milk 200 ml', name_fr = 'Lait écrémé Almarai 200 ml' where id = 'pos-9520' and name_en is null;
