-- 20270115_product_names_9.sql
--
-- Product names, batch 9: the next 80 rows of «غير مصنف», in id order
-- (pos-15533 through pos-15897).
--
-- Same rules as batches 1 to 8: the Arabic name is never touched, sizes keep
-- their unit (جم → g، كجم → kg، مل → ml، لتر → L), a price inside the source
-- name («ب 8ج») stays in the price column and out of the generated name, brand
-- names stay as the brand writes them, and French writes decimals with a comma.
-- Every statement is guarded with "and name_en is null", so a name the owner
-- corrects by hand is never overwritten by a later batch.
--
-- Safe to re-run.

update public.products set name_en = 'Nuggets, two-burner pack, 1 kg', name_fr = 'Nuggets, lot deux feux, 1 kg' where id = 'pos-15533' and name_en is null;
update public.products set name_en = 'Spicy strips, two-burner pack, 1 kg', name_fr = 'Aiguillettes épicées, lot deux feux, 1 kg' where id = 'pos-15534' and name_en is null;
update public.products set name_en = 'Cold strips, two-burner pack, 1 kg', name_fr = 'Aiguillettes froides, lot deux feux, 1 kg' where id = 'pos-15536' and name_en is null;
update public.products set name_en = 'Reef barley bread, 3 pieces', name_fr = 'Pain d''orge Reef, 3 pièces' where id = 'pos-15540' and name_en is null;
update public.products set name_en = 'Reef oat bread, 3 pieces', name_fr = 'Pain d''avoine Reef, 3 pièces' where id = 'pos-15541' and name_en is null;
update public.products set name_en = 'Reef flaxseed bread, 3 pieces', name_fr = 'Pain aux graines de lin Reef, 3 pièces' where id = 'pos-15542' and name_en is null;
update public.products set name_en = 'Reef chia seed bread, 3 pieces', name_fr = 'Pain aux graines de chia Reef, 3 pièces' where id = 'pos-15543' and name_en is null;
update public.products set name_en = 'Reef wholewheat bread, 3 pieces', name_fr = 'Pain complet Reef, 3 pièces' where id = 'pos-15544' and name_en is null;
update public.products set name_en = 'Reef high protein bread, 3 pieces', name_fr = 'Pain riche en protéines Reef, 3 pièces' where id = 'pos-15545' and name_en is null;
update public.products set name_en = 'Reef high fibre bread, 3 pieces', name_fr = 'Pain riche en fibres Reef, 3 pièces' where id = 'pos-15546' and name_en is null;
update public.products set name_en = 'Mirinda glass bottle 300 ml', name_fr = 'Mirinda bouteille en verre 300 ml' where id = 'pos-15562' and name_en is null;
update public.products set name_en = 'Corn flakes, by weight', name_fr = 'Corn flakes, au poids' where id = 'pos-15573' and name_en is null;
update public.products set name_en = 'Golden mozzarella, offer', name_fr = 'Mozzarella Golden, offre' where id = 'pos-15576' and name_en is null;
update public.products set name_en = 'Dango super strawberry 85 g', name_fr = 'Dango super fraise 85 g' where id = 'pos-15577' and name_en is null;
update public.products set name_en = 'Bonky crispy long snacks 75 g, assorted flavours', name_fr = 'Snacks Bonky long croustillant 75 g, saveurs assorties' where id = 'pos-15585' and name_en is null;
update public.products set name_en = 'Bonjorno iced Spanish latte 20 g', name_fr = 'Latte espagnol glacé Bonjorno 20 g' where id = 'pos-15586' and name_en is null;
update public.products set name_en = 'AMR sweet corn 400 g', name_fr = 'Maïs doux AMR 400 g' where id = 'pos-15595' and name_en is null;
update public.products set name_en = 'Brill + General 2.5 kg', name_fr = 'Brill + General 2,5 kg' where id = 'pos-15618' and name_en is null;
update public.products set name_en = 'Infinity Fruity Cent roll, 1+1 offer', name_fr = 'Rouleau Infinity Fruity Cent, offre 1+1' where id = 'pos-15638' and name_en is null;
update public.products set name_en = 'La Vache Kiri cream spread 150 g', name_fr = 'Tartinade crème La Vache Kiri 150 g' where id = 'pos-15648' and name_en is null;
update public.products set name_en = 'Molped sanitary pads, 16 pads, 2-piece offer', name_fr = 'Serviettes hygiéniques Molped, 16, offre 2' where id = 'pos-15652' and name_en is null;
update public.products set name_en = 'Molped sanitary pads, 14 pads, 2-piece offer', name_fr = 'Serviettes hygiéniques Molped, 14, offre 2' where id = 'pos-15653' and name_en is null;
update public.products set name_en = 'El Doha smoked paprika with salt 60 g', name_fr = 'Paprika fumé salé El Doha 60 g' where id = 'pos-15656' and name_en is null;
update public.products set name_en = 'Lifebuoy complete care hand wash 450 g', name_fr = 'Savon pour les mains Lifebuoy soin complet 450 g' where id = 'pos-15669' and name_en is null;
update public.products set name_en = 'Lifebuoy cool fresh hand wash 450 g', name_fr = 'Savon pour les mains Lifebuoy fraîcheur 450 g' where id = 'pos-15670' and name_en is null;
update public.products set name_en = 'Snickers Duo 70 g', name_fr = 'Snickers Duo 70 g' where id = 'pos-15680' and name_en is null;
update public.products set name_en = 'Spicy musahab, two-burner pack, 1 kg', name_fr = 'Musahab épicé, lot deux feux, 1 kg' where id = 'pos-15681' and name_en is null;
update public.products set name_en = 'El Rashidi El Mizan tahini 700 g', name_fr = 'Tahini El Rashidi El Mizan 700 g' where id = 'pos-15690' and name_en is null;
update public.products set name_en = 'Home care shish skewer sticks', name_fr = 'Piques à brochette maison' where id = 'pos-15694' and name_en is null;
update public.products set name_en = 'Citrus 7 in 1 degreaser 600 ml', name_fr = 'Dégraissant 7 en 1 Citrus 600 ml' where id = 'pos-15698' and name_en is null;
update public.products set name_en = 'Sanita cotton buds, 50 sticks', name_fr = 'Coton-tiges Sanita, 50' where id = 'pos-15715' and name_en is null;
update public.products set name_en = 'Twirl lollipop 40 g', name_fr = 'Sucette Twirl 40 g' where id = 'pos-15716' and name_en is null;
update public.products set name_en = 'Imported Bank sour jelly, assorted flavours', name_fr = 'Gelée acidulée Bank importée, saveurs assorties' where id = 'pos-15719' and name_en is null;
update public.products set name_en = 'Egg Pop Turbido lollipop with toy', name_fr = 'Sucette Egg Pop Turbido avec jouet' where id = 'pos-15723' and name_en is null;
update public.products set name_en = 'Trinkito Italian drink 70 ml', name_fr = 'Boisson italienne Trinkito 70 ml' where id = 'pos-15724' and name_en is null;
update public.products set name_en = 'Sparks Mini bonbon', name_fr = 'Bonbon Sparks Mini' where id = 'pos-15725' and name_en is null;
update public.products set name_en = 'Juicy Drop Bazooka lollipop', name_fr = 'Sucette Juicy Drop Bazooka' where id = 'pos-15728' and name_en is null;
update public.products set name_en = 'Push Pop pen lollipop 15 g', name_fr = 'Sucette stylo Push Pop 15 g' where id = 'pos-15730' and name_en is null;
update public.products set name_en = '7 Up mojito 320 ml', name_fr = '7 Up mojito 320 ml' where id = 'pos-15745' and name_en is null;
update public.products set name_en = 'El Shorouk stretch film 100 m', name_fr = 'Film étirable El Shorouk 100 m' where id = 'pos-15751' and name_en is null;
update public.products set name_en = 'El Shorouk stretch film 40 m', name_fr = 'Film étirable El Shorouk 40 m' where id = 'pos-15752' and name_en is null;
update public.products set name_en = 'El Shorouk stretch film 20 m', name_fr = 'Film étirable El Shorouk 20 m' where id = 'pos-15753' and name_en is null;
update public.products set name_en = 'El Shorouk butter paper 15x40 m', name_fr = 'Papier beurre El Shorouk 15x40 m' where id = 'pos-15754' and name_en is null;
update public.products set name_en = 'El Shorouk butter paper 10x40 m', name_fr = 'Papier beurre El Shorouk 10x40 m' where id = 'pos-15755' and name_en is null;
update public.products set name_en = 'El Shorouk butter paper 10x30 m', name_fr = 'Papier beurre El Shorouk 10x30 m' where id = 'pos-15756' and name_en is null;
update public.products set name_en = 'El Shorouk table cover 1 kg', name_fr = 'Nappe El Shorouk 1 kg' where id = 'pos-15757' and name_en is null;
update public.products set name_en = 'El Shorouk table cover 500 g', name_fr = 'Nappe El Shorouk 500 g' where id = 'pos-15758' and name_en is null;
update public.products set name_en = 'El Shorouk table cover 250 g', name_fr = 'Nappe El Shorouk 250 g' where id = 'pos-15759' and name_en is null;
update public.products set name_en = 'El Shorouk garbage bags 70x90, 500 g', name_fr = 'Sacs poubelle El Shorouk 70x90, 500 g' where id = 'pos-15761' and name_en is null;
update public.products set name_en = 'El Shorouk garbage bags 60x70, 1 kg', name_fr = 'Sacs poubelle El Shorouk 60x70, 1 kg' where id = 'pos-15762' and name_en is null;
update public.products set name_en = 'El Shorouk garbage bags 70x90, 1 kg', name_fr = 'Sacs poubelle El Shorouk 70x90, 1 kg' where id = 'pos-15763' and name_en is null;
update public.products set name_en = 'Dexy Mills ranch sauce 300 ml', name_fr = 'Sauce ranch Dexy Mills 300 ml' where id = 'pos-15764' and name_en is null;
update public.products set name_en = 'Dolce cone', name_fr = 'Cône Dolce' where id = 'pos-15765' and name_en is null;
update public.products set name_en = 'Molped sanitary pads with musk, 6 pads', name_fr = 'Serviettes hygiéniques Molped au musc, 6' where id = 'pos-15767' and name_en is null;
update public.products set name_en = 'Molped economy pack sanitary pads, 22 pads', name_fr = 'Serviettes hygiéniques Molped pack économique, 22' where id = 'pos-15768' and name_en is null;
update public.products set name_en = 'Molped long sanitary pads with musk, 16 pads', name_fr = 'Serviettes hygiéniques Molped longues au musc, 16' where id = 'pos-15769' and name_en is null;
update public.products set name_en = 'Molped sanitary pads with musk, 24 pads', name_fr = 'Serviettes hygiéniques Molped au musc, 24' where id = 'pos-15770' and name_en is null;
update public.products set name_en = 'Small jar 55 ml', name_fr = 'Petit bocal 55 ml' where id = 'pos-15781' and name_en is null;
update public.products set name_en = 'Twinkies super strawberry', name_fr = 'Twinkies super fraise' where id = 'pos-15785' and name_en is null;
update public.products set name_en = 'Mimix change bonbon', name_fr = 'Bonbon monnaie Mimix' where id = 'pos-15787' and name_en is null;
update public.products set name_en = 'Mimix butter bonbon', name_fr = 'Bonbon beurre Mimix' where id = 'pos-15788' and name_en is null;
update public.products set name_en = 'Almarai butter 10 g', name_fr = 'Beurre Almarai 10 g' where id = 'pos-15790' and name_en is null;
update public.products set name_en = 'Fakakis plain coffee 100 g', name_fr = 'Café Fakakis nature 100 g' where id = 'pos-15795' and name_en is null;
update public.products set name_en = 'Power degreaser spray', name_fr = 'Dégraissant en spray Power' where id = 'pos-15798' and name_en is null;
update public.products set name_en = 'Almarai sandwich slices, 10 pieces', name_fr = 'Tranches sandwich Almarai, 10 pièces' where id = 'pos-15810' and name_en is null;
update public.products set name_en = 'El Dahbia beef 340 g', name_fr = 'Bœuf El Dahbia 340 g' where id = 'pos-15815' and name_en is null;
update public.products set name_en = 'Kanana sweet corn 400 g', name_fr = 'Maïs doux Kanana 400 g' where id = 'pos-15825' and name_en is null;
update public.products set name_en = 'Jazal fish fillet, two-burner pack, 1 kg', name_fr = 'Filet de poisson Jazal, lot deux feux, 1 kg' where id = 'pos-15830' and name_en is null;
update public.products set name_en = 'Cold musahab, two-burner pack, 1 kg', name_fr = 'Musahab froid, lot deux feux, 1 kg' where id = 'pos-15834' and name_en is null;
update public.products set name_en = 'McVitie''s berry cheesecake, 6 pieces', name_fr = 'Cheesecake aux fruits rouges McVitie''s, 6 pièces' where id = 'pos-15835' and name_en is null;
update public.products set name_en = 'McVitie''s Joy toffee caramel, 6 pieces', name_fr = 'McVitie''s Joy caramel toffee, 6 pièces' where id = 'pos-15837' and name_en is null;
update public.products set name_en = 'Schweppes lemon mint 240 ml', name_fr = 'Schweppes citron menthe 240 ml' where id = 'pos-15849' and name_en is null;
update public.products set name_en = 'Fayrouz pineapple 1.5 L', name_fr = 'Fayrouz ananas 1,5 L' where id = 'pos-15856' and name_en is null;
update public.products set name_en = 'Eva Skin spray, Pearly Haze', name_fr = 'Spray Eva Skin, Pearly Haze' where id = 'pos-15880' and name_en is null;
update public.products set name_en = 'Eva Skin spray, Gold Spell', name_fr = 'Spray Eva Skin, Gold Spell' where id = 'pos-15881' and name_en is null;
update public.products set name_en = 'Eva Skin spray, Arabian Nights', name_fr = 'Spray Eva Skin, Arabian Nights' where id = 'pos-15882' and name_en is null;
update public.products set name_en = 'Royal parsley and celery tea, 20 bags', name_fr = 'Infusion persil et céleri Royal, 20 sachets' where id = 'pos-15887' and name_en is null;
update public.products set name_en = 'Forni mini pizza, 8 pieces', name_fr = 'Mini pizza Forni, 8 pièces' where id = 'pos-15888' and name_en is null;
update public.products set name_en = 'Dexy Mills thousand island sauce 300 ml', name_fr = 'Sauce thousand island Dexy Mills 300 ml' where id = 'pos-15890' and name_en is null;
update public.products set name_en = 'Pound cake orange 225 g', name_fr = 'Pound cake orange 225 g' where id = 'pos-15897' and name_en is null;

select kind, total, with_english, with_french from public.name_translation_counts();
