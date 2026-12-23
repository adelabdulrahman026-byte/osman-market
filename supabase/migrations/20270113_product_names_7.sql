-- 20270113_product_names_7.sql
--
-- Product names, batch 7: the next 80 rows of «غير مصنف», in id order
-- (pos-14348 through pos-14987), plus the correction to pos-14295 at the top.
--
-- Same rules as batches 1 to 6: the Arabic name is never touched, sizes keep
-- their unit (جم → g، كجم → kg، مل → ml، لتر → L), a price inside the source
-- name («ب 20ج») stays in the price column and out of the generated name, brand
-- names stay as the brand writes them, and French writes decimals with a comma.
-- Every statement is guarded with "and name_en is null", so a name the owner
-- corrects by hand is never overwritten by a later batch.
--
-- Safe to re-run.

-- «قنبلة» in the shop's usage is a bundle deal, not a bomb. This line also
-- corrects the literal translation if batch 6 already wrote it.
update public.products set name_en = 'Osman grocery bundle', name_fr = 'Pack bazar Osman' where id = 'pos-14295' and (name_en is null or name_en = 'Osman grocery bomb');

update public.products set name_en = 'El Raheeq El Makhtoum dark soy sauce 150 ml', name_fr = 'Sauce soja foncée El Raheeq El Makhtoum 150 ml' where id = 'pos-14348' and name_en is null;
update public.products set name_en = 'El Raheeq El Makhtoum light soy sauce 150 ml', name_fr = 'Sauce soja claire El Raheeq El Makhtoum 150 ml' where id = 'pos-14352' and name_en is null;
update public.products set name_en = 'Dettol spray 200 ml', name_fr = 'Spray Dettol 200 ml' where id = 'pos-14359' and name_en is null;
update public.products set name_en = 'McVitie''s Digestive Light, 16 pieces', name_fr = 'McVitie''s Digestive Light, 16 pièces' where id = 'pos-14362' and name_en is null;
update public.products set name_en = 'McVitie''s Digestive oat, 16 pieces', name_fr = 'McVitie''s Digestive avoine, 16 pièces' where id = 'pos-14363' and name_en is null;
update public.products set name_en = 'Mentos 29 g, assorted flavours', name_fr = 'Mentos 29 g, saveurs assorties' where id = 'pos-14376' and name_en is null;
update public.products set name_en = 'Dibz sour lollipop', name_fr = 'Sucette acidulée Dibz' where id = 'pos-14379' and name_en is null;
update public.products set name_en = 'Oniro lotus, 3 pieces', name_fr = 'Lotus Oniro, 3 pièces' where id = 'pos-14395' and name_en is null;
update public.products set name_en = 'El Ahram tea 250 g', name_fr = 'Thé El Ahram 250 g' where id = 'pos-14398' and name_en is null;
update public.products set name_en = 'Zahret El Wady fallahi rakakat, 5 pieces', name_fr = 'Rakakat fallahi Zahret El Wady, 5 pièces' where id = 'pos-14410' and name_en is null;
update public.products set name_en = 'Dobella cream 155 g', name_fr = 'Crème Dobella 155 g' where id = 'pos-14423' and name_en is null;
update public.products set name_en = 'Dobella couscous jar 700 g', name_fr = 'Couscous Dobella bocal 700 g' where id = 'pos-14424' and name_en is null;
update public.products set name_en = 'Dobella couscous bag 800 g', name_fr = 'Couscous Dobella sachet 800 g' where id = 'pos-14426' and name_en is null;
update public.products set name_en = 'Basma broccoli 400 g', name_fr = 'Brocoli Basma 400 g' where id = 'pos-14427' and name_en is null;
update public.products set name_en = 'Sila ronza, 7 pieces', name_fr = 'Ronza Sila, 7 pièces' where id = 'pos-14443' and name_en is null;
update public.products set name_en = 'Sila table cover, 20 covers', name_fr = 'Nappe Sila, 20 nappes' where id = 'pos-14445' and name_en is null;
update public.products set name_en = 'Sila freezer bags 25x40, 60 bags', name_fr = 'Sacs congélation Sila 25x40, 60 sacs' where id = 'pos-14446' and name_en is null;
update public.products set name_en = 'Ansam bakhoor, 5 hours, 5 large sticks', name_fr = 'Bakhoor Ansam, 5 heures, 5 grands bâtons' where id = 'pos-14454' and name_en is null;
update public.products set name_en = 'Himto lollipop 150 g, 15 pieces, spicy', name_fr = 'Sucette Himto 150 g, 15 pièces, épicée' where id = 'pos-14456' and name_en is null;
update public.products set name_en = 'Big Himto large lollipop with toy', name_fr = 'Grande sucette Big Himto avec jouet' where id = 'pos-14457' and name_en is null;
update public.products set name_en = 'Spicy broasted', name_fr = 'Broasted épicé' where id = 'pos-14463' and name_en is null;
update public.products set name_en = 'Add Me light mayonnaise 360 g', name_fr = 'Mayonnaise allégée Add Me 360 g' where id = 'pos-14472' and name_en is null;
update public.products set name_en = 'Add Me spicy mayonnaise 360 g', name_fr = 'Mayonnaise épicée Add Me 360 g' where id = 'pos-14473' and name_en is null;
update public.products set name_en = 'Bonjorno Mzago mix 15 g', name_fr = 'Mzago mix Bonjorno 15 g' where id = 'pos-14478' and name_en is null;
update public.products set name_en = 'Schweppes peach plastic bottle 250 ml', name_fr = 'Schweppes pêche bouteille plastique 250 ml' where id = 'pos-14483' and name_en is null;
update public.products set name_en = 'El Naggar plain light coffee 100 g', name_fr = 'Café El Naggar nature clair 100 g' where id = 'pos-14511' and name_en is null;
update public.products set name_en = 'Snickers peanut 24 g', name_fr = 'Snickers cacahuète 24 g' where id = 'pos-14517' and name_en is null;
update public.products set name_en = 'Ahmed Tea mint blend, 25 bags', name_fr = 'Thé Ahmed Tea menthe, 25 sachets' where id = 'pos-14518' and name_en is null;
update public.products set name_en = 'Tofina Kent toffee with strawberry 47 g', name_fr = 'Caramel Tofina Kent à la fraise 47 g' where id = 'pos-14528' and name_en is null;
update public.products set name_en = 'Melody whistle lollipop', name_fr = 'Sucette sifflet Melody' where id = 'pos-14529' and name_en is null;
update public.products set name_en = 'Domty plain toast', name_fr = 'Toast Domty nature' where id = 'pos-14568' and name_en is null;
update public.products set name_en = 'Domty bran toast', name_fr = 'Toast Domty au son' where id = 'pos-14569' and name_en is null;
update public.products set name_en = 'Sanita Maxi Roll XXL, 950 sheets', name_fr = 'Maxi Roll Sanita XXL, 950 feuilles' where id = 'pos-14603' and name_en is null;
update public.products set name_en = 'Freshdays long sanitary pads, 72 pads', name_fr = 'Serviettes hygiéniques Freshdays longues, 72' where id = 'pos-14605' and name_en is null;
update public.products set name_en = 'Private night sanitary pads, 48 pads', name_fr = 'Serviettes hygiéniques Private nuit, 48' where id = 'pos-14609' and name_en is null;
update public.products set name_en = 'Private pocket super sanitary pads, 50 pads', name_fr = 'Serviettes hygiéniques Private pocket super, 50' where id = 'pos-14610' and name_en is null;
update public.products set name_en = 'Layta mango ice pops 60 ml', name_fr = 'Glaces bâtonnets Layta mangue 60 ml' where id = 'pos-14611' and name_en is null;
update public.products set name_en = 'Royal peach tea', name_fr = 'Thé à la pêche Royal' where id = 'pos-14615' and name_en is null;
update public.products set name_en = 'Balance Shots, assorted flavours', name_fr = 'Shots Balance, saveurs assorties' where id = 'pos-14644' and name_en is null;
update public.products set name_en = 'Dove hand wash 450 ml', name_fr = 'Savon pour les mains Dove 450 ml' where id = 'pos-14678' and name_en is null;
update public.products set name_en = 'Frida floor cleaner 2 L, lavender', name_fr = 'Nettoyant sol Frida 2 L, lavande' where id = 'pos-14701' and name_en is null;
update public.products set name_en = 'Frida floor cleaner 4 L', name_fr = 'Nettoyant sol Frida 4 L' where id = 'pos-14702' and name_en is null;
update public.products set name_en = 'Snickers wafer 12 g', name_fr = 'Gaufrette Snickers 12 g' where id = 'pos-14704' and name_en is null;
update public.products set name_en = 'AMR cocktail compote 820 g', name_fr = 'Compote cocktail AMR 820 g' where id = 'pos-14717' and name_en is null;
update public.products set name_en = 'Dried prunes, apricots and figs mix, by weight', name_fr = 'Pruneaux, abricots et figues secs mélangés, au poids' where id = 'pos-14723' and name_en is null;
update public.products set name_en = 'Ketilo Damietta cheese 250 g', name_fr = 'Fromage Damietta Ketilo 250 g' where id = 'pos-14731' and name_en is null;
update public.products set name_en = 'Ketilo natural roumi cheese 250 g', name_fr = 'Fromage roumi nature Ketilo 250 g' where id = 'pos-14735' and name_en is null;
update public.products set name_en = 'Ketilo light feta 500 g', name_fr = 'Feta allégée Ketilo 500 g' where id = 'pos-14736' and name_en is null;
update public.products set name_en = 'Ketilo mortadella 500 g', name_fr = 'Mortadelle Ketilo 500 g' where id = 'pos-14737' and name_en is null;
update public.products set name_en = 'Larch cake, single piece', name_fr = 'Cake Larch, une pièce' where id = 'pos-14742' and name_en is null;
update public.products set name_en = 'Helwani cold fillet 500 g', name_fr = 'Filet froid Helwani 500 g' where id = 'pos-14755' and name_en is null;
update public.products set name_en = 'HoHo''s family strawberry cake', name_fr = 'Cake HoHo''s fraise familial' where id = 'pos-14761' and name_en is null;
update public.products set name_en = 'Healthy nectar mango 250 ml', name_fr = 'Nectar Healthy mangue 250 ml' where id = 'pos-14770' and name_en is null;
update public.products set name_en = 'Rich roumi cheese wedges', name_fr = 'Fromage roumi en portions Rich' where id = 'pos-14788' and name_en is null;
update public.products set name_en = 'El Tahhan Qassim dates, Saudi', name_fr = 'Dattes Qassim El Tahhan, saoudiennes' where id = 'pos-14792' and name_en is null;
update public.products set name_en = 'Theo peri peri sauce 300 g', name_fr = 'Sauce peri peri Theo 300 g' where id = 'pos-14820' and name_en is null;
update public.products set name_en = 'Theo grilled vegetable sandwich spread 320 g', name_fr = 'Tartinade sandwich légumes grillés Theo 320 g' where id = 'pos-14825' and name_en is null;
update public.products set name_en = 'Sila garbage bag roll 500 g, 70x90 cm', name_fr = 'Rouleau sacs poubelle Sila 500 g, 70x90 cm' where id = 'pos-14831' and name_en is null;
update public.products set name_en = 'Sila toilet seat covers, 14 pieces', name_fr = 'Couvre-abattants Sila, 14 pièces' where id = 'pos-14834' and name_en is null;
update public.products set name_en = 'Relisho orange blossom water 275 g', name_fr = 'Eau de fleur d''oranger Relisho 275 g' where id = 'pos-14851' and name_en is null;
update public.products set name_en = 'Relisho rose water 275 g', name_fr = 'Eau de rose Relisho 275 g' where id = 'pos-14852' and name_en is null;
update public.products set name_en = 'Molped long sanitary pads, 16 pads, 2-pack offer', name_fr = 'Serviettes hygiéniques Molped longues, 16, offre 2' where id = 'pos-14860' and name_en is null;
update public.products set name_en = 'Molped extra long sanitary pads, 14 pads, 2-pack offer', name_fr = 'Serviettes hygiéniques Molped extra longues, 14, offre 2' where id = 'pos-14861' and name_en is null;
update public.products set name_en = 'Forni puff pastry 400 g', name_fr = 'Pâte feuilletée Forni 400 g' where id = 'pos-14869' and name_en is null;
update public.products set name_en = 'Givrex mixed vegetables 400 g', name_fr = 'Légumes mélangés Givrex 400 g' where id = 'pos-14877' and name_en is null;
update public.products set name_en = 'Healthy nectar apple 250 ml', name_fr = 'Nectar Healthy pomme 250 ml' where id = 'pos-14888' and name_en is null;
update public.products set name_en = 'Barista light coffee 100 g', name_fr = 'Café Barista clair 100 g' where id = 'pos-14889' and name_en is null;
update public.products set name_en = 'Barista dark coffee 100 g', name_fr = 'Café Barista foncé 100 g' where id = 'pos-14891' and name_en is null;
update public.products set name_en = 'Cooky chicken 1200-1300 g', name_fr = 'Poulet Cooky 1200-1300 g' where id = 'pos-14896' and name_en is null;
update public.products set name_en = 'White Shark smart loofah, 2 pieces', name_fr = 'Fleur de douche intelligente White Shark, 2 pièces' where id = 'pos-14897' and name_en is null;
update public.products set name_en = 'Hatlo large marshmallow', name_fr = 'Grande guimauve Hatlo' where id = 'pos-14899' and name_en is null;
update public.products set name_en = 'El Asdekaa natural labani cream 500 g', name_fr = 'Crème labani nature El Asdekaa 500 g' where id = 'pos-14901' and name_en is null;
update public.products set name_en = 'Vitrac mango sherbet 635 ml', name_fr = 'Sorbet mangue Vitrac 635 ml' where id = 'pos-14909' and name_en is null;
update public.products set name_en = 'HoHo''s strawberry', name_fr = 'HoHo''s fraise' where id = 'pos-14912' and name_en is null;
update public.products set name_en = 'Dove Care and Protect hand wash 500 ml', name_fr = 'Savon pour les mains Dove Care and Protect 500 ml' where id = 'pos-14925' and name_en is null;
update public.products set name_en = 'Domty roumi feta, by weight', name_fr = 'Feta roumi Domty, au poids' where id = 'pos-14953' and name_en is null;
update public.products set name_en = 'El Shamaan mega, green', name_fr = 'Mega El Shamaan, vert' where id = 'pos-14979' and name_en is null;
update public.products set name_en = 'El Shamaan mega, yellow', name_fr = 'Mega El Shamaan, jaune' where id = 'pos-14980' and name_en is null;
update public.products set name_en = 'Ketilo light feta 250 g', name_fr = 'Feta allégée Ketilo 250 g' where id = 'pos-14983' and name_en is null;
update public.products set name_en = 'Sting strawberry plastic bottle 400 ml', name_fr = 'Sting fraise bouteille plastique 400 ml' where id = 'pos-14987' and name_en is null;

select kind, total, with_english, with_french from public.name_translation_counts();
