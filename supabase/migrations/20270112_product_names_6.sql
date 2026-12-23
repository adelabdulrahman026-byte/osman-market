-- 20270112_product_names_6.sql
--
-- Product names, batch 6: the next 80 rows of «غير مصنف», in id order
-- (pos-13615 through pos-14347).
--
-- Same rules as batches 1 to 5: the Arabic name is never touched, sizes keep
-- their unit (جم → g، كجم → kg، مل → ml، لتر → L), a price inside the source
-- name («ب 2ج») stays in the price column and out of the generated name, brand
-- names stay as the brand writes them, and French writes decimals with a comma.
-- Every statement is guarded with "and name_en is null", so a name the owner
-- corrects by hand is never overwritten by a later batch.
--
-- Safe to re-run.

update public.products set name_en = 'Psyllium husk', name_fr = 'Son de psyllium' where id = 'pos-13615' and name_en is null;
update public.products set name_en = 'Abu Auf plain coffee, medium 50 g', name_fr = 'Café nature Abu Auf, moyen 50 g' where id = 'pos-13629' and name_en is null;
update public.products set name_en = 'Fakakis plain coffee 50 g', name_fr = 'Café Fakakis nature 50 g' where id = 'pos-13667' and name_en is null;
update public.products set name_en = 'White Shark kharbish, 2 pieces', name_fr = 'Kharbish White Shark, 2 pièces' where id = 'pos-13675' and name_en is null;
update public.products set name_en = 'White Shark Nemo, 2 pieces', name_fr = 'White Shark Nemo, 2 pièces' where id = 'pos-13676' and name_en is null;
update public.products set name_en = 'White Shark Jumbo scouring pad', name_fr = 'Tampon à récurer Jumbo White Shark' where id = 'pos-13677' and name_en is null;
update public.products set name_en = 'White Shark scouring pads, 3 pieces', name_fr = 'Tampons à récurer White Shark, 3 pièces' where id = 'pos-13678' and name_en is null;
update public.products set name_en = 'Sante muesli oats with fruit 350 g', name_fr = 'Flocons d''avoine muesli Sante aux fruits 350 g' where id = 'pos-13699' and name_en is null;
update public.products set name_en = 'Sila garbage bag roll 1 kg, 60x70 cm', name_fr = 'Rouleau sacs poubelle Sila 1 kg, 60x70 cm' where id = 'pos-13705' and name_en is null;
update public.products set name_en = 'Sila garbage bag roll 500 g, 70x90 cm', name_fr = 'Rouleau sacs poubelle Sila 500 g, 70x90 cm' where id = 'pos-13706' and name_en is null;
update public.products set name_en = 'Sila garbage bag roll 500 g, 60x70 cm', name_fr = 'Rouleau sacs poubelle Sila 500 g, 60x70 cm' where id = 'pos-13707' and name_en is null;
update public.products set name_en = 'Bubana brightening and cleansing mask 250 g', name_fr = 'Masque éclaircissant et nettoyant Bubana 250 g' where id = 'pos-13713' and name_en is null;
update public.products set name_en = 'Bubana pomegranate sheet mask', name_fr = 'Masque en feuille Bubana à la grenade' where id = 'pos-13724' and name_en is null;
update public.products set name_en = 'Emami 7 Oils hair oil 19 ml', name_fr = 'Huile capillaire Emami 7 Oils 19 ml' where id = 'pos-13727' and name_en is null;
update public.products set name_en = 'Flo spray 75 ml', name_fr = 'Spray Flo 75 ml' where id = 'pos-13729' and name_en is null;
update public.products set name_en = 'El Karma green apples', name_fr = 'Pommes vertes El Karma' where id = 'pos-13769' and name_en is null;
update public.products set name_en = 'Children''s cup with shapes and straw', name_fr = 'Gobelet enfant avec formes et paille' where id = 'pos-13780' and name_en is null;
update public.products set name_en = 'Easy Care hand wash 500 ml', name_fr = 'Savon pour les mains Easy Care 500 ml' where id = 'pos-13809' and name_en is null;
update public.products set name_en = 'Almarai feta 250 g', name_fr = 'Feta Almarai 250 g' where id = 'pos-13814' and name_en is null;
update public.products set name_en = 'Almarai cheddar feta 250 g', name_fr = 'Feta cheddar Almarai 250 g' where id = 'pos-13815' and name_en is null;
update public.products set name_en = 'Almarai roumi feta 250 g', name_fr = 'Feta roumi Almarai 250 g' where id = 'pos-13816' and name_en is null;
update public.products set name_en = 'Schweppes pomegranate 250 ml plastic bottle', name_fr = 'Schweppes grenade 250 ml bouteille plastique' where id = 'pos-13817' and name_en is null;
update public.products set name_en = 'Sanita toilet paper, 6 rolls', name_fr = 'Papier toilette Sanita, 6 rouleaux' where id = 'pos-13825' and name_en is null;
update public.products set name_en = 'Max bubble gum, one metre', name_fr = 'Chewing-gum Max, un mètre' where id = 'pos-13849' and name_en is null;
update public.products set name_en = 'Big Himto lollipop', name_fr = 'Sucette Big Himto' where id = 'pos-13856' and name_en is null;
update public.products set name_en = 'El Doha oat flakes 500 g', name_fr = 'Flocons d''avoine El Doha 500 g' where id = 'pos-13866' and name_en is null;
update public.products set name_en = 'Mirinda orange 2.5 L, summer offer', name_fr = 'Mirinda orange 2,5 L, offre d''été' where id = 'pos-13869' and name_en is null;
update public.products set name_en = 'Miza premium beefy, by weight', name_fr = 'Beefy premium Miza, au poids' where id = 'pos-13873' and name_en is null;
update public.products set name_en = 'Dove spray 150 ml, even skin tone', name_fr = 'Spray Dove 150 ml, teint unifié' where id = 'pos-13877' and name_en is null;
update public.products set name_en = 'Mimix fruity lollipop', name_fr = 'Sucette fruitée Mimix' where id = 'pos-13890' and name_en is null;
update public.products set name_en = 'Lino granola oat flakes 350 g, assorted', name_fr = 'Flocons d''avoine granola Lino 350 g, assortis' where id = 'pos-13909' and name_en is null;
update public.products set name_en = 'Lino corn flakes 250 g, assorted flavours', name_fr = 'Corn flakes Lino 250 g, saveurs assorties' where id = 'pos-13911' and name_en is null;
update public.products set name_en = 'Lino muesli oat flakes 375 g, assorted flavours', name_fr = 'Flocons d''avoine muesli Lino 375 g, saveurs assorties' where id = 'pos-13914' and name_en is null;
update public.products set name_en = 'Lino oat flakes 500 g', name_fr = 'Flocons d''avoine Lino 500 g' where id = 'pos-13919' and name_en is null;
update public.products set name_en = 'Himto children''s money box with sweets', name_fr = 'Tirelire enfant Himto avec bonbons' where id = 'pos-13931' and name_en is null;
update public.products set name_en = 'Sofy maxi long sanitary pads, 16 pads', name_fr = 'Serviettes hygiéniques Sofy maxi longues, 16' where id = 'pos-13933' and name_en is null;
update public.products set name_en = 'Sofy maxi long sanitary pads with musk, 16 pads', name_fr = 'Serviettes hygiéniques Sofy maxi longues au musc, 16' where id = 'pos-13934' and name_en is null;
update public.products set name_en = 'Marsh Zone sports t-shirt marshmallow 65 g', name_fr = 'Guimauve Marsh Zone t-shirt sport 65 g' where id = 'pos-13944' and name_en is null;
update public.products set name_en = 'Oxi hand-wash powder 200 g', name_fr = 'Lessive main Oxi 200 g' where id = 'pos-13948' and name_en is null;
update public.products set name_en = 'Oxi hand-wash powder 500 g', name_fr = 'Lessive main Oxi 500 g' where id = 'pos-13950' and name_en is null;
update public.products set name_en = 'Crystal sunflower oil 700 ml', name_fr = 'Huile de tournesol Crystal 700 ml' where id = 'pos-13952' and name_en is null;
update public.products set name_en = 'Crystal corn oil 700 ml', name_fr = 'Huile de maïs Crystal 700 ml' where id = 'pos-13953' and name_en is null;
update public.products set name_en = 'Rich Bake super fino bread', name_fr = 'Pain fino super Rich Bake' where id = 'pos-13955' and name_en is null;
update public.products set name_en = 'Shaheen coffee mix 3 in 1', name_fr = 'Mélange café Shaheen 3 en 1' where id = 'pos-13998' and name_en is null;
update public.products set name_en = 'El Arrab chilli paste 375 g', name_fr = 'Pâte de piment El Arrab 375 g' where id = 'pos-14018' and name_en is null;
update public.products set name_en = 'Pepsi glass bottle 300 ml', name_fr = 'Pepsi bouteille en verre 300 ml' where id = 'pos-14027' and name_en is null;
update public.products set name_en = 'El Asdekaa beef ghee 250 g', name_fr = 'Smen de bœuf El Asdekaa 250 g' where id = 'pos-14047' and name_en is null;
update public.products set name_en = 'Oxi hand-wash powder 290 g, lavender', name_fr = 'Lessive main Oxi 290 g, lavande' where id = 'pos-14063' and name_en is null;
update public.products set name_en = 'Finish rinse aid 400 ml', name_fr = 'Liquide de rinçage Finish 400 ml' where id = 'pos-14067' and name_en is null;
update public.products set name_en = 'Helw El Sham sahlabina 100 g', name_fr = 'Sahlabina Helw El Sham 100 g' where id = 'pos-14072' and name_en is null;
update public.products set name_en = 'Rich salami', name_fr = 'Salami Rich' where id = 'pos-14093' and name_en is null;
update public.products set name_en = 'Sila food wrapping paper roll 30x20', name_fr = 'Rouleau papier alimentaire Sila 30x20' where id = 'pos-14100' and name_en is null;
update public.products set name_en = 'Lador degreaser 1 L, jasmine', name_fr = 'Dégraissant Lador 1 L, jasmin' where id = 'pos-14101' and name_en is null;
update public.products set name_en = 'Ulker McVitie''s Minis wheat, 16 pieces', name_fr = 'Ulker McVitie''s Minis blé, 16 pièces' where id = 'pos-14111' and name_en is null;
update public.products set name_en = 'Mirinda plastic bottle 390 ml', name_fr = 'Mirinda bouteille plastique 390 ml' where id = 'pos-14122' and name_en is null;
update public.products set name_en = 'Lino corn flakes 30 g, assorted flavours', name_fr = 'Corn flakes Lino 30 g, saveurs assorties' where id = 'pos-14143' and name_en is null;
update public.products set name_en = 'Big Himto skull lollipop', name_fr = 'Sucette tête de mort Big Himto' where id = 'pos-14148' and name_en is null;
update public.products set name_en = 'Rexona roll-on 50 ml, extra cool', name_fr = 'Roll-on Rexona 50 ml, extra frais' where id = 'pos-14158' and name_en is null;
update public.products set name_en = 'Oniro choco lava vanilla', name_fr = 'Choco lava Oniro vanille' where id = 'pos-14162' and name_en is null;
update public.products set name_en = 'White Shark scouring pads, 3 in 1', name_fr = 'Tampons à récurer White Shark, 3 en 1' where id = 'pos-14168' and name_en is null;
update public.products set name_en = 'Bonz shrimp butterfly snacks 50 g', name_fr = 'Snacks crevette papillon Bonz 50 g' where id = 'pos-14169' and name_en is null;
update public.products set name_en = 'Zoro bath loofah', name_fr = 'Fleur de douche Zoro' where id = 'pos-14187' and name_en is null;
update public.products set name_en = 'Atyab hot dog, 25 pieces', name_fr = 'Hot dog Atyab, 25 pièces' where id = 'pos-14191' and name_en is null;
update public.products set name_en = 'Obour Land cream 250 g', name_fr = 'Crème Obour Land 250 g' where id = 'pos-14214' and name_en is null;
update public.products set name_en = 'Puck cream 160 g', name_fr = 'Crème Puck 160 g' where id = 'pos-14230' and name_en is null;
update public.products set name_en = 'Chupa Chups sour jelly 57 g', name_fr = 'Gelée acidulée Chupa Chups 57 g' where id = 'pos-14237' and name_en is null;
update public.products set name_en = 'Yubi jelly, assorted flavours 28 g', name_fr = 'Gelée Yubi, saveurs assorties 28 g' where id = 'pos-14240' and name_en is null;
update public.products set name_en = 'Borden blue beef 350 g', name_fr = 'Bœuf en conserve Borden 350 g' where id = 'pos-14272' and name_en is null;
update public.products set name_en = 'Ground sidr leaves', name_fr = 'Feuilles de sidr moulues' where id = 'pos-14287' and name_en is null;
update public.products set name_en = 'Rich Bake whole wheat tortilla bread, large', name_fr = 'Pain tortilla au son de blé Rich Bake, grand' where id = 'pos-14290' and name_en is null;
update public.products set name_en = 'Osman grocery bomb', name_fr = 'Bombe épicerie Osman' where id = 'pos-14295' and name_en is null;
update public.products set name_en = 'Mountain Dew Power Red 500 ml', name_fr = 'Mountain Dew Power Red 500 ml' where id = 'pos-14298' and name_en is null;
update public.products set name_en = 'Sayad Samak shrimp 40/60, 400 g', name_fr = 'Crevettes Sayad Samak 40/60, 400 g' where id = 'pos-14306' and name_en is null;
update public.products set name_en = 'Sayad Samak shrimp 60/80 large, 400 g', name_fr = 'Crevettes Sayad Samak 60/80 grandes, 400 g' where id = 'pos-14307' and name_en is null;
update public.products set name_en = 'Sayad Samak shrimp 80/120 small, 400 g', name_fr = 'Crevettes Sayad Samak 80/120 petites, 400 g' where id = 'pos-14308' and name_en is null;
update public.products set name_en = 'Nescafé deep dark jar 95 g', name_fr = 'Nescafé deep dark bocal 95 g' where id = 'pos-14340' and name_en is null;
update public.products set name_en = 'Nescafé Gold jar 95 g', name_fr = 'Nescafé Gold bocal 95 g' where id = 'pos-14342' and name_en is null;
update public.products set name_en = 'El Fath cheddar sauce 500 g', name_fr = 'Sauce cheddar El Fath 500 g' where id = 'pos-14345' and name_en is null;
update public.products set name_en = 'Zahret El Wady meshaltet pastry, 1 piece', name_fr = 'Feuilleté meshaltet Zahret El Wady, 1 pièce' where id = 'pos-14346' and name_en is null;
update public.products set name_en = 'El Raheeq El Makhtoum pomegranate molasses 200 ml', name_fr = 'Mélasse de grenade El Raheeq El Makhtoum 200 ml' where id = 'pos-14347' and name_en is null;

select kind, total, with_english, with_french from public.name_translation_counts();
