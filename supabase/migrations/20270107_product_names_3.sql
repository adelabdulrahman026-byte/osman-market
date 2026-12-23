-- 20270107_product_names_3.sql
--
-- Product names, batch 3: the next 80 rows of «غير مصنف», in id order.
--
-- Same rules as batches 1 and 2: the Arabic name is never touched, sizes keep
-- their unit (جم → g، كجم → kg، مل → ml، لتر → L), a price inside the source
-- name («ب 10ج») stays in the price column and out of the generated name,
-- brand names stay as the brand writes them, and French writes decimals with
-- a comma. Every statement is guarded with "and name_en is null", so a name
-- the owner corrects by hand is never overwritten by a later batch.
--
-- Safe to re-run.

update public.products set name_en = 'Abu El Walad triangles, 8 pieces', name_fr = 'Triangles Abu El Walad, 8 pièces' where id = 'pos-11171' and name_en is null;
update public.products set name_en = 'Argan oil, Zabet', name_fr = 'Huile d''argan, Zabet' where id = 'pos-11174' and name_en is null;
update public.products set name_en = 'Monster energy drink 500 ml', name_fr = 'Boisson énergisante Monster 500 ml' where id = 'pos-11185' and name_en is null;
update public.products set name_en = 'Oxi hand-wash powder 2 kg, Spring Breeze', name_fr = 'Lessive main Oxi 2 kg, brise de printemps' where id = 'pos-11212' and name_en is null;
update public.products set name_en = 'Halls bonbons 22 g, 8 pieces, extra strong mint', name_fr = 'Bonbons Halls 22 g, 8 pièces, menthe forte' where id = 'pos-11222' and name_en is null;
update public.products set name_en = 'Sayad Samak shrimp 20/40, 400 g', name_fr = 'Crevettes Sayad Samak 20/40, 400 g' where id = 'pos-11226' and name_en is null;
update public.products set name_en = 'Cooky chicken wings 700 g', name_fr = 'Ailes de poulet Cooky 700 g' where id = 'pos-11228' and name_en is null;
update public.products set name_en = 'Lifebuoy hand wash 500 ml, gentle care', name_fr = 'Savon pour les mains Lifebuoy 500 ml, douceur' where id = 'pos-11286' and name_en is null;
update public.products set name_en = 'High Pro Mix berry drink 260 ml', name_fr = 'Boisson High Pro Mix fruits rouges 260 ml' where id = 'pos-11343' and name_en is null;
update public.products set name_en = 'Molped long sanitary pads, 8 pads', name_fr = 'Serviettes hygiéniques Molped longues, 8' where id = 'pos-11345' and name_en is null;
update public.products set name_en = 'Molped long sanitary pads, 16+2 pads', name_fr = 'Serviettes hygiéniques Molped longues, 16+2' where id = 'pos-11346' and name_en is null;
update public.products set name_en = 'Molped extra long sanitary pads, 7 pads', name_fr = 'Serviettes hygiéniques Molped extra longues, 7' where id = 'pos-11352' and name_en is null;
update public.products set name_en = 'Crab salad', name_fr = 'Salade de crabe' where id = 'pos-11372' and name_en is null;
update public.products set name_en = 'Ansam incense, large, oud roots', name_fr = 'Encens Ansam, grand, racines d''oud' where id = 'pos-11378' and name_en is null;
update public.products set name_en = 'Abu Auf caramel popcorn', name_fr = 'Pop-corn Abu Auf caramel' where id = 'pos-11401' and name_en is null;
update public.products set name_en = 'Puffs protein bar 60 g, Abu Auf smoked barbecue', name_fr = 'Barre protéinée Puffs 60 g, barbecue fumé Abu Auf' where id = 'pos-11402' and name_en is null;
update public.products set name_en = 'El Arrab pomegranate molasses 200 ml', name_fr = 'Mélasse de grenade El Arrab 200 ml' where id = 'pos-11474' and name_en is null;
update public.products set name_en = 'El Arrab dark soy sauce 250 ml', name_fr = 'Sauce soja foncée El Arrab 250 ml' where id = 'pos-11475' and name_en is null;
update public.products set name_en = 'El Arrab soy sauce 175 ml', name_fr = 'Sauce soja El Arrab 175 ml' where id = 'pos-11476' and name_en is null;
update public.products set name_en = 'El Arrab rose water spray 200 ml', name_fr = 'Eau de rose El Arrab spray 200 ml' where id = 'pos-11477' and name_en is null;
update public.products set name_en = 'El Karma local garlic', name_fr = 'Ail local El Karma' where id = 'pos-11481' and name_en is null;
update public.products set name_en = 'Dixy Mills hot ketchup 250 ml', name_fr = 'Ketchup piquant Dixy Mills 250 ml' where id = 'pos-11485' and name_en is null;
update public.products set name_en = 'Queen rubbish bags with ties 90x70 cm, 1 kg', name_fr = 'Sacs poubelle Queen avec liens 90x70 cm, 1 kg' where id = 'pos-11514' and name_en is null;
update public.products set name_en = 'Johnson''s baby cologne 100 ml, lemon freshness', name_fr = 'Eau de Cologne Johnson''s bébé 100 ml, fraîcheur citron' where id = 'pos-11543' and name_en is null;
update public.products set name_en = 'Ahmed El Sheikh coffee 100 g', name_fr = 'Café Ahmed El Sheikh 100 g' where id = 'pos-11593' and name_en is null;
update public.products set name_en = 'Abu Auf spiced light coffee 50 g', name_fr = 'Café épicé clair Abu Auf 50 g' where id = 'pos-11610' and name_en is null;
update public.products set name_en = 'Mirinda orange 1.5 L', name_fr = 'Mirinda orange 1,5 L' where id = 'pos-11612' and name_en is null;
update public.products set name_en = 'Bounty snack 28.5 g', name_fr = 'Snack Bounty 28,5 g' where id = 'pos-11620' and name_en is null;
update public.products set name_en = '7Up 1.5 L', name_fr = '7Up 1,5 L' where id = 'pos-11622' and name_en is null;
update public.products set name_en = 'Shaheen plain coffee, medium, 50 g', name_fr = 'Café nature Shaheen, moyen, 50 g' where id = 'pos-11626' and name_en is null;
update public.products set name_en = 'Skittles sweets 38 g', name_fr = 'Bonbons Skittles 38 g' where id = 'pos-11645' and name_en is null;
update public.products set name_en = 'Juhayna strawberry with fruit pieces 105 g', name_fr = 'Juhayna fraise avec morceaux de fruits 105 g' where id = 'pos-11650' and name_en is null;
update public.products set name_en = 'Dina Farms cheddar, cooked, 500 g', name_fr = 'Cheddar Dina Farms, fondu, 500 g' where id = 'pos-11661' and name_en is null;
update public.products set name_en = 'Fitness bar strawberry 23.5 g, single piece', name_fr = 'Barre Fitness fraise 23,5 g, 1 pièce' where id = 'pos-11699' and name_en is null;
update public.products set name_en = 'Blended oils', name_fr = 'Huiles mélangées' where id = 'pos-11720' and name_en is null;
update public.products set name_en = 'Mr Brown iced coffee mocha 240 g', name_fr = 'Café glacé Mr Brown moka 240 g' where id = 'pos-11723' and name_en is null;
update public.products set name_en = 'Mr Brown iced coffee 240 g', name_fr = 'Café glacé Mr Brown 240 g' where id = 'pos-11724' and name_en is null;
update public.products set name_en = 'Diva shower gel 1 L, assorted fragrances', name_fr = 'Gel douche Diva 1 L, parfums assortis' where id = 'pos-11772' and name_en is null;
update public.products set name_en = 'El Karma mango, Naomi', name_fr = 'Mangue El Karma, Naomi' where id = 'pos-11787' and name_en is null;
update public.products set name_en = 'Doro butter cake', name_fr = 'Cake au beurre Doro' where id = 'pos-11797' and name_en is null;
update public.products set name_en = 'Ulker Finger cinnamon', name_fr = 'Ulker Finger cannelle' where id = 'pos-11814' and name_en is null;
update public.products set name_en = 'Ulker Digestive oat portions, plain, 2 pieces', name_fr = 'Ulker Digestive avoine, nature, 2 pièces' where id = 'pos-11823' and name_en is null;
update public.products set name_en = 'Ulker Finger, 30 pieces', name_fr = 'Ulker Finger, 30 pièces' where id = 'pos-11824' and name_en is null;
update public.products set name_en = 'X spray 150 ml, assorted scents', name_fr = 'Spray X 150 ml, senteurs assorties' where id = 'pos-11848' and name_en is null;
update public.products set name_en = 'Juhayna Pure guava 235 ml', name_fr = 'Juhayna Pure goyave 235 ml' where id = 'pos-11851' and name_en is null;
update public.products set name_en = 'Al Sunbula green molokhia 400 g', name_fr = 'Mloukhia verte Al Sunbula 400 g' where id = 'pos-11852' and name_en is null;
update public.products set name_en = 'Al Sunbula plain peas 400 g', name_fr = 'Petits pois nature Al Sunbula 400 g' where id = 'pos-11853' and name_en is null;
update public.products set name_en = 'Dina Farms cheddar, cooked, 275 g', name_fr = 'Cheddar Dina Farms, fondu, 275 g' where id = 'pos-11859' and name_en is null;
update public.products set name_en = 'Royal chamomile tea, 20 bags', name_fr = 'Thé camomille Royal, 20 sachets' where id = 'pos-11879' and name_en is null;
update public.products set name_en = 'Handy loofah, 3 large pieces', name_fr = 'Fleur de douche Handy, 3 grandes pièces' where id = 'pos-11882' and name_en is null;
update public.products set name_en = 'Handy loofah, 3 small pieces', name_fr = 'Fleur de douche Handy, 3 petites pièces' where id = 'pos-11887' and name_en is null;
update public.products set name_en = 'Express soft cleaning sponge, single piece', name_fr = 'Éponge de nettoyage douce Express, 1 pièce' where id = 'pos-11889' and name_en is null;
update public.products set name_en = 'Kronos cleaning loofah, 2 pieces', name_fr = 'Fleur de nettoyage Kronos, 2 pièces' where id = 'pos-11891' and name_en is null;
update public.products set name_en = 'Gash cleaning loofah', name_fr = 'Fleur de nettoyage Gash' where id = 'pos-11892' and name_en is null;
update public.products set name_en = 'Natural mastic gum', name_fr = 'Mastic naturel' where id = 'pos-11894' and name_en is null;
update public.products set name_en = 'Crispy bar 40 g, Coco Lover peanut and caramel', name_fr = 'Barre croustillante 40 g, Coco Lover cacahuète et caramel' where id = 'pos-11898' and name_en is null;
update public.products set name_en = 'Gillette Blue razor, single piece', name_fr = 'Rasoir Gillette Blue, 1 pièce' where id = 'pos-11915' and name_en is null;
update public.products set name_en = 'Sofy sanitary pads, 14 pads, pack of 2', name_fr = 'Serviettes hygiéniques Sofy, 14, lot de 2' where id = 'pos-11919' and name_en is null;
update public.products set name_en = 'Private Pocket Lily sanitary pads, 24 pads', name_fr = 'Serviettes hygiéniques Private Pocket Lily, 24' where id = 'pos-11936' and name_en is null;
update public.products set name_en = 'Private regular sanitary pads, 8 pads', name_fr = 'Serviettes hygiéniques Private normal, 8' where id = 'pos-11942' and name_en is null;
update public.products set name_en = 'Private Super Pocket sanitary pads, 26 pads', name_fr = 'Serviettes hygiéniques Private Super Pocket, 26' where id = 'pos-11944' and name_en is null;
update public.products set name_en = 'Private Super Pocket sanitary pads, 9 pads', name_fr = 'Serviettes hygiéniques Private Super Pocket, 9' where id = 'pos-11947' and name_en is null;
update public.products set name_en = 'Al Sunbula peas with carrots', name_fr = 'Petits pois aux carottes Al Sunbula' where id = 'pos-11974' and name_en is null;
update public.products set name_en = 'Lamma pane, Helwani, 1 kg', name_fr = 'Panée Lamma, Helwani, 1 kg' where id = 'pos-11977' and name_en is null;
update public.products set name_en = 'Lamma strips, cold, Helwani, 1 kg', name_fr = 'Strips Lamma, froid, Helwani, 1 kg' where id = 'pos-11978' and name_en is null;
update public.products set name_en = 'Shaheen spiced coffee, medium, 200 g', name_fr = 'Café épicé Shaheen, moyen, 200 g' where id = 'pos-11987' and name_en is null;
update public.products set name_en = 'Pepsi 2.5 L', name_fr = 'Pepsi 2,5 L' where id = 'pos-11989' and name_en is null;
update public.products set name_en = 'El Doha paprika seasoning 70 g', name_fr = 'Assaisonnement paprika El Doha 70 g' where id = 'pos-12029' and name_en is null;
update public.products set name_en = 'Monk hair wax 100 ml, coconut', name_fr = 'Cire coiffante Monk 100 ml, coco' where id = 'pos-12034' and name_en is null;
update public.products set name_en = 'Fern butter 500 g', name_fr = 'Beurre Fern 500 g' where id = 'pos-12038' and name_en is null;
update public.products set name_en = 'Pepsi 250 ml', name_fr = 'Pepsi 250 ml' where id = 'pos-12042' and name_en is null;
update public.products set name_en = 'Finish tablets, 30 tablets', name_fr = 'Pastilles Finish, 30' where id = 'pos-12044' and name_en is null;
update public.products set name_en = 'Forni Molto plain, 6 pieces', name_fr = 'Forni Molto nature, 6 pièces' where id = 'pos-12058' and name_en is null;
update public.products set name_en = 'Oxi hand-wash powder 1 kg', name_fr = 'Lessive main Oxi 1 kg' where id = 'pos-12060' and name_en is null;
update public.products set name_en = 'Oxi hand-wash powder 90 g, lavender', name_fr = 'Lessive main Oxi 90 g, lavande' where id = 'pos-12062' and name_en is null;
update public.products set name_en = 'Queen aluminium plate Q9', name_fr = 'Assiette aluminium Queen Q9' where id = 'pos-12067' and name_en is null;
update public.products set name_en = 'Queen aluminium plate Q8', name_fr = 'Assiette aluminium Queen Q8' where id = 'pos-12068' and name_en is null;
update public.products set name_en = 'Queen aluminium plate Q7', name_fr = 'Assiette aluminium Queen Q7' where id = 'pos-12069' and name_en is null;
update public.products set name_en = 'Domty Gold Premium 500 g', name_fr = 'Domty Gold Premium 500 g' where id = 'pos-12085' and name_en is null;
update public.products set name_en = 'Domty Gold Premium 250 g', name_fr = 'Domty Gold Premium 250 g' where id = 'pos-12086' and name_en is null;

select kind, total, with_english, with_french from public.name_translation_counts();
