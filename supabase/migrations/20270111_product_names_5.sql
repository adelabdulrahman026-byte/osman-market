-- 20270111_product_names_5.sql
--
-- Product names, batch 5: the next 80 rows of «غير مصنف», in id order
-- (pos-12917 through pos-13610).
--
-- Same rules as batches 1 to 4: the Arabic name is never touched, sizes keep
-- their unit (جم → g، كجم → kg، مل → ml، لتر → L), a price inside the source
-- name («ب 7ج») stays in the price column and out of the generated name, brand
-- names stay as the brand writes them, and French writes decimals with a comma.
-- Every statement is guarded with "and name_en is null", so a name the owner
-- corrects by hand is never overwritten by a later batch.
--
-- Safe to re-run.

update public.products set name_en = 'Sila food wrapping paper roll 30x175', name_fr = 'Rouleau papier alimentaire Sila 30x175' where id = 'pos-12917' and name_en is null;
update public.products set name_en = 'Crunchy assorted flavours', name_fr = 'Crunchy saveurs assorties' where id = 'pos-12926' and name_en is null;
update public.products set name_en = 'Forni Molto margherita pizza', name_fr = 'Pizza margherita Forni Molto' where id = 'pos-12930' and name_en is null;
update public.products set name_en = 'Fun Day marble cake 50 g', name_fr = 'Cake marbré Fun Day 50 g' where id = 'pos-12975' and name_en is null;
update public.products set name_en = 'Forni Molto pizza bases, 3 pieces', name_fr = 'Bases de pizza Forni Molto, 3 pièces' where id = 'pos-12987' and name_en is null;
update public.products set name_en = 'El Arrab orange blossom water 250 ml', name_fr = 'Eau de fleur d''oranger El Arrab 250 ml' where id = 'pos-13048' and name_en is null;
update public.products set name_en = 'Freska choco sticks, 4 pieces', name_fr = 'Bâtons chocolatés Freska, 4 pièces' where id = 'pos-13053' and name_en is null;
update public.products set name_en = 'Heinz barbecue sauce, double pack 125 g', name_fr = 'Sauce barbecue Heinz, double pack 125 g' where id = 'pos-13061' and name_en is null;
update public.products set name_en = 'Heinz mustard 125 g', name_fr = 'Moutarde Heinz 125 g' where id = 'pos-13062' and name_en is null;
update public.products set name_en = 'Harpic Power 700 ml', name_fr = 'Harpic Power 700 ml' where id = 'pos-13091' and name_en is null;
update public.products set name_en = 'Relisho dark soy sauce 150 ml', name_fr = 'Sauce soja foncée Relisho 150 ml' where id = 'pos-13098' and name_en is null;
update public.products set name_en = 'Relisho wholegrain oats 500 g', name_fr = 'Flocons d''avoine complets Relisho 500 g' where id = 'pos-13099' and name_en is null;
update public.products set name_en = 'Relisho light soy sauce 150 ml', name_fr = 'Sauce soja claire Relisho 150 ml' where id = 'pos-13100' and name_en is null;
update public.products set name_en = 'Oreo covered, 2 pieces', name_fr = 'Oreo enrobé, 2 pièces' where id = 'pos-13102' and name_en is null;
update public.products set name_en = 'Excellence Tiger 15 g', name_fr = 'Excellence Tiger 15 g' where id = 'pos-13114' and name_en is null;
update public.products set name_en = 'Juhayna Pure orange carrot 235 ml', name_fr = 'Juhayna Pure orange carotte 235 ml' where id = 'pos-13123' and name_en is null;
update public.products set name_en = 'Ahmed Tea Earl Grey, 25 bags', name_fr = 'Thé Earl Grey Ahmed Tea, 25 sachets' where id = 'pos-13140' and name_en is null;
update public.products set name_en = 'Fayrouz prickly pear 1 L', name_fr = 'Fayrouz figue de barbarie 1 L' where id = 'pos-13141' and name_en is null;
update public.products set name_en = 'Fayrouz apple 1 L', name_fr = 'Fayrouz pomme 1 L' where id = 'pos-13142' and name_en is null;
update public.products set name_en = 'Ulker Finger, 20 pieces', name_fr = 'Ulker Finger, 20 pièces' where id = 'pos-13153' and name_en is null;
update public.products set name_en = 'Flamenco assorted flavours', name_fr = 'Flamenco saveurs assorties' where id = 'pos-13161' and name_en is null;
update public.products set name_en = 'Max Mask sanitary pads, 12 pads, super extra long', name_fr = 'Serviettes hygiéniques Max Mask, 12, super longues' where id = 'pos-13189' and name_en is null;
update public.products set name_en = 'Molped ultra extra long sanitary pads, 22 pads', name_fr = 'Serviettes hygiéniques Molped ultra extra longues, 22' where id = 'pos-13190' and name_en is null;
update public.products set name_en = 'Molped ultra thin long sanitary pads, 24 pads', name_fr = 'Serviettes hygiéniques Molped ultra fines longues, 24' where id = 'pos-13191' and name_en is null;
update public.products set name_en = 'Molped maxi compressed long sanitary pads, 44 pads', name_fr = 'Serviettes hygiéniques Molped maxi compressées longues, 44' where id = 'pos-13193' and name_en is null;
update public.products set name_en = 'El Kory aloe vera gel 250 ml', name_fr = 'Gel d''aloe vera El Kory 250 ml' where id = 'pos-13216' and name_en is null;
update public.products set name_en = 'Abu Auf spiced coffee, medium 50 g', name_fr = 'Café épicé Abu Auf, moyen 50 g' where id = 'pos-13240' and name_en is null;
update public.products set name_en = 'Add Me barbecue squeeze 430 g', name_fr = 'Sauce barbecue squeeze Add Me 430 g' where id = 'pos-13250' and name_en is null;
update public.products set name_en = 'Add Me ranch squeeze 370 g', name_fr = 'Sauce ranch squeeze Add Me 370 g' where id = 'pos-13251' and name_en is null;
update public.products set name_en = 'Bonjorno coffee mix 400 g', name_fr = 'Mélange café Bonjorno 400 g' where id = 'pos-13253' and name_en is null;
update public.products set name_en = 'Mandolin 40 g', name_fr = 'Mandoline 40 g' where id = 'pos-13276' and name_en is null;
update public.products set name_en = 'Kinder Happy Hippo', name_fr = 'Kinder Happy Hippo' where id = 'pos-13282' and name_en is null;
update public.products set name_en = 'Obour Land feta with basturma 250 g', name_fr = 'Feta à la basturma Obour Land 250 g' where id = 'pos-13292' and name_en is null;
update public.products set name_en = 'Freska bar with halva', name_fr = 'Barre Freska au halva' where id = 'pos-13321' and name_en is null;
update public.products set name_en = 'Freska bar with chocolate', name_fr = 'Barre Freska au chocolat' where id = 'pos-13322' and name_en is null;
update public.products set name_en = 'Danone Greek yogurt mixed berry 170 g', name_fr = 'Yaourt grec Danone fruits rouges 170 g' where id = 'pos-13351' and name_en is null;
update public.products set name_en = 'Danone Greek yogurt plain 110 g', name_fr = 'Yaourt grec Danone nature 110 g' where id = 'pos-13352' and name_en is null;
update public.products set name_en = 'El Kabous tea 100 g', name_fr = 'Thé El Kabous 100 g' where id = 'pos-13355' and name_en is null;
update public.products set name_en = 'El Kabous tea 30 g', name_fr = 'Thé El Kabous 30 g' where id = 'pos-13356' and name_en is null;
update public.products set name_en = 'Ahmed Tea extra strong 200 g', name_fr = 'Thé Ahmed Tea extra fort 200 g' where id = 'pos-13371' and name_en is null;
update public.products set name_en = 'Abu Auf spiced dark coffee 100 g', name_fr = 'Café épicé foncé Abu Auf 100 g' where id = 'pos-13382' and name_en is null;
update public.products set name_en = 'Abu Auf plain dark coffee 100 g', name_fr = 'Café foncé nature Abu Auf 100 g' where id = 'pos-13383' and name_en is null;
update public.products set name_en = 'Pepsi plastic bottle 390 ml', name_fr = 'Pepsi bouteille plastique 390 ml' where id = 'pos-13384' and name_en is null;
update public.products set name_en = 'El Nahar crab sticks 250 g', name_fr = 'Bâtonnets de crabe El Nahar 250 g' where id = 'pos-13385' and name_en is null;
update public.products set name_en = 'Sayad Samak shrimp 30/40, unpeeled', name_fr = 'Crevettes Sayad Samak 30/40, non décortiquées' where id = 'pos-13386' and name_en is null;
update public.products set name_en = 'Squeeze stick mango 60 ml', name_fr = 'Stick squeeze mangue 60 ml' where id = 'pos-1339' and name_en is null;
update public.products set name_en = 'Monk hair food 125 ml', name_fr = 'Soin capillaire Monk 125 ml' where id = 'pos-13396' and name_en is null;
update public.products set name_en = 'Royal green tea with mint, 12 bags', name_fr = 'Thé vert à la menthe Royal, 12 sachets' where id = 'pos-13408' and name_en is null;
update public.products set name_en = 'Gardino sauce 380 g', name_fr = 'Sauce Gardino 380 g' where id = 'pos-13409' and name_en is null;
update public.products set name_en = 'Obour Land cream 500 g', name_fr = 'Crème Obour Land 500 g' where id = 'pos-13425' and name_en is null;
update public.products set name_en = 'Bake Rolls grill flavour 55 g', name_fr = 'Bake Rolls saveur grill 55 g' where id = 'pos-13436' and name_en is null;
update public.products set name_en = 'HoHo''s plain strawberry', name_fr = 'HoHo''s fraise nature' where id = 'pos-13446' and name_en is null;
update public.products set name_en = 'Basma mixed vegetables with corn 400 g', name_fr = 'Légumes mélangés au maïs Basma 400 g' where id = 'pos-13454' and name_en is null;
update public.products set name_en = 'Cadbury stick 100 ml', name_fr = 'Stick Cadbury 100 ml' where id = 'pos-1346' and name_en is null;
update public.products set name_en = 'El Asdekaa beef ghee 500 g', name_fr = 'Smen de bœuf El Asdekaa 500 g' where id = 'pos-13480' and name_en is null;
update public.products set name_en = 'El Asdekaa buffalo ghee 425 g', name_fr = 'Smen de bufflonne El Asdekaa 425 g' where id = 'pos-13481' and name_en is null;
update public.products set name_en = 'El Asdekaa buffalo ghee 900 g', name_fr = 'Smen de bufflonne El Asdekaa 900 g' where id = 'pos-13482' and name_en is null;
update public.products set name_en = 'Add Me sauce 750 g', name_fr = 'Sauce Add Me 750 g' where id = 'pos-13484' and name_en is null;
update public.products set name_en = 'Hatlo strawberry waffle cone 100 g', name_fr = 'Cône gaufré fraise Hatlo 100 g' where id = 'pos-13504' and name_en is null;
update public.products set name_en = 'Hatlo biscuit waffle cone 100 g', name_fr = 'Cône gaufré biscuit Hatlo 100 g' where id = 'pos-13505' and name_en is null;
update public.products set name_en = 'El Doha kabsa Easy Rice', name_fr = 'Kabsa El Doha Easy Rice' where id = 'pos-13511' and name_en is null;
update public.products set name_en = 'El Doha ground breadcrumbs 300 g', name_fr = 'Chapelure El Doha 300 g' where id = 'pos-13512' and name_en is null;
update public.products set name_en = 'Nescafé iced coffee latte', name_fr = 'Café glacé Nescafé latte' where id = 'pos-13516' and name_en is null;
update public.products set name_en = 'Nescafé iced coffee mocha', name_fr = 'Café glacé Nescafé moka' where id = 'pos-13517' and name_en is null;
update public.products set name_en = 'Ahmed El Sheikh coffee 250 g', name_fr = 'Café Ahmed El Sheikh 250 g' where id = 'pos-13522' and name_en is null;
update public.products set name_en = 'Pepsi pocket 240 ml', name_fr = 'Pepsi format poche 240 ml' where id = 'pos-13537' and name_en is null;
update public.products set name_en = 'Pure acetone 70 ml', name_fr = 'Acétone pure 70 ml' where id = 'pos-13549' and name_en is null;
update public.products set name_en = 'Lotcy plain biscuits', name_fr = 'Biscuits Lotcy nature' where id = 'pos-13554' and name_en is null;
update public.products set name_en = 'El Karma beetroot', name_fr = 'Betterave El Karma' where id = 'pos-13556' and name_en is null;
update public.products set name_en = 'Dolce sauce 75 g', name_fr = 'Sauce Dolce 75 g' where id = 'pos-13561' and name_en is null;
update public.products set name_en = 'Private super economy sanitary pads, 18 pads', name_fr = 'Serviettes hygiéniques Private super économiques, 18' where id = 'pos-13585' and name_en is null;
update public.products set name_en = 'Private night sanitary pads, 16 pads', name_fr = 'Serviettes hygiéniques Private nuit, 16' where id = 'pos-13587' and name_en is null;
update public.products set name_en = 'Schweppes lemon mint plastic bottle 250 ml', name_fr = 'Schweppes citron menthe bouteille 250 ml' where id = 'pos-13589' and name_en is null;
update public.products set name_en = 'Schweppes pineapple plastic bottle 250 ml', name_fr = 'Schweppes ananas bouteille 250 ml' where id = 'pos-13590' and name_en is null;
update public.products set name_en = 'Molped ultra thin sanitary pads, 6 pads', name_fr = 'Serviettes hygiéniques Molped ultra fines, 6' where id = 'pos-13592' and name_en is null;
update public.products set name_en = 'Danone Greek yogurt strawberry 170 g', name_fr = 'Yaourt grec Danone fraise 170 g' where id = 'pos-13593' and name_en is null;
update public.products set name_en = 'Mood Bali hand wash 500 ml', name_fr = 'Savon pour les mains Mood Bali 500 ml' where id = 'pos-13597' and name_en is null;
update public.products set name_en = 'HoHo''s chocolate cake', name_fr = 'Cake HoHo''s chocolat' where id = 'pos-13607' and name_en is null;
update public.products set name_en = 'Twinkies chocolate cake', name_fr = 'Cake Twinkies chocolat' where id = 'pos-13609' and name_en is null;
update public.products set name_en = 'Twinkies strawberry cake, small', name_fr = 'Cake Twinkies fraise, petit' where id = 'pos-13610' and name_en is null;

select kind, total, with_english, with_french from public.name_translation_counts();
