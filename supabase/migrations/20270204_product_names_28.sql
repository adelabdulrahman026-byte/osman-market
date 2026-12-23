-- 20270204_product_names_28.sql
--
-- Product names, batch 28: the last 61 unnamed rows of «عناية الجسم»,
-- in id order, pos-19553 through pos-9969. With batches 25 to 27 that closes
-- the department: 301 rows.
--
-- Same rules as batches 1 to 27: the Arabic name is never touched, sizes keep
-- their unit, a price inside the source name stays in the price column while a
-- discount stays in the name, brand names stay as the brand writes them, and
-- French writes decimals with a comma. Every statement is guarded with
-- "and name_en is null", so a hand correction is never overwritten.
--
-- Safe to re-run.

update public.products set name_en = 'Glassy economy pine nuts 500+100', name_fr = 'Pignons économiques Glassy 500+100' where id = 'pos-19553' and name_en is null;
update public.products set name_en = 'Eva glycerin cream 50 g, for dry skin', name_fr = 'Crème Eva à la glycérine 50 g, peaux sèches' where id = 'pos-19598' and name_en is null;
update public.products set name_en = 'Eva honey cream 50 g, for normal skin', name_fr = 'Crème Eva au miel 50 g, peaux normales' where id = 'pos-19599' and name_en is null;
update public.products set name_en = 'Care & More cream 75 g, strawberry', name_fr = 'Crème Care & More 75 g, fraise' where id = 'pos-19600' and name_en is null;
update public.products set name_en = 'Care & More cream 75 g, mixed berries', name_fr = 'Crème Care & More 75 g, fruits rouges' where id = 'pos-19601' and name_en is null;
update public.products set name_en = 'Care & More cream 75 g, glycerin and tropical fruits', name_fr = 'Crème Care & More 75 g, glycérine et fruits tropicaux' where id = 'pos-19602' and name_en is null;
update public.products set name_en = 'Care & More cream 75 g, glycerin', name_fr = 'Crème Care & More 75 g, glycérine' where id = 'pos-19603' and name_en is null;
update public.products set name_en = 'Care & More lotion 150 g, mixed berries', name_fr = 'Lotion Care & More 150 g, fruits rouges' where id = 'pos-19604' and name_en is null;
update public.products set name_en = 'Care & More lotion 150 g, coconut', name_fr = 'Lotion Care & More 150 g, coco' where id = 'pos-19605' and name_en is null;
update public.products set name_en = 'Care & More lotion 150 g, strawberry', name_fr = 'Lotion Care & More 150 g, fraise' where id = 'pos-19606' and name_en is null;
update public.products set name_en = 'Johnson''s moisturising care cream 170 g, blue', name_fr = 'Crème hydratante Johnson''s soin 170 g, bleu' where id = 'pos-19654' and name_en is null;
update public.products set name_en = 'Johnson''s moisturising cream 170 g, glycerin', name_fr = 'Crème hydratante Johnson''s 170 g, glycérine' where id = 'pos-19655' and name_en is null;
update public.products set name_en = 'Tiger glazed kettle cooked crisps', name_fr = 'Chips kettle cooked Tiger glacées' where id = 'pos-19775' and name_en is null;
update public.products set name_en = 'Sofy long with glycerin, 16 pads', name_fr = 'Sofy longues à la glycérine, 16' where id = 'pos-19783' and name_en is null;
update public.products set name_en = 'Sofy extra long with glycerin, 14 pads', name_fr = 'Sofy très longues à la glycérine, 14' where id = 'pos-19784' and name_en is null;
update public.products set name_en = 'Glade Boker refill, Sahar El Oud, 269 ml', name_fr = 'Recharge Glade Boker, Sahar El Oud, 269 ml' where id = 'pos-19788' and name_en is null;
update public.products set name_en = 'Glade Boker refill, royal oud, 269 ml', name_fr = 'Recharge Glade Boker, oud royal, 269 ml' where id = 'pos-19789' and name_en is null;
update public.products set name_en = 'Glade automatic device + free refill', name_fr = 'Diffuseur automatique Glade + recharge gratuite' where id = 'pos-19802' and name_en is null;
update public.products set name_en = 'Casanova hair cream 150 g, white', name_fr = 'Crème capillaire Casanova 150 g, blanc' where id = 'pos-19833' and name_en is null;
update public.products set name_en = 'Haircode gel jar 160 ml', name_fr = 'Gel Haircode en pot 160 ml' where id = 'pos-19837' and name_en is null;
update public.products set name_en = 'Velveta automatic laundry gel 1.5 kg, lavender', name_fr = 'Gel lessive automatique Velveta 1,5 kg, lavande' where id = 'pos-19856' and name_en is null;
update public.products set name_en = 'Pastry cream, by weight', name_fr = 'Crème pâtissière, au poids' where id = 'pos-19861' and name_en is null;
update public.products set name_en = 'Oxi hand-wash gel', name_fr = 'Gel Oxi à la main' where id = 'pos-19908' and name_en is null;
update public.products set name_en = 'Mood Latino body lotion 150 g', name_fr = 'Lotion corporelle Mood Latino 150 g' where id = 'pos-19932' and name_en is null;
update public.products set name_en = 'Forno plain goulash 350 g', name_fr = 'Goulash Forno nature 350 g' where id = 'pos-19938' and name_en is null;
update public.products set name_en = 'Molto twist, strawberry and cream', name_fr = 'Twist Molto, fraise et crème' where id = 'pos-19940' and name_en is null;
update public.products set name_en = 'Domty berry jam creamy 240 g', name_fr = 'Crémeux Domty confiture de fruits rouges 240 g' where id = 'pos-19984' and name_en is null;
update public.products set name_en = 'Oxi Oriental automatic gel 2.5 kg', name_fr = 'Gel automatique Oxi Oriental 2,5 kg' where id = 'pos-19987' and name_en is null;
update public.products set name_en = 'Oxi black gel 900 g', name_fr = 'Gel Oxi noir 900 g' where id = 'pos-19989' and name_en is null;
update public.products set name_en = 'Oxi perfume breeze automatic gel 3 kg', name_fr = 'Gel automatique Oxi brise de parfums 3 kg' where id = 'pos-19990' and name_en is null;
update public.products set name_en = 'Almarai chocolate pudding', name_fr = 'Flan Almarai chocolat' where id = 'pos-19993' and name_en is null;
update public.products set name_en = 'Pandoline anti-dandruff hair cream 150 ml', name_fr = 'Crème capillaire Pandoline antipelliculaire 150 ml' where id = 'pos-20063' and name_en is null;
update public.products set name_en = 'Dream cooking cream 50 g', name_fr = 'Crème culinaire Dream 50 g' where id = 'pos-20230' and name_en is null;
update public.products set name_en = 'Danette caramel cream, 4-piece offer', name_fr = 'Crème caramel Danette, offre 4 pièces' where id = 'pos-20252' and name_en is null;
update public.products set name_en = 'Ingram shaving cream 60 g', name_fr = 'Crème à raser Ingram 60 g' where id = 'pos-20266' and name_en is null;
update public.products set name_en = 'Vatika cream bath 225 g, shea butter', name_fr = 'Bain de crème Vatika 225 g, beurre de karité' where id = 'pos-20271' and name_en is null;
update public.products set name_en = 'Oxi gel', name_fr = 'Gel Oxi' where id = 'pos-20302' and name_en is null;
update public.products set name_en = 'Johnson''s moisturising cream 100 ml', name_fr = 'Crème hydratante Johnson''s 100 ml' where id = 'pos-2464' and name_en is null;
update public.products set name_en = 'Purslane seed', name_fr = 'Graines de pourpier' where id = 'pos-4641' and name_en is null;
update public.products set name_en = 'Radish seed', name_fr = 'Graines de radis' where id = 'pos-4650' and name_en is null;
update public.products set name_en = 'Raw chantilly cream', name_fr = 'Chantilly brute' where id = 'pos-5639' and name_en is null;
update public.products set name_en = 'Dream chantilly cream single 45 g', name_fr = 'Crème chantilly Dream single 45 g' where id = 'pos-641' and name_en is null;
update public.products set name_en = 'Dream chantilly cream strawberry 45 g', name_fr = 'Crème chantilly Dream fraise 45 g' where id = 'pos-644' and name_en is null;
update public.products set name_en = 'Dream caramel cream single 70 g', name_fr = 'Crème caramel Dream single 70 g' where id = 'pos-645' and name_en is null;
update public.products set name_en = 'HoHo''s cream cake', name_fr = 'Cake HoHo''s à la crème' where id = 'pos-6505' and name_en is null;
update public.products set name_en = 'Dream caramel cream family 210 g', name_fr = 'Crème caramel Dream familial 210 g' where id = 'pos-653' and name_en is null;
update public.products set name_en = 'Lion''s foot herb', name_fr = 'Herbe pied-de-lion' where id = 'pos-7315' and name_en is null;
update public.products set name_en = 'Silver brown shoe polish 75 ml', name_fr = 'Cirage Silver marron 75 ml' where id = 'pos-7373' and name_en is null;
update public.products set name_en = 'Silver black shoe polish 75 ml', name_fr = 'Cirage Silver noir 75 ml' where id = 'pos-7376' and name_en is null;
update public.products set name_en = 'El Karma red Crimson grapes', name_fr = 'Raisin rouge Crimson El Karma' where id = 'pos-7467' and name_en is null;
update public.products set name_en = 'Silver clear shoe polish 75 ml', name_fr = 'Cirage Silver incolore 75 ml' where id = 'pos-8090' and name_en is null;
update public.products set name_en = 'Camina cream powder', name_fr = 'Poudre crémeuse Camina' where id = 'pos-8175' and name_en is null;
update public.products set name_en = 'Revoly shower gel 500 ml, aloe and chamomile flower', name_fr = 'Gel douche Revoly 500 ml, aloès et fleur de camomille' where id = 'pos-8328' and name_en is null;
update public.products set name_en = 'Medical Vaseline', name_fr = 'Vaseline médicale' where id = 'pos-8474' and name_en is null;
update public.products set name_en = 'Eva Foot aloe foot powder 50 g', name_fr = 'Poudre pour les pieds Eva Foot aloès 50 g' where id = 'pos-8974' and name_en is null;
update public.products set name_en = 'El Arrab rose water spray 100 ml', name_fr = 'Eau de rose El Arrab en spray 100 ml' where id = 'pos-9075' and name_en is null;
update public.products set name_en = 'Pure Vaseline 70 g', name_fr = 'Vaseline pure 70 g' where id = 'pos-9596' and name_en is null;
update public.products set name_en = 'Mink cream with honey and argan oil 125 ml', name_fr = 'Crème Mink au miel et huile d''argan 125 ml' where id = 'pos-9601' and name_en is null;
update public.products set name_en = 'Mink cream with garlic and rosemary 125 ml', name_fr = 'Crème Mink à l''ail et au romarin 125 ml' where id = 'pos-9603' and name_en is null;
update public.products set name_en = 'Fair & Lovely cream 40 g, for the skin', name_fr = 'Crème Fair & Lovely 40 g, pour la peau' where id = 'pos-9968' and name_en is null;
update public.products set name_en = 'Fair & Lovely advanced whitening cream 18 g', name_fr = 'Crème Fair & Lovely éclaircissante avancée 18 g' where id = 'pos-9969' and name_en is null;
