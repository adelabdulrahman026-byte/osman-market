-- 20270222_product_names_46.sql
--
-- Product names, batch 46: the first 80 unnamed rows of «مشروبات قهوة», in id order.
-- The department is read as coalesce(category_override, category_id).
--
-- Same rules as batches 1 to 45. «ظرف» is a sachet, «باوتش» a pouch,
-- «برطمان» a jar, «صفيح» a tin; 3*1 is written 3-in-1 in English and 3 en 1 in
-- French. The packaging word in unit2_label stays data and is display
-- translated, not repeated here.
-- Every statement is guarded with "and name_en is null".
--
-- Safe to re-run.

update public.products set name_en = 'Nescafé Classic 190 g', name_fr = 'Nescafé Classique 190 g' where id = 'pos-11027' and name_en is null;
update public.products set name_en = 'Nescafé unsweetened cappuccino sachet', name_fr = 'Cappuccino Nescafé non sucré sachet' where id = 'pos-11028' and name_en is null;
update public.products set name_en = 'Nescafé Black Egypt Cafe 50 g', name_fr = 'Nescafé Black Egypt Cafe 50 g' where id = 'pos-12104' and name_en is null;
update public.products set name_en = 'Nescafé Black Egypt Cafe sachet 2 g', name_fr = 'Nescafé Black Egypt Cafe sachet 2 g' where id = 'pos-12106' and name_en is null;
update public.products set name_en = 'Shaheen espresso coffee 200 g', name_fr = 'Café espresso Shaheen 200 g' where id = 'pos-12598' and name_en is null;
update public.products set name_en = 'Abu Auf Nescafé Gold 100 g', name_fr = 'Nescafé Gold Abu Auf 100 g' where id = 'pos-12933' and name_en is null;
update public.products set name_en = 'Abu Auf Nescafé Classic 100 g', name_fr = 'Nescafé Classique Abu Auf 100 g' where id = 'pos-12934' and name_en is null;
update public.products set name_en = 'Abu Auf Nescafé Classic 50 g', name_fr = 'Nescafé Classique Abu Auf 50 g' where id = 'pos-12935' and name_en is null;
update public.products set name_en = 'Abu Auf Nescafé Gold 50 g', name_fr = 'Nescafé Gold Abu Auf 50 g' where id = 'pos-13381' and name_en is null;
update public.products set name_en = 'Nestlé Ice Coffee cappuccino', name_fr = 'Café glacé Nestlé cappuccino' where id = 'pos-13515' and name_en is null;
update public.products set name_en = 'Nescafé pouch 200 g', name_fr = 'Nescafé pouch 200 g' where id = 'pos-13874' and name_en is null;
update public.products set name_en = 'Nescafé espresso sachet 1 g', name_fr = 'Nescafé espresso sachet 1 g' where id = 'pos-13875' and name_en is null;
update public.products set name_en = 'Abu Auf Gold instant coffee 1-in-1', name_fr = 'Café instantané Gold Abu Auf 1 en 1' where id = 'pos-14150' and name_en is null;
update public.products set name_en = 'Torabika Indonesian cappuccino 25 g', name_fr = 'Cappuccino indonésien Torabika 25 g' where id = 'pos-14387' and name_en is null;
update public.products set name_en = 'Hatlow waffle cone coffee 100 g', name_fr = 'Cône gaufré Hatlow café 100 g' where id = 'pos-14486' and name_en is null;
update public.products set name_en = 'Abu Auf instant coffee 2-in-1', name_fr = 'Café instantané Abu Auf 2 en 1' where id = 'pos-14516' and name_en is null;
update public.products set name_en = 'Ali Café creamy white coffee 30 g', name_fr = 'Café blanc crémeux Ali Café 30 g' where id = 'pos-14800' and name_en is null;
update public.products set name_en = 'Ali Café 3-in-1 salted caramel 18 g', name_fr = 'Ali Café 3 en 1 caramel salé 18 g' where id = 'pos-14801' and name_en is null;
update public.products set name_en = 'Ali Café 3-in-1 original 18 g', name_fr = 'Ali Café 3 en 1 original 18 g' where id = 'pos-14802' and name_en is null;
update public.products set name_en = 'Ali Café instant cappuccino 25 g', name_fr = 'Cappuccino instantané Ali Café 25 g' where id = 'pos-14803' and name_en is null;
update public.products set name_en = 'Ali Café 4-in-1 with ginseng 12 g', name_fr = 'Ali Café 4 en 1 au ginseng 12 g' where id = 'pos-14804' and name_en is null;
update public.products set name_en = 'Ali Café 2-in-1 classic 12 g', name_fr = 'Ali Café 2 en 1 classique 12 g' where id = 'pos-14805' and name_en is null;
update public.products set name_en = 'Ali Café 3-in-1 classic 12 g', name_fr = 'Ali Café 3 en 1 classique 12 g' where id = 'pos-14806' and name_en is null;
update public.products set name_en = 'Ali Café 5-in-1 with ginseng 20 g', name_fr = 'Ali Café 5 en 1 au ginseng 20 g' where id = 'pos-14807' and name_en is null;
update public.products set name_en = 'El Naggar plain gold coffee 250 g', name_fr = 'Café Gold nature El Naggar 250 g' where id = 'pos-15088' and name_en is null;
update public.products set name_en = 'Ali Café 3-in-1 original 18 g', name_fr = 'Ali Café 3 en 1 original 18 g' where id = 'pos-15116' and name_en is null;
update public.products set name_en = 'Nescafé Gold pouch 190 g', name_fr = 'Nescafé Gold pouch 190 g' where id = 'pos-15199' and name_en is null;
update public.products set name_en = 'Nescafé Gold pouch 47 g', name_fr = 'Nescafé Gold pouch 47 g' where id = 'pos-15200' and name_en is null;
update public.products set name_en = 'Nescafé Gold pouch 95 g', name_fr = 'Nescafé Gold pouch 95 g' where id = 'pos-15201' and name_en is null;
update public.products set name_en = 'Abu Auf Classic instant coffee 1-in-1', name_fr = 'Café instantané Classique Abu Auf 1 en 1' where id = 'pos-15498' and name_en is null;
update public.products set name_en = 'Nescafé Roots 2-in-1', name_fr = 'Nescafé Roots 2 en 1' where id = 'pos-15527' and name_en is null;
update public.products set name_en = 'Nescafé Roots 3-in-1', name_fr = 'Nescafé Roots 3 en 1' where id = 'pos-15528' and name_en is null;
update public.products set name_en = 'Nescafé 3-in-1 Ali Café hazelnut', name_fr = 'Nescafé 3 en 1 Ali Café noisette' where id = 'pos-15582' and name_en is null;
update public.products set name_en = 'Shaheen espresso coffee creamy 200 g', name_fr = 'Café espresso Shaheen crémeux 200 g' where id = 'pos-15647' and name_en is null;
update public.products set name_en = 'MiMix butter bonbon coffee', name_fr = 'Bonbon au beurre MiMix café' where id = 'pos-15789' and name_en is null;
update public.products set name_en = 'Shaheen ground coffee 1-in-1', name_fr = 'Café moulu Shaheen 1 en 1' where id = 'pos-15956' and name_en is null;
update public.products set name_en = 'So Sweet jar cake coffee', name_fr = 'Jar cake So Sweet café' where id = 'pos-15962' and name_en is null;
update public.products set name_en = 'Nescafé Gold Bon Aroma 50 g', name_fr = 'Nescafé Gold Bon Aroma 50 g' where id = 'pos-16146' and name_en is null;
update public.products set name_en = 'Nescafé Classic Bon Aroma 50 g', name_fr = 'Nescafé Classique Bon Aroma 50 g' where id = 'pos-16147' and name_en is null;
update public.products set name_en = 'Uni Café Classic 2 g', name_fr = 'Uni Café Classique 2 g' where id = 'pos-16169' and name_en is null;
update public.products set name_en = 'Uni Café 2-in-1', name_fr = 'Uni Café 2 en 1' where id = 'pos-16170' and name_en is null;
update public.products set name_en = 'Uni Café Gold sachet', name_fr = 'Uni Café Gold sachet' where id = 'pos-16172' and name_en is null;
update public.products set name_en = 'Uni Café cappuccino caramel', name_fr = 'Cappuccino Uni Café caramel' where id = 'pos-16176' and name_en is null;
update public.products set name_en = 'Uni Café cappuccino hazelnut', name_fr = 'Cappuccino Uni Café noisette' where id = 'pos-16177' and name_en is null;
update public.products set name_en = 'Uni Café cappuccino original', name_fr = 'Cappuccino Uni Café original' where id = 'pos-16178' and name_en is null;
update public.products set name_en = 'Uni Café cappuccino diet', name_fr = 'Cappuccino Uni Café light' where id = 'pos-16179' and name_en is null;
update public.products set name_en = 'Uni Café hot chocolate', name_fr = 'Chocolat chaud Uni Café' where id = 'pos-16180' and name_en is null;
update public.products set name_en = 'Uni Café hot chocolate hazelnut', name_fr = 'Chocolat chaud Uni Café noisette' where id = 'pos-16181' and name_en is null;
update public.products set name_en = 'Ali Café 3-in-1 classic', name_fr = 'Ali Café 3 en 1 classique' where id = 'pos-16212' and name_en is null;
update public.products set name_en = 'Uni Café chocolate cappuccino 20 g', name_fr = 'Cappuccino chocolat Uni Café 20 g' where id = 'pos-16321' and name_en is null;
update public.products set name_en = 'Uni Café 3-in-1 original 20 g', name_fr = 'Uni Café 3 en 1 original 20 g' where id = 'pos-16322' and name_en is null;
update public.products set name_en = 'Nescafé Gold Bon Aroma 100 g', name_fr = 'Nescafé Gold Bon Aroma 100 g' where id = 'pos-16328' and name_en is null;
update public.products set name_en = 'Café Oh milkshake chocolate 31 g', name_fr = 'Milkshake Café Oh chocolat 31 g' where id = 'pos-16338' and name_en is null;
update public.products set name_en = 'Café Oh milkshake strawberry 31 g', name_fr = 'Milkshake Café Oh fraise 31 g' where id = 'pos-16339' and name_en is null;
update public.products set name_en = 'Café Oh milkshake coffee 31 g', name_fr = 'Milkshake Café Oh café 31 g' where id = 'pos-16340' and name_en is null;
update public.products set name_en = 'Nescafé Gold Insta Mug 200 g tin', name_fr = 'Nescafé Gold Insta Mug 200 g boîte métal' where id = 'pos-16659' and name_en is null;
update public.products set name_en = 'Bonjourno Mazagou cappuccino 18 g', name_fr = 'Cappuccino Bonjourno Mazagou 18 g' where id = 'pos-16681' and name_en is null;
update public.products set name_en = 'Nescafé Classic Bon Aroma 100 g', name_fr = 'Nescafé Classique Bon Aroma 100 g' where id = 'pos-16974' and name_en is null;
update public.products set name_en = 'Ali Café Nescafé Gold jar 100 g', name_fr = 'Nescafé Gold bocal Ali Café 100 g' where id = 'pos-17025' and name_en is null;
update public.products set name_en = 'Nescafé 3-in-1 Shot', name_fr = 'Nescafé 3 en 1 Shot' where id = 'pos-17292' and name_en is null;
update public.products set name_en = 'Nescafé 3-in-1 Extra Shot', name_fr = 'Nescafé 3 en 1 Extra Shot' where id = 'pos-17293' and name_en is null;
update public.products set name_en = 'Nescafé 3-in-1 Caramel Shot', name_fr = 'Nescafé 3 en 1 Caramel Shot' where id = 'pos-17294' and name_en is null;
update public.products set name_en = 'Nescafé 3-in-1 Chocolate Shot', name_fr = 'Nescafé 3 en 1 Chocolate Shot' where id = 'pos-17295' and name_en is null;
update public.products set name_en = 'Nescafé Suleiman Classic 60 g', name_fr = 'Nescafé Suleiman Classique 60 g' where id = 'pos-17351' and name_en is null;
update public.products set name_en = 'Nescafé Gold Bon Aroma 200 g', name_fr = 'Nescafé Gold Bon Aroma 200 g' where id = 'pos-17431' and name_en is null;
update public.products set name_en = 'Nescafé Gold cappuccino bag 3-in-1', name_fr = 'Cappuccino Nescafé Gold sachet 3 en 1' where id = 'pos-1750' and name_en is null;
update public.products set name_en = 'Nescafé Rich bag 3-in-1', name_fr = 'Nescafé Rich sachet 3 en 1' where id = 'pos-1751' and name_en is null;
update public.products set name_en = 'Nescafé Milk sachet 3-in-1', name_fr = 'Nescafé Milk sachet 3 en 1' where id = 'pos-1752' and name_en is null;
update public.products set name_en = 'Abu Auf protein bar coffee, cocoa and chocolate 70 g', name_fr = 'Barre protéinée Abu Auf café, cacao et chocolat 70 g' where id = 'pos-17538' and name_en is null;
update public.products set name_en = 'Nescafé Gold bag', name_fr = 'Nescafé Gold sachet' where id = 'pos-1754' and name_en is null;
update public.products set name_en = 'Nescafé Black sachet', name_fr = 'Nescafé Black sachet' where id = 'pos-1755' and name_en is null;
update public.products set name_en = 'Nescafé Classic pouch 18 g', name_fr = 'Nescafé Classique pouch 18 g' where id = 'pos-1756' and name_en is null;
update public.products set name_en = 'Nescafé sachet 2-in-1', name_fr = 'Nescafé sachet 2 en 1' where id = 'pos-1758' and name_en is null;
update public.products set name_en = 'Nescafé Classic jar 50 g', name_fr = 'Nescafé Classique bocal 50 g' where id = 'pos-1759' and name_en is null;
update public.products set name_en = 'Nescafé Chocolate sachet 3-in-1', name_fr = 'Nescafé Chocolat sachet 3 en 1' where id = 'pos-1763' and name_en is null;
update public.products set name_en = 'Nescafé Hazelnut sachet 3-in-1', name_fr = 'Nescafé Noisette sachet 3 en 1' where id = 'pos-1764' and name_en is null;
update public.products set name_en = 'Nescafé Caramel sachet 3-in-1', name_fr = 'Nescafé Caramel sachet 3 en 1' where id = 'pos-1766' and name_en is null;
update public.products set name_en = 'Nescafé Original sachet 3-in-1', name_fr = 'Nescafé Original sachet 3 en 1' where id = 'pos-1767' and name_en is null;
update public.products set name_en = 'MiMix toffee 9 pieces caramel coffee', name_fr = 'Toffee MiMix 9 pièces caramel café' where id = 'pos-17869' and name_en is null;
update public.products set name_en = 'Nescafé pouch 95 g, 15% lower price', name_fr = 'Nescafé pouch 95 g, 15 % moins cher' where id = 'pos-17910' and name_en is null;
