-- 20270116_product_names_10.sql
--
-- Product names, batch 10: the next 80 rows of «غير مصنف», in id order
-- (pos-15906 through pos-16403).
--
-- Same rules as batches 1 to 9: the Arabic name is never touched, sizes keep
-- their unit (جم → g، كجم → kg، مل → ml، لتر → L), a price inside the source
-- name stays in the price column and out of the generated name, brand names
-- stay as the brand writes them, and French writes decimals with a comma.
-- Every statement is guarded with "and name_en is null", so a name the owner
-- corrects by hand is never overwritten by a later batch.
--
-- Safe to re-run.

update public.products set name_en = 'Turbido unicorn ring lollipop', name_fr = 'Sucette bague licorne Turbido' where id = 'pos-15906' and name_en is null;
update public.products set name_en = 'Turbido Popping Fit lollipop', name_fr = 'Sucette Turbido Popping Fit' where id = 'pos-15907' and name_en is null;
update public.products set name_en = 'La Vache Kiri squares, 12 pieces, 20% off', name_fr = 'Carrés La Vache Kiri, 12 pièces, -20%' where id = 'pos-15914' and name_en is null;
update public.products set name_en = 'Ketilo Damietta cheese 250 g', name_fr = 'Fromage Damietta Ketilo 250 g' where id = 'pos-15915' and name_en is null;
update public.products set name_en = 'Molped sanitary pads with musk, 14 pads', name_fr = 'Serviettes hygiéniques Molped au musc, 14' where id = 'pos-15919' and name_en is null;
update public.products set name_en = 'Molped sanitary pads with musk, 40 pads', name_fr = 'Serviettes hygiéniques Molped au musc, 40' where id = 'pos-15921' and name_en is null;
update public.products set name_en = 'Molped sanitary pads with musk, 36 pads', name_fr = 'Serviettes hygiéniques Molped au musc, 36' where id = 'pos-15922' and name_en is null;
update public.products set name_en = 'Molped very thin sanitary pads, 16 pads x2', name_fr = 'Serviettes hygiéniques Molped très fines, 16 x2' where id = 'pos-15924' and name_en is null;
update public.products set name_en = 'Molped very thin sanitary pads, 14 pads x2', name_fr = 'Serviettes hygiéniques Molped très fines, 14 x2' where id = 'pos-15925' and name_en is null;
update public.products set name_en = 'Cox mango jelly 70 g', name_fr = 'Gelée Cox mangue 70 g' where id = 'pos-15927' and name_en is null;
update public.products set name_en = 'Tag El Molouk custard, small sachet', name_fr = 'Flan Tag El Molouk, petit sachet' where id = 'pos-15928' and name_en is null;
update public.products set name_en = 'Zeina Pro multi-use drying towels, 300 sheets, 2 ply', name_fr = 'Essuie-tout Pro Zeina, 300 feuilles, 2 plis' where id = 'pos-15929' and name_en is null;
update public.products set name_en = 'Life Green baked snacks 125 g, barbecue', name_fr = 'Snacks cuits Life Green 125 g, barbecue' where id = 'pos-15931' and name_en is null;
update public.products set name_en = 'So Sweet Nutella qashtota', name_fr = 'Qashtota Nutella So Sweet' where id = 'pos-15959' and name_en is null;
update public.products set name_en = 'So Sweet Nutella medallion', name_fr = 'Médaillon Nutella So Sweet' where id = 'pos-15960' and name_en is null;
update public.products set name_en = 'So Sweet Nutella heba cake', name_fr = 'Cake heba Nutella So Sweet' where id = 'pos-15961' and name_en is null;
update public.products set name_en = 'Rani orange 240 ml', name_fr = 'Rani orange 240 ml' where id = 'pos-15967' and name_en is null;
update public.products set name_en = 'Daima lupin beans 500 g', name_fr = 'Lupins Daima 500 g' where id = 'pos-15974' and name_en is null;
update public.products set name_en = 'Himto Babrona sour lollipop', name_fr = 'Sucette acidulée Himto Babrona' where id = 'pos-15995' and name_en is null;
update public.products set name_en = 'Rich Bake premium patty', name_fr = 'Feuilleté premium Rich Bake' where id = 'pos-16008' and name_en is null;
update public.products set name_en = 'Nivea spray 150 ml, assorted', name_fr = 'Spray Nivea 150 ml, assortis' where id = 'pos-16010' and name_en is null;
update public.products set name_en = 'Queen Mega Mini 60x70, 30 bags', name_fr = 'Queen Mega Mini 60x70, 30 sacs' where id = 'pos-16022' and name_en is null;
update public.products set name_en = 'Queen Mega Mini 70x90, 20 bags', name_fr = 'Queen Mega Mini 70x90, 20 sacs' where id = 'pos-16023' and name_en is null;
update public.products set name_en = 'Durra mustard 410 g', name_fr = 'Moutarde Durra 410 g' where id = 'pos-16030' and name_en is null;
update public.products set name_en = 'Durra barbecue sauce 400 g', name_fr = 'Sauce barbecue Durra 400 g' where id = 'pos-16031' and name_en is null;
update public.products set name_en = 'Durra hot sauce 88 ml', name_fr = 'Sauce piquante Durra 88 ml' where id = 'pos-16032' and name_en is null;
update public.products set name_en = 'Durra soy sauce 155 g', name_fr = 'Sauce soja Durra 155 g' where id = 'pos-16040' and name_en is null;
update public.products set name_en = 'Durra pomegranate molasses 235 g', name_fr = 'Mélasse de grenade Durra 235 g' where id = 'pos-16041' and name_en is null;
update public.products set name_en = 'Durra sweet chilli 410 g', name_fr = 'Sweet chilli Durra 410 g' where id = 'pos-16042' and name_en is null;
update public.products set name_en = 'Molped sanitary pads with musk, 16x2', name_fr = 'Serviettes hygiéniques Molped au musc, 16x2' where id = 'pos-16047' and name_en is null;
update public.products set name_en = 'Molped sanitary pads with musk, 14x2', name_fr = 'Serviettes hygiéniques Molped au musc, 14x2' where id = 'pos-16048' and name_en is null;
update public.products set name_en = 'Molped sanitary pads with musk, 7 pads', name_fr = 'Serviettes hygiéniques Molped au musc, 7' where id = 'pos-16049' and name_en is null;
update public.products set name_en = 'Sanabel fino and kaiser rolls, 4 pieces', name_fr = 'Petits pains fino et kaiser Sanabel, 4 pièces' where id = 'pos-16058' and name_en is null;
update public.products set name_en = 'Matrix Squeezy sweet and sour 300 g', name_fr = 'Squeezy Matrix aigre-doux 300 g' where id = 'pos-16069' and name_en is null;
update public.products set name_en = 'Matrix Squeezy smoked barbecue sauce 300 g', name_fr = 'Sauce barbecue fumée Squeezy Matrix 300 g' where id = 'pos-16072' and name_en is null;
update public.products set name_en = 'Crazy Dibz lollipop 14 g', name_fr = 'Sucette Crazy Dibz 14 g' where id = 'pos-16086' and name_en is null;
update public.products set name_en = 'Chupa Chups whistle lollipop 15 g', name_fr = 'Sucette sifflet Chupa Chups 15 g' where id = 'pos-16087' and name_en is null;
update public.products set name_en = 'Joy Foot Candy lollipop 10 g', name_fr = 'Sucette Foot Candy Joy 10 g' where id = 'pos-16088' and name_en is null;
update public.products set name_en = 'Chupa Chups skull lollipop', name_fr = 'Sucette tête de mort Chupa Chups' where id = 'pos-16089' and name_en is null;
update public.products set name_en = 'Mars Minis 150 g', name_fr = 'Mars Minis 150 g' where id = 'pos-16090' and name_en is null;
update public.products set name_en = 'Twix Minis 150 g', name_fr = 'Twix Minis 150 g' where id = 'pos-16091' and name_en is null;
update public.products set name_en = 'Dobella Spanish anchovy 45 g', name_fr = 'Anchois espagnol Dobella 45 g' where id = 'pos-16100' and name_en is null;
update public.products set name_en = 'Aya El Saeedi triangles, 8 pieces', name_fr = 'Triangles Aya El Saeedi, 8 pièces' where id = 'pos-16106' and name_en is null;
update public.products set name_en = 'Aya El Saeedi cheddar sauce 500 g', name_fr = 'Sauce cheddar Aya El Saeedi 500 g' where id = 'pos-16107' and name_en is null;
update public.products set name_en = 'Extra gum 1.7 g', name_fr = 'Chewing-gum Extra 1,7 g' where id = 'pos-16127' and name_en is null;
update public.products set name_en = 'So Sweet cheesecake', name_fr = 'Cheesecake So Sweet' where id = 'pos-16136' and name_en is null;
update public.products set name_en = 'Barbican berry barley drink 330 ml', name_fr = 'Boisson d''orge Barbican fruits rouges 330 ml' where id = 'pos-16138' and name_en is null;
update public.products set name_en = 'Ketilo Damietta cheese 500 g', name_fr = 'Fromage Damietta Ketilo 500 g' where id = 'pos-16140' and name_en is null;
update public.products set name_en = 'Ketilo Istanbul cheese 250 g', name_fr = 'Fromage Istanbul Ketilo 250 g' where id = 'pos-16141' and name_en is null;
update public.products set name_en = 'Ketilo natural barmili cheese 250 g', name_fr = 'Fromage barmili nature Ketilo 250 g' where id = 'pos-16142' and name_en is null;
update public.products set name_en = 'Dexy Mills fries sauce 280 g', name_fr = 'Sauce frites Dexy Mills 280 g' where id = 'pos-16148' and name_en is null;
update public.products set name_en = 'Romance wet wipes, 40 wipes', name_fr = 'Lingettes Romance, 40' where id = 'pos-16161' and name_en is null;
update public.products set name_en = 'California Garden mixed salad 330 g', name_fr = 'Salade mixte California Garden 330 g' where id = 'pos-16166' and name_en is null;
update public.products set name_en = 'Venus Daisy women''s razor blades', name_fr = 'Lames de rasoir femme Venus Daisy' where id = 'pos-16192' and name_en is null;
update public.products set name_en = 'Frolla toffee Mimix, assorted flavours 36 g', name_fr = 'Caramel Frolla Mimix, saveurs assorties 36 g' where id = 'pos-16203' and name_en is null;
update public.products set name_en = 'El Sanabel El Dahbia barley bread', name_fr = 'Pain d''orge El Sanabel El Dahbia' where id = 'pos-16204' and name_en is null;
update public.products set name_en = 'Alam El Din matches, small', name_fr = 'Allumettes Alam El Din, petites' where id = 'pos-16207' and name_en is null;
update public.products set name_en = 'El Sanabel El Dahbia sun bread, 5 pieces', name_fr = 'Pain sun El Sanabel El Dahbia, 5 pièces' where id = 'pos-16209' and name_en is null;
update public.products set name_en = 'Dolce vanilla witch', name_fr = 'Sorcière vanille Dolce' where id = 'pos-16218' and name_en is null;
update public.products set name_en = 'Children''s cup with straw', name_fr = 'Gobelet enfant avec paille' where id = 'pos-16226' and name_en is null;
update public.products set name_en = 'Kitchen scissors', name_fr = 'Ciseaux de cuisine' where id = 'pos-16232' and name_en is null;
update public.products set name_en = 'El Sanabel El Dahbia breadcrumbs', name_fr = 'Chapelure El Sanabel El Dahbia' where id = 'pos-16237' and name_en is null;
update public.products set name_en = 'El Sanabel El Dahbia breadcrumbs 500 g', name_fr = 'Chapelure El Sanabel El Dahbia 500 g' where id = 'pos-16238' and name_en is null;
update public.products set name_en = 'Durra garlic sauce 390 ml', name_fr = 'Sauce à l''ail Durra 390 ml' where id = 'pos-16247' and name_en is null;
update public.products set name_en = 'Danette caramel 85 g', name_fr = 'Danette caramel 85 g' where id = 'pos-16256' and name_en is null;
update public.products set name_en = 'Diva hand wash, offer', name_fr = 'Savon pour les mains Diva, offre' where id = 'pos-16257' and name_en is null;
update public.products set name_en = 'Forni round pizza bases, 3 pieces', name_fr = 'Bases de pizza rondes Forni, 3 pièces' where id = 'pos-16296' and name_en is null;
update public.products set name_en = 'Mandolin 17 g', name_fr = 'Mandoline 17 g' where id = 'pos-16297' and name_en is null;
update public.products set name_en = 'Pistachio sauce, by weight', name_fr = 'Sauce pistache, au poids' where id = 'pos-16304' and name_en is null;
update public.products set name_en = 'Kinder Duplo 26 g', name_fr = 'Kinder Duplo 26 g' where id = 'pos-16326' and name_en is null;
update public.products set name_en = 'Kinder biscuit, 3 pieces', name_fr = 'Biscuit Kinder, 3 pièces' where id = 'pos-16327' and name_en is null;
update public.products set name_en = 'AMR cocktail compote 400 g', name_fr = 'Compote cocktail AMR 400 g' where id = 'pos-16330' and name_en is null;
update public.products set name_en = 'Tag El Molouk custard 300 g', name_fr = 'Flan Tag El Molouk 300 g' where id = 'pos-16336' and name_en is null;
update public.products set name_en = 'Domty mozzarella 180 g', name_fr = 'Mozzarella Domty 180 g' where id = 'pos-16347' and name_en is null;
update public.products set name_en = 'Taama triangles, 16 pieces', name_fr = 'Triangles Taama, 16 pièces' where id = 'pos-16364' and name_en is null;
update public.products set name_en = 'Scallop, two-burner pack, 1 kg', name_fr = 'Escalope, lot deux feux, 1 kg' where id = 'pos-16381' and name_en is null;
update public.products set name_en = 'Americana corned beef 400 g', name_fr = 'Corned beef Americana 400 g' where id = 'pos-16383' and name_en is null;
update public.products set name_en = 'Americana beef hot dog 400 g', name_fr = 'Hot dog au bœuf Americana 400 g' where id = 'pos-16385' and name_en is null;
update public.products set name_en = 'Veba apple 2 L', name_fr = 'Veba pomme 2 L' where id = 'pos-16391' and name_en is null;
update public.products set name_en = 'Trident berry gum, 7 pieces', name_fr = 'Chewing-gum Trident fruits rouges, 7' where id = 'pos-16403' and name_en is null;

select kind, total, with_english, with_french from public.name_translation_counts();
