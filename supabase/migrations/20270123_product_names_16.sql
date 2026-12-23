-- 20270123_product_names_16.sql
--
-- Product names, batch 16: the next 80 rows of «غير مصنف», in id order
-- (pos-17918 through pos-18196).
--
-- Same rules as batches 1 to 15: the Arabic name is never touched, sizes keep
-- their unit, a price inside the source name stays in the price column and out
-- of the generated name, brand names stay as the brand writes them, and French
-- writes decimals with a comma. Every statement is guarded with
-- "and name_en is null", so a hand correction is never overwritten.
--
-- Safe to re-run.

update public.products set name_en = 'Cheetos popcorn 60 g, tangy tomato', name_fr = 'Popcorn Cheetos 60 g, tomate relevée' where id = 'pos-17918' and name_en is null;
update public.products set name_en = 'Crunchy Mix Grill 72 g, hot', name_fr = 'Crunchy Mix Grill 72 g, piquant' where id = 'pos-17920' and name_en is null;
update public.products set name_en = 'Crunchy hot', name_fr = 'Crunchy piquant' where id = 'pos-17921' and name_en is null;
update public.products set name_en = 'Crunchy hot lemon', name_fr = 'Crunchy piquant citron' where id = 'pos-17922' and name_en is null;
update public.products set name_en = 'Breadway soft roll bread, 4 pieces', name_fr = 'Pain soft roll Breadway, 4 pièces' where id = 'pos-17930' and name_en is null;
update public.products set name_en = 'Breadway whole wheat soft roll bread', name_fr = 'Pain soft roll blé complet Breadway' where id = 'pos-17931' and name_en is null;
update public.products set name_en = 'Bake Rolls 50 g, spicy kebab', name_fr = 'Bake Rolls 50 g, kebab épicé' where id = 'pos-17945' and name_en is null;
update public.products set name_en = 'Bake Rolls 50 g, pizza', name_fr = 'Bake Rolls 50 g, pizza' where id = 'pos-17946' and name_en is null;
update public.products set name_en = 'Bake Rolls 50 g, tomato', name_fr = 'Bake Rolls 50 g, tomate' where id = 'pos-17947' and name_en is null;
update public.products set name_en = 'Bake Rolls 50 g, sweet chilli', name_fr = 'Bake Rolls 50 g, sweet chilli' where id = 'pos-17949' and name_en is null;
update public.products set name_en = 'Bake Rolls 50 g, pizza', name_fr = 'Bake Rolls 50 g, pizza' where id = 'pos-17951' and name_en is null;
update public.products set name_en = 'Bake Sticks barbecue', name_fr = 'Bake Sticks barbecue' where id = 'pos-17957' and name_en is null;
update public.products set name_en = 'Bones snacks 50 g, hot chilli', name_fr = 'Snacks Bones 50 g, hot chilli' where id = 'pos-17975' and name_en is null;
update public.products set name_en = 'Bones snacks 50 g, seasoned tomato', name_fr = 'Snacks Bones 50 g, tomate épicée' where id = 'pos-17978' and name_en is null;
update public.products set name_en = 'Doritos corn chips 55 g, hot', name_fr = 'Chips de maïs Doritos 55 g, piquant' where id = 'pos-17980' and name_en is null;
update public.products set name_en = 'Doritos corn chips 55 g, flaming jalapeño', name_fr = 'Chips de maïs Doritos 55 g, jalapeño flamboyant' where id = 'pos-17981' and name_en is null;
update public.products set name_en = 'Flamenco snacks 65 g, tangy tomato', name_fr = 'Snacks Flamenco 65 g, tomate relevée' where id = 'pos-17991' and name_en is null;
update public.products set name_en = 'Flamenco snacks 65 g, peanut', name_fr = 'Snacks Flamenco 65 g, cacahuète' where id = 'pos-17992' and name_en is null;
update public.products set name_en = 'Frita fried chips 40 g, tomato', name_fr = 'Chips frites Frita 40 g, tomate' where id = 'pos-17999' and name_en is null;
update public.products set name_en = 'Durra barbecue sauce 250 g', name_fr = 'Sauce barbecue Durra 250 g' where id = 'pos-18004' and name_en is null;
update public.products set name_en = 'Durra sweet chilli 420 g', name_fr = 'Sweet chilli Durra 420 g' where id = 'pos-18005' and name_en is null;
update public.products set name_en = 'Timys Fruit Rings 225 g', name_fr = 'Fruit Rings Timys 225 g' where id = 'pos-18011' and name_en is null;
update public.products set name_en = 'Timys Choco Scoops 225 g', name_fr = 'Choco Scoops Timys 225 g' where id = 'pos-18012' and name_en is null;
update public.products set name_en = 'Timys Choco Pops 225 g', name_fr = 'Choco Pops Timys 225 g' where id = 'pos-18013' and name_en is null;
update public.products set name_en = 'Bake Rolls family 90 g, pizza flavour', name_fr = 'Bake Rolls familial 90 g, saveur pizza' where id = 'pos-18018' and name_en is null;
update public.products set name_en = 'Sabdz sweet potato, daqqa spice', name_fr = 'Patate douce Sabdz, épices daqqa' where id = 'pos-18021' and name_en is null;
update public.products set name_en = 'Sabdz sweet potato, original', name_fr = 'Patate douce Sabdz, nature' where id = 'pos-18022' and name_en is null;
update public.products set name_en = 'Sabdz sweet potato, hot harissa', name_fr = 'Patate douce Sabdz, harissa piquante' where id = 'pos-18023' and name_en is null;
update public.products set name_en = 'Abu Auf baked pretzels 54 g, barbecue', name_fr = 'Bretzels cuits Abu Auf 54 g, barbecue' where id = 'pos-18028' and name_en is null;
update public.products set name_en = 'Raz pound cake, vanilla, 225 g', name_fr = 'Pound cake Raz, vanille, 225 g' where id = 'pos-18034' and name_en is null;
update public.products set name_en = 'Raz pound cake, chocolate, 225 g', name_fr = 'Pound cake Raz, chocolat, 225 g' where id = 'pos-18035' and name_en is null;
update public.products set name_en = 'Raz pound cake, marble, 225 g', name_fr = 'Pound cake Raz, marbré, 225 g' where id = 'pos-18036' and name_en is null;
update public.products set name_en = 'El Karma mango, zebda variety', name_fr = 'Mangue El Karma, variété zebda' where id = 'pos-18037' and name_en is null;
update public.products set name_en = 'Maxi lemon and mint 400 ml', name_fr = 'Maxi citron menthe 400 ml' where id = 'pos-18040' and name_en is null;
update public.products set name_en = 'Maxi lemon 400 ml', name_fr = 'Maxi citron 400 ml' where id = 'pos-18041' and name_en is null;
update public.products set name_en = 'Maxi lemon and mint 1 L', name_fr = 'Maxi citron menthe 1 L' where id = 'pos-18042' and name_en is null;
update public.products set name_en = 'Maxi apple 400 ml', name_fr = 'Maxi pomme 400 ml' where id = 'pos-18043' and name_en is null;
update public.products set name_en = 'Fun Day popcorn 50 g, caramel flavour', name_fr = 'Popcorn Fun Day 50 g, saveur caramel' where id = 'pos-18046' and name_en is null;
update public.products set name_en = 'Abu Auf baked pretzels 250 g, barbecue', name_fr = 'Bretzels cuits Abu Auf 250 g, barbecue' where id = 'pos-18049' and name_en is null;
update public.products set name_en = 'Bones snacks 50 g, fiery pineapple', name_fr = 'Snacks Bones 50 g, ananas piquant' where id = 'pos-18054' and name_en is null;
update public.products set name_en = 'Jaguar Prime 58 g, sweet corn', name_fr = 'Jaguar Prime 58 g, maïs doux' where id = 'pos-18055' and name_en is null;
update public.products set name_en = 'Jaguar Prime 58 g, pizza flavour', name_fr = 'Jaguar Prime 58 g, saveur pizza' where id = 'pos-18058' and name_en is null;
update public.products set name_en = 'Jaguar Prime 58 g, kebab', name_fr = 'Jaguar Prime 58 g, kebab' where id = 'pos-18060' and name_en is null;
update public.products set name_en = 'Jaguar Puff Corn, sweet corn flavour', name_fr = 'Jaguar Puff Corn, saveur maïs doux' where id = 'pos-18066' and name_en is null;
update public.products set name_en = 'Jaguar Prime 58 g, sweet corn', name_fr = 'Jaguar Prime 58 g, maïs doux' where id = 'pos-18067' and name_en is null;
update public.products set name_en = 'Y J pate 100 g, strawberry', name_fr = 'Pâté Y J 100 g, fraise' where id = 'pos-18077' and name_en is null;
update public.products set name_en = 'Dedos fruit cookies 15 g', name_fr = 'Cookies aux fruits Dedos 15 g' where id = 'pos-18078' and name_en is null;
update public.products set name_en = 'Ahmed Hassanein nut kunafa 500 g', name_fr = 'Kunafa aux fruits secs Ahmed Hassanein 500 g' where id = 'pos-18091' and name_en is null;
update public.products set name_en = 'Mr Zebda butter paper', name_fr = 'Papier beurre Mr Zebda' where id = 'pos-18093' and name_en is null;
update public.products set name_en = 'Diva Elegance Magic shower gel 1 L', name_fr = 'Gel douche Diva magie d''élégance 1 L' where id = 'pos-18106' and name_en is null;
update public.products set name_en = 'Domty pate, Flaminco flavour', name_fr = 'Pâté Domty, saveur Flaminco' where id = 'pos-18124' and name_en is null;
update public.products set name_en = 'Eva body splash 240 ml, Morning Blossom', name_fr = 'Body splash Eva 240 ml, Morning Blossom' where id = 'pos-18125' and name_en is null;
update public.products set name_en = 'Sodo cleaning loofah, 6 pieces', name_fr = 'Fleur de douche Sodo, 6 pièces' where id = 'pos-18126' and name_en is null;
update public.products set name_en = 'Avova body splash 250 ml, vanilla and coconut', name_fr = 'Body splash Avova 250 ml, vanille et coco' where id = 'pos-18130' and name_en is null;
update public.products set name_en = 'Avova body splash 250 ml, passion fruit', name_fr = 'Body splash Avova 250 ml, fruit de la passion' where id = 'pos-18131' and name_en is null;
update public.products set name_en = 'Avova body splash 250 ml, cherry blossom', name_fr = 'Body splash Avova 250 ml, fleur de cerisier' where id = 'pos-18132' and name_en is null;
update public.products set name_en = 'Flo Aqua spray 75 ml', name_fr = 'Spray Flo Aqua 75 ml' where id = 'pos-18134' and name_en is null;
update public.products set name_en = 'Flo Sport spray 75 ml', name_fr = 'Spray Flo Sport 75 ml' where id = 'pos-18135' and name_en is null;
update public.products set name_en = 'Flo Secret spray 75 ml', name_fr = 'Spray Flo Secret 75 ml' where id = 'pos-18136' and name_en is null;
update public.products set name_en = 'Flo Chic spray 75 ml', name_fr = 'Spray Flo Chic 75 ml' where id = 'pos-18137' and name_en is null;
update public.products set name_en = 'X Black spray 150 ml, 15% off', name_fr = 'Spray X Black 150 ml, -15%' where id = 'pos-18138' and name_en is null;
update public.products set name_en = 'X Ice Chill spray 150 ml, 15% off', name_fr = 'Spray X Ice Chill 150 ml, -15%' where id = 'pos-18139' and name_en is null;
update public.products set name_en = 'X Black premium spray 150 ml, vanilla', name_fr = 'Spray premium X Black 150 ml, vanille' where id = 'pos-18140' and name_en is null;
update public.products set name_en = 'Royal black tea, 25 tea bags', name_fr = 'Thé noir Royal, 25 sachets' where id = 'pos-18141' and name_en is null;
update public.products set name_en = 'X Recharge spray 150 ml, 15% off', name_fr = 'Spray X Recharge 150 ml, -15%' where id = 'pos-18151' and name_en is null;
update public.products set name_en = 'Delights cake, coffee flavour', name_fr = 'Gâteau Delights, saveur café' where id = 'pos-18154' and name_en is null;
update public.products set name_en = 'Jano pizza bases, 3 pieces', name_fr = 'Bases à pizza Jano, 3 pièces' where id = 'pos-18157' and name_en is null;
update public.products set name_en = 'Royal lemon mint, 20 tea bags', name_fr = 'Menthe citron Royal, 20 sachets' where id = 'pos-18160' and name_en is null;
update public.products set name_en = 'Royal pomegranate, 20 tea bags', name_fr = 'Grenade Royal, 20 sachets' where id = 'pos-18162' and name_en is null;
update public.products set name_en = 'Dubila basil seed drink 290 ml, apricot', name_fr = 'Boisson aux graines de basilic Dubila 290 ml, abricot' where id = 'pos-18165' and name_en is null;
update public.products set name_en = '7Up Diet can 355 ml', name_fr = '7Up Diet canette 355 ml' where id = 'pos-18169' and name_en is null;
update public.products set name_en = 'Almarai cheddar slices, 10 pieces', name_fr = 'Tranches de cheddar Almarai, 10 pièces' where id = 'pos-18175' and name_en is null;
update public.products set name_en = 'X spray 150 ml, Ice Chilli', name_fr = 'Spray X 150 ml, Ice Chilli' where id = 'pos-18182' and name_en is null;
update public.products set name_en = 'X spray 150 ml, Gold', name_fr = 'Spray X 150 ml, Gold' where id = 'pos-18183' and name_en is null;
update public.products set name_en = 'X spray 150 ml, Black', name_fr = 'Spray X 150 ml, Black' where id = 'pos-18184' and name_en is null;
update public.products set name_en = 'Nescafé Gardien Colombia Midline jar 95 g', name_fr = 'Nescafé Gardien Colombia Midline bocal 95 g' where id = 'pos-18186' and name_en is null;
update public.products set name_en = 'Dove spray 150 ml, cucumber and tea', name_fr = 'Spray Dove 150 ml, concombre et thé' where id = 'pos-18191' and name_en is null;
update public.products set name_en = 'Dove roll-on Original 50 ml', name_fr = 'Roll-on Dove Original 50 ml' where id = 'pos-18192' and name_en is null;
update public.products set name_en = 'Tang orange 10 g', name_fr = 'Tang orange 10 g' where id = 'pos-18195' and name_en is null;
update public.products set name_en = 'Tang orange 40 g', name_fr = 'Tang orange 40 g' where id = 'pos-18196' and name_en is null;
