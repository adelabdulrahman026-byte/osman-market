-- 20270124_product_names_17.sql
--
-- Product names, batch 17: the next 80 rows of «غير مصنف», in id order
-- (pos-18197 through pos-18357).
--
-- Same rules as batches 1 to 16: the Arabic name is never touched, sizes keep
-- their unit, a price inside the source name stays in the price column and out
-- of the generated name, brand names stay as the brand writes them, and French
-- writes decimals with a comma. Every statement is guarded with
-- "and name_en is null", so a hand correction is never overwritten.
--
-- Safe to re-run.

update public.products set name_en = 'Dove roll-on, cucumber scent, 50 ml', name_fr = 'Roll-on Dove, parfum concombre, 50 ml' where id = 'pos-18197' and name_en is null;
update public.products set name_en = 'Dove roll-on, even skin tone, 50 ml', name_fr = 'Roll-on Dove, teint uniforme, 50 ml' where id = 'pos-18198' and name_en is null;
update public.products set name_en = 'Rexona spray 150 ml, blue lavender', name_fr = 'Spray Rexona 150 ml, lavande bleue' where id = 'pos-18199' and name_en is null;
update public.products set name_en = 'Rexona spray 150 ml, mint and rosewood', name_fr = 'Spray Rexona 150 ml, menthe et bois de rose' where id = 'pos-18200' and name_en is null;
update public.products set name_en = 'Rexona roll-on Extra Cool 50 ml', name_fr = 'Roll-on Rexona Extra Cool 50 ml' where id = 'pos-18201' and name_en is null;
update public.products set name_en = 'Rexona roll-on charcoal purity 50 ml', name_fr = 'Roll-on Rexona pureté au charbon 50 ml' where id = 'pos-18202' and name_en is null;
update public.products set name_en = 'Rexona roll-on men V 50 ml', name_fr = 'Roll-on Rexona homme V 50 ml' where id = 'pos-18203' and name_en is null;
update public.products set name_en = 'Rexona roll-on women, aloe vera, 50 ml', name_fr = 'Roll-on Rexona femme, aloe vera, 50 ml' where id = 'pos-18204' and name_en is null;
update public.products set name_en = 'Rexona spray 150 ml, iced berry and jasmine', name_fr = 'Spray Rexona 150 ml, baies glacées et jasmin' where id = 'pos-18205' and name_en is null;
update public.products set name_en = 'Rexona spray 150 ml, peach and lemongrass', name_fr = 'Spray Rexona 150 ml, pêche et citronnelle' where id = 'pos-18206' and name_en is null;
update public.products set name_en = 'Lux velvet jasmine hand wash 500 ml', name_fr = 'Savon pour les mains Lux jasmin velouté 500 ml' where id = 'pos-18209' and name_en is null;
update public.products set name_en = 'Lux orchid flower hand wash 500 ml', name_fr = 'Savon pour les mains Lux fleur d''orchidée 500 ml' where id = 'pos-18210' and name_en is null;
update public.products set name_en = 'Helw El Sham basbousa 400 g, coconut', name_fr = 'Basbousa Helw El Sham 400 g, coco' where id = 'pos-18212' and name_en is null;
update public.products set name_en = 'Fun Day cake slice 45 g, vanilla', name_fr = 'Tranche de cake Fun Day 45 g, vanille' where id = 'pos-18217' and name_en is null;
update public.products set name_en = 'Fun Day cake 45 g, marble', name_fr = 'Cake Fun Day 45 g, marbré' where id = 'pos-18219' and name_en is null;
update public.products set name_en = 'Fun Day cake, 2 pieces, vanilla with fruit pieces', name_fr = 'Cake Fun Day, 2 pièces, vanille et fruits' where id = 'pos-18222' and name_en is null;
update public.products set name_en = 'Fun Day cake, 2 pieces, red velvet', name_fr = 'Cake Fun Day, 2 pièces, red velvet' where id = 'pos-18223' and name_en is null;
update public.products set name_en = 'Fun Day cake, 2 pieces, mixed berries', name_fr = 'Cake Fun Day, 2 pièces, fruits rouges' where id = 'pos-18224' and name_en is null;
update public.products set name_en = 'Skittles fruit sweets bag 38 g', name_fr = 'Sachet de bonbons Skittles fruits 38 g' where id = 'pos-18225' and name_en is null;
update public.products set name_en = 'Raz gold cupcake, vanilla, single piece', name_fr = 'Cupcake Raz gold, vanille, une pièce' where id = 'pos-18228' and name_en is null;
update public.products set name_en = 'Damla sour jelly 30 g, berry', name_fr = 'Gelée acidulée Damla 30 g, fruits rouges' where id = 'pos-18230' and name_en is null;
update public.products set name_en = 'Damla sour jelly 30 g, strawberry', name_fr = 'Gelée acidulée Damla 30 g, fraise' where id = 'pos-18231' and name_en is null;
update public.products set name_en = 'Damla sour jelly 30 g, tropical fruit', name_fr = 'Gelée acidulée Damla 30 g, fruits tropicaux' where id = 'pos-18232' and name_en is null;
update public.products set name_en = 'Damla sour jelly 30 g, apple', name_fr = 'Gelée acidulée Damla 30 g, pomme' where id = 'pos-18233' and name_en is null;
update public.products set name_en = 'High Pro Greek mix berries 200 g', name_fr = 'High Pro Greek mix fruits rouges 200 g' where id = 'pos-18237' and name_en is null;
update public.products set name_en = 'High Pro Greek natural 200 g', name_fr = 'High Pro Greek nature 200 g' where id = 'pos-18238' and name_en is null;
update public.products set name_en = 'L''Oréal Elseve marula and camellia oils 400 ml', name_fr = 'Huiles de marula et camélia L''Oréal Elseve 400 ml' where id = 'pos-18241' and name_en is null;
update public.products set name_en = 'Fury energy drink 250 g', name_fr = 'Boisson énergisante Fury 250 g' where id = 'pos-18243' and name_en is null;
update public.products set name_en = 'Dedos original fruit cookies 16 g', name_fr = 'Cookies aux fruits Dedos original 16 g' where id = 'pos-18246' and name_en is null;
update public.products set name_en = 'Dedos fruit cookies 16 g', name_fr = 'Cookies aux fruits Dedos 16 g' where id = 'pos-18247' and name_en is null;
update public.products set name_en = 'Fun Day Bon Bon bag, 20 pieces, natural fruit flavour', name_fr = 'Sachet Bon Bon Fun Day, 20 pièces, saveur fruits naturels' where id = 'pos-18249' and name_en is null;
update public.products set name_en = 'Fun Day Bon Bon bag, 20 pieces, mint flavour', name_fr = 'Sachet Bon Bon Fun Day, 20 pièces, saveur menthe' where id = 'pos-18250' and name_en is null;
update public.products set name_en = 'Atam Oreo donut cake', name_fr = 'Gâteau donut Oreo Atam' where id = 'pos-18263' and name_en is null;
update public.products set name_en = 'Atam Oreo donut cake', name_fr = 'Gâteau donut Oreo Atam' where id = 'pos-18264' and name_en is null;
update public.products set name_en = 'Balance sweet lemon 15 g', name_fr = 'Citron sucré Balance 15 g' where id = 'pos-18266' and name_en is null;
update public.products set name_en = 'Benson marshmallow 60 g, strawberry', name_fr = 'Guimauve Benson 60 g, fraise' where id = 'pos-18272' and name_en is null;
update public.products set name_en = 'Benson marshmallow 60 g, mango', name_fr = 'Guimauve Benson 60 g, mangue' where id = 'pos-18273' and name_en is null;
update public.products set name_en = 'Benson marshmallow 60 g, vanilla', name_fr = 'Guimauve Benson 60 g, vanille' where id = 'pos-18274' and name_en is null;
update public.products set name_en = 'Hatlow sour tubes, strawberry', name_fr = 'Tubes acidulés Hatlow, fraise' where id = 'pos-18275' and name_en is null;
update public.products set name_en = 'Stretch Fresh 20 m', name_fr = 'Stretch Fresh 20 m' where id = 'pos-18276' and name_en is null;
update public.products set name_en = 'Hatlow sour tubes 30 g, green apple', name_fr = 'Tubes acidulés Hatlow 30 g, pomme verte' where id = 'pos-18277' and name_en is null;
update public.products set name_en = 'Hatlow sour tubes 13 g, tutti frutti', name_fr = 'Tubes acidulés Hatlow 13 g, tutti frutti' where id = 'pos-18278' and name_en is null;
update public.products set name_en = 'Halls candy 22 g, 8 pieces, menthol', name_fr = 'Bonbon Halls 22 g, 8 pièces, menthol' where id = 'pos-18282' and name_en is null;
update public.products set name_en = 'Halls candy 22 g, 8 pieces, cherry', name_fr = 'Bonbon Halls 22 g, 8 pièces, cerise' where id = 'pos-18283' and name_en is null;
update public.products set name_en = 'Damla sour jelly 30 g, fruit flavour', name_fr = 'Gelée acidulée Damla 30 g, saveur fruits' where id = 'pos-18289' and name_en is null;
update public.products set name_en = 'El Karma peach falafel', name_fr = 'Pêche falafel El Karma' where id = 'pos-18292' and name_en is null;
update public.products set name_en = 'Golden natural mozzarella 400 g', name_fr = 'Mozzarella naturelle Golden 400 g' where id = 'pos-18293' and name_en is null;
update public.products set name_en = 'Deto Sauvage spray 200 ml', name_fr = 'Spray Deto Sauvage 200 ml' where id = 'pos-18308' and name_en is null;
update public.products set name_en = 'Deto Hugo spray 200 ml', name_fr = 'Spray Deto Hugo 200 ml' where id = 'pos-18309' and name_en is null;
update public.products set name_en = 'Deto 1 Billion spray 200 ml', name_fr = 'Spray Deto 1 Billion 200 ml' where id = 'pos-18310' and name_en is null;
update public.products set name_en = 'Deto Victory spray 200 ml', name_fr = 'Spray Deto Victory 200 ml' where id = 'pos-18311' and name_en is null;
update public.products set name_en = 'Deto Dakar spray 200 ml', name_fr = 'Spray Deto Dakar 200 ml' where id = 'pos-18312' and name_en is null;
update public.products set name_en = 'Deto Escalda spray 200 ml', name_fr = 'Spray Deto Escalda 200 ml' where id = 'pos-18313' and name_en is null;
update public.products set name_en = 'Deto Flower Baby spray 200 ml', name_fr = 'Spray Deto Flower Baby 200 ml' where id = 'pos-18314' and name_en is null;
update public.products set name_en = 'Deto Coco spray 200 ml', name_fr = 'Spray Deto Coco 200 ml' where id = 'pos-18315' and name_en is null;
update public.products set name_en = 'Call Ocean spray', name_fr = 'Spray Call Ocean' where id = 'pos-18316' and name_en is null;
update public.products set name_en = 'Call Max spray 150 ml', name_fr = 'Spray Call Max 150 ml' where id = 'pos-18317' and name_en is null;
update public.products set name_en = 'Call Power spray 150 ml', name_fr = 'Spray Call Power 150 ml' where id = 'pos-18318' and name_en is null;
update public.products set name_en = 'Call Gold spray 150 ml', name_fr = 'Spray Call Gold 150 ml' where id = 'pos-18319' and name_en is null;
update public.products set name_en = 'Call Dynamic spray 150 ml', name_fr = 'Spray Call Dynamic 150 ml' where id = 'pos-18320' and name_en is null;
update public.products set name_en = 'Call Dynamic roll-on 50 ml', name_fr = 'Roll-on Call Dynamic 50 ml' where id = 'pos-18326' and name_en is null;
update public.products set name_en = 'Call Ocean roll-on 50 ml', name_fr = 'Roll-on Call Ocean 50 ml' where id = 'pos-18327' and name_en is null;
update public.products set name_en = 'Call Passion roll-on 50 ml', name_fr = 'Roll-on Call Passion 50 ml' where id = 'pos-18328' and name_en is null;
update public.products set name_en = 'Call Secret roll-on 50 ml', name_fr = 'Roll-on Call Secret 50 ml' where id = 'pos-18329' and name_en is null;
update public.products set name_en = 'Call Bali roll-on 50 ml', name_fr = 'Roll-on Call Bali 50 ml' where id = 'pos-18330' and name_en is null;
update public.products set name_en = 'Heinz Sriracha sauce 165 g', name_fr = 'Sauce Sriracha Heinz 165 g' where id = 'pos-18332' and name_en is null;
update public.products set name_en = 'Heinz Sumatra sauce 165 g', name_fr = 'Sauce Sumatra Heinz 165 g' where id = 'pos-18333' and name_en is null;
update public.products set name_en = 'Cherry Gold bath loofah, 100% natural', name_fr = 'Fleur de douche Cherry Gold, 100% naturelle' where id = 'pos-18334' and name_en is null;
update public.products set name_en = 'Prestige Fine pull pack, 500 sheets', name_fr = 'Prestige Fine, paquet à tirer, 500 feuilles' where id = 'pos-18335' and name_en is null;
update public.products set name_en = 'Abu Auf Protein Puffs 60 g, tomato and basil', name_fr = 'Protein Puffs Abu Auf 60 g, tomate et basilic' where id = 'pos-18337' and name_en is null;
update public.products set name_en = 'Abu Auf popcorn 80 g, fruit flavour', name_fr = 'Popcorn Abu Auf 80 g, saveur fruits' where id = 'pos-18339' and name_en is null;
update public.products set name_en = 'Domty feta croissant, Flaminco', name_fr = 'Croissant feta Domty, Flaminco' where id = 'pos-18341' and name_en is null;
update public.products set name_en = 'Domty feta croissant, Istambouli', name_fr = 'Croissant feta Domty, Istambouli' where id = 'pos-18342' and name_en is null;
update public.products set name_en = 'Domty feta croissant, smoked romi', name_fr = 'Croissant feta Domty, romi fumé' where id = 'pos-18343' and name_en is null;
update public.products set name_en = 'Domty feta croissant, jalapeño', name_fr = 'Croissant feta Domty, jalapeño' where id = 'pos-18344' and name_en is null;
update public.products set name_en = 'Domty feta croissant, pastirma', name_fr = 'Croissant feta Domty, pastirma' where id = 'pos-18345' and name_en is null;
update public.products set name_en = 'Sabdz grilled ribs 95 g', name_fr = 'Côtes grillées Sabdz 95 g' where id = 'pos-18352' and name_en is null;
update public.products set name_en = 'Sabdz cheese twist 95 g', name_fr = 'Cheese twist Sabdz 95 g' where id = 'pos-18354' and name_en is null;
update public.products set name_en = 'Shish skewers, bag', name_fr = 'Piques à brochettes, sachet' where id = 'pos-18356' and name_en is null;
update public.products set name_en = 'Helwany Lamma luncheon, by weight', name_fr = 'Luncheon Lamma Helwany, au poids' where id = 'pos-18357' and name_en is null;
