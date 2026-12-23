-- 20270207_product_names_31.sql
--
-- Product names, batch 31: the next 80 unnamed rows of «قسم الشيكولاتة»,
-- in id order, pos-17675 through pos-2030.
--
-- Same rules as batches 1 to 30: the Arabic name is never touched, sizes keep
-- their unit, brand names stay as the brand writes them, and French writes
-- decimals with a comma. Every statement is guarded with "and name_en is
-- null", so a hand correction is never overwritten.
--
-- Safe to re-run.

update public.products set name_en = 'Molto Double X 40 g, chocolate and cream', name_fr = 'Molto Double X 40 g, chocolat et crème' where id = 'pos-17675' and name_en is null;
update public.products set name_en = 'Magnum 78 g, Molto chocolate and gram', name_fr = 'Magnum 78 g, Molto chocolat et gram' where id = 'pos-17679' and name_en is null;
update public.products set name_en = 'Onero chocolate cookie, single piece', name_fr = 'Cookie chocolat Onero, une pièce' where id = 'pos-17772' and name_en is null;
update public.products set name_en = 'Bobo sticks 23 g, chocolate', name_fr = 'Sticks Bobo 23 g, chocolat' where id = 'pos-17777' and name_en is null;
update public.products set name_en = 'Crispy bar 40 g, Coco Lover hazelnut chocolate', name_fr = 'Barre croustillante 40 g, Coco Lover chocolat noisette' where id = 'pos-17807' and name_en is null;
update public.products set name_en = 'Molto King 124 g, hazelnut chocolate', name_fr = 'Molto King 124 g, chocolat noisette' where id = 'pos-17861' and name_en is null;
update public.products set name_en = 'Corona dark couverture chocolate 150 g', name_fr = 'Chocolat noir couverture Corona 150 g' where id = 'pos-17881' and name_en is null;
update public.products set name_en = 'Abu Auf maamoul, single piece, white chocolate', name_fr = 'Maamoul Abu Auf, une pièce, chocolat blanc' where id = 'pos-17901' and name_en is null;
update public.products set name_en = 'Abu Auf maamoul, single piece, chocolate', name_fr = 'Maamoul Abu Auf, une pièce, chocolat' where id = 'pos-17902' and name_en is null;
update public.products set name_en = 'Lindor chocolate pen 38 g', name_fr = 'Crayon chocolat Lindor 38 g' where id = 'pos-18044' and name_en is null;
update public.products set name_en = 'Fun Day popcorn 50 g, chocolate and toffee', name_fr = 'Popcorn Fun Day 50 g, chocolat et toffee' where id = 'pos-18047' and name_en is null;
update public.products set name_en = 'Twix single chocolate 23 g', name_fr = 'Chocolat Twix single 23 g' where id = 'pos-18050' and name_en is null;
update public.products set name_en = 'Day Light chocolate, Tika Fun Fekka', name_fr = 'Chocolat Day Light, Tika Fun Fekka' where id = 'pos-18082' and name_en is null;
update public.products set name_en = 'Delights chocolate roll cake', name_fr = 'Cake roulé Delights chocolat' where id = 'pos-18155' and name_en is null;
update public.products set name_en = 'Domty hazelnut chocolate pate', name_fr = 'Pâté Domty chocolat noisette' where id = 'pos-18166' and name_en is null;
update public.products set name_en = 'Moro chocolate 20 g', name_fr = 'Chocolat Moro 20 g' where id = 'pos-18193' and name_en is null;
update public.products set name_en = 'Himto chocolate egg toy, for boys', name_fr = 'Œuf en chocolat Himto avec jouet, pour garçons' where id = 'pos-18215' and name_en is null;
update public.products set name_en = 'Fun Day muffin cake 64 g, vanilla with chocolate pieces', name_fr = 'Cake muffin Fun Day 64 g, vanille et éclats de chocolat' where id = 'pos-18220' and name_en is null;
update public.products set name_en = 'Fun Day muffin cake 64 g, chocolate pieces', name_fr = 'Cake muffin Fun Day 64 g, éclats de chocolat' where id = 'pos-18221' and name_en is null;
update public.products set name_en = 'Raz hazelnut chocolate cupcake, single piece', name_fr = 'Cupcake Raz chocolat noisette, une pièce' where id = 'pos-18226' and name_en is null;
update public.products set name_en = 'Raz white chocolate cupcake, single piece', name_fr = 'Cupcake Raz chocolat blanc, une pièce' where id = 'pos-18227' and name_en is null;
update public.products set name_en = 'Dedos white chocolate cookies 16 g', name_fr = 'Cookies chocolat blanc Dedos 16 g' where id = 'pos-18248' and name_en is null;
update public.products set name_en = 'Galaxy Crispy chocolate 14 g', name_fr = 'Chocolat Galaxy Crispy 14 g' where id = 'pos-18290' and name_en is null;
update public.products set name_en = 'Galaxy milk chocolate 9 g', name_fr = 'Chocolat Galaxy au lait 9 g' where id = 'pos-18291' and name_en is null;
update public.products set name_en = 'Friday Switch chocolate', name_fr = 'Chocolat Friday Switch' where id = 'pos-18331' and name_en is null;
update public.products set name_en = 'Ritter Sport hazelnut chocolate 100 g', name_fr = 'Chocolat Ritter Sport noisette 100 g' where id = 'pos-18347' and name_en is null;
update public.products set name_en = 'Oreo stick, vanilla chocolate', name_fr = 'Stick Oreo, chocolat vanille' where id = 'pos-18348' and name_en is null;
update public.products set name_en = 'Ritter Sport chocolate with hazelnut pieces 100 g', name_fr = 'Chocolat Ritter Sport éclats de noisette 100 g' where id = 'pos-18350' and name_en is null;
update public.products set name_en = 'Ritter Sport dark hazelnut chocolate 100 g', name_fr = 'Chocolat Ritter Sport noir noisette 100 g' where id = 'pos-18351' and name_en is null;
update public.products set name_en = 'Ferrero Rocher chocolate, 3 pieces', name_fr = 'Chocolat Ferrero Rocher, 3 pièces' where id = 'pos-1841' and name_en is null;
update public.products set name_en = 'Dulce chocolate sauce', name_fr = 'Sauce chocolat Dulce' where id = 'pos-18435' and name_en is null;
update public.products set name_en = 'Snickers chocolate 23 g', name_fr = 'Chocolat Snickers 23 g' where id = 'pos-18513' and name_en is null;
update public.products set name_en = 'Cadbury Bubbly strawberry chocolate 27 g', name_fr = 'Chocolat Cadbury Bubbly fraise 27 g' where id = 'pos-18530' and name_en is null;
update public.products set name_en = 'Jawaher chocolate, 175 g box', name_fr = 'Chocolat Jawaher, boîte 175 g' where id = 'pos-18577' and name_en is null;
update public.products set name_en = 'Cadbury Bubbly Oreo chocolate 27 g', name_fr = 'Chocolat Cadbury Bubbly Oreo 27 g' where id = 'pos-18641' and name_en is null;
update public.products set name_en = 'Moro plain chocolate 35 g', name_fr = 'Chocolat Moro nature 35 g' where id = 'pos-18642' and name_en is null;
update public.products set name_en = 'Milka triple chocolate 90 g', name_fr = 'Chocolat Milka triple 90 g' where id = 'pos-18690' and name_en is null;
update public.products set name_en = 'Trio coconut chocolate Bounty 75 g', name_fr = 'Trio chocolat coco Bounty 75 g' where id = 'pos-18800' and name_en is null;
update public.products set name_en = 'Jawaher assorted chocolate 300 g', name_fr = 'Chocolat assorti Jawaher 300 g' where id = 'pos-18801' and name_en is null;
update public.products set name_en = 'Almarai Treats double chocolate 200 ml', name_fr = 'Almarai Treats double chocolat 200 ml' where id = 'pos-19031' and name_en is null;
update public.products set name_en = 'Todo cupcake filled with chocolate', name_fr = 'Cupcake Todo fourré au chocolat' where id = 'pos-19047' and name_en is null;
update public.products set name_en = 'Mandolin chocolate 15 g', name_fr = 'Chocolat Mandoline 15 g' where id = 'pos-19057' and name_en is null;
update public.products set name_en = 'Break Even fruit chocolate 90 g', name_fr = 'Chocolat Break Even fruits 90 g' where id = 'pos-19189' and name_en is null;
update public.products set name_en = 'Break Even plain chocolate 90 g, 70% cocoa', name_fr = 'Chocolat Break Even nature 90 g, 70% cacao' where id = 'pos-19190' and name_en is null;
update public.products set name_en = 'Break Even dark chocolate 90 g', name_fr = 'Chocolat Break Even noir 90 g' where id = 'pos-19191' and name_en is null;
update public.products set name_en = 'Break Even orange chocolate 90 g', name_fr = 'Chocolat Break Even orange 90 g' where id = 'pos-19192' and name_en is null;
update public.products set name_en = 'Break Even chocolate with whole hazelnuts 90 g', name_fr = 'Chocolat Break Even noisettes entières 90 g' where id = 'pos-19193' and name_en is null;
update public.products set name_en = 'Cadbury Flake chocolate 15 g', name_fr = 'Chocolat Cadbury Flake 15 g' where id = 'pos-19326' and name_en is null;
update public.products set name_en = 'Dark chocolate pound cake', name_fr = 'Pound cake chocolat noir' where id = 'pos-19344' and name_en is null;
update public.products set name_en = 'Twix tiramisu chocolate bar, 2 pieces, 46 g', name_fr = 'Barre chocolatée Twix tiramisu, 2 pièces, 46 g' where id = 'pos-19382' and name_en is null;
update public.products set name_en = 'Dumfy Breadway chocolate and hazelnut sandwich 80 g', name_fr = 'Sandwich chocolat et noisette Dumfy Breadway 80 g' where id = 'pos-19439' and name_en is null;
update public.products set name_en = 'Class A stroop waffle with chocolate and caramel 240 g', name_fr = 'Gaufre stroop Class A chocolat et caramel 240 g' where id = 'pos-19446' and name_en is null;
update public.products set name_en = 'Kinder Bueno Dark chocolate 43 g', name_fr = 'Chocolat Kinder Bueno Dark 43 g' where id = 'pos-19456' and name_en is null;
update public.products set name_en = 'Galaxy Flutes single cream chocolate 11.25 g', name_fr = 'Chocolat Galaxy Flutes single crème 11,25 g' where id = 'pos-19595' and name_en is null;
update public.products set name_en = 'Galaxy strawberry flavour chocolate 30 g', name_fr = 'Chocolat Galaxy saveur fraise 30 g' where id = 'pos-19635' and name_en is null;
update public.products set name_en = 'Danette hazelnut chocolate 85 g', name_fr = 'Chocolat Danette noisette 85 g' where id = 'pos-19727' and name_en is null;
update public.products set name_en = 'Corona extra dark cooking chocolate', name_fr = 'Chocolat de cuisson extra noir Corona' where id = 'pos-19760' and name_en is null;
update public.products set name_en = 'Cadbury Oreo chocolate 28.6 g', name_fr = 'Chocolat Cadbury Oreo 28,6 g' where id = 'pos-19857' and name_en is null;
update public.products set name_en = 'Galaxy kunafa chocolate 90 g', name_fr = 'Chocolat Galaxy kunafa 90 g' where id = 'pos-19863' and name_en is null;
update public.products set name_en = 'Galaxy mixed berry chocolate 80 g', name_fr = 'Chocolat Galaxy fruits rouges 80 g' where id = 'pos-19922' and name_en is null;
update public.products set name_en = 'Galaxy mixed berry chocolate 30 g', name_fr = 'Chocolat Galaxy fruits rouges 30 g' where id = 'pos-19923' and name_en is null;
update public.products set name_en = 'Galaxy plain chocolate 16 g', name_fr = 'Chocolat Galaxy nature 16 g' where id = 'pos-20072' and name_en is null;
update public.products set name_en = 'Galaxy berry chocolate, 11 pieces, 137.5 g', name_fr = 'Chocolat Galaxy fruits rouges, 11 pièces, 137,5 g' where id = 'pos-20073' and name_en is null;
update public.products set name_en = 'Ahla Tella cocoa cream with hazelnut chocolate 800 g', name_fr = 'Chocolat à la crème de cacao noisette Ahla Tella 800 g' where id = 'pos-20136' and name_en is null;
update public.products set name_en = 'Ahla Tella cocoa cream with hazelnut chocolate 220 g', name_fr = 'Chocolat à la crème de cacao noisette Ahla Tella 220 g' where id = 'pos-20137' and name_en is null;
update public.products set name_en = 'Ahla Tella cocoa cream with hazelnut chocolate 400 g', name_fr = 'Chocolat à la crème de cacao noisette Ahla Tella 400 g' where id = 'pos-20138' and name_en is null;
update public.products set name_en = 'Branch premium wheat croissant, chocolate', name_fr = 'Croissant de blé premium Branch, chocolat' where id = 'pos-20149' and name_en is null;
update public.products set name_en = 'Milka Milkinis chocolate 100 g', name_fr = 'Chocolat Milka Milkinis 100 g' where id = 'pos-20176' and name_en is null;
update public.products set name_en = 'Kit Kat Chunky Lotus chocolate 41 g', name_fr = 'Chocolat Kit Kat Chunky Lotus 41 g' where id = 'pos-2019' and name_en is null;
update public.products set name_en = 'Magic Moment sugar-free chocolate sauce 170 g', name_fr = 'Sauce chocolat sans sucre Magic Moment 170 g' where id = 'pos-20190' and name_en is null;
update public.products set name_en = 'Hero chocolate, 1 piece', name_fr = 'Chocolat Hero, 1 pièce' where id = 'pos-20193' and name_en is null;
update public.products set name_en = 'Snickers chocolate 23 g', name_fr = 'Chocolat Snickers 23 g' where id = 'pos-20224' and name_en is null;
update public.products set name_en = 'Dream dark raw cooking chocolate 100 g', name_fr = 'Chocolat de cuisson noir brut Dream 100 g' where id = 'pos-20229' and name_en is null;
update public.products set name_en = 'Kit Kat Chunky plain chocolate 40 g', name_fr = 'Chocolat Kit Kat Chunky nature 40 g' where id = 'pos-2023' and name_en is null;
update public.products set name_en = 'Cadbury toffee caramel crunchy chocolate 36 g', name_fr = 'Chocolat Cadbury toffee caramel croquant 36 g' where id = 'pos-20232' and name_en is null;
update public.products set name_en = 'Dream vanilla chocolate 10 g', name_fr = 'Chocolat vanille Dream 10 g' where id = 'pos-20248' and name_en is null;
update public.products set name_en = 'Cadbury CDM pistachio chocolate 36.5 g', name_fr = 'Chocolat Cadbury CDM pistache 36,5 g' where id = 'pos-20281' and name_en is null;
update public.products set name_en = 'Cadbury Bubbly plain chocolate 87 g', name_fr = 'Chocolat Cadbury Bubbly nature 87 g' where id = 'pos-20295' and name_en is null;
update public.products set name_en = 'Cadbury plain chocolate 160 g', name_fr = 'Chocolat Cadbury nature 160 g' where id = 'pos-20296' and name_en is null;
update public.products set name_en = 'Kit Kat Chunky caramel chocolate 42 g', name_fr = 'Chocolat Kit Kat Chunky caramel 42 g' where id = 'pos-2030' and name_en is null;
