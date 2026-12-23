-- 20270241_product_names_65.sql
--
-- Product names, batch 65: rows 241 to 320 of «غير مصنف», in id order.
-- The department is read as coalesce(category_override, category_id).
--
-- Same rules as batches 1 to 64. The Dubela drinks are the Finoot line, so the
-- flavour is the name and iced tea reads iced tea. A plastic bottle is a 1 L
-- bottle of the soft drink, and the price in the till name stays out.
-- Every statement is guarded with "and name_en is null".
--
-- Safe to re-run.

update public.products set name_en = 'Gorilla mango energy drink 500 ml', name_fr = 'Boisson énergisante mangue Gorilla 500 ml' where id = 'pos-19819' and name_en is null;
update public.products set name_en = 'Gorilla classic energy drink 500 ml', name_fr = 'Boisson énergisante Gorilla classique 500 ml' where id = 'pos-19820' and name_en is null;
update public.products set name_en = 'Bonjourno Coffee Mix Power, 50 g pack', name_fr = 'Coffee Mix Power Bonjourno, paquet 50 g' where id = 'pos-19821' and name_en is null;
update public.products set name_en = 'Monster Ultra Paradise energy drink 500 ml', name_fr = 'Boisson énergisante Monster Ultra Paradise 500 ml' where id = 'pos-19822' and name_en is null;
update public.products set name_en = 'Monster Pipeline Punch energy drink 500 ml', name_fr = 'Boisson énergisante Monster Pipeline Punch 500 ml' where id = 'pos-19823' and name_en is null;
update public.products set name_en = 'Mood Vienna hand wash 500 g', name_fr = 'Savon mains Mood Vienne 500 g' where id = 'pos-19829' and name_en is null;
update public.products set name_en = 'Nivea Deep Extreme spray 150 ml', name_fr = 'Spray Nivea Deep Extreme 150 ml' where id = 'pos-19830' and name_en is null;
update public.products set name_en = 'Shahd paneer 800 g', name_fr = 'Paneer Shahd 800 g' where id = 'pos-19849' and name_en is null;
update public.products set name_en = 'Shahd strips mild 750 g', name_fr = 'Aiguillettes Shahd douces 750 g' where id = 'pos-19850' and name_en is null;
update public.products set name_en = 'Shahd pulled chicken mild 750 g', name_fr = 'Poulet effiloché Shahd doux 750 g' where id = 'pos-19851' and name_en is null;
update public.products set name_en = 'Shahd pulled chicken spicy 750 g', name_fr = 'Poulet effiloché Shahd épicé 750 g' where id = 'pos-19852' and name_en is null;
update public.products set name_en = 'Qishr Bayad fillet 400 g', name_fr = 'Filet de qishr bayad 400 g' where id = 'pos-19859' and name_en is null;
update public.products set name_en = 'Blue Corner calamari rings 500 g approx.', name_fr = 'Anneaux de calamar Blue Corner 500 g env.' where id = 'pos-19860' and name_en is null;
update public.products set name_en = 'Oxi hand-wash powder', name_fr = 'Lessive à la main Oxi' where id = 'pos-19862' and name_en is null;
update public.products set name_en = 'Friday bûche vanilla and berry', name_fr = 'Bûche Friday vanille et fruits rouges' where id = 'pos-19864' and name_en is null;
update public.products set name_en = 'Pepsi plastic 1 L', name_fr = 'Pepsi plastique 1 L' where id = 'pos-19867' and name_en is null;
update public.products set name_en = 'Mirinda orange plastic 1 L', name_fr = 'Mirinda orange plastique 1 L' where id = 'pos-19868' and name_en is null;
update public.products set name_en = '7Up plastic 1 L', name_fr = '7Up plastique 1 L' where id = 'pos-19869' and name_en is null;
update public.products set name_en = 'Mirinda green apple plastic 1.5 L', name_fr = 'Mirinda pomme verte plastique 1,5 L' where id = 'pos-19870' and name_en is null;
update public.products set name_en = 'Dina Farms Egyptian Gouda slices 200 g', name_fr = 'Tranches de gouda égyptien Dina Farms 200 g' where id = 'pos-19872' and name_en is null;
update public.products set name_en = 'Branch Premium caramel croissant patty', name_fr = 'Feuilleté croissant caramel Branch Premium' where id = 'pos-19873' and name_en is null;
update public.products set name_en = 'Finoot Dubela mint and ginger 320 ml', name_fr = 'Finoot Dubela menthe et gingembre 320 ml' where id = 'pos-19876' and name_en is null;
update public.products set name_en = 'Finoot Dubela coconut with mango 330 ml', name_fr = 'Finoot Dubela coco mangue 330 ml' where id = 'pos-19877' and name_en is null;
update public.products set name_en = 'Finoot Dubela cocktail 330 ml', name_fr = 'Finoot Dubela cocktail 330 ml' where id = 'pos-19878' and name_en is null;
update public.products set name_en = 'Finoot Dubela red grape 330 ml', name_fr = 'Finoot Dubela raisin rouge 330 ml' where id = 'pos-19879' and name_en is null;
update public.products set name_en = 'Finoot Dubela ginger and lemon 330 ml', name_fr = 'Finoot Dubela gingembre et citron 330 ml' where id = 'pos-19880' and name_en is null;
update public.products set name_en = 'Finoot Dubela pomegranate 330 ml', name_fr = 'Finoot Dubela grenade 330 ml' where id = 'pos-19881' and name_en is null;
update public.products set name_en = 'Finoot Dubela peach 330 ml', name_fr = 'Finoot Dubela pêche 330 ml' where id = 'pos-19882' and name_en is null;
update public.products set name_en = 'Finoot Dubela guava 330 ml', name_fr = 'Finoot Dubela goyave 330 ml' where id = 'pos-19883' and name_en is null;
update public.products set name_en = 'Finoot Dubela mango 330 ml', name_fr = 'Finoot Dubela mangue 330 ml' where id = 'pos-19884' and name_en is null;
update public.products set name_en = 'Finoot Dubela avocado 330 ml', name_fr = 'Finoot Dubela avocat 330 ml' where id = 'pos-19885' and name_en is null;
update public.products set name_en = 'Finoot Dubela passion fruit 330 ml', name_fr = 'Finoot Dubela fruit de la passion 330 ml' where id = 'pos-19886' and name_en is null;
update public.products set name_en = 'Finoot Dubela apple 330 ml', name_fr = 'Finoot Dubela pomme 330 ml' where id = 'pos-19887' and name_en is null;
update public.products set name_en = 'Finoot Dubela iced mango tea 320 ml', name_fr = 'Finoot Dubela thé glacé mangue 320 ml' where id = 'pos-19888' and name_en is null;
update public.products set name_en = 'Finoot Dubela iced lychee tea 320 ml', name_fr = 'Finoot Dubela thé glacé litchi 320 ml' where id = 'pos-19889' and name_en is null;
update public.products set name_en = 'Finoot Dubela iced strawberry tea 320 ml', name_fr = 'Finoot Dubela thé glacé fraise 320 ml' where id = 'pos-19890' and name_en is null;
update public.products set name_en = 'Finoot Dubela iced peach tea 320 ml', name_fr = 'Finoot Dubela thé glacé pêche 320 ml' where id = 'pos-19891' and name_en is null;
update public.products set name_en = 'Finoot Dubela iced pineapple tea 320 ml', name_fr = 'Finoot Dubela thé glacé ananas 320 ml' where id = 'pos-19892' and name_en is null;
update public.products set name_en = 'Finoot Dubela iced guava tea 320 ml', name_fr = 'Finoot Dubela thé glacé goyave 320 ml' where id = 'pos-19893' and name_en is null;
update public.products set name_en = 'Dubela Lotus spread 800 g', name_fr = 'Pâte Lotus Dubela 800 g' where id = 'pos-19898' and name_en is null;
update public.products set name_en = 'El Karma local orange', name_fr = 'Orange locale El Karma' where id = 'pos-19901' and name_en is null;
update public.products set name_en = 'Oxi washing powder for regular and top-load machines 3 kg + 350 g', name_fr = 'Lessive Oxi machines classiques et top 3 kg + 350 g' where id = 'pos-19905' and name_en is null;
update public.products set name_en = 'Mood Latino red moukhammariya 200 g', name_fr = 'Moukhammariya Mood Latino rouge 200 g' where id = 'pos-19930' and name_en is null;
update public.products set name_en = 'V7 orange can 300 ml', name_fr = 'V7 orange canette 300 ml' where id = 'pos-19933' and name_en is null;
update public.products set name_en = 'Hayah Kamanna 300 ml', name_fr = 'Hayah Kamanna 300 ml' where id = 'pos-19934' and name_en is null;
update public.products set name_en = 'Haday sweet chilli sauce 730 g', name_fr = 'Sauce sweet chilli Haday 730 g' where id = 'pos-19937' and name_en is null;
update public.products set name_en = 'Ema mastic sachet', name_fr = 'Mastic Ema sachet' where id = 'pos-19941' and name_en is null;
update public.products set name_en = 'Rich Bake large shami bread', name_fr = 'Grand pain chami Rich Bake' where id = 'pos-19963' and name_en is null;
update public.products set name_en = 'Fosfor calamari 1 kg', name_fr = 'Calamar Fosfor 1 kg' where id = 'pos-19964' and name_en is null;
update public.products set name_en = 'Red Bull pomelo energy drink 250 ml', name_fr = 'Boisson énergisante Red Bull pomelo 250 ml' where id = 'pos-19983' and name_en is null;
update public.products set name_en = 'Oxi hand-wash powder lavender 200 g', name_fr = 'Lessive à la main Oxi lavande 200 g' where id = 'pos-19986' and name_en is null;
update public.products set name_en = 'Oxi hand-wash powder 2 kg + 300 g', name_fr = 'Lessive à la main Oxi 2 kg + 300 g' where id = 'pos-19991' and name_en is null;
update public.products set name_en = 'Oxi hand-wash powder 1.5 kg + 200 g', name_fr = 'Lessive à la main Oxi 1,5 kg + 200 g' where id = 'pos-19992' and name_en is null;
update public.products set name_en = 'Forni soft thin pastry 450 g', name_fr = 'Rakakat souples Forni 450 g' where id = 'pos-19997' and name_en is null;
update public.products set name_en = 'Forni samosas 350 g', name_fr = 'Samoussas Forni 350 g' where id = 'pos-19998' and name_en is null;
update public.products set name_en = 'Doritos chicken ranch', name_fr = 'Doritos chicken ranch' where id = 'pos-20002' and name_en is null;
update public.products set name_en = 'Oxi hand-wash powder 1 kg + 115 g', name_fr = 'Lessive à la main Oxi 1 kg + 115 g' where id = 'pos-20005' and name_en is null;
update public.products set name_en = 'Twist mango fizzy drink 250 ml', name_fr = 'Boisson gazeuse mangue Twist 250 ml' where id = 'pos-20006' and name_en is null;
update public.products set name_en = 'Twist berry mix fizzy drink 250 ml', name_fr = 'Boisson gazeuse fruits rouges Twist 250 ml' where id = 'pos-20007' and name_en is null;
update public.products set name_en = 'Twist watermelon fizzy drink 250 ml', name_fr = 'Boisson gazeuse pastèque Twist 250 ml' where id = 'pos-20008' and name_en is null;
update public.products set name_en = 'Wiley''s blue passion fizzy drink 375 ml', name_fr = 'Boisson gazeuse blue passion Wiley''s 375 ml' where id = 'pos-20009' and name_en is null;
update public.products set name_en = 'Wow baby nappies size 5', name_fr = 'Couches bébé Wow taille 5' where id = 'pos-20013' and name_en is null;
update public.products set name_en = 'Chickles popping candy', name_fr = 'Bonbon pétillant Chickles' where id = 'pos-20015' and name_en is null;
update public.products set name_en = 'Light-up basketball toy', name_fr = 'Jouet basket lumineux' where id = 'pos-20032' and name_en is null;
update public.products set name_en = 'Rainbow marshmallow lollipop 10 g', name_fr = 'Sucette guimauve arc-en-ciel 10 g' where id = 'pos-20033' and name_en is null;
update public.products set name_en = 'Miss You jelly jar 80 g', name_fr = 'Gelée Miss You en pot 80 g' where id = 'pos-20034' and name_en is null;
update public.products set name_en = 'Abu Auf sahlab 200 g', name_fr = 'Sahlab Abu Auf 200 g' where id = 'pos-20036' and name_en is null;
update public.products set name_en = 'Chupa jelly tubes 24 g', name_fr = 'Tubes de gelée Chupa 24 g' where id = 'pos-20038' and name_en is null;
update public.products set name_en = 'Chupa jelly 10 g', name_fr = 'Gelée Chupa 10 g' where id = 'pos-20040' and name_en is null;
update public.products set name_en = 'Chupa candy floss strawberry 11 g', name_fr = 'Barbe à papa Chupa fraise 11 g' where id = 'pos-20041' and name_en is null;
update public.products set name_en = 'Chupa candy floss fruit 11 g', name_fr = 'Barbe à papa Chupa fruits 11 g' where id = 'pos-20042' and name_en is null;
update public.products set name_en = 'Chupa candy floss watermelon 11 g', name_fr = 'Barbe à papa Chupa pastèque 11 g' where id = 'pos-20043' and name_en is null;
update public.products set name_en = 'Break Rizo Tiffany 17 g', name_fr = 'Break Rizo Tiffany 17 g' where id = 'pos-20044' and name_en is null;
update public.products set name_en = 'Break Rizo Tiffany peanut 17 g', name_fr = 'Break Rizo Tiffany cacahuète 17 g' where id = 'pos-20045' and name_en is null;
update public.products set name_en = 'Break Tiffany 26 g', name_fr = 'Break Tiffany 26 g' where id = 'pos-20046' and name_en is null;
update public.products set name_en = 'Break Tiffany biscuit 13 g', name_fr = 'Break Tiffany biscuit 13 g' where id = 'pos-20048' and name_en is null;
update public.products set name_en = 'Zero protein bar Lotus 70 g', name_fr = 'Barre protéinée Zero Lotus 70 g' where id = 'pos-20053' and name_en is null;
update public.products set name_en = 'Zero protein bar coconut and pineapple 70 g', name_fr = 'Barre protéinée Zero coco et ananas 70 g' where id = 'pos-20054' and name_en is null;
update public.products set name_en = 'Zero protein bar doughnuts 70 g', name_fr = 'Barre protéinée Zero donuts 70 g' where id = 'pos-20055' and name_en is null;
update public.products set name_en = 'Zero protein bar red berry 70 g', name_fr = 'Barre protéinée Zero fruits rouges 70 g' where id = 'pos-20056' and name_en is null;
