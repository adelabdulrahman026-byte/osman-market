-- 20270202_product_names_26.sql
--
-- Product names, batch 26: the next 80 unnamed rows of «عناية الجسم»,
-- in id order, pos-15453 through pos-18390.
--
-- Same rules as batches 1 to 25: the Arabic name is never touched, sizes keep
-- their unit, a price inside the source name stays in the price column while a
-- discount stays in the name, brand names stay as the brand writes them, and
-- French writes decimals with a comma. Every statement is guarded with
-- "and name_en is null", so a hand correction is never overwritten.
--
-- The last statement is a correction, not a new name: pos-15410 «كريم شعر
-- بارشوت» is the same brand as pos-15877 «كريم شعر باراشوت», Parachute, and
-- batch 25 spelled it Parchute. This line fixes it whether or not batch 25 has
-- run, and it also fires if the row is still unnamed.

update public.products set name_en = 'Juhayna premium pudding 150 g, caramel', name_fr = 'Flan Juhayna premium 150 g, caramel' where id = 'pos-15453' and name_en is null;
update public.products set name_en = 'Juhayna premium pudding 150 g, latte chocolate', name_fr = 'Flan Juhayna premium 150 g, chocolat latte' where id = 'pos-15454' and name_en is null;
update public.products set name_en = 'Mood gift set: hand cream + body splash + body lotion', name_fr = 'Coffret Mood : crème pour les mains + body splash + lotion corporelle' where id = 'pos-15479' and name_en is null;
update public.products set name_en = 'Great Foods goulash 350 g', name_fr = 'Goulash Great Foods 350 g' where id = 'pos-15514' and name_en is null;
update public.products set name_en = 'Vaseline royal oud mokhamaria 50 g', name_fr = 'Mokhamaria oud royal Vaseline 50 g' where id = 'pos-15642' and name_en is null;
update public.products set name_en = 'Sunsilk hair cream 200 ml, 20% off', name_fr = 'Crème capillaire Sunsilk 200 ml, -20%' where id = 'pos-15674' and name_en is null;
update public.products set name_en = 'Oxi automatic gel 2.5 L', name_fr = 'Gel automatique Oxi 2,5 L' where id = 'pos-15700' and name_en is null;
update public.products set name_en = 'Bless leave-in hair cream 450 g', name_fr = 'Crème capillaire sans rinçage Bless 450 g' where id = 'pos-15874' and name_en is null;
update public.products set name_en = 'Palmer''s hair silk cream 50 g', name_fr = 'Crème soie capillaire Palmer''s 50 g' where id = 'pos-15875' and name_en is null;
update public.products set name_en = 'Parachute hair cream 210 g', name_fr = 'Crème capillaire Parachute 210 g' where id = 'pos-15877' and name_en is null;
update public.products set name_en = 'Khams Khamsat shaving cream 50 ml', name_fr = 'Crème à raser Khams Khamsat 50 ml' where id = 'pos-15899' and name_en is null;
update public.products set name_en = 'Nivea moisturising cream 30 ml', name_fr = 'Crème hydratante Nivea 30 ml' where id = 'pos-15902' and name_en is null;
update public.products set name_en = 'El Rashidi El Mizan cremita 200 g', name_fr = 'Cremita El Rashidi El Mizan 200 g' where id = 'pos-16154' and name_en is null;
update public.products set name_en = 'Danette vanilla pudding 85 g', name_fr = 'Flan Danette vanille 85 g' where id = 'pos-16213' and name_en is null;
update public.products set name_en = 'Pandoline kids hair cream, plain', name_fr = 'Crème capillaire enfant Pandoline, nature' where id = 'pos-16224' and name_en is null;
update public.products set name_en = 'Pandoline kids hair cream, shea butter', name_fr = 'Crème capillaire enfant Pandoline, beurre de karité' where id = 'pos-16225' and name_en is null;
update public.products set name_en = 'Glycerin oil', name_fr = 'Glycérine huile' where id = 'pos-16240' and name_en is null;
update public.products set name_en = 'Oxi automatic gel 2.5 kg, lavender', name_fr = 'Gel automatique Oxi 2,5 kg, lavande' where id = 'pos-16299' and name_en is null;
update public.products set name_en = 'Almarai chocolate pudding 100 g', name_fr = 'Flan Almarai chocolat 100 g' where id = 'pos-16530' and name_en is null;
update public.products set name_en = 'Almarai caramel pudding 100 g', name_fr = 'Flan Almarai caramel 100 g' where id = 'pos-16544' and name_en is null;
update public.products set name_en = 'Creamy Greek salad', name_fr = 'Salade grecque crémeuse' where id = 'pos-16550' and name_en is null;
update public.products set name_en = 'Eva Reasy lotion 375 ml, vanilla scent', name_fr = 'Lotion Eva Reasy 375 ml, parfum vanille' where id = 'pos-16567' and name_en is null;
update public.products set name_en = 'Sanosan nappy rash cream 100 ml', name_fr = 'Crème pour l''érythème fessier Sanosan 100 ml' where id = 'pos-16579' and name_en is null;
update public.products set name_en = 'Rich Bake glazed fino', name_fr = 'Fino glacé Rich Bake' where id = 'pos-16607' and name_en is null;
update public.products set name_en = 'Helw El Sham chantilly cream 45 g', name_fr = 'Crème chantilly Helw El Sham 45 g' where id = 'pos-16697' and name_en is null;
update public.products set name_en = 'Lotus biscuit cream AMR 350 g', name_fr = 'Crème biscuit Lotus AMR 350 g' where id = 'pos-16774' and name_en is null;
update public.products set name_en = 'AMR pistachio cream 350 g', name_fr = 'Crème pistache AMR 350 g' where id = 'pos-16775' and name_en is null;
update public.products set name_en = 'Call women body mist 75 ml, Secret Oud', name_fr = 'Body mist Call femme 75 ml, Secret Oud' where id = 'pos-16806' and name_en is null;
update public.products set name_en = 'Call women body mist 240 ml', name_fr = 'Body mist Call femme 240 ml' where id = 'pos-16807' and name_en is null;
update public.products set name_en = 'Caviar Cream Mills 185 g', name_fr = 'Caviar Cream Mills 185 g' where id = 'pos-16852' and name_en is null;
update public.products set name_en = 'Vaseline even tone 200 ml', name_fr = 'Vaseline teint uniforme 200 ml' where id = 'pos-16897' and name_en is null;
update public.products set name_en = 'Friska green 12 pieces with hazelnut cream', name_fr = 'Friska vert 12 pièces à la crème de noisette' where id = 'pos-16995' and name_en is null;
update public.products set name_en = 'Vaseline aloe lotion 400 g', name_fr = 'Lotion Vaseline aloès 400 g' where id = 'pos-17104' and name_en is null;
update public.products set name_en = 'Jif multi-use cleaning cream 750 ml, original', name_fr = 'Crème nettoyante multi-usage Jif 750 ml, original' where id = 'pos-17106' and name_en is null;
update public.products set name_en = 'Jif multi-use cleaning cream 750 ml, lemon', name_fr = 'Crème nettoyante multi-usage Jif 750 ml, citron' where id = 'pos-17107' and name_en is null;
update public.products set name_en = 'Healthy Meal Light gluten-free wafer 150 g', name_fr = 'Gaufre sans gluten Healthy Meal Light 150 g' where id = 'pos-17284' and name_en is null;
update public.products set name_en = 'Healthy Meal Crunchy gluten-free wafer 150 g', name_fr = 'Gaufre sans gluten Healthy Meal Crunchy 150 g' where id = 'pos-17285' and name_en is null;
update public.products set name_en = 'Domty creamy pate, burger', name_fr = 'Pâté crémeux Domty, burger' where id = 'pos-17471' and name_en is null;
update public.products set name_en = 'Domty creamy pate, plain', name_fr = 'Pâté crémeux Domty, nature' where id = 'pos-17472' and name_en is null;
update public.products set name_en = 'Domty creamy pate, romi', name_fr = 'Pâté crémeux Domty, romi' where id = 'pos-17473' and name_en is null;
update public.products set name_en = 'Domty creamy pate, jalapeño', name_fr = 'Pâté crémeux Domty, jalapeño' where id = 'pos-17475' and name_en is null;
update public.products set name_en = 'Carnavalita ice cream cup 850 g, strawberry', name_fr = 'Pot de glace Carnavalita 850 g, fraise' where id = 'pos-17545' and name_en is null;
update public.products set name_en = 'Carnavalita ice cream cup 850 g, vanilla chocolate', name_fr = 'Pot de glace Carnavalita 850 g, vanille chocolat' where id = 'pos-17546' and name_en is null;
update public.products set name_en = 'Carnavalita ice cream cup 850 g, vanilla', name_fr = 'Pot de glace Carnavalita 850 g, vanille' where id = 'pos-17547' and name_en is null;
update public.products set name_en = 'Carnavalita ice cream cup 850 g, vanilla and mango', name_fr = 'Pot de glace Carnavalita 850 g, vanille et mangue' where id = 'pos-17548' and name_en is null;
update public.products set name_en = 'Balance Protein sour cream crisps 70 g', name_fr = 'Chips crème acidulée Balance Protein 70 g' where id = 'pos-17617' and name_en is null;
update public.products set name_en = 'Balance Protein sour cream crisps 70 g', name_fr = 'Chips crème acidulée Balance Protein 70 g' where id = 'pos-17618' and name_en is null;
update public.products set name_en = 'Mini Magnum Molto cheesecake strawberry and cream 78 g', name_fr = 'Mini Magnum Molto cheesecake fraise et crème 78 g' where id = 'pos-17671' and name_en is null;
update public.products set name_en = 'Molto mini croissant 40 g, strawberry and cream', name_fr = 'Mini croissant Molto 40 g, fraise et crème' where id = 'pos-17673' and name_en is null;
update public.products set name_en = 'Magnum 78 g, Molto salted caramel and cream', name_fr = 'Magnum 78 g, Molto caramel salé et crème' where id = 'pos-17680' and name_en is null;
update public.products set name_en = 'Vatika hair cream 125 g, henna, almond and aloe vera', name_fr = 'Crème capillaire Vatika 125 g, henné, amande et aloe vera' where id = 'pos-17716' and name_en is null;
update public.products set name_en = 'Vatika hair cream 125 g, lemon and tea tree', name_fr = 'Crème capillaire Vatika 125 g, citron et arbre à thé' where id = 'pos-17717' and name_en is null;
update public.products set name_en = 'Vatika hair cream 125 g, for dry and rough hair', name_fr = 'Crème capillaire Vatika 125 g, cheveux secs et rêches' where id = 'pos-17718' and name_en is null;
update public.products set name_en = 'Vatika hair cream 125 g, for dull and curly hair', name_fr = 'Crème capillaire Vatika 125 g, cheveux ternes et bouclés' where id = 'pos-17719' and name_en is null;
update public.products set name_en = 'Vatika hair cream 125 g, black seed', name_fr = 'Crème capillaire Vatika 125 g, nigelle' where id = 'pos-17720' and name_en is null;
update public.products set name_en = 'Vatika hair cream 125 g, rocket', name_fr = 'Crème capillaire Vatika 125 g, roquette' where id = 'pos-17721' and name_en is null;
update public.products set name_en = 'Vatika hair cream 125 g, shea butter', name_fr = 'Crème capillaire Vatika 125 g, beurre de karité' where id = 'pos-17722' and name_en is null;
update public.products set name_en = 'Vatika hair cream 125 g, aloe vera and olive', name_fr = 'Crème capillaire Vatika 125 g, aloe vera et olive' where id = 'pos-17723' and name_en is null;
update public.products set name_en = 'Vatika hair cream 125 g, coconut', name_fr = 'Crème capillaire Vatika 125 g, coco' where id = 'pos-17724' and name_en is null;
update public.products set name_en = 'Y J pate with milk cream', name_fr = 'Pâté Y J à la crème de lait' where id = 'pos-17746' and name_en is null;
update public.products set name_en = 'Pringles sour cream and onion 40 g', name_fr = 'Pringles crème acidulée et oignon 40 g' where id = 'pos-17756' and name_en is null;
update public.products set name_en = 'Pringles spicy hot 40 g', name_fr = 'Pringles épicé piquant 40 g' where id = 'pos-17758' and name_en is null;
update public.products set name_en = 'Pringles sour cream and onion 165 g', name_fr = 'Pringles crème acidulée et oignon 165 g' where id = 'pos-18048' and name_en is null;
update public.products set name_en = 'Mood body splash 175 ml, Santorini', name_fr = 'Body splash Mood 175 ml, Santorini' where id = 'pos-18118' and name_en is null;
update public.products set name_en = 'Mood body splash 175 ml, Latina', name_fr = 'Body splash Mood 175 ml, Latina' where id = 'pos-18119' and name_en is null;
update public.products set name_en = 'Mood body splash 175 ml, Cairo', name_fr = 'Body splash Mood 175 ml, Cairo' where id = 'pos-18120' and name_en is null;
update public.products set name_en = 'Mood body splash 175 ml, Tahiti', name_fr = 'Body splash Mood 175 ml, Tahiti' where id = 'pos-18121' and name_en is null;
update public.products set name_en = 'Mood body splash 175 ml, Bali', name_fr = 'Body splash Mood 175 ml, Bali' where id = 'pos-18122' and name_en is null;
update public.products set name_en = 'Call women body mist 240 ml, Secret Oud', name_fr = 'Body mist Call femme 240 ml, Secret Oud' where id = 'pos-18127' and name_en is null;
update public.products set name_en = 'Call women body mist 240 ml, Midnight Stars', name_fr = 'Body mist Call femme 240 ml, Midnight Stars' where id = 'pos-18128' and name_en is null;
update public.products set name_en = 'Call women body mist 240 ml, Paradise Falls', name_fr = 'Body mist Call femme 240 ml, Paradise Falls' where id = 'pos-18129' and name_en is null;
update public.products set name_en = 'Call women body mist 75 ml, Cheesecake Dream', name_fr = 'Body mist Call femme 75 ml, Cheesecake Dream' where id = 'pos-18133' and name_en is null;
update public.products set name_en = 'Pantene moisturising care oil replacement 275 ml', name_fr = 'Substitut d''huile Pantene soin hydratant 275 ml' where id = 'pos-18149' and name_en is null;
update public.products set name_en = 'Jano goulash 400 g', name_fr = 'Goulash Jano 400 g' where id = 'pos-18156' and name_en is null;
update public.products set name_en = 'Vatika Splash blue gel tube 185 ml + 35% extra', name_fr = 'Gel Vatika Splash bleu en tube 185 ml + 35% offerts' where id = 'pos-1827' and name_en is null;
update public.products set name_en = 'Vatika Splash green gel tube 185 ml + 35% extra', name_fr = 'Gel Vatika Splash vert en tube 185 ml + 35% offerts' where id = 'pos-1828' and name_en is null;
update public.products set name_en = 'Abu Auf Protein Puffs 60 g, onion and cream flavour', name_fr = 'Protein Puffs Abu Auf 60 g, saveur oignon et crème' where id = 'pos-18336' and name_en is null;
update public.products set name_en = 'Sabdz spiced cream 95 g', name_fr = 'Crème épicée Sabdz 95 g' where id = 'pos-18353' and name_en is null;
update public.products set name_en = 'Juhayna creamy stirred yoghurt 105 g', name_fr = 'Yaourt brassé crémeux Juhayna 105 g' where id = 'pos-18388' and name_en is null;
update public.products set name_en = 'Juhayna caramel pudding 60 g', name_fr = 'Flan Juhayna caramel 60 g' where id = 'pos-18390' and name_en is null;

update public.products set name_en = 'Parachute hair cream 210 g', name_fr = 'Crème capillaire Parachute 210 g'
 where id = 'pos-15410' and (name_en is null or name_en = 'Parchute hair cream 210 g');
