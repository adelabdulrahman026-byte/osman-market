-- 20270240_product_names_64.sql
--
-- Product names, batch 64: rows 161 to 240 of «غير مصنف», in id order.
-- The department is read as coalesce(category_override, category_id).
--
-- Same rules as batches 1 to 63. The Break rows are the Break crisp flavours,
-- so the flavour is the name. A price printed in the till name stays out.
-- Every statement is guarded with "and name_en is null".
--
-- Safe to re-run.

update public.products set name_en = 'Nivea Derma Control roll-on 50 ml', name_fr = 'Roll-on Nivea Derma Control 50 ml' where id = 'pos-19631' and name_en is null;
update public.products set name_en = 'Puffs Cheetos tomato', name_fr = 'Puffs Cheetos tomate' where id = 'pos-19632' and name_en is null;
update public.products set name_en = 'Puffs Cheetos hot dog', name_fr = 'Puffs Cheetos hot dog' where id = 'pos-19633' and name_en is null;
update public.products set name_en = 'El Safwa maamoul assorted', name_fr = 'Maamoul El Safwa assortis' where id = 'pos-19634' and name_en is null;
update public.products set name_en = 'Diva Mini hand wash 125 ml, blue', name_fr = 'Savon mains Diva Mini 125 ml, bleu' where id = 'pos-19640' and name_en is null;
update public.products set name_en = 'Diva Mini hand wash 125 ml, purple', name_fr = 'Savon mains Diva Mini 125 ml, violet' where id = 'pos-19641' and name_en is null;
update public.products set name_en = 'Diva Mini hand wash 125 ml, orange', name_fr = 'Savon mains Diva Mini 125 ml, orange' where id = 'pos-19642' and name_en is null;
update public.products set name_en = 'Kinder Bueno 21.5 g', name_fr = 'Kinder Bueno 21,5 g' where id = 'pos-19643' and name_en is null;
update public.products set name_en = 'Friday chocolate spread 330 g', name_fr = 'Pâte à tartiner chocolat Friday 330 g' where id = 'pos-19644' and name_en is null;
update public.products set name_en = 'Ames French Fino bread, 4 pieces', name_fr = 'Pain Fino français Ames, 4 pièces' where id = 'pos-19645' and name_en is null;
update public.products set name_en = 'Ames Kaiser bread, 5 pieces', name_fr = 'Pain Kaiser Ames, 5 pièces' where id = 'pos-19646' and name_en is null;
update public.products set name_en = 'Ames plain Fino bread, 4 pieces', name_fr = 'Pain Fino nature Ames, 4 pièces' where id = 'pos-19647' and name_en is null;
update public.products set name_en = 'Ames petit pain, 5 pieces', name_fr = 'Petits pains Ames, 5 pièces' where id = 'pos-19648' and name_en is null;
update public.products set name_en = 'General jasmine 730 ml', name_fr = 'Jasmin General 730 ml' where id = 'pos-19650' and name_en is null;
update public.products set name_en = 'Schweppes berry 950 ml', name_fr = 'Schweppes fruits rouges 950 ml' where id = 'pos-19657' and name_en is null;
update public.products set name_en = 'Hala sunflower oil 2.1 L', name_fr = 'Huile de tournesol Hala 2,1 L' where id = 'pos-19659' and name_en is null;
update public.products set name_en = 'Family Twinkies chocolate', name_fr = 'Twinkies chocolat Family' where id = 'pos-19660' and name_en is null;
update public.products set name_en = 'Oxi hand-wash powder, eastern breeze 1 kg', name_fr = 'Lessive à la main Oxi, brise d''Orient 1 kg' where id = 'pos-19662' and name_en is null;
update public.products set name_en = 'Bonjourno Breki spiced coffee light 50 g', name_fr = 'Café épicé Bonjourno Breki clair 50 g' where id = 'pos-19665' and name_en is null;
update public.products set name_en = 'Bonjourno Breki spiced coffee medium 50 g', name_fr = 'Café épicé Bonjourno Breki moyen 50 g' where id = 'pos-19666' and name_en is null;
update public.products set name_en = 'Bonjourno Breki plain coffee medium 40 g', name_fr = 'Café nature Bonjourno Breki moyen 40 g' where id = 'pos-19667' and name_en is null;
update public.products set name_en = 'Easy Care hand wash', name_fr = 'Savon mains Easy Care' where id = 'pos-19670' and name_en is null;
update public.products set name_en = 'Easy Care hand wash', name_fr = 'Savon mains Easy Care' where id = 'pos-19671' and name_en is null;
update public.products set name_en = 'Easy Care wipes, 80 wipes', name_fr = 'Lingettes Easy Care, 80 lingettes' where id = 'pos-19672' and name_en is null;
update public.products set name_en = 'Easy Care wipes, 72 wipes', name_fr = 'Lingettes Easy Care, 72 lingettes' where id = 'pos-19673' and name_en is null;
update public.products set name_en = 'Sofy long sanitary pads with musk, 8 pads', name_fr = 'Serviettes hygiéniques Sofy longues au musc, 8 serviettes' where id = 'pos-19680' and name_en is null;
update public.products set name_en = '444 back-to-school pack', name_fr = 'Pack rentrée 444' where id = 'pos-19681' and name_en is null;
update public.products set name_en = 'Ames diet Fino bread, 3 pieces', name_fr = 'Pain Fino allégé Ames, 3 pièces' where id = 'pos-19682' and name_en is null;
update public.products set name_en = 'Ames soft toast', name_fr = 'Toast moelleux Ames' where id = 'pos-19683' and name_en is null;
update public.products set name_en = 'Axe Dark Temptation spray 150 ml', name_fr = 'Spray Axe Dark Temptation 150 ml' where id = 'pos-19686' and name_en is null;
update public.products set name_en = 'Dove Roman roll-on 50 ml', name_fr = 'Roll-on Dove Roman 50 ml' where id = 'pos-19688' and name_en is null;
update public.products set name_en = 'Dove vitamin B roll-on', name_fr = 'Roll-on Dove vitamine B' where id = 'pos-19689' and name_en is null;
update public.products set name_en = 'Dove Original roll-on 50 ml', name_fr = 'Roll-on Dove Original 50 ml' where id = 'pos-19690' and name_en is null;
update public.products set name_en = 'Schweppes berry 250 ml', name_fr = 'Schweppes fruits rouges 250 ml' where id = 'pos-19702' and name_en is null;
update public.products set name_en = 'Dixy shish tawook 1 kg', name_fr = 'Chich taouk Dixy 1 kg' where id = 'pos-19703' and name_en is null;
update public.products set name_en = 'Twist strawberry fizzy drink 250 ml', name_fr = 'Boisson gazeuse fraise Twist 250 ml' where id = 'pos-19704' and name_en is null;
update public.products set name_en = 'Kinder Tronky 18 g', name_fr = 'Kinder Tronky 18 g' where id = 'pos-19707' and name_en is null;
update public.products set name_en = 'Yamila jelly dinosaurs 35 g', name_fr = 'Gelée Yamila dinosaures 35 g' where id = 'pos-19709' and name_en is null;
update public.products set name_en = 'Yamila jelly teeth 35 g', name_fr = 'Gelée Yamila dents 35 g' where id = 'pos-19710' and name_en is null;
update public.products set name_en = 'Yamila jelly turtles 35 g', name_fr = 'Gelée Yamila tortues 35 g' where id = 'pos-19713' and name_en is null;
update public.products set name_en = 'Yamila jelly shells 35 g', name_fr = 'Gelée Yamila coquillages 35 g' where id = 'pos-19714' and name_en is null;
update public.products set name_en = 'Yamila jelly numbers 35 g', name_fr = 'Gelée Yamila chiffres 35 g' where id = 'pos-19715' and name_en is null;
update public.products set name_en = 'Yamila jelly letters 35 g', name_fr = 'Gelée Yamila lettres 35 g' where id = 'pos-19716' and name_en is null;
update public.products set name_en = 'Yamila jelly watermelon 35 g', name_fr = 'Gelée Yamila pastèque 35 g' where id = 'pos-19717' and name_en is null;
update public.products set name_en = 'Yamila jelly berry 35 g', name_fr = 'Gelée Yamila fruits rouges 35 g' where id = 'pos-19718' and name_en is null;
update public.products set name_en = 'El Rabie green tea 25 tea bags', name_fr = 'Thé vert El Rabie 25 sachets' where id = 'pos-19719' and name_en is null;
update public.products set name_en = 'Ames breadcrumbs', name_fr = 'Chapelure Ames' where id = 'pos-19721' and name_en is null;
update public.products set name_en = 'El Shorouk butter paper 40 cm x 10 m', name_fr = 'Papier beurre El Shorouk 40 cm x 10 m' where id = 'pos-19723' and name_en is null;
update public.products set name_en = 'El Shorouk butter paper 40 cm x 15 m', name_fr = 'Papier beurre El Shorouk 40 cm x 15 m' where id = 'pos-19724' and name_en is null;
update public.products set name_en = 'Lotus spread by weight', name_fr = 'Pâte Lotus au poids' where id = 'pos-19731' and name_en is null;
update public.products set name_en = 'Break vegetables', name_fr = 'Break légumes' where id = 'pos-19732' and name_en is null;
update public.products set name_en = 'Break seasoned cheese', name_fr = 'Break fromage épicé' where id = 'pos-19733' and name_en is null;
update public.products set name_en = 'Break tomato and basil', name_fr = 'Break tomate et basilic' where id = 'pos-19734' and name_en is null;
update public.products set name_en = 'Break lemon and chilli', name_fr = 'Break citron et piment' where id = 'pos-19735' and name_en is null;
update public.products set name_en = 'Break berry', name_fr = 'Break fruits rouges' where id = 'pos-19736' and name_en is null;
update public.products set name_en = 'Break sriracha', name_fr = 'Break sriracha' where id = 'pos-19737' and name_en is null;
update public.products set name_en = 'Trident watermelon gum 35 g', name_fr = 'Chewing-gum Trident pastèque 35 g' where id = 'pos-19742' and name_en is null;
update public.products set name_en = 'Trident strawberry gum 35 g', name_fr = 'Chewing-gum Trident fraise 35 g' where id = 'pos-19743' and name_en is null;
update public.products set name_en = 'Trident menthol gum 35 g', name_fr = 'Chewing-gum Trident menthol 35 g' where id = 'pos-19744' and name_en is null;
update public.products set name_en = 'Friday extra dark bûche', name_fr = 'Bûche extra noire Friday' where id = 'pos-19752' and name_en is null;
update public.products set name_en = 'Oxi washing powder for regular and top-load machines, lavender 2 kg + 300 g', name_fr = 'Lessive Oxi machines classiques et top, lavande 2 kg + 300 g' where id = 'pos-19755' and name_en is null;
update public.products set name_en = 'Oxi washing powder for regular and top-load machines 1 kg + 115 g', name_fr = 'Lessive Oxi machines classiques et top 1 kg + 115 g' where id = 'pos-19756' and name_en is null;
update public.products set name_en = 'Mentos mint', name_fr = 'Mentos menthe' where id = 'pos-19757' and name_en is null;
update public.products set name_en = 'Mentos strawberry 29 g', name_fr = 'Mentos fraise 29 g' where id = 'pos-19758' and name_en is null;
update public.products set name_en = 'Sun Bites seasoned tomato', name_fr = 'Sun Bites tomate épicée' where id = 'pos-19762' and name_en is null;
update public.products set name_en = 'Shots Balance sweet corn', name_fr = 'Shots Balance maïs doux' where id = 'pos-19766' and name_en is null;
update public.products set name_en = 'Ahmad Tea Earl Grey 250 g', name_fr = 'Thé Earl Grey Ahmad Tea 250 g' where id = 'pos-19778' and name_en is null;
update public.products set name_en = 'Zeina Ultra tissues 480 sheets', name_fr = 'Mouchoirs Zeina Ultra 480 feuilles' where id = 'pos-19779' and name_en is null;
update public.products set name_en = 'Zeina Ultra kitchen towels 4 rolls', name_fr = 'Essuie-tout Zeina Ultra 4 rouleaux' where id = 'pos-19782' and name_en is null;
update public.products set name_en = 'Elio rice sauce spicy tiger', name_fr = 'Sauce riz Elio spicy tiger' where id = 'pos-19785' and name_en is null;
update public.products set name_en = 'Solly calamari 1 kg', name_fr = 'Calamar Solly 1 kg' where id = 'pos-19786' and name_en is null;
update public.products set name_en = 'Dogra rubbish bag roll 80x110 cm', name_fr = 'Rouleau sacs poubelle Dogra 80x110 cm' where id = 'pos-19790' and name_en is null;
update public.products set name_en = 'Farida Sea Waves floor cleaner 2 L', name_fr = 'Nettoyant sols Farida Sea Waves 2 L' where id = 'pos-19797' and name_en is null;
update public.products set name_en = 'Kiddy baby nappies size M, 4', name_fr = 'Couches bébé Kiddy taille M, 4' where id = 'pos-19799' and name_en is null;
update public.products set name_en = 'Fresh Days long regular, 48 pads', name_fr = 'Fresh Days long classiques, 48 serviettes' where id = 'pos-19800' and name_en is null;
update public.products set name_en = 'Oxi washing powder 2 kg, eastern breeze + 300 g', name_fr = 'Lessive Oxi 2 kg, brise d''Orient + 300 g' where id = 'pos-19805' and name_en is null;
update public.products set name_en = 'Oxi washing powder 3 kg + 350 g, lavender', name_fr = 'Lessive Oxi 3 kg + 350 g, lavande' where id = 'pos-19806' and name_en is null;
update public.products set name_en = 'Oxi washing powder 145 g', name_fr = 'Lessive Oxi 145 g' where id = 'pos-19808' and name_en is null;
update public.products set name_en = 'Gillette razor', name_fr = 'Rasoir Gillette' where id = 'pos-19812' and name_en is null;
update public.products set name_en = 'Alweez maxi thick extra long, 2 packs of 14 pads', name_fr = 'Alweez maxi épais extra longs, 2 paquets de 14 serviettes' where id = 'pos-19813' and name_en is null;
