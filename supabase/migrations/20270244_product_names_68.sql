-- 20270244_product_names_68.sql
--
-- Product names, batch 68: rows 481 to 560 of «غير مصنف», in id order.
-- The department is read as coalesce(category_override, category_id).
--
-- Same rules as batches 1 to 67. The عطارة rows are the loose attar sold by
-- kilo. The packaging rows are cups, plates and hinged containers, named by
-- the size the till uses.
-- Every statement is guarded with "and name_en is null".
--
-- Safe to re-run.

update public.products set name_en = 'Natural oils blend', name_fr = 'Mélange d''huiles naturelles' where id = 'pos-4682' and name_en is null;
update public.products set name_en = 'Chinese cubeb, whole', name_fr = 'Cubèbe chinois en grains' where id = 'pos-4683' and name_en is null;
update public.products set name_en = 'Linden leaves', name_fr = 'Feuilles de tilleul' where id = 'pos-4684' and name_en is null;
update public.products set name_en = 'Coriander', name_fr = 'Coriandre' where id = 'pos-4694' and name_en is null;
update public.products set name_en = 'Ground ginger', name_fr = 'Gingembre moulu' where id = 'pos-4702' and name_en is null;
update public.products set name_en = 'Ground cinnamon', name_fr = 'Cannelle moulue' where id = 'pos-4703' and name_en is null;
update public.products set name_en = 'Cinnamon sticks', name_fr = 'Bâtons de cannelle' where id = 'pos-4704' and name_en is null;
update public.products set name_en = 'Crispy', name_fr = 'Crispy' where id = 'pos-4707' and name_en is null;
update public.products set name_en = 'Indian curry', name_fr = 'Curry indien' where id = 'pos-4708' and name_en is null;
update public.products set name_en = 'Saffron powder', name_fr = 'Safran en poudre' where id = 'pos-4714' and name_en is null;
update public.products set name_en = 'Gelatin', name_fr = 'Gélatine' where id = 'pos-4715' and name_en is null;
update public.products set name_en = 'Flax seed', name_fr = 'Graines de lin' where id = 'pos-4719' and name_en is null;
update public.products set name_en = 'Chia seed', name_fr = 'Graines de chia' where id = 'pos-4720' and name_en is null;
update public.products set name_en = 'Aloe', name_fr = 'Aloès' where id = 'pos-4722' and name_en is null;
update public.products set name_en = 'Carbonate', name_fr = 'Carbonate' where id = 'pos-4724' and name_en is null;
update public.products set name_en = 'Osman Vegeta (hot or mild)', name_fr = 'Vegeta Osman (fort ou doux)' where id = 'pos-4726' and name_en is null;
update public.products set name_en = 'Mixed flavour enhancers', name_fr = 'Exhausteurs de goût mélangés' where id = 'pos-4727' and name_en is null;
update public.products set name_en = 'Dam ghazal', name_fr = 'Dam ghazal' where id = 'pos-4729' and name_en is null;
update public.products set name_en = 'Cloves', name_fr = 'Clous de girofle' where id = 'pos-4730' and name_en is null;
update public.products set name_en = 'El Tayeb nutmeg, whole', name_fr = 'Muscade El Tayeb en morceaux' where id = 'pos-4731' and name_en is null;
update public.products set name_en = 'El Tayeb nutmeg, ground', name_fr = 'Muscade El Tayeb moulue' where id = 'pos-4732' and name_en is null;
update public.products set name_en = 'Popcorn corn', name_fr = 'Maïs à pop-corn' where id = 'pos-4739' and name_en is null;
update public.products set name_en = 'Belila wheat', name_fr = 'Blé pour bélila' where id = 'pos-4740' and name_en is null;
update public.products set name_en = 'Upper Egyptian molokhia', name_fr = 'Mloukhia saïdie' where id = 'pos-4753' and name_en is null;
update public.products set name_en = 'Red mustard', name_fr = 'Moutarde rouge' where id = 'pos-4756' and name_en is null;
update public.products set name_en = 'Salamaki', name_fr = 'Salamaki' where id = 'pos-4759' and name_en is null;
update public.products set name_en = 'Borax dankar', name_fr = 'Borax dankar' where id = 'pos-4760' and name_en is null;
update public.products set name_en = 'Turkish hadar', name_fr = 'Hadar turc' where id = 'pos-4783' and name_en is null;
update public.products set name_en = 'Mini Oreo stick', name_fr = 'Mini Oreo stick' where id = 'pos-4789' and name_en is null;
update public.products set name_en = 'Bay leaves', name_fr = 'Feuilles de laurier' where id = 'pos-4804' and name_en is null;
update public.products set name_en = 'Sweet lupin', name_fr = 'Lupin doux' where id = 'pos-4806' and name_en is null;
update public.products set name_en = 'Imported paprika', name_fr = 'Paprika importé' where id = 'pos-4812' and name_en is null;
update public.products set name_en = 'Mastic', name_fr = 'Mastic' where id = 'pos-4813' and name_en is null;
update public.products set name_en = 'Dove hand wash 500 ml coconut', name_fr = 'Savon mains Dove 500 ml coco' where id = 'pos-4915' and name_en is null;
update public.products set name_en = 'El Karma pear', name_fr = 'Poire El Karma' where id = 'pos-4962' and name_en is null;
update public.products set name_en = 'El Karma Owais mango', name_fr = 'Mangue Owais El Karma' where id = 'pos-5135' and name_en is null;
update public.products set name_en = 'Nivea anti-perspirant roll-on 50 ml', name_fr = 'Roll-on anti-transpirant Nivea 50 ml' where id = 'pos-5495' and name_en is null;
update public.products set name_en = 'Ground coconut', name_fr = 'Noix de coco moulue' where id = 'pos-5584' and name_en is null;
update public.products set name_en = 'Coarse coconut', name_fr = 'Noix de coco concassée' where id = 'pos-5585' and name_en is null;
update public.products set name_en = 'Brown vermicelli', name_fr = 'Vermicelles bruns' where id = 'pos-5638' and name_en is null;
update public.products set name_en = 'Coloured vermicelli', name_fr = 'Vermicelles colorés' where id = 'pos-5724' and name_en is null;
update public.products set name_en = 'El Karma yellow seedless grapes', name_fr = 'Raisin jaune sans pépins El Karma' where id = 'pos-5942' and name_en is null;
update public.products set name_en = 'Foam plate, 1 kg', name_fr = 'Assiettes en mousse, 1 kg' where id = 'pos-6010' and name_en is null;
update public.products set name_en = '12 oz hinged container', name_fr = 'Boîte à charnière 12 oz' where id = 'pos-6015' and name_en is null;
update public.products set name_en = 'Milk Minis, 8 pieces', name_fr = 'Milk Minis, 8 pièces' where id = 'pos-6059' and name_en is null;
update public.products set name_en = 'Pure flat plate 125 g', name_fr = 'Assiette plate Pure 125 g' where id = 'pos-6151' and name_en is null;
update public.products set name_en = 'Abu Auf mini maamoul plain', name_fr = 'Mini maamoul nature Abu Auf' where id = 'pos-6160' and name_en is null;
update public.products set name_en = 'Dream jelly strawberry 70 g', name_fr = 'Gelée Dream fraise 70 g' where id = 'pos-632' and name_en is null;
update public.products set name_en = 'Dream jelly apricot 70 g', name_fr = 'Gelée Dream abricot 70 g' where id = 'pos-633' and name_en is null;
update public.products set name_en = 'Dream jelly mango 70 g', name_fr = 'Gelée Dream mangue 70 g' where id = 'pos-634' and name_en is null;
update public.products set name_en = 'Dream jelly pineapple 70 g', name_fr = 'Gelée Dream ananas 70 g' where id = 'pos-635' and name_en is null;
update public.products set name_en = 'El Karma ginger', name_fr = 'Gingembre El Karma' where id = 'pos-6357' and name_en is null;
update public.products set name_en = 'Half kilo hinged container', name_fr = 'Boîte à charnière demi-kilo' where id = 'pos-6358' and name_en is null;
update public.products set name_en = 'Dream jelly cherry 70 g', name_fr = 'Gelée Dream cerise 70 g' where id = 'pos-636' and name_en is null;
update public.products set name_en = 'Dream jelly berry 70 g', name_fr = 'Gelée Dream fruits rouges 70 g' where id = 'pos-637' and name_en is null;
update public.products set name_en = 'Dream jelly apple 70 g', name_fr = 'Gelée Dream pomme 70 g' where id = 'pos-638' and name_en is null;
update public.products set name_en = '1 kg hinged container', name_fr = 'Boîte à charnière 1 kg' where id = 'pos-6388' and name_en is null;
update public.products set name_en = 'Dream family jelly strawberry 210 g', name_fr = 'Gelée familiale Dream fraise 210 g' where id = 'pos-639' and name_en is null;
update public.products set name_en = 'Dream jelly watermelon 70 g', name_fr = 'Gelée Dream pastèque 70 g' where id = 'pos-640' and name_en is null;
update public.products set name_en = 'Osman seasoned fenugreek', name_fr = 'Fenugrec épicé Osman' where id = 'pos-6424' and name_en is null;
update public.products set name_en = 'Osman premium sahlab', name_fr = 'Sahlab premium Osman' where id = 'pos-6427' and name_en is null;
update public.products set name_en = 'El Karma broccoli', name_fr = 'Brocoli El Karma' where id = 'pos-6451' and name_en is null;
update public.products set name_en = 'Dream cake mix vanilla 400 g', name_fr = 'Préparation gâteau Dream vanille 400 g' where id = 'pos-647' and name_en is null;
update public.products set name_en = 'Dream cake mix orange 400 g', name_fr = 'Préparation gâteau Dream orange 400 g' where id = 'pos-648' and name_en is null;
update public.products set name_en = 'Dream cake mix strawberry 400 g', name_fr = 'Préparation gâteau Dream fraise 400 g' where id = 'pos-649' and name_en is null;
update public.products set name_en = 'Dream sponge cake vanilla 400 g', name_fr = 'Gâteau éponge Dream vanille 400 g' where id = 'pos-651' and name_en is null;
update public.products set name_en = 'El Karma strawberry', name_fr = 'Fraises El Karma' where id = 'pos-6518' and name_en is null;
update public.products set name_en = 'Dream brownies cake 400 g', name_fr = 'Gâteau brownies Dream 400 g' where id = 'pos-652' and name_en is null;
update public.products set name_en = 'Dream muffin cake vanilla 390 g', name_fr = 'Gâteau muffin Dream vanille 390 g' where id = 'pos-654' and name_en is null;
update public.products set name_en = 'Dream chef cake 23 g', name_fr = 'Cake chef Dream 23 g' where id = 'pos-657' and name_en is null;
update public.products set name_en = '7 oz clear printed cups', name_fr = 'Gobelets 7 oz transparents imprimés' where id = 'pos-6585' and name_en is null;
update public.products set name_en = 'Dream jelly mint 85 g', name_fr = 'Gelée Dream menthe 85 g' where id = 'pos-660' and name_en is null;
update public.products set name_en = 'Dream jelly strawberry and pomegranate 85 g', name_fr = 'Gelée Dream fraise et grenade 85 g' where id = 'pos-661' and name_en is null;
update public.products set name_en = 'Dream fudge 485 g', name_fr = 'Fudge Dream 485 g' where id = 'pos-671' and name_en is null;
update public.products set name_en = 'Dream Om Ali 200 g', name_fr = 'Om Ali Dream 200 g' where id = 'pos-674' and name_en is null;
update public.products set name_en = 'Dream custard 300 g pack', name_fr = 'Crème pâtissière Dream paquet 300 g' where id = 'pos-675' and name_en is null;
update public.products set name_en = 'Dream cornflour 60 g', name_fr = 'Fécule de maïs Dream 60 g' where id = 'pos-676' and name_en is null;
update public.products set name_en = 'Gika lollipop with gum', name_fr = 'Sucette Gika avec chewing-gum' where id = 'pos-6850' and name_en is null;
update public.products set name_en = 'Tefal White Shark Primo loofah, 2 pieces', name_fr = 'Fleur de bain Tefal White Shark Primo, 2 pièces' where id = 'pos-6958' and name_en is null;
update public.products set name_en = 'Tefal White Shark jumbo loofah, 1 piece', name_fr = 'Fleur de bain Tefal White Shark jumbo, 1 pièce' where id = 'pos-6959' and name_en is null;
