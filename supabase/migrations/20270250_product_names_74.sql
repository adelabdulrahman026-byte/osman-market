-- 20270250_product_names_74.sql
--
-- Product names, batch 74: the first 80 unnamed rows of «مشروبات غازية», in id order.
-- The department is read as coalesce(category_override, category_id).
--
-- Same rules as batches 1 to 73. كانز is a can, زجاج a glass bottle, بلاستيك a
-- plastic bottle, and «+ 500 مل زيادة» is the free top-up and stays in the name.
-- A few cosmetics sit in this department and are named as what they are.
-- Every statement is guarded with "and name_en is null".
--
-- Safe to re-run.

update public.products set name_en = 'Big Cola 200 ml', name_fr = 'Big Cola 200 ml' where id = 'pos-12327' and name_en is null;
update public.products set name_en = 'V7 cola fizzy drink 300 ml', name_fr = 'Boisson gazeuse V7 cola 300 ml' where id = 'pos-12579' and name_en is null;
update public.products set name_en = 'Coca-Cola Zero 1 L', name_fr = 'Coca-Cola Zero 1 L' where id = 'pos-12581' and name_en is null;
update public.products set name_en = 'Coca-Cola can 320 ml', name_fr = 'Coca-Cola canette 320 ml' where id = 'pos-13498' and name_en is null;
update public.products set name_en = 'Fanta red apple plastic 300 ml', name_fr = 'Fanta pomme rouge plastique 300 ml' where id = 'pos-13591' and name_en is null;
update public.products set name_en = 'Maxi Cola orange 400 ml', name_fr = 'Maxi Cola orange 400 ml' where id = 'pos-13633' and name_en is null;
update public.products set name_en = 'Big Cola 1.25 L', name_fr = 'Big Cola 1,25 L' where id = 'pos-13659' and name_en is null;
update public.products set name_en = 'Bopana collagen and honey face scrub 300 ml', name_fr = 'Gommage visage collagène et miel Bopana 300 ml' where id = 'pos-13716' and name_en is null;
update public.products set name_en = 'Diva hand wash 480 ml cola scent', name_fr = 'Savon mains Diva 480 ml parfum cola' where id = 'pos-14873' and name_en is null;
update public.products set name_en = 'Sprite Zero 330 ml glass', name_fr = 'Sprite Zero 330 ml verre' where id = 'pos-15005' and name_en is null;
update public.products set name_en = 'Coca-Cola Action Zero can 330 ml', name_fr = 'Coca-Cola Action Zero canette 330 ml' where id = 'pos-15006' and name_en is null;
update public.products set name_en = 'Hatlow candy cola, assorted flavours', name_fr = 'Bonbon cola Hatlow, saveurs assorties' where id = 'pos-15133' and name_en is null;
update public.products set name_en = 'Ubee cola jelly, 1 piece', name_fr = 'Gelée cola Ubee, 1 pièce' where id = 'pos-15444' and name_en is null;
update public.products set name_en = 'Sprite can 330 ml, 10% extra', name_fr = 'Sprite canette 330 ml, 10 % en plus' where id = 'pos-15660' and name_en is null;
update public.products set name_en = 'Dolce granita cola flavour', name_fr = 'Granita Dolce saveur cola' where id = 'pos-16689' and name_en is null;
update public.products set name_en = 'Coca-Cola Action Zero plastic 300 ml', name_fr = 'Coca-Cola Action Zero plastique 300 ml' where id = 'pos-16691' and name_en is null;
update public.products set name_en = 'Pepsi Diet glass 300 ml', name_fr = 'Pepsi Diet verre 300 ml' where id = 'pos-16881' and name_en is null;
update public.products set name_en = 'Maxi Cola lemon mint can 300 ml', name_fr = 'Maxi Cola citron menthe canette 300 ml' where id = 'pos-16926' and name_en is null;
update public.products set name_en = 'Maxi Cola lemon can 300 ml', name_fr = 'Maxi Cola citron canette 300 ml' where id = 'pos-16927' and name_en is null;
update public.products set name_en = 'Maxi Cola orange can 300 ml', name_fr = 'Maxi Cola orange canette 300 ml' where id = 'pos-16928' and name_en is null;
update public.products set name_en = 'Maxi Cola cola can 300 ml', name_fr = 'Maxi Cola cola canette 300 ml' where id = 'pos-16929' and name_en is null;
update public.products set name_en = 'Maxi Cola 2 L', name_fr = 'Maxi Cola 2 L' where id = 'pos-16933' and name_en is null;
update public.products set name_en = 'Maxi Cola 1 L', name_fr = 'Maxi Cola 1 L' where id = 'pos-16934' and name_en is null;
update public.products set name_en = 'Reese''s chocolate 42 g', name_fr = 'Chocolat Reese''s 42 g' where id = 'pos-17059' and name_en is null;
update public.products set name_en = 'Coca-Cola Action Zero plastic 500 ml', name_fr = 'Coca-Cola Action Zero plastique 500 ml' where id = 'pos-17176' and name_en is null;
update public.products set name_en = 'Coca-Cola Action Fiva 500 ml', name_fr = 'Coca-Cola Action Fiva 500 ml' where id = 'pos-17177' and name_en is null;
update public.products set name_en = 'Fanta Geep lemon mint can 240 ml', name_fr = 'Fanta Geep citron menthe canette 240 ml' where id = 'pos-17260' and name_en is null;
update public.products set name_en = 'Fanta lemon mint plastic 300 ml', name_fr = 'Fanta citron menthe plastique 300 ml' where id = 'pos-17261' and name_en is null;
update public.products set name_en = 'Hatlow sour tubes cola 13 g', name_fr = 'Tubes acidulés Hatlow cola 13 g' where id = 'pos-17399' and name_en is null;
update public.products set name_en = 'Sprite can 300 ml', name_fr = 'Sprite canette 300 ml' where id = 'pos-17400' and name_en is null;
update public.products set name_en = 'V7 strawberry fizzy drink 300 ml', name_fr = 'Boisson gazeuse V7 fraise 300 ml' where id = 'pos-17444' and name_en is null;
update public.products set name_en = 'V7 lemon mint fizzy drink 300 ml', name_fr = 'Boisson gazeuse V7 citron menthe 300 ml' where id = 'pos-17445' and name_en is null;
update public.products set name_en = 'V7 berry fizzy drink 300 ml', name_fr = 'Boisson gazeuse V7 fruits rouges 300 ml' where id = 'pos-17446' and name_en is null;
update public.products set name_en = 'V7 pineapple fizzy drink 300 ml', name_fr = 'Boisson gazeuse V7 ananas 300 ml' where id = 'pos-17447' and name_en is null;
update public.products set name_en = 'V7 coconut fizzy drink 300 ml', name_fr = 'Boisson gazeuse V7 coco 300 ml' where id = 'pos-17448' and name_en is null;
update public.products set name_en = 'V7 pomegranate fizzy drink 300 ml', name_fr = 'Boisson gazeuse V7 grenade 300 ml' where id = 'pos-17449' and name_en is null;
update public.products set name_en = 'V7 apple barley fizzy drink 300 ml', name_fr = 'Boisson gazeuse V7 pomme orge 300 ml' where id = 'pos-17450' and name_en is null;
update public.products set name_en = 'V7 lemon fizzy drink 300 ml', name_fr = 'Boisson gazeuse V7 citron 300 ml' where id = 'pos-17451' and name_en is null;
update public.products set name_en = 'V7 cola diet fizzy drink 300 ml', name_fr = 'Boisson gazeuse V7 cola light 300 ml' where id = 'pos-17452' and name_en is null;
update public.products set name_en = 'Cola Tutti Frutti gum', name_fr = 'Chewing-gum cola Tutti Frutti' where id = 'pos-17633' and name_en is null;
update public.products set name_en = 'Juicy Drop cola lollipop', name_fr = 'Sucette Juicy Drop cola' where id = 'pos-17639' and name_en is null;
update public.products set name_en = 'Fanta lemon 1.25 L', name_fr = 'Fanta citron 1,25 L' where id = 'pos-17682' and name_en is null;
update public.products set name_en = 'Sprite 1.25 L', name_fr = 'Sprite 1,25 L' where id = 'pos-17760' and name_en is null;
update public.products set name_en = 'Magical cola jelly 80 g', name_fr = 'Gelée Magical cola 80 g' where id = 'pos-17841' and name_en is null;
update public.products set name_en = 'Maxi Cola 400 ml', name_fr = 'Maxi Cola 400 ml' where id = 'pos-18038' and name_en is null;
update public.products set name_en = 'Maxi Cola Diet 400 ml', name_fr = 'Maxi Cola Diet 400 ml' where id = 'pos-18039' and name_en is null;
update public.products set name_en = 'Damla sour jelly cola flavour 30 g', name_fr = 'Gelée acidulée Damla cola 30 g' where id = 'pos-18229' and name_en is null;
update public.products set name_en = 'Fanta red apple 1.25 L', name_fr = 'Fanta pomme rouge 1,25 L' where id = 'pos-18244' and name_en is null;
update public.products set name_en = 'Coca-Cola Zero can 300 ml', name_fr = 'Coca-Cola Zero canette 300 ml' where id = 'pos-18245' and name_en is null;
update public.products set name_en = 'Hatlow sour tubes cola 13 g', name_fr = 'Tubes acidulés Hatlow cola 13 g' where id = 'pos-18367' and name_en is null;
update public.products set name_en = 'Coca-Cola Fiva can 300 ml', name_fr = 'Coca-Cola Fiva canette 300 ml' where id = 'pos-18456' and name_en is null;
update public.products set name_en = 'Fanta orange 1.25 L', name_fr = 'Fanta orange 1,25 L' where id = 'pos-18531' and name_en is null;
update public.products set name_en = 'Collagra roll-on 120 ml, pack of 2, cotton scent', name_fr = 'Roll-on Collagra 120 ml, lot de 2, parfum coton' where id = 'pos-18583' and name_en is null;
update public.products set name_en = 'Collagra roll-on 120 ml, pack of 2, rose scent', name_fr = 'Roll-on Collagra 120 ml, lot de 2, parfum rose' where id = 'pos-18584' and name_en is null;
update public.products set name_en = 'Collagra roll-on 60 ml, pack of 2, unscented', name_fr = 'Roll-on Collagra 60 ml, lot de 2, sans parfum' where id = 'pos-18585' and name_en is null;
update public.products set name_en = 'Collagra roll-on 60 ml, pack of 2, oud scent', name_fr = 'Roll-on Collagra 60 ml, lot de 2, parfum oud' where id = 'pos-18586' and name_en is null;
update public.products set name_en = 'Sprite Zero can 320 ml', name_fr = 'Sprite Zero canette 320 ml' where id = 'pos-18589' and name_en is null;
update public.products set name_en = 'Prestis cola bonbon, 9 pieces', name_fr = 'Bonbon cola Prestis, 9 pièces' where id = 'pos-18610' and name_en is null;
update public.products set name_en = 'Ubee cola jelly', name_fr = 'Gelée cola Ubee' where id = 'pos-18674' and name_en is null;
update public.products set name_en = 'Bopana collagen sheet mask', name_fr = 'Masque en feuille collagène Bopana' where id = 'pos-18823' and name_en is null;
update public.products set name_en = 'Fanta orange can 240 g', name_fr = 'Fanta orange canette 240 g' where id = 'pos-18952' and name_en is null;
update public.products set name_en = 'Coca-Cola Zero glass 330 ml', name_fr = 'Coca-Cola Zero verre 330 ml' where id = 'pos-18953' and name_en is null;
update public.products set name_en = 'Zac Advantage spray 25 ml', name_fr = 'Spray Zac Advantage 25 ml' where id = 'pos-19252' and name_en is null;
update public.products set name_en = 'Hatlow sour cola 13 g', name_fr = 'Hatlow cola acidulé 13 g' where id = 'pos-19266' and name_en is null;
update public.products set name_en = 'Flamenco cola flavour', name_fr = 'Flamenco saveur cola' where id = 'pos-19668' and name_en is null;
update public.products set name_en = 'Coca-Cola Coffee can 240 ml', name_fr = 'Coca-Cola Coffee canette 240 ml' where id = 'pos-19676' and name_en is null;
update public.products set name_en = 'Yamila jelly cola 35 g', name_fr = 'Gelée Yamila cola 35 g' where id = 'pos-19712' and name_en is null;
update public.products set name_en = 'Coca-Cola Zero Zero can 240 ml', name_fr = 'Coca-Cola Zero Zero canette 240 ml' where id = 'pos-19948' and name_en is null;
update public.products set name_en = 'Wiley''s cola fizzy drink 375 ml', name_fr = 'Boisson gazeuse cola Wiley''s 375 ml' where id = 'pos-20010' and name_en is null;
update public.products set name_en = 'Fayrouz pineapple malt drink 330 ml', name_fr = 'Boisson malt Fayrouz ananas 330 ml' where id = 'pos-3196' and name_en is null;
update public.products set name_en = 'Birell malt drink can 330 ml', name_fr = 'Boisson malt Birell canette 330 ml' where id = 'pos-3198' and name_en is null;
update public.products set name_en = 'Schweppes peach can 300 ml', name_fr = 'Schweppes pêche canette 300 ml' where id = 'pos-3466' and name_en is null;
update public.products set name_en = 'Coca-Cola bottle 2 L + 500 ml extra', name_fr = 'Coca-Cola bouteille 2 L + 500 ml en plus' where id = 'pos-3666' and name_en is null;
update public.products set name_en = 'Fanta orange 2 L + 500 ml extra', name_fr = 'Fanta orange 2 L + 500 ml en plus' where id = 'pos-3669' and name_en is null;
update public.products set name_en = 'Schweppes pineapple 2 L', name_fr = 'Schweppes ananas 2 L' where id = 'pos-3671' and name_en is null;
update public.products set name_en = 'Schweppes pomegranate 2 L', name_fr = 'Schweppes grenade 2 L' where id = 'pos-3672' and name_en is null;
update public.products set name_en = 'Schweppes pomegranate can 300 ml', name_fr = 'Schweppes grenade canette 300 ml' where id = 'pos-3675' and name_en is null;
update public.products set name_en = 'Schweppes pineapple 300 ml', name_fr = 'Schweppes ananas 300 ml' where id = 'pos-3676' and name_en is null;
update public.products set name_en = 'Schweppes lemon mint 300 ml', name_fr = 'Schweppes citron menthe 300 ml' where id = 'pos-3677' and name_en is null;
update public.products set name_en = 'Schweppes tangerine 300 ml', name_fr = 'Schweppes mandarine 300 ml' where id = 'pos-3679' and name_en is null;
