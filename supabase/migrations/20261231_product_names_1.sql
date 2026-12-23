-- 20261231_product_names_1.sql
--
-- Product names, batch 1 of the catalogue: 120 rows in id order.
--
-- Same rules as the category and brand file: the Arabic name is never touched,
-- a price inside the source name («ب 7ج») stays in the price column and out of
-- the generated name, sizes keep their unit (جم → g، كجم → kg، مل → ml) and
-- French writes decimals with a comma, and every statement is guarded with
-- "and name_en is null" so a name the owner corrects by hand is never
-- overwritten by a later batch.
--
-- Safe to re-run.

update public.products set name_en = 'Test product', name_fr = 'Produit test' where id = 'p_42138068' and name_en is null;
update public.products set name_en = 'Premium blended oil 1 L', name_fr = 'Huile mélange premium 1 L' where id = 'pos-10' and name_en is null;
update public.products set name_en = 'Halwani tahini 475 g', name_fr = 'Tahini Halwani 475 g' where id = 'pos-100' and name_en is null;
update public.products set name_en = 'Rivoli shower gel 1 L, musk and vanilla', name_fr = 'Gel douche Rivoli 1 L, musc et vanille' where id = 'pos-10006' and name_en is null;
update public.products set name_en = 'Ariel hand-wash powder 1.5 kg, lavender', name_fr = 'Lessive main Ariel 1,5 kg, lavande' where id = 'pos-10011' and name_en is null;
update public.products set name_en = 'Ariel hand-wash powder 1.5 kg, Downy', name_fr = 'Lessive main Ariel 1,5 kg, Downy' where id = 'pos-10012' and name_en is null;
update public.products set name_en = 'Pampers Premium Care size 2, 70 nappies', name_fr = 'Pampers Premium Care taille 2, 70 couches' where id = 'pos-10016' and name_en is null;
update public.products set name_en = 'Pampers Premium Care size 3, 62 nappies', name_fr = 'Pampers Premium Care taille 3, 62 couches' where id = 'pos-10017' and name_en is null;
update public.products set name_en = 'Pampers Premium Care size 4, 58 nappies', name_fr = 'Pampers Premium Care taille 4, 58 couches' where id = 'pos-10018' and name_en is null;
update public.products set name_en = 'Pampers Premium Care size 5, 50 nappies', name_fr = 'Pampers Premium Care taille 5, 50 couches' where id = 'pos-10019' and name_en is null;
update public.products set name_en = 'Ariel automatic powder 2.5 kg, Downy', name_fr = 'Lessive automatique Ariel 2,5 kg, Downy' where id = 'pos-10020' and name_en is null;
update public.products set name_en = 'Fairy capsules, 30 pods', name_fr = 'Capsules Fairy, 30 doses' where id = 'pos-10021' and name_en is null;
update public.products set name_en = 'Dobella garlic cloves jar 370 g', name_fr = 'Ail en gousses Dobella, bocal 370 g' where id = 'pos-10038' and name_en is null;
update public.products set name_en = 'Farida hand wash 520 ml, Nasim El Shark', name_fr = 'Savon pour les mains Farida 520 ml, Nasim El Shark' where id = 'pos-10055' and name_en is null;
update public.products set name_en = 'Veba surface cleaner 7-in-1, mint', name_fr = 'Nettoyant surfaces Veba 7-en-1, menthe' where id = 'pos-10071' and name_en is null;
update public.products set name_en = 'Veba surface cleaner 7-in-1, lavender', name_fr = 'Nettoyant surfaces Veba 7-en-1, lavande' where id = 'pos-10072' and name_en is null;
update public.products set name_en = 'Moral furniture polish 400 ml', name_fr = 'Lustrant meubles Moral 400 ml' where id = 'pos-10082' and name_en is null;
update public.products set name_en = 'Fine Baby nappies size 4, 58 pcs', name_fr = 'Couches Fine Baby taille 4, 58 pièces' where id = 'pos-10083' and name_en is null;
update public.products set name_en = 'Maxel Crystal refill 6-in-1, assorted', name_fr = 'Recharge Maxel Crystal 6-en-1, assorti' where id = 'pos-10085' and name_en is null;
update public.products set name_en = 'Maxel Crystal refill 6-in-1, assorted blue', name_fr = 'Recharge Maxel Crystal 6-en-1, bleu' where id = 'pos-10086' and name_en is null;
update public.products set name_en = 'Pumpkin seeds', name_fr = 'Graines de courge' where id = 'pos-10089' and name_en is null;
update public.products set name_en = 'Halwani tahini 240 g', name_fr = 'Tahini Halwani 240 g' where id = 'pos-101' and name_en is null;
update public.products set name_en = 'Tika egg toy, kids'' fan, medium, blue', name_fr = 'Jouet œuf Tika, éventail enfant, moyen, bleu' where id = 'pos-10114' and name_en is null;
update public.products set name_en = 'Extra Hygiene wet wipes, 15 wipes', name_fr = 'Lingettes Extra Hygiene, 15 lingettes' where id = 'pos-10126' and name_en is null;
update public.products set name_en = 'Extra Hygiene wet wipes, 15 wipes, protection', name_fr = 'Lingettes Extra Hygiene, 15 lingettes, protection' where id = 'pos-10128' and name_en is null;
update public.products set name_en = 'Nawara clover honey, sealed nectar 250 g', name_fr = 'Miel de trèfle Nawara, nectar scellé 250 g' where id = 'pos-1013' and name_en is null;
update public.products set name_en = 'Baby Joy size 1, 60 pcs', name_fr = 'Baby Joy taille 1, 60 pièces' where id = 'pos-10130' and name_en is null;
update public.products set name_en = 'Baby Joy size 2, 60 pcs', name_fr = 'Baby Joy taille 2, 60 pièces' where id = 'pos-10131' and name_en is null;
update public.products set name_en = 'Juhayna mango yoghurt 440 g', name_fr = 'Yaourt mangue Juhayna 440 g' where id = 'pos-10132' and name_en is null;
update public.products set name_en = 'Nawara clover honey, sealed nectar 500 g', name_fr = 'Miel de trèfle Nawara, nectar scellé 500 g' where id = 'pos-1014' and name_en is null;
update public.products set name_en = 'El Karma avocado', name_fr = 'Avocat El Karma' where id = 'pos-10145' and name_en is null;
update public.products set name_en = 'El Wadi honey, clover flower 235 g', name_fr = 'Miel El Wadi, fleur de trèfle 235 g' where id = 'pos-10146' and name_en is null;
update public.products set name_en = 'El Wadi honey, spring flower 235 g', name_fr = 'Miel El Wadi, fleur de printemps 235 g' where id = 'pos-10147' and name_en is null;
update public.products set name_en = 'El Wadi honey, clover flower 435 g', name_fr = 'Miel El Wadi, fleur de trèfle 435 g' where id = 'pos-10148' and name_en is null;
update public.products set name_en = 'El Wadi honey, spring flower 435 g', name_fr = 'Miel El Wadi, fleur de printemps 435 g' where id = 'pos-10149' and name_en is null;
update public.products set name_en = 'Nawara clover honey, sealed nectar 1 kg + 250 g offer', name_fr = 'Miel de trèfle Nawara, nectar scellé 1 kg + 250 g offert' where id = 'pos-1015' and name_en is null;
update public.products set name_en = 'El Wadi honey, clover flower 810 g', name_fr = 'Miel El Wadi, fleur de trèfle 810 g' where id = 'pos-10150' and name_en is null;
update public.products set name_en = 'Atyab chicken full meal, 12 pcs with potatoes', name_fr = 'Poulet Atyab repas complet, 12 pièces avec pommes de terre' where id = 'pos-10152' and name_en is null;
update public.products set name_en = 'El Zaeem all-purpose flour 1 kg', name_fr = 'Farine tout usage El Zaeem 1 kg' where id = 'pos-10153' and name_en is null;
update public.products set name_en = 'El Zaeem premium white sugar 1 kg', name_fr = 'Sucre blanc premium El Zaeem 1 kg' where id = 'pos-10154' and name_en is null;
update public.products set name_en = 'Carrot seeds', name_fr = 'Graines de carotte' where id = 'pos-10157' and name_en is null;
update public.products set name_en = 'Sparkle shampoo 400 ml, normal hair', name_fr = 'Shampooing Sparkle 400 ml, cheveux normaux' where id = 'pos-10170' and name_en is null;
update public.products set name_en = 'Eva face wash with milk proteins', name_fr = 'Nettoyant visage Eva aux protéines de lait' where id = 'pos-10174' and name_en is null;
update public.products set name_en = 'Eve glycerine skin cream 20 g', name_fr = 'Crème peau glycérine Eve 20 g' where id = 'pos-10175' and name_en is null;
update public.products set name_en = 'Eva cream 50 g, yoghurt and cucumber', name_fr = 'Crème Eva 50 g, yaourt et concombre' where id = 'pos-10176' and name_en is null;
update public.products set name_en = 'Eva henna hair dye, black', name_fr = 'Henné colorant Eva, noir' where id = 'pos-10177' and name_en is null;
update public.products set name_en = 'Hair Life gel 275 ml', name_fr = 'Gel Hair Life 275 ml' where id = 'pos-10181' and name_en is null;
update public.products set name_en = 'Eva acetone 100 ml, regular', name_fr = 'Acétone Eva 100 ml, normal' where id = 'pos-10188' and name_en is null;
update public.products set name_en = 'Watermelon marshmallow sweets', name_fr = 'Guimauve pastèque' where id = 'pos-10201' and name_en is null;
update public.products set name_en = 'Saudi dates, Nabtat Ali 400 g', name_fr = 'Dattes saoudiennes Nabtat Ali 400 g' where id = 'pos-10207' and name_en is null;
update public.products set name_en = 'Qassim Sukkari dates, Al Tahhan 400 g', name_fr = 'Dattes Sukkari Qassim, Al Tahhan 400 g' where id = 'pos-10208' and name_en is null;
update public.products set name_en = 'Vimto red berry juice, bottle', name_fr = 'Jus Vimto fruits rouges, bouteille' where id = 'pos-10225' and name_en is null;
update public.products set name_en = 'Rani cocktail, 3 pearls', name_fr = 'Cocktail Rani, 3 perles' where id = 'pos-10226' and name_en is null;
update public.products set name_en = 'White wet wipes 40+10', name_fr = 'Lingettes White 40+10' where id = 'pos-10227' and name_en is null;
update public.products set name_en = 'Maggi béchamel mix 75 g', name_fr = 'Préparation béchamel Maggi 75 g' where id = 'pos-10235' and name_en is null;
update public.products set name_en = 'Maggi shish tawook mix 30 g', name_fr = 'Préparation chich taouk Maggi 30 g' where id = 'pos-10236' and name_en is null;
update public.products set name_en = 'Clorox bleach 1 L, lavender', name_fr = 'Eau de Javel Clorox 1 L, lavande' where id = 'pos-1024' and name_en is null;
update public.products set name_en = 'Rawabi ghee, cream flavour 1 kg net', name_fr = 'Smen Rawabi, goût crème 1 kg net' where id = 'pos-10240' and name_en is null;
update public.products set name_en = 'Dina Farms butter 400 g', name_fr = 'Beurre Dina Farms 400 g' where id = 'pos-10250' and name_en is null;
update public.products set name_en = 'Dina Farms butter 900 g', name_fr = 'Beurre Dina Farms 900 g' where id = 'pos-10251' and name_en is null;
update public.products set name_en = 'Pampers Pants size 4, 58 pcs', name_fr = 'Pampers Pants taille 4, 58 pièces' where id = 'pos-10253' and name_en is null;
update public.products set name_en = 'Knorr mushroom cream soup', name_fr = 'Soupe crème de champignons Knorr' where id = 'pos-10258' and name_en is null;
update public.products set name_en = 'Dove anti-hair-loss shampoo 180 ml', name_fr = 'Shampooing Dove anti-chute 180 ml' where id = 'pos-10270' and name_en is null;
update public.products set name_en = 'Dove daily care shampoo 350 ml + conditioner 350 ml offer', name_fr = 'Shampooing Dove soin quotidien 350 ml + après-shampooing 350 ml offert' where id = 'pos-10271' and name_en is null;
update public.products set name_en = 'Dove nourishing oils shampoo + conditioner, 2 x 350 ml', name_fr = 'Shampooing + après-shampooing Dove huiles nourrissantes, 2 x 350 ml' where id = 'pos-10273' and name_en is null;
update public.products set name_en = 'Farm Frites thin Alumette potatoes 1 kg', name_fr = 'Pommes de terre Alumette fines Farm Frites 1 kg' where id = 'pos-10289' and name_en is null;
update public.products set name_en = 'Nestlé sweetened condensed full-cream milk 370 g', name_fr = 'Lait concentré sucré entier Nestlé 370 g' where id = 'pos-10293' and name_en is null;
update public.products set name_en = 'Fine Baby nappies size 5, 58 pcs', name_fr = 'Couches Fine Baby taille 5, 58 pièces' where id = 'pos-10298' and name_en is null;
update public.products set name_en = 'Zeina toilet paper Trio 5+1', name_fr = 'Papier toilette Zeina Trio 5+1' where id = 'pos-10319' and name_en is null;
update public.products set name_en = 'Extra Hygiene wet wipes with aloe, 80 wipes', name_fr = 'Lingettes Extra Hygiene à l''aloe vera, 80 lingettes' where id = 'pos-10320' and name_en is null;
update public.products set name_en = 'Clorox gel 750 ml, lemon', name_fr = 'Gel Clorox 750 ml, citron' where id = 'pos-1034' and name_en is null;
update public.products set name_en = 'Chinese salt', name_fr = 'Sel chinois' where id = 'pos-10342' and name_en is null;
update public.products set name_en = 'Qassim fresh dates, Saudi', name_fr = 'Dattes fraîches Qassim, Arabie saoudite' where id = 'pos-10344' and name_en is null;
update public.products set name_en = 'Sunbula Al Furat yellow corn flour 1 kg', name_fr = 'Farine de maïs jaune Sunbula Al Furat 1 kg' where id = 'pos-10353' and name_en is null;
update public.products set name_en = 'Mink avocado shampoo 400 ml', name_fr = 'Shampooing Mink à l''avocat 400 ml' where id = 'pos-10357' and name_en is null;
update public.products set name_en = 'Mink coconut shampoo 400 ml', name_fr = 'Shampooing Mink coco 400 ml' where id = 'pos-10358' and name_en is null;
update public.products set name_en = 'Mink olive oil and almond shampoo 400 ml', name_fr = 'Shampooing Mink huile d''olive et amande 400 ml' where id = 'pos-10360' and name_en is null;
update public.products set name_en = 'Mink garlic and rosemary shampoo 400 ml', name_fr = 'Shampooing Mink ail et romarin 400 ml' where id = 'pos-10361' and name_en is null;
update public.products set name_en = 'Eva face wash, yoghurt, cucumber and milk proteins', name_fr = 'Nettoyant visage Eva, yaourt, concombre et protéines de lait' where id = 'pos-10369' and name_en is null;
update public.products set name_en = 'Eva glycerine face wash', name_fr = 'Nettoyant visage à la glycérine Eva' where id = 'pos-10371' and name_en is null;
update public.products set name_en = 'Eva honey face wash 150 ml', name_fr = 'Nettoyant visage au miel Eva 150 ml' where id = 'pos-10372' and name_en is null;
update public.products set name_en = 'Opal cocoa butter, coconut', name_fr = 'Beurre de cacao Opal, coco' where id = 'pos-10376' and name_en is null;
update public.products set name_en = 'Milky natural mozzarella 1 kg', name_fr = 'Mozzarella naturelle Milky 1 kg' where id = 'pos-10378' and name_en is null;
update public.products set name_en = 'Milky natural mozzarella 500 g', name_fr = 'Mozzarella naturelle Milky 500 g' where id = 'pos-10379' and name_en is null;
update public.products set name_en = 'Clorox colour disinfectant 950 ml', name_fr = 'Désinfectant couleurs Clorox 950 ml' where id = 'pos-1038' and name_en is null;
update public.products set name_en = 'Coffee Break hot chocolate sachet', name_fr = 'Chocolat chaud Coffee Break, sachet' where id = 'pos-10380' and name_en is null;
update public.products set name_en = 'Juhayna lactose-free milk 1 L', name_fr = 'Lait sans lactose Juhayna 1 L' where id = 'pos-10381' and name_en is null;
update public.products set name_en = 'Saidi freekeh', name_fr = 'Freekeh du Saïd' where id = 'pos-10382' and name_en is null;
update public.products set name_en = 'Gold Fury 400 ml', name_fr = 'Gold Fury 400 ml' where id = 'pos-10385' and name_en is null;
update public.products set name_en = 'Abu Auf hazelnut coffee 100 g', name_fr = 'Café Abu Auf goût noisette 100 g' where id = 'pos-10387' and name_en is null;
update public.products set name_en = 'Sodo loofah, 3 pcs', name_fr = 'Fleur de douche Sodo, 3 pièces' where id = 'pos-10388' and name_en is null;
update public.products set name_en = 'Brilla cleaning loofah, 3 pcs', name_fr = 'Fleur de nettoyage Brilla, 3 pièces' where id = 'pos-10389' and name_en is null;
update public.products set name_en = 'Clorox disinfectant 2 L, flower colours', name_fr = 'Désinfectant Clorox 2 L, couleurs fleurs' where id = 'pos-1039' and name_en is null;
update public.products set name_en = 'Handy loofah, 1 pc', name_fr = 'Fleur de douche Handy, 1 pièce' where id = 'pos-10390' and name_en is null;
update public.products set name_en = 'Asper loofah, 2 pcs', name_fr = 'Fleur de douche Asper, 2 pièces' where id = 'pos-10391' and name_en is null;
update public.products set name_en = 'Asper loofah, 1 pc', name_fr = 'Fleur de douche Asper, 1 pièce' where id = 'pos-10392' and name_en is null;
update public.products set name_en = 'Erizo loofah, 1 pc', name_fr = 'Fleur de douche Erizo, 1 pièce' where id = 'pos-10393' and name_en is null;
update public.products set name_en = 'Erizo loofah, 3 pcs', name_fr = 'Fleur de douche Erizo, 3 pièces' where id = 'pos-10394' and name_en is null;
update public.products set name_en = 'Ergu loofah, 2 pcs', name_fr = 'Fleur de douche Ergu, 2 pièces' where id = 'pos-10395' and name_en is null;
update public.products set name_en = 'Ergu loofah, 4 pcs', name_fr = 'Fleur de douche Ergu, 4 pièces' where id = 'pos-10396' and name_en is null;
update public.products set name_en = 'Tello kitchen drying sponge, 3 pcs', name_fr = 'Éponge de cuisine Tello, 3 pièces' where id = 'pos-10398' and name_en is null;
update public.products set name_en = 'Sealed Nectar dark soy sauce 280 ml', name_fr = 'Sauce soja foncée Sealed Nectar 280 ml' where id = 'pos-10406' and name_en is null;
update public.products set name_en = 'Sealed Nectar pomegranate molasses 280 ml', name_fr = 'Mélasse de grenade Sealed Nectar 280 ml' where id = 'pos-10407' and name_en is null;
update public.products set name_en = 'Sealed Nectar light soy sauce 280 ml', name_fr = 'Sauce soja claire Sealed Nectar 280 ml' where id = 'pos-10408' and name_en is null;
update public.products set name_en = 'Sealed Nectar apple cider vinegar 280 ml', name_fr = 'Vinaigre de cidre Sealed Nectar 280 ml' where id = 'pos-10409' and name_en is null;
update public.products set name_en = 'Farm Frites crinkle potatoes 1 kg', name_fr = 'Pommes de terre crinkle Farm Frites 1 kg' where id = 'pos-10416' and name_en is null;
update public.products set name_en = 'Farm Frites Alumette potatoes 2.5 kg, thin', name_fr = 'Pommes de terre Alumette Farm Frites 2,5 kg, fines' where id = 'pos-10418' and name_en is null;
update public.products set name_en = 'Clorox disinfectant 2 L, colours', name_fr = 'Désinfectant Clorox 2 L, couleurs' where id = 'pos-1042' and name_en is null;
update public.products set name_en = 'Knorr stock cubes, 12 beef cubes', name_fr = 'Bouillon Knorr, 12 cubes bœuf' where id = 'pos-10427' and name_en is null;
update public.products set name_en = 'Basma sweet corn 400 g', name_fr = 'Maïs doux Basma 400 g' where id = 'pos-10429' and name_en is null;
update public.products set name_en = 'Listerine Tartar Control 250 ml', name_fr = 'Listerine Tartar Control 250 ml' where id = 'pos-10435' and name_en is null;
update public.products set name_en = 'Emtenan anise, 16 filter bags', name_fr = 'Anis Emtenan, 16 sachets' where id = 'pos-10437' and name_en is null;
update public.products set name_en = 'Emtenan parsley and celery herb tea', name_fr = 'Infusion persil et céleri Emtenan' where id = 'pos-10438' and name_en is null;
update public.products set name_en = 'Emtenan healthy digestion herb tea', name_fr = 'Infusion digestion Emtenan' where id = 'pos-10439' and name_en is null;
update public.products set name_en = 'Emtenan cough-soothing herb tea, 18 filter bags', name_fr = 'Infusion toux Emtenan, 18 sachets' where id = 'pos-10440' and name_en is null;
update public.products set name_en = 'Shami chickpeas', name_fr = 'Pois chiches Shami' where id = 'pos-10445' and name_en is null;
update public.products set name_en = 'Chipsy assorted flavours', name_fr = 'Chipsy saveurs assorties' where id = 'pos-10449' and name_en is null;
update public.products set name_en = 'Clorox disinfectant 1.89 L, white', name_fr = 'Désinfectant Clorox 1,89 L, blanc' where id = 'pos-1045' and name_en is null;
update public.products set name_en = 'Nescafé Gold 190 g', name_fr = 'Nescafé Gold 190 g' where id = 'pos-10450' and name_en is null;
update public.products set name_en = 'Maggi stock cubes, 12 vegetable cubes', name_fr = 'Bouillon Maggi, 12 cubes légumes' where id = 'pos-10451' and name_en is null;

select kind, total, with_english, with_french from public.name_translation_counts();
