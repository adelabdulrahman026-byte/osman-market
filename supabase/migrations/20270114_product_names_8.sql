-- 20270114_product_names_8.sql
--
-- Product names, batch 8: the next 80 rows of «غير مصنف», in id order
-- (pos-14988 through pos-15532).
--
-- Same rules as batches 1 to 7: the Arabic name is never touched, sizes keep
-- their unit (جم → g، كجم → kg، مل → ml، لتر → L), a price inside the source
-- name («ب 15ج») stays in the price column and out of the generated name, brand
-- names stay as the brand writes them, and French writes decimals with a comma.
-- Every statement is guarded with "and name_en is null", so a name the owner
-- corrects by hand is never overwritten by a later batch.
--
-- Safe to re-run.

update public.products set name_en = '7 Up can 320 ml', name_fr = '7 Up canette 320 ml' where id = 'pos-14988' and name_en is null;
update public.products set name_en = 'Dobella pomegranate molasses 540 g', name_fr = 'Mélasse de grenade Dobella 540 g' where id = 'pos-14992' and name_en is null;
update public.products set name_en = 'Dobella pomegranate molasses 280 g', name_fr = 'Mélasse de grenade Dobella 280 g' where id = 'pos-14993' and name_en is null;
update public.products set name_en = 'Badry plain vine leaves 1 kg', name_fr = 'Feuilles de vigne nature Badry 1 kg' where id = 'pos-14996' and name_en is null;
update public.products set name_en = 'Badry vine leaves with meat 1 kg', name_fr = 'Feuilles de vigne à la viande Badry 1 kg' where id = 'pos-14997' and name_en is null;
update public.products set name_en = 'Badry meat samosa, 10 pieces', name_fr = 'Samoussas à la viande Badry, 10 pièces' where id = 'pos-14999' and name_en is null;
update public.products set name_en = 'Badry shami kibbeh', name_fr = 'Kibbé chami Badry' where id = 'pos-15001' and name_en is null;
update public.products set name_en = 'Badry mombar 450 g', name_fr = 'Mombar Badry 450 g' where id = 'pos-15002' and name_en is null;
update public.products set name_en = 'Badry stuffed cabbage 1 kg', name_fr = 'Chou farci Badry 1 kg' where id = 'pos-15003' and name_en is null;
update public.products set name_en = 'Downy Naseem El Wadi 1 L', name_fr = 'Downy Naseem El Wadi 1 L' where id = 'pos-15007' and name_en is null;
update public.products set name_en = 'Shaheen special coffee, plain medium 200 g', name_fr = 'Café Shaheen spécial, nature moyen 200 g' where id = 'pos-15011' and name_en is null;
update public.products set name_en = 'Sofy sanitary pads, 14 pads, 2-piece offer', name_fr = 'Serviettes hygiéniques Sofy, 14, offre 2' where id = 'pos-15028' and name_en is null;
update public.products set name_en = 'Friday 5G cups', name_fr = 'Gobelets Friday 5G' where id = 'pos-15039' and name_en is null;
update public.products set name_en = 'Yubi pizza jelly', name_fr = 'Gelée pizza Yubi' where id = 'pos-15065' and name_en is null;
update public.products set name_en = 'Corona Gerovy 80 g', name_fr = 'Corona Gerovy 80 g' where id = 'pos-15083' and name_en is null;
update public.products set name_en = 'Thai Ho teriyaki sauce 200 ml', name_fr = 'Sauce teriyaki Thai Ho 200 ml' where id = 'pos-15114' and name_en is null;
update public.products set name_en = 'Thai Ho oyster sauce 430 g', name_fr = 'Sauce d''huître Thai Ho 430 g' where id = 'pos-15115' and name_en is null;
update public.products set name_en = 'Nescafé Spanish latte 220 ml', name_fr = 'Latte espagnol Nescafé 220 ml' where id = 'pos-15131' and name_en is null;
update public.products set name_en = 'Tifa Fruit Rangers corn flakes 250 g', name_fr = 'Corn flakes Tifa Fruit Rangers 250 g' where id = 'pos-15142' and name_en is null;
update public.products set name_en = 'Tifa plain corn flakes 250 g', name_fr = 'Corn flakes Tifa nature 250 g' where id = 'pos-15145' and name_en is null;
update public.products set name_en = 'Fiore mango 400 g', name_fr = 'Fiore mangue 400 g' where id = 'pos-15170' and name_en is null;
update public.products set name_en = 'Cadbury Moro plain 50 g', name_fr = 'Cadbury Moro nature 50 g' where id = 'pos-15175' and name_en is null;
update public.products set name_en = 'Molped ultra long sanitary pads, 7 pads', name_fr = 'Serviettes hygiéniques Molped ultra longues, 7' where id = 'pos-15179' and name_en is null;
update public.products set name_en = 'Fun Day popcorn 80 g', name_fr = 'Pop-corn Fun Day 80 g' where id = 'pos-15180' and name_en is null;
update public.products set name_en = '7 Up Extra Fizz 250 ml', name_fr = '7 Up Extra Fizz 250 ml' where id = 'pos-15210' and name_en is null;
update public.products set name_en = 'El Tahhan Madinah ajwa 400 g', name_fr = 'Ajwa de Médine El Tahhan 400 g' where id = 'pos-15216' and name_en is null;
update public.products set name_en = 'Bahi automatic washing powder 2.5 kg', name_fr = 'Lessive automatique Bahi 2,5 kg' where id = 'pos-15221' and name_en is null;
update public.products set name_en = 'Oxi hand-wash powder 1.5 kg, spring breeze', name_fr = 'Lessive main Oxi 1,5 kg, brise de printemps' where id = 'pos-15228' and name_en is null;
update public.products set name_en = 'Friday pistachio cone', name_fr = 'Cône pistache Friday' where id = 'pos-15229' and name_en is null;
update public.products set name_en = 'Friday Freitag stick', name_fr = 'Stick Freitag Friday' where id = 'pos-15230' and name_en is null;
update public.products set name_en = 'Friday Free Good cup', name_fr = 'Gobelet Free Good Friday' where id = 'pos-15231' and name_en is null;
update public.products set name_en = 'Jawi red', name_fr = 'Jawi rouge' where id = 'pos-15233' and name_en is null;
update public.products set name_en = 'Afrit ain', name_fr = 'Afrit ain' where id = 'pos-15234' and name_en is null;
update public.products set name_en = 'Tyar camphor cubes', name_fr = 'Cubes de camphre Tyar' where id = 'pos-15235' and name_en is null;
update public.products set name_en = 'AMR sweet corn 400 g', name_fr = 'Maïs doux AMR 400 g' where id = 'pos-15279' and name_en is null;
update public.products set name_en = 'Ketilo mortadella 250 g', name_fr = 'Mortadelle Ketilo 250 g' where id = 'pos-15280' and name_en is null;
update public.products set name_en = 'Cold broasted', name_fr = 'Broasted froid' where id = 'pos-15297' and name_en is null;
update public.products set name_en = 'Rani cocktail 235 ml', name_fr = 'Cocktail Rani 235 ml' where id = 'pos-15300' and name_en is null;
update public.products set name_en = 'Rani guava 235 ml', name_fr = 'Rani goyave 235 ml' where id = 'pos-15301' and name_en is null;
update public.products set name_en = 'Rani guava 1 L', name_fr = 'Rani goyave 1 L' where id = 'pos-15305' and name_en is null;
update public.products set name_en = 'Forni pepperoni pizza, single piece', name_fr = 'Pizza pepperoni Forni, une part' where id = 'pos-15312' and name_en is null;
update public.products set name_en = 'Bahi hand-wash powder 2 kg', name_fr = 'Lessive main Bahi 2 kg' where id = 'pos-15323' and name_en is null;
update public.products set name_en = 'Dove hand wash 450 g', name_fr = 'Savon pour les mains Dove 450 g' where id = 'pos-15324' and name_en is null;
update public.products set name_en = 'Bahi automatic washing powder 4 kg', name_fr = 'Lessive automatique Bahi 4 kg' where id = 'pos-15328' and name_en is null;
update public.products set name_en = 'Aqua + Zahref 400 ml Red, 1+1 offer, 20% off', name_fr = 'Aqua + Zahref 400 ml Red, offre 1+1, -20%' where id = 'pos-15332' and name_en is null;
update public.products set name_en = 'Rabie tea 250 g, extra strong', name_fr = 'Thé Rabie 250 g, extra fort' where id = 'pos-15336' and name_en is null;
update public.products set name_en = 'Rabie tea, 25 bags, extra strong', name_fr = 'Thé Rabie, 25 sachets, extra fort' where id = 'pos-15338' and name_en is null;
update public.products set name_en = 'Dexy Mills dynamite sauce 400 ml', name_fr = 'Sauce dynamite Dexy Mills 400 ml' where id = 'pos-15349' and name_en is null;
update public.products set name_en = 'Miss U marshmallow 10 g', name_fr = 'Guimauve Miss U 10 g' where id = 'pos-15355' and name_en is null;
update public.products set name_en = 'Ulker Albela, large', name_fr = 'Ulker Albela, grand' where id = 'pos-15377' and name_en is null;
update public.products set name_en = 'Schweppes red apple 300 ml', name_fr = 'Schweppes pomme rouge 300 ml' where id = 'pos-15395' and name_en is null;
update public.products set name_en = 'Haircode blue gel 100 g jar', name_fr = 'Gel bleu Haircode pot 100 g' where id = 'pos-15398' and name_en is null;
update public.products set name_en = 'Mood assorted yeast 200 g', name_fr = 'Levure assortie Mood 200 g' where id = 'pos-15399' and name_en is null;
update public.products set name_en = 'Bubana charcoal mask 120 g', name_fr = 'Masque au charbon Bubana 120 g' where id = 'pos-15407' and name_en is null;
update public.products set name_en = 'Bubana gold face scrub 300 g', name_fr = 'Gommage visage or Bubana 300 g' where id = 'pos-15416' and name_en is null;
update public.products set name_en = 'Crazy Roll bubble gum, 1 piece', name_fr = 'Chewing-gum Crazy Roll, 1 pièce' where id = 'pos-15425' and name_en is null;
update public.products set name_en = 'Big Bubble bubble gum, 5 pieces', name_fr = 'Chewing-gum Big Bubble, 5 pièces' where id = 'pos-15428' and name_en is null;
update public.products set name_en = 'Airheads jelly, 1 piece', name_fr = 'Gelée Airheads, 1 pièce' where id = 'pos-15429' and name_en is null;
update public.products set name_en = 'Chupa Chups lollipop, 1 piece', name_fr = 'Sucette Chupa Chups, 1 pièce' where id = 'pos-15434' and name_en is null;
update public.products set name_en = 'Red Bull Gold energy drink', name_fr = 'Boisson énergisante Red Bull Gold' where id = 'pos-15439' and name_en is null;
update public.products set name_en = 'Castella spicy lollipop', name_fr = 'Sucette épicée Castella' where id = 'pos-15441' and name_en is null;
update public.products set name_en = 'Fresquito lollipop, 1 piece', name_fr = 'Sucette Fresquito, 1 pièce' where id = 'pos-15442' and name_en is null;
update public.products set name_en = 'Ahmed Tea clove, 20 bags', name_fr = 'Thé aux clous de girofle Ahmed Tea, 20 sachets' where id = 'pos-15455' and name_en is null;
update public.products set name_en = 'Big Himto sweets car stand', name_fr = 'Présentoir voiture Big Himto bonbons' where id = 'pos-15461' and name_en is null;
update public.products set name_en = 'El Naggar Gold plain light 125 g', name_fr = 'El Naggar Gold nature clair 125 g' where id = 'pos-15463' and name_en is null;
update public.products set name_en = 'El Naggar Gold plain medium 125 g', name_fr = 'El Naggar Gold nature moyen 125 g' where id = 'pos-15464' and name_en is null;
update public.products set name_en = 'Herring salad', name_fr = 'Salade de hareng' where id = 'pos-15465' and name_en is null;
update public.products set name_en = 'Rani red grape 235 ml', name_fr = 'Rani raisin rouge 235 ml' where id = 'pos-15466' and name_en is null;
update public.products set name_en = 'Oxi red apple 600 g', name_fr = 'Oxi pomme rouge 600 g' where id = 'pos-15468' and name_en is null;
update public.products set name_en = 'Vegetables, per kilo', name_fr = 'Légumes, au kilo' where id = 'pos-15469' and name_en is null;
update public.products set name_en = 'Meat, per kilo', name_fr = 'Viande, au kilo' where id = 'pos-15471' and name_en is null;
update public.products set name_en = 'P.T flat plate 250 g', name_fr = 'Assiette plate P.T 250 g' where id = 'pos-15480' and name_en is null;
update public.products set name_en = 'Red Bull Cherry energy drink 250 ml', name_fr = 'Boisson énergisante Red Bull cerise 250 ml' where id = 'pos-15481' and name_en is null;
update public.products set name_en = 'White Shark stainless scouring pad', name_fr = 'Tampon à récurer inox White Shark' where id = 'pos-15490' and name_en is null;
update public.products set name_en = 'Abu Auf maamoul box, 12 pieces, plain', name_fr = 'Boîte maamoul Abu Auf, 12 pièces, nature' where id = 'pos-15492' and name_en is null;
update public.products set name_en = 'Abu Auf maamoul box, 12 pieces, strawberry', name_fr = 'Boîte maamoul Abu Auf, 12 pièces, fraise' where id = 'pos-15497' and name_en is null;
update public.products set name_en = 'Basma mango slices 800 g', name_fr = 'Tranches de mangue Basma 800 g' where id = 'pos-15505' and name_en is null;
update public.products set name_en = 'Rose Queen hand soap 500 ml, assorted scents', name_fr = 'Savon pour les mains Rose Queen 500 ml, parfums assortis' where id = 'pos-15517' and name_en is null;
update public.products set name_en = 'Roots mint, 20 filters', name_fr = 'Menthe Roots, 20 filtres' where id = 'pos-15524' and name_en is null;
update public.products set name_en = 'Cold panée, two-burner pack, 1 kg', name_fr = 'Panée froide, lot deux feux, 1 kg' where id = 'pos-15532' and name_en is null;

select kind, total, with_english, with_french from public.name_translation_counts();
