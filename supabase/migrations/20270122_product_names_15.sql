-- 20270122_product_names_15.sql
--
-- Product names, batch 15: the next 80 rows of «غير مصنف», in id order
-- (pos-17627 through pos-17914).
--
-- Same rules as batches 1 to 14: the Arabic name is never touched, sizes keep
-- their unit, a price inside the source name stays in the price column and out
-- of the generated name, brand names stay as the brand writes them, and French
-- writes decimals with a comma. Every statement is guarded with
-- "and name_en is null", so a hand correction is never overwritten.
--
-- Safe to re-run.

update public.products set name_en = 'Brain Licker liquid lollipop', name_fr = 'Sucette liquide Brain Licker' where id = 'pos-17627' and name_en is null;
update public.products set name_en = 'Brain Licker red liquid lollipop', name_fr = 'Sucette liquide Brain Licker rouge' where id = 'pos-17628' and name_en is null;
update public.products set name_en = 'Rista stick, strawberry', name_fr = 'Stick Rista, fraise' where id = 'pos-17629' and name_en is null;
update public.products set name_en = 'Kent Tufina black grape toffee', name_fr = 'Caramel Tufina Kent raisin noir' where id = 'pos-17630' and name_en is null;
update public.products set name_en = 'Tufina orange toffee', name_fr = 'Caramel Tufina orange' where id = 'pos-17631' and name_en is null;
update public.products set name_en = 'Tufina cherry toffee', name_fr = 'Caramel Tufina cerise' where id = 'pos-17632' and name_en is null;
update public.products set name_en = 'Tutti Frutti fruit chewing gum', name_fr = 'Chewing-gum aux fruits Tutti Frutti' where id = 'pos-17634' and name_en is null;
update public.products set name_en = 'Bon Bon Bolon can', name_fr = 'Bon Bon Bolon boîte' where id = 'pos-17636' and name_en is null;
update public.products set name_en = 'Liquid jam tube, strawberry', name_fr = 'Confiture liquide en tube, fraise' where id = 'pos-17637' and name_en is null;
update public.products set name_en = 'Extreme sour candy 18 g', name_fr = 'Bonbon acidulé Extreme 18 g' where id = 'pos-17638' and name_en is null;
update public.products set name_en = 'Gornado lollipop, strawberry', name_fr = 'Sucette Gornado, fraise' where id = 'pos-17640' and name_en is null;
update public.products set name_en = 'Mahlab small bottle', name_fr = 'Mahleb petite bouteille' where id = 'pos-17642' and name_en is null;
update public.products set name_en = 'Flamenco kebab flavour 29 g', name_fr = 'Flamenco saveur kebab 29 g' where id = 'pos-17644' and name_en is null;
update public.products set name_en = 'Flamenco chilli and lemon flavour 29 g', name_fr = 'Flamenco saveur piment et citron 29 g' where id = 'pos-17645' and name_en is null;
update public.products set name_en = 'Flamenco peanut flavour 29 g', name_fr = 'Flamenco saveur cacahuète 29 g' where id = 'pos-17646' and name_en is null;
update public.products set name_en = 'Flamenco chilli and lemon flavour 63 g', name_fr = 'Flamenco saveur piment et citron 63 g' where id = 'pos-17650' and name_en is null;
update public.products set name_en = 'Flamenco sweet peanut flavour 63 g', name_fr = 'Flamenco saveur cacahuète sucrée 63 g' where id = 'pos-17652' and name_en is null;
update public.products set name_en = 'Flamenco oats flavour 63 g', name_fr = 'Flamenco saveur avoine 63 g' where id = 'pos-17653' and name_en is null;
update public.products set name_en = 'Flamenco tomato flavour 63 g', name_fr = 'Flamenco saveur tomate 63 g' where id = 'pos-17656' and name_en is null;
update public.products set name_en = 'Trident chewing gum, 7 pieces, lemon raspberry', name_fr = 'Chewing-gum Trident, 7 pièces, citron framboise' where id = 'pos-17658' and name_en is null;
update public.products set name_en = 'Crunchy Alexandrian liver', name_fr = 'Foie alexandrin croustillant' where id = 'pos-17660' and name_en is null;
update public.products set name_en = 'Crunchy butterfly shrimp', name_fr = 'Crevettes papillon croustillantes' where id = 'pos-17662' and name_en is null;
update public.products set name_en = 'Mini Magnum Molto cheesecake', name_fr = 'Mini Magnum Molto cheesecake' where id = 'pos-17669' and name_en is null;
update public.products set name_en = 'Magnum 78 g, Molto cheesecake strawberry', name_fr = 'Magnum 78 g, Molto cheesecake fraise' where id = 'pos-17678' and name_en is null;
update public.products set name_en = 'Plastic cotton buds, 100 sticks', name_fr = 'Coton-tiges en plastique, 100' where id = 'pos-17694' and name_en is null;
update public.products set name_en = 'El Raheeq El Makhtoum sweet chilli sauce 280 ml', name_fr = 'Sauce sweet chilli El Raheeq El Makhtoum 280 ml' where id = 'pos-17708' and name_en is null;
update public.products set name_en = 'El Raheeq El Makhtoum citric acid 275 ml', name_fr = 'Acide citrique El Raheeq El Makhtoum 275 ml' where id = 'pos-17710' and name_en is null;
update public.products set name_en = 'Dermoviva Assol 150 ml, orange, for oily skin', name_fr = 'Assol Dermoviva 150 ml, orange, peaux grasses' where id = 'pos-17715' and name_en is null;
update public.products set name_en = 'Eva body splash 240 ml, Love Tale', name_fr = 'Body splash Eva 240 ml, Love Tale' where id = 'pos-17733' and name_en is null;
update public.products set name_en = 'Eva body splash 240 ml, Summer Twist', name_fr = 'Body splash Eva 240 ml, Summer Twist' where id = 'pos-17735' and name_en is null;
update public.products set name_en = 'Eva body splash 240 ml, Muky Jasmine', name_fr = 'Body splash Eva 240 ml, Muky Jasmine' where id = 'pos-17736' and name_en is null;
update public.products set name_en = 'Eva body splash 240 ml, Night Out', name_fr = 'Body splash Eva 240 ml, Night Out' where id = 'pos-17737' and name_en is null;
update public.products set name_en = 'Eva body splash 240 ml, Spring Littles', name_fr = 'Body splash Eva 240 ml, Spring Littles' where id = 'pos-17738' and name_en is null;
update public.products set name_en = 'Eva body splash 240 ml, Gold Spell', name_fr = 'Body splash Eva 240 ml, Gold Spell' where id = 'pos-17739' and name_en is null;
update public.products set name_en = 'Timys corn flakes 225 g', name_fr = 'Corn flakes Timys 225 g' where id = 'pos-17741' and name_en is null;
update public.products set name_en = 'Johnson''s shower gel 500 ml', name_fr = 'Gel douche Johnson''s 500 ml' where id = 'pos-17743' and name_en is null;
update public.products set name_en = 'Johnson''s baby bedtime shower gel 500 ml', name_fr = 'Gel douche bébé Johnson''s avant le coucher 500 ml' where id = 'pos-17744' and name_en is null;
update public.products set name_en = 'Puffs Cheetos 58 g', name_fr = 'Puffs Cheetos 58 g' where id = 'pos-17747' and name_en is null;
update public.products set name_en = 'Green citrus hand wash 500 ml', name_fr = 'Savon pour les mains agrumes vert 500 ml' where id = 'pos-1775' and name_en is null;
update public.products set name_en = 'Timys Chocobello 25 g', name_fr = 'Chocobello Timys 25 g' where id = 'pos-17750' and name_en is null;
update public.products set name_en = 'Timys Fruit Rings 25 g', name_fr = 'Fruit Rings Timys 25 g' where id = 'pos-17751' and name_en is null;
update public.products set name_en = 'Timys Choco Rice 25 g', name_fr = 'Choco Rice Timys 25 g' where id = 'pos-17752' and name_en is null;
update public.products set name_en = 'Timys Choco Scoops 25 g', name_fr = 'Choco Scoops Timys 25 g' where id = 'pos-17753' and name_en is null;
update public.products set name_en = 'Timys Choco Pops 25 g', name_fr = 'Choco Pops Timys 25 g' where id = 'pos-17754' and name_en is null;
update public.products set name_en = 'Friday Mazag guava', name_fr = 'Mazag Friday goyave' where id = 'pos-17759' and name_en is null;
update public.products set name_en = 'Onero vanilla cookies, 2 pieces', name_fr = 'Cookies vanille Onero, 2 pièces' where id = 'pos-17770' and name_en is null;
update public.products set name_en = 'Onero vanilla family cookies, 9 pieces', name_fr = 'Cookies vanille Onero familial, 9 pièces' where id = 'pos-17771' and name_en is null;
update public.products set name_en = 'Bobo sticks 23 g, strawberry', name_fr = 'Sticks Bobo 23 g, fraise' where id = 'pos-17778' and name_en is null;
update public.products set name_en = 'Lita ice pops 60 ml, pineapple', name_fr = 'Glaces à l''eau Lita 60 ml, ananas' where id = 'pos-17786' and name_en is null;
update public.products set name_en = 'Lux orchid flower magic hand wash 500 ml, 10% off', name_fr = 'Savon pour les mains Lux magie fleur d''orchidée 500 ml, -10%' where id = 'pos-17788' and name_en is null;
update public.products set name_en = 'Stroop waffle 30 g, caramel', name_fr = 'Gaufre stroop 30 g, caramel' where id = 'pos-17799' and name_en is null;
update public.products set name_en = 'Fitness bar 23.5 g, caramel, single piece', name_fr = 'Barre Fitness 23,5 g, caramel, une pièce' where id = 'pos-17803' and name_en is null;
update public.products set name_en = 'Fitness bar 23.5 g, cereal bar, single piece', name_fr = 'Barre Fitness 23,5 g, céréales, une pièce' where id = 'pos-17804' and name_en is null;
update public.products set name_en = 'Crispy bar 40 g, Coco Lover caramel', name_fr = 'Barre croustillante 40 g, Coco Lover caramel' where id = 'pos-17806' and name_en is null;
update public.products set name_en = 'Oxi washing powder for regular and top-load machines 3 kg', name_fr = 'Lessive Oxi pour machines ordinaires et top 3 kg' where id = 'pos-17808' and name_en is null;
update public.products set name_en = 'El Fath natural mozzarella 200 g', name_fr = 'Mozzarella naturelle El Fath 200 g' where id = 'pos-17824' and name_en is null;
update public.products set name_en = 'El Fath natural mozzarella 1 kg', name_fr = 'Mozzarella naturelle El Fath 1 kg' where id = 'pos-17825' and name_en is null;
update public.products set name_en = 'El Tahhan maamoul 35 g, saffron', name_fr = 'Maamoul El Tahhan 35 g, safran' where id = 'pos-17848' and name_en is null;
update public.products set name_en = 'Todo red velvet cupcake', name_fr = 'Cupcake Todo red velvet' where id = 'pos-17855' and name_en is null;
update public.products set name_en = 'Prestis candy, 9 pieces, Mimix green apple', name_fr = 'Bonbon Prestis, 9 pièces, Mimix pomme verte' where id = 'pos-17857' and name_en is null;
update public.products set name_en = 'Prestis candy, 9 pieces, Mimix strawberry', name_fr = 'Bonbon Prestis, 9 pièces, Mimix fraise' where id = 'pos-17858' and name_en is null;
update public.products set name_en = 'Fruity Frolla, 9 pieces, Mimix strawberry', name_fr = 'Fruity Frolla, 9 pièces, Mimix fraise' where id = 'pos-17862' and name_en is null;
update public.products set name_en = 'Fruity Frolla, 9 pieces, Mimix cherry', name_fr = 'Fruity Frolla, 9 pièces, Mimix cerise' where id = 'pos-17863' and name_en is null;
update public.products set name_en = 'Fruity Frolla, 9 pieces, Mimix mango', name_fr = 'Fruity Frolla, 9 pièces, Mimix mangue' where id = 'pos-17865' and name_en is null;
update public.products set name_en = 'Fruity Frolla, 9 pieces, Mimix pineapple', name_fr = 'Fruity Frolla, 9 pièces, Mimix ananas' where id = 'pos-17866' and name_en is null;
update public.products set name_en = 'Fruity Frolla, 9 pieces, Mimix caramel', name_fr = 'Fruity Frolla, 9 pièces, Mimix caramel' where id = 'pos-17867' and name_en is null;
update public.products set name_en = 'Toffee, 9 pieces, Mimix caramel', name_fr = 'Toffee, 9 pièces, Mimix caramel' where id = 'pos-17868' and name_en is null;
update public.products set name_en = 'Toffee, 9 pieces, Mimix coconut', name_fr = 'Toffee, 9 pièces, Mimix coco' where id = 'pos-17871' and name_en is null;
update public.products set name_en = 'Fruity Frolla, 9 pieces, Mimix apple', name_fr = 'Fruity Frolla, 9 pièces, Mimix pomme' where id = 'pos-17872' and name_en is null;
update public.products set name_en = 'Dixy Mills barbecue steak 300 g', name_fr = 'Steak barbecue Dixy Mills 300 g' where id = 'pos-17879' and name_en is null;
update public.products set name_en = 'Shaheen special spiced coffee, light, 200 g', name_fr = 'Café épicé spécial Shaheen, clair, 200 g' where id = 'pos-17887' and name_en is null;
update public.products set name_en = 'Shaheen special spiced coffee, medium, 200 g', name_fr = 'Café épicé spécial Shaheen, moyen, 200 g' where id = 'pos-17888' and name_en is null;
update public.products set name_en = 'Abu Auf maamoul, single piece, plain', name_fr = 'Maamoul Abu Auf, une pièce, nature' where id = 'pos-17900' and name_en is null;
update public.products set name_en = 'Abu Auf maamoul, single piece, strawberry', name_fr = 'Maamoul Abu Auf, une pièce, fraise' where id = 'pos-17903' and name_en is null;
update public.products set name_en = 'Trident chewing gum, 7 pieces, strawberry', name_fr = 'Chewing-gum Trident, 7 pièces, fraise' where id = 'pos-17905' and name_en is null;
update public.products set name_en = 'Trident chewing gum, 7 pieces, green mint', name_fr = 'Chewing-gum Trident, 7 pièces, menthe verte' where id = 'pos-17906' and name_en is null;
update public.products set name_en = 'Trident chewing gum, 7 pieces, watermelon', name_fr = 'Chewing-gum Trident, 7 pièces, pastèque' where id = 'pos-17907' and name_en is null;
update public.products set name_en = 'Twist squeeze lemon', name_fr = 'Twist squeeze citron' where id = 'pos-17908' and name_en is null;
update public.products set name_en = 'Ahmad Tea green tea selection, 20 tea bags', name_fr = 'Sélection thé vert Ahmad Tea, 20 sachets' where id = 'pos-17913' and name_en is null;
update public.products set name_en = 'Ahmad Tea clove tea 250 g', name_fr = 'Thé aux clous de girofle Ahmad Tea 250 g' where id = 'pos-17914' and name_en is null;
