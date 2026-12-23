-- 20270291_product_names_115.sql
--
-- Product names: the 37 unnamed rows of «مياه معدنية», in id order, one batch.
--
-- Same rules as the batches before it. Mineral water, the 19 L gallon refills, and the sparkling and flavoured water lines.
-- Every statement carries the live Arabic name it was built from, and is
-- guarded with "and name_en is null". Safe to re-run.

-- pos-12163 | مياه معدنية ايزيس جالون 11 لتر
update public.products set name_en = 'Isis mineral water gallon 11 L', name_fr = 'Bonbonne d''eau minérale Isis 11 L' where id = 'pos-12163' and name_en is null;
-- pos-13344 | مياه ايلانو 600 مل
update public.products set name_en = 'Ilano water 600 ml', name_fr = 'Eau Ilano 600 ml' where id = 'pos-13344' and name_en is null;
-- pos-13345 | مياه ايلانو 1.5لتر
update public.products set name_en = 'Ilano water 1.5 L', name_fr = 'Eau Ilano 1,5 L' where id = 'pos-13345' and name_en is null;
-- pos-14166 | مياه فوارة ساده نستلة 240 ملل
update public.products set name_en = 'Nestlé plain sparkling water 240 ml', name_fr = 'Eau pétillante nature Nestlé 240 ml' where id = 'pos-14166' and name_en is null;
-- pos-15436 | مياه فوارة بيريرفوار 330 ملل
update public.products set name_en = 'Perrier sparkling water 330 ml', name_fr = 'Eau pétillante Perrier 330 ml' where id = 'pos-15436' and name_en is null;
-- pos-16815 | مياه قلويه بيوفانا 330ملل
update public.products set name_en = 'Biofana alkaline water 330 ml', name_fr = 'Eau alcaline Biofana 330 ml' where id = 'pos-16815' and name_en is null;
-- pos-16817 | مياه قلويه بيوفانا 1.5 لتر
update public.products set name_en = 'Biofana alkaline water 1.5 L', name_fr = 'Eau alcaline Biofana 1,5 L' where id = 'pos-16817' and name_en is null;
-- pos-17403 | مياه فواره اكوافينا 250 مل
update public.products set name_en = 'Aquafina sparkling water 250 ml', name_fr = 'Eau pétillante Aquafina 250 ml' where id = 'pos-17403' and name_en is null;
-- pos-17424 | مياه فوارة بيريرفوار 330 ملل ليمون
update public.products set name_en = 'Perrier sparkling water 330 ml, lemon', name_fr = 'Eau pétillante Perrier 330 ml, citron' where id = 'pos-17424' and name_en is null;
-- pos-17427 | مشروب مياه فوارة اليشا برتقال بدون سكر
update public.products set name_en = 'Alisha sparkling water drink, orange, sugar-free', name_fr = 'Boisson pétillante Alisha, orange, sans sucre' where id = 'pos-17427' and name_en is null;
-- pos-17428 | مشروب مياه فوارة 350 ملل اليشا برتقال
update public.products set name_en = 'Alisha sparkling water drink 350 ml, orange', name_fr = 'Boisson pétillante Alisha 350 ml, orange' where id = 'pos-17428' and name_en is null;
-- pos-17429 | مشروب مياه فوارة 350 ملل اليشا ليتشي بدون سكر
update public.products set name_en = 'Alisha sparkling water drink 350 ml, lychee, sugar-free', name_fr = 'Boisson pétillante Alisha 350 ml, litchi, sans sucre' where id = 'pos-17429' and name_en is null;
-- pos-17430 | مشروب مياه فوارة 350 ملل اليشا خوخ
update public.products set name_en = 'Alisha sparkling water drink 350 ml, peach', name_fr = 'Boisson pétillante Alisha 350 ml, pêche' where id = 'pos-17430' and name_en is null;
-- pos-17433 | مشروب مياه فوارة 350 ملل اليشا مانجو
update public.products set name_en = 'Alisha sparkling water drink 350 ml, mango', name_fr = 'Boisson pétillante Alisha 350 ml, mangue' where id = 'pos-17433' and name_en is null;
-- pos-17434 | مشروب مياه فوارة 350 ملل اليشا بطيخ
update public.products set name_en = 'Alisha sparkling water drink 350 ml, watermelon', name_fr = 'Boisson pétillante Alisha 350 ml, pastèque' where id = 'pos-17434' and name_en is null;
-- pos-17435 | مشروب مياه فوارة 350 ملل اليشا اناناس
update public.products set name_en = 'Alisha sparkling water drink 350 ml, pineapple', name_fr = 'Boisson pétillante Alisha 350 ml, ananas' where id = 'pos-17435' and name_en is null;
-- pos-17436 | مشروب مياه فوارة 350 ملل اليشا تفاح أخضر
update public.products set name_en = 'Alisha sparkling water drink 350 ml, green apple', name_fr = 'Boisson pétillante Alisha 350 ml, pomme verte' where id = 'pos-17436' and name_en is null;
-- pos-17437 | مشروب مياه فوارة 350 ملل اليشا اناناس بدون سكر
update public.products set name_en = 'Alisha sparkling water drink 350 ml, pineapple, sugar-free', name_fr = 'Boisson pétillante Alisha 350 ml, ananas, sans sucre' where id = 'pos-17437' and name_en is null;
-- pos-17439 | مشروب مياه فوارة 350 ملل اليشا مانجو بدون سكر
update public.products set name_en = 'Alisha sparkling water drink 350 ml, mango, sugar-free', name_fr = 'Boisson pétillante Alisha 350 ml, mangue, sans sucre' where id = 'pos-17439' and name_en is null;
-- pos-19557 | مياه فواره ساده بدون سكر اسبرنج 275 ملل
update public.products set name_en = 'Spring plain sparkling water, sugar-free 275 ml', name_fr = 'Eau pétillante nature Spring, sans sucre 275 ml' where id = 'pos-19557' and name_en is null;
-- pos-19558 | مياه فواره ليمون نعناع بدون سكر اسبرنج 275 ملل
update public.products set name_en = 'Spring lemon and mint sparkling water, sugar-free 275 ml', name_fr = 'Eau pétillante citron menthe Spring, sans sucre 275 ml' where id = 'pos-19558' and name_en is null;
-- pos-19559 | مياه فواره اناناس بدون سكر اسبرنج 275 ملل
update public.products set name_en = 'Spring pineapple sparkling water, sugar-free 275 ml', name_fr = 'Eau pétillante ananas Spring, sans sucre 275 ml' where id = 'pos-19559' and name_en is null;
-- pos-2972 | مياه معدنية نستلة 6 لتر
update public.products set name_en = 'Nestlé mineral water 6 L', name_fr = 'Eau minérale Nestlé 6 L' where id = 'pos-2972' and name_en is null;
-- pos-3 | مياه معدنية نستلة 1.5 لتر
update public.products set name_en = 'Nestlé mineral water 1.5 L', name_fr = 'Eau minérale Nestlé 1,5 L' where id = 'pos-3' and name_en is null;
-- pos-3085 | جالون نستلة غيار مياة فقط 19لتر
update public.products set name_en = 'Nestlé water-only refill gallon 19 L', name_fr = 'Bonbonne Nestlé recharge eau seule 19 L' where id = 'pos-3085' and name_en is null;
-- pos-3861 | مياة معدنيه حياة 1.5 لتر
update public.products set name_en = 'Hayat mineral water 1.5 L', name_fr = 'Eau minérale Hayat 1,5 L' where id = 'pos-3861' and name_en is null;
-- pos-3862 | مياة معدنيه حياة 600 ملل
update public.products set name_en = 'Hayat mineral water 600 ml', name_fr = 'Eau minérale Hayat 600 ml' where id = 'pos-3862' and name_en is null;
-- pos-3864 | جالون حياة 19 لتر
update public.products set name_en = 'Hayat gallon 19 L', name_fr = 'Bonbonne Hayat 19 L' where id = 'pos-3864' and name_en is null;
-- pos-3873 | جالون دسانى 19 لتر
update public.products set name_en = 'Dasani gallon 19 L', name_fr = 'Bonbonne Dasani 19 L' where id = 'pos-3873' and name_en is null;
-- pos-4283 | مياة معدنيه دسانى 1.5 لتر
update public.products set name_en = 'Dasani mineral water 1.5 L', name_fr = 'Eau minérale Dasani 1,5 L' where id = 'pos-4283' and name_en is null;
-- pos-4590 | جالون حياة 6 لتر
update public.products set name_en = 'Hayat gallon 6 L', name_fr = 'Bonbonne Hayat 6 L' where id = 'pos-4590' and name_en is null;
-- pos-4879 | مياة معدنيه دسانى 600 مل
update public.products set name_en = 'Dasani mineral water 600 ml', name_fr = 'Eau minérale Dasani 600 ml' where id = 'pos-4879' and name_en is null;
-- pos-5 | مياه معدنية نستلة 600 مل
update public.products set name_en = 'Nestlé mineral water 600 ml', name_fr = 'Eau minérale Nestlé 600 ml' where id = 'pos-5' and name_en is null;
-- pos-5603 | مياه معدنية نستلة جالون 19لتر فارغ
update public.products set name_en = 'Nestlé empty gallon 19 L', name_fr = 'Bonbonne vide Nestlé 19 L' where id = 'pos-5603' and name_en is null;
-- pos-845 | مياة معدنيه اكوا فينا زجاجه 600 مل
update public.products set name_en = 'Aquafina bottled water 600 ml', name_fr = 'Eau en bouteille Aquafina 600 ml' where id = 'pos-845' and name_en is null;
-- pos-846 | مياة معدنيه اكوا فينا زجاجه 1.5 لتر
update public.products set name_en = 'Aquafina bottled water 1.5 L', name_fr = 'Eau en bouteille Aquafina 1,5 L' where id = 'pos-846' and name_en is null;
-- pos-866 | جالون اكوا فينا 19 لتر
update public.products set name_en = 'Aquafina gallon 19 L', name_fr = 'Bonbonne Aquafina 19 L' where id = 'pos-866' and name_en is null;
