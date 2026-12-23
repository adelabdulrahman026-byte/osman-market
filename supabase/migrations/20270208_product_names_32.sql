-- 20270208_product_names_32.sql
--
-- Product names, batch 32: the last 45 unnamed rows of «قسم الشيكولاتة»,
-- in id order, pos-2032 through pos-9825. With batches 29 to 31 that closes
-- the department: 285 rows.
--
-- Same rules as batches 1 to 31: the Arabic name is never touched, sizes keep
-- their unit, brand names stay as the brand writes them, and French writes
-- decimals with a comma. Every statement is guarded with "and name_en is
-- null", so a hand correction is never overwritten.
--
-- Safe to re-run.

update public.products set name_en = 'Kit Kat 2 fingers plain chocolate', name_fr = 'Chocolat Kit Kat 2 doigts nature' where id = 'pos-2032' and name_en is null;
update public.products set name_en = 'Friska block, single piece, white chocolate', name_fr = 'Bloc Friska, une pièce, chocolat blanc' where id = 'pos-2080' and name_en is null;
update public.products set name_en = 'Couverture cooking chocolate 150 g', name_fr = 'Chocolat de cuisson couverture 150 g' where id = 'pos-2561' and name_en is null;
update public.products set name_en = 'Corona milk chocolate, medium', name_fr = 'Chocolat au lait Corona, moyen' where id = 'pos-2572' and name_en is null;
update public.products set name_en = 'Corona dark chocolate, medium', name_fr = 'Chocolat noir Corona, moyen' where id = 'pos-2573' and name_en is null;
update public.products set name_en = 'Corona light chocolate, medium', name_fr = 'Chocolat light Corona, moyen' where id = 'pos-2576' and name_en is null;
update public.products set name_en = 'Corona Crispy chocolate, medium', name_fr = 'Chocolat Corona Crispy, moyen' where id = 'pos-2578' and name_en is null;
update public.products set name_en = 'Cadbury Double Delight chocolate 34 g', name_fr = 'Chocolat Cadbury Double Delight 34 g' where id = 'pos-3418' and name_en is null;
update public.products set name_en = 'El Shamadan Tibo Mini chocolate', name_fr = 'Chocolat Tibo Mini El Shamadan' where id = 'pos-3770' and name_en is null;
update public.products set name_en = 'Galaxy hazelnut chocolate 90 g', name_fr = 'Chocolat Galaxy noisette 90 g' where id = 'pos-3786' and name_en is null;
update public.products set name_en = 'M&M''s Crispy chocolate', name_fr = 'Chocolat M&M''s Crispy' where id = 'pos-3856' and name_en is null;
update public.products set name_en = 'Tika Fun egg, for girls', name_fr = 'Œuf Tika Fun, pour filles' where id = 'pos-3921' and name_en is null;
update public.products set name_en = 'Tika Fun egg, for boys', name_fr = 'Œuf Tika Fun, pour garçons' where id = 'pos-3922' and name_en is null;
update public.products set name_en = 'Corona milk King chocolate', name_fr = 'Chocolat Corona lait King' where id = 'pos-4308' and name_en is null;
update public.products set name_en = 'Nutella B-Ready 22 g', name_fr = 'Nutella B-Ready 22 g' where id = 'pos-4360' and name_en is null;
update public.products set name_en = 'El Abd Chunks cookies with chocolate pieces, 6 pieces', name_fr = 'Cookies El Abd Chunks aux éclats de chocolat, 6 pièces' where id = 'pos-4896' and name_en is null;
update public.products set name_en = 'Galaxy milk chocolate 56 g', name_fr = 'Chocolat Galaxy au lait 56 g' where id = 'pos-4927' and name_en is null;
update public.products set name_en = 'Kinder Bueno White chocolate 43 g', name_fr = 'Chocolat Kinder Bueno White 43 g' where id = 'pos-5209' and name_en is null;
update public.products set name_en = 'Corona dark King chocolate', name_fr = 'Chocolat Corona noir King' where id = 'pos-6018' and name_en is null;
update public.products set name_en = 'Galaxy chocolate 18 g', name_fr = 'Chocolat Galaxy 18 g' where id = 'pos-6139' and name_en is null;
update public.products set name_en = 'Dream chocolate cake mix 400 g', name_fr = 'Préparation pour cake chocolat Dream 400 g' where id = 'pos-646' and name_en is null;
update public.products set name_en = 'Dream chocolate sponge cake 400 g', name_fr = 'Cake éponge chocolat Dream 400 g' where id = 'pos-650' and name_en is null;
update public.products set name_en = 'Dream chocolate muffin cake 390 g', name_fr = 'Cake muffin chocolat Dream 390 g' where id = 'pos-655' and name_en is null;
update public.products set name_en = 'Dream chocolate molten cake 400 g', name_fr = 'Cake fondant chocolat Dream 400 g' where id = 'pos-656' and name_en is null;
update public.products set name_en = 'Dream dark raw chocolate 200 g', name_fr = 'Chocolat noir brut Dream 200 g' where id = 'pos-678' and name_en is null;
update public.products set name_en = 'Jawaher assorted chocolate 625 g', name_fr = 'Chocolat assorti Jawaher 625 g' where id = 'pos-6784' and name_en is null;
update public.products set name_en = 'Dream milk raw chocolate 200 g', name_fr = 'Chocolat au lait brut Dream 200 g' where id = 'pos-679' and name_en is null;
update public.products set name_en = 'Dream white raw chocolate 200 g', name_fr = 'Chocolat blanc brut Dream 200 g' where id = 'pos-680' and name_en is null;
update public.products set name_en = 'Dream extra dark raw chocolate 200 g', name_fr = 'Chocolat noir brut extra Dream 200 g' where id = 'pos-681' and name_en is null;
update public.products set name_en = 'Corona Extra Milk King chocolate', name_fr = 'Chocolat Corona Extra Milk King' where id = 'pos-6841' and name_en is null;
update public.products set name_en = 'Corona Crispy King chocolate', name_fr = 'Chocolat Corona Crispy King' where id = 'pos-6842' and name_en is null;
update public.products set name_en = 'Corona King Light chocolate', name_fr = 'Chocolat Corona King Light' where id = 'pos-6843' and name_en is null;
update public.products set name_en = 'Corona Fruit strawberry chocolate', name_fr = 'Chocolat Corona Fruit fraise' where id = 'pos-6845' and name_en is null;
update public.products set name_en = 'Corona Fruit orange chocolate', name_fr = 'Chocolat Corona Fruit orange' where id = 'pos-6846' and name_en is null;
update public.products set name_en = 'Corona Fruit mint chocolate', name_fr = 'Chocolat Corona Fruit menthe' where id = 'pos-6847' and name_en is null;
update public.products set name_en = 'Friska sticks, hazelnut chocolate, 2 pieces', name_fr = 'Sticks Friska, chocolat noisette, 2 pièces' where id = 'pos-7121' and name_en is null;
update public.products set name_en = 'Galaxy hazelnut chocolate 18 g', name_fr = 'Chocolat Galaxy noisette 18 g' where id = 'pos-7254' and name_en is null;
update public.products set name_en = 'Raw black chocolate', name_fr = 'Chocolat noir brut' where id = 'pos-7300' and name_en is null;
update public.products set name_en = 'Raw white chocolate', name_fr = 'Chocolat blanc brut' where id = 'pos-7301' and name_en is null;
update public.products set name_en = 'Cadbury hazelnut chocolate 10 g', name_fr = 'Chocolat noisette Cadbury 10 g' where id = 'pos-8412' and name_en is null;
update public.products set name_en = 'Stroop waffle 30 g, chocolate', name_fr = 'Gaufre stroop 30 g, chocolat' where id = 'pos-9030' and name_en is null;
update public.products set name_en = 'Flutes creamy chocolate, 2 fingers', name_fr = 'Chocolat Flutes crémeux, 2 doigts' where id = 'pos-9606' and name_en is null;
update public.products set name_en = 'Cadbury Oreo chocolate 35 g', name_fr = 'Chocolat Cadbury Oreo 35 g' where id = 'pos-9654' and name_en is null;
update public.products set name_en = 'Twix wafer roll chocolate 22.5 g', name_fr = 'Chocolat Twix wafer roulé 22,5 g' where id = 'pos-9765' and name_en is null;
update public.products set name_en = 'Moro Moro chocolate 35 g', name_fr = 'Chocolat Moro Moro 35 g' where id = 'pos-9825' and name_en is null;
