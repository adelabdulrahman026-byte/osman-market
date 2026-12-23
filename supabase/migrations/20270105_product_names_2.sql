-- 20270105_product_names_2.sql
--
-- Product names, batch 2: 80 rows from «غير مصنف», in id order.
--
-- Same rules as batch 1: the Arabic name is never touched, sizes keep their
-- unit (جم → g، كجم/ك → kg، مل/ملل → ml، لتر → L), a price written inside the
-- source name («ب 10ج») stays in the price column and out of the generated
-- name, brand names stay as the brand writes them, and French writes decimals
-- with a comma. Every statement is guarded with "and name_en is null", so a
-- name the owner corrects by hand is never overwritten by a later batch.
--
-- Safe to re-run.

update public.products set name_en = 'Farida hand wash 520 ml, Nasim El Shark', name_fr = 'Savon pour les mains Farida 520 ml, Nasim El Shark' where id = 'pos-10055' and name_en is null;
update public.products set name_en = 'Pumpkin seeds, herbs and spices', name_fr = 'Graines de courge, épices' where id = 'pos-10089' and name_en is null;
update public.products set name_en = 'Baby Joy size 1, 60 nappies', name_fr = 'Baby Joy taille 1, 60 couches' where id = 'pos-10130' and name_en is null;
update public.products set name_en = 'Baby Joy size 2, 60 nappies', name_fr = 'Baby Joy taille 2, 60 couches' where id = 'pos-10131' and name_en is null;
update public.products set name_en = 'Avocado, El Karma', name_fr = 'Avocat, El Karma' where id = 'pos-10145' and name_en is null;
update public.products set name_en = 'Carrot seeds', name_fr = 'Graines de carotte' where id = 'pos-10157' and name_en is null;
update public.products set name_en = 'Eva hair colour henna, black', name_fr = 'Henné colorant Eva, noir' where id = 'pos-10177' and name_en is null;
update public.products set name_en = 'Eva acetone 100 ml, regular', name_fr = 'Acétone Eva 100 ml, ordinaire' where id = 'pos-10188' and name_en is null;
update public.products set name_en = 'Watermelon marshmallow sweets', name_fr = 'Guimauve pastèque' where id = 'pos-10201' and name_en is null;
update public.products set name_en = 'Rani cocktail, 3 jewels', name_fr = 'Cocktail Rani, 3 joyaux' where id = 'pos-10226' and name_en is null;
update public.products set name_en = 'Dina Farms butter 400 g', name_fr = 'Beurre Dina Farms 400 g' where id = 'pos-10250' and name_en is null;
update public.products set name_en = 'Dina Farms butter 900 g', name_fr = 'Beurre Dina Farms 900 g' where id = 'pos-10251' and name_en is null;
update public.products set name_en = 'Milky natural mozzarella 1 kg', name_fr = 'Mozzarella naturelle Milky 1 kg' where id = 'pos-10378' and name_en is null;
update public.products set name_en = 'Milky natural mozzarella 500 g', name_fr = 'Mozzarella naturelle Milky 500 g' where id = 'pos-10379' and name_en is null;
update public.products set name_en = 'Coffee Break hot chocolate sachet', name_fr = 'Chocolat chaud Coffee Break, sachet' where id = 'pos-10380' and name_en is null;
update public.products set name_en = 'Saidi freekeh, herbs and spices', name_fr = 'Freekeh saïdi, épices' where id = 'pos-10382' and name_en is null;
update public.products set name_en = 'Gold Fury 400 ml', name_fr = 'Gold Fury 400 ml' where id = 'pos-10385' and name_en is null;
update public.products set name_en = 'Sodo loofah, 3 pieces', name_fr = 'Fleur de douche Sodo, 3 pièces' where id = 'pos-10388' and name_en is null;
update public.products set name_en = 'Brilla cleaning loofah, 3 pieces', name_fr = 'Fleur de nettoyage Brilla, 3 pièces' where id = 'pos-10389' and name_en is null;
update public.products set name_en = 'Handy loofah, single piece', name_fr = 'Fleur de douche Handy, 1 pièce' where id = 'pos-10390' and name_en is null;
update public.products set name_en = 'Asper loofah, 2 pieces', name_fr = 'Fleur de douche Asper, 2 pièces' where id = 'pos-10391' and name_en is null;
update public.products set name_en = 'Asper loofah, single piece', name_fr = 'Fleur de douche Asper, 1 pièce' where id = 'pos-10392' and name_en is null;
update public.products set name_en = 'Erizo loofah, single piece', name_fr = 'Fleur de douche Erizo, 1 pièce' where id = 'pos-10393' and name_en is null;
update public.products set name_en = 'Erizo loofah, 3 pieces', name_fr = 'Fleur de douche Erizo, 3 pièces' where id = 'pos-10394' and name_en is null;
update public.products set name_en = 'Ergu loofah, 2 pieces', name_fr = 'Fleur de douche Ergu, 2 pièces' where id = 'pos-10395' and name_en is null;
update public.products set name_en = 'Ergu loofah, 4 pieces', name_fr = 'Fleur de douche Ergu, 4 pièces' where id = 'pos-10396' and name_en is null;
update public.products set name_en = 'Tello kitchen drying sponge, 3 pieces', name_fr = 'Éponge de séchage Tello, 3 pièces' where id = 'pos-10398' and name_en is null;
update public.products set name_en = 'Sealed Nectar dark soy sauce 280 ml', name_fr = 'Sauce soja foncée Sealed Nectar 280 ml' where id = 'pos-10406' and name_en is null;
update public.products set name_en = 'Sealed Nectar pomegranate molasses 280 ml', name_fr = 'Mélasse de grenade Sealed Nectar 280 ml' where id = 'pos-10407' and name_en is null;
update public.products set name_en = 'Sealed Nectar light soy sauce 280 ml', name_fr = 'Sauce soja claire Sealed Nectar 280 ml' where id = 'pos-10408' and name_en is null;
update public.products set name_en = 'Listerine Tartar Control 250 ml', name_fr = 'Listerine Tartar Control 250 ml' where id = 'pos-10435' and name_en is null;
update public.products set name_en = 'Magnum 78 g, Molto cheesecake and strawberry', name_fr = 'Magnum 78 g, Molto cheesecake et fraise' where id = 'pos-10460' and name_en is null;
update public.products set name_en = 'Dobella dark soy sauce 170 ml', name_fr = 'Sauce soja foncée Dobella 170 ml' where id = 'pos-10476' and name_en is null;
update public.products set name_en = 'Dobella light soy sauce 170 ml', name_fr = 'Sauce soja claire Dobella 170 ml' where id = 'pos-10477' and name_en is null;
update public.products set name_en = 'Elio cheesy sauce', name_fr = 'Sauce fromagère Elio' where id = 'pos-10499' and name_en is null;
update public.products set name_en = 'Elio ranch sauce 200 g', name_fr = 'Sauce ranch Elio 200 g' where id = 'pos-10500' and name_en is null;
update public.products set name_en = 'Elio Thousand Island sauce 200 g', name_fr = 'Sauce mille-îles Elio 200 g' where id = 'pos-10501' and name_en is null;
update public.products set name_en = 'Telio Royal tea, 20 bags', name_fr = 'Thé Telio Royal, 20 sachets' where id = 'pos-10510' and name_en is null;
update public.products set name_en = '7Up glass bottle 300 ml', name_fr = '7Up bouteille en verre 300 ml' where id = 'pos-10512' and name_en is null;
update public.products set name_en = 'El Fak wa El Fokouk incense, spiced', name_fr = 'Encens El Fak wa El Fokouk, épicé' where id = 'pos-10514' and name_en is null;
update public.products set name_en = 'Smoked paprika, bulk', name_fr = 'Paprika fumé, en vrac' where id = 'pos-10518' and name_en is null;
update public.products set name_en = 'Prunes, medium', name_fr = 'Pruneaux, moyen' where id = 'pos-10530' and name_en is null;
update public.products set name_en = 'Dried apricots, medium, per kilo', name_fr = 'Abricots secs, moyen, au kilo' where id = 'pos-10535' and name_en is null;
update public.products set name_en = 'Cadbury Dairy Milk bubbly 13 g', name_fr = 'Cadbury Dairy Milk bubbly 13 g' where id = 'pos-10574' and name_en is null;
update public.products set name_en = 'El Asdaa natural mozzarella 300 g', name_fr = 'Mozzarella naturelle El Asdaa 300 g' where id = 'pos-10624' and name_en is null;
update public.products set name_en = 'Dina Farms natural beef ghee 600 g', name_fr = 'Smen de bœuf naturel Dina Farms 600 g' where id = 'pos-10678' and name_en is null;
update public.products set name_en = 'Dina Farms natural beef ghee 275 g', name_fr = 'Smen de bœuf naturel Dina Farms 275 g' where id = 'pos-10679' and name_en is null;
update public.products set name_en = 'Excellence Tiger, assorted flavours', name_fr = 'Excellence Tiger, saveurs assorties' where id = 'pos-10700' and name_en is null;
update public.products set name_en = 'Othman mixed nuts for stuffing', name_fr = 'Fruits secs Othman pour farce' where id = 'pos-10710' and name_en is null;
update public.products set name_en = 'Mango squeeze-up, large', name_fr = 'Mangue à presser, grand format' where id = 'pos-10719' and name_en is null;
update public.products set name_en = 'La Vache Qui Rit portions 240 g', name_fr = 'Portions La Vache Qui Rit 240 g' where id = 'pos-10727' and name_en is null;
update public.products set name_en = 'General jasmine rice 730 ml', name_fr = 'Riz jasmin General 730 ml' where id = 'pos-10735' and name_en is null;
update public.products set name_en = 'Breadway soft rolls, assorted', name_fr = 'Petits pains moelleux Breadway, assortis' where id = 'pos-10750' and name_en is null;
update public.products set name_en = 'Schweppes mandarin 1 L', name_fr = 'Schweppes mandarine 1 L' where id = 'pos-10754' and name_en is null;
update public.products set name_en = 'Express zigzag cleaning sponge, 1 piece', name_fr = 'Éponge de nettoyage Express zigzag, 1 pièce' where id = 'pos-10756' and name_en is null;
update public.products set name_en = 'Maple curved cleaning sponge, 2 large pieces', name_fr = 'Éponge courbée Maple, 2 grandes pièces' where id = 'pos-10757' and name_en is null;
update public.products set name_en = 'Maple curved cleaning sponge, 2 small pieces', name_fr = 'Éponge courbée Maple, 2 petites pièces' where id = 'pos-10758' and name_en is null;
update public.products set name_en = 'Bamboo cleaning sponge, 2 pieces', name_fr = 'Éponge en bambou, 2 pièces' where id = 'pos-10759' and name_en is null;
update public.products set name_en = 'El Naggar light ground coffee 200 g', name_fr = 'Café moulu clair El Naggar 200 g' where id = 'pos-10762' and name_en is null;
update public.products set name_en = 'Almarai pineapple cocktail 235 ml', name_fr = 'Cocktail ananas Almarai 235 ml' where id = 'pos-10791' and name_en is null;
update public.products set name_en = 'Almarai pineapple 1 L carton', name_fr = 'Ananas Almarai 1 L, carton' where id = 'pos-10792' and name_en is null;
update public.products set name_en = 'Moussa barley drink 275 ml', name_fr = 'Boisson d''orge Moussa 275 ml' where id = 'pos-10810' and name_en is null;
update public.products set name_en = 'Al Sunbula sambousek 500 g', name_fr = 'Sambousek Al Sunbula 500 g' where id = 'pos-10822' and name_en is null;
update public.products set name_en = 'Basma cauliflower 400 g', name_fr = 'Chou-fleur Basma 400 g' where id = 'pos-10863' and name_en is null;
update public.products set name_en = 'Molped antibacterial sanitary pads, extra long, 24 pads', name_fr = 'Serviettes hygiéniques Molped antibactériennes, extra longues, 24' where id = 'pos-10888' and name_en is null;
update public.products set name_en = 'Molped antibacterial sanitary pads, extra long, 16 pads', name_fr = 'Serviettes hygiéniques Molped antibactériennes, extra longues, 16' where id = 'pos-10889' and name_en is null;
update public.products set name_en = 'Molped long sanitary pads, 26 pads', name_fr = 'Serviettes hygiéniques Molped longues, 26' where id = 'pos-10893' and name_en is null;
update public.products set name_en = 'Royal lemon and ginger tea, 20 bags', name_fr = 'Thé citron-gingembre Royal, 20 sachets' where id = 'pos-10975' and name_en is null;
update public.products set name_en = 'Royal chamomile and mint tea, 20 bags', name_fr = 'Thé camomille-menthe Royal, 20 sachets' where id = 'pos-10977' and name_en is null;
update public.products set name_en = 'Diet Pepsi 1.5 L', name_fr = 'Pepsi sans sucre 1,5 L' where id = 'pos-10990' and name_en is null;
update public.products set name_en = 'Diet 7Up 1.5 L', name_fr = '7Up sans sucre 1,5 L' where id = 'pos-10991' and name_en is null;
update public.products set name_en = 'Fun Day Bobo cake slice with fruit 50 g', name_fr = 'Tranche de cake Fun Day Bobo aux fruits 50 g' where id = 'pos-11018' and name_en is null;
update public.products set name_en = 'Royal mint tea, 50 bags', name_fr = 'Thé à la menthe Royal, 50 sachets' where id = 'pos-11025' and name_en is null;
update public.products set name_en = 'Breadway wholemeal tortilla, large', name_fr = 'Tortilla complète Breadway, grande' where id = 'pos-11038' and name_en is null;
update public.products set name_en = 'Americana sweet corn 330 g', name_fr = 'Maïs doux Americana 330 g' where id = 'pos-11065' and name_en is null;
update public.products set name_en = 'Americana original beefy 340 g', name_fr = 'Beefy original Americana 340 g' where id = 'pos-11068' and name_en is null;
update public.products set name_en = 'Isis celery and parsley tea, 20 bags', name_fr = 'Thé céleri-persil Isis, 20 sachets' where id = 'pos-11105' and name_en is null;
update public.products set name_en = 'Heinz cheddar, assorted', name_fr = 'Cheddar Heinz, assorti' where id = 'pos-11133' and name_en is null;
update public.products set name_en = 'Private Maxi regular, 8 pads', name_fr = 'Private Maxi normal, 8 serviettes' where id = 'pos-11142' and name_en is null;
update public.products set name_en = 'Snickers original 40 g', name_fr = 'Snickers original 40 g' where id = 'pos-11158' and name_en is null;

select kind, total, with_english, with_french from public.name_translation_counts();
