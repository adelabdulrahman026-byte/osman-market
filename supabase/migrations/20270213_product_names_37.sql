-- 20270213_product_names_37.sql
--
-- Product names, batch 37: the first 80 unnamed rows of «منظفات ملابس»
-- (laundry), in id order, pos-10683 through pos-18187.
--
-- Same rules as batches 1 to 36, including your rule from tonight: broken
-- Arabic gets a clean English name, terse or misspelled Arabic stays faithful.
-- A discount or a gift inside the source name stays in the name; a price stays
-- in the price column. Every statement is guarded with "and name_en is null".
--
-- Safe to re-run.

update public.products set name_en = 'Tide automatic lavender gel 3.3 L', name_fr = 'Gel automatique Tide lavande 3,3 L' where id = 'pos-10683' and name_en is null;
update public.products set name_en = 'Persil regular lavender 110 g', name_fr = 'Persil ordinaire lavande 110 g' where id = 'pos-10713' and name_en is null;
update public.products set name_en = 'Persil high-foam lavender 1 kg', name_fr = 'Persil haute mousse lavande 1 kg' where id = 'pos-10714' and name_en is null;
update public.products set name_en = 'English Lather Royal Glow soap 110 g', name_fr = 'Savon English Lather Royal Glow 110 g' where id = 'pos-10780' and name_en is null;
update public.products set name_en = 'Persil automatic washing powder 800 g, colours', name_fr = 'Lessive automatique Persil 800 g, couleurs' where id = 'pos-10834' and name_en is null;
update public.products set name_en = 'Persil washing powder 1,500 g', name_fr = 'Lessive Persil 1 500 g' where id = 'pos-10981' and name_en is null;
update public.products set name_en = 'Lux orchid flower magic soap 115 g', name_fr = 'Savon Lux magie fleur d''orchidée 115 g' where id = 'pos-11081' and name_en is null;
update public.products set name_en = 'Ariel Downy gel 3.3 L', name_fr = 'Gel Ariel Downy 3,3 L' where id = 'pos-11122' and name_en is null;
update public.products set name_en = 'Ariel hand-wash powder 170 g', name_fr = 'Lessive à la main Ariel 170 g' where id = 'pos-11131' and name_en is null;
update public.products set name_en = 'Ariel hand-wash powder', name_fr = 'Lessive à la main Ariel' where id = 'pos-11132' and name_en is null;
update public.products set name_en = 'Dove beauty cream bar soap 90 g', name_fr = 'Savon en pain Dove crème de beauté 90 g' where id = 'pos-11281' and name_en is null;
update public.products set name_en = 'Dove soft skin bar soap 90 g', name_fr = 'Savon en pain Dove peau douce 90 g' where id = 'pos-11282' and name_en is null;
update public.products set name_en = 'Lifebuoy lemon freshness soap 115 g', name_fr = 'Savon Lifebuoy fraîcheur citron 115 g' where id = 'pos-11288' and name_en is null;
update public.products set name_en = 'Lifebuoy cool freshness soap 125 ml', name_fr = 'Savon Lifebuoy fraîcheur glaciale 125 ml' where id = 'pos-11290' and name_en is null;
update public.products set name_en = 'Velveta concentrated fabric softener 1 L, elegance', name_fr = 'Adoucissant concentré Velveta 1 L, élégance' where id = 'pos-11757' and name_en is null;
update public.products set name_en = 'Velveta luxury fabric softener 1 L', name_fr = 'Adoucissant Velveta luxe 1 L' where id = 'pos-11758' and name_en is null;
update public.products set name_en = 'Velveta fresh fabric softener 1 L', name_fr = 'Adoucissant Velveta fraîcheur 1 L' where id = 'pos-11759' and name_en is null;
update public.products set name_en = 'Lifebuoy complete care red soap 165 g', name_fr = 'Savon Lifebuoy soin complet rouge 165 g' where id = 'pos-11834' and name_en is null;
update public.products set name_en = 'Velveta fabric softener 3 L, freshness', name_fr = 'Adoucissant Velveta 3 L, fraîcheur' where id = 'pos-12254' and name_en is null;
update public.products set name_en = 'Velveta Freshness fabric softener 400 ml', name_fr = 'Adoucissant Velveta Freshness 400 ml' where id = 'pos-12256' and name_en is null;
update public.products set name_en = 'Lifebuoy soft care soap 115 g', name_fr = 'Savon Lifebuoy soin doux 115 g' where id = 'pos-12621' and name_en is null;
update public.products set name_en = 'Lifebuoy complete care soap 75 g, blue', name_fr = 'Savon Lifebuoy soin complet 75 g, bleu' where id = 'pos-12622' and name_en is null;
update public.products set name_en = 'Comfort flower softness fabric softener 1 L, save 9 EGP', name_fr = 'Adoucissant Comfort douceur de fleurs 1 L, 9 EGP d''économie' where id = 'pos-12626' and name_en is null;
update public.products set name_en = 'Tide automatic washing powder 4 kg', name_fr = 'Lessive automatique Tide 4 kg' where id = 'pos-12843' and name_en is null;
update public.products set name_en = 'Ariel automatic washing powder 4 kg + 500 g gift', name_fr = 'Lessive automatique Ariel 4 kg + 500 g offerts' where id = 'pos-12845' and name_en is null;
update public.products set name_en = 'Velveta relaxation perfume fabric softener 1 L', name_fr = 'Adoucissant Velveta parfum détente 1 L' where id = 'pos-12886' and name_en is null;
update public.products set name_en = 'Ariel hand-wash powder 2 kg, lavender', name_fr = 'Lessive à la main Ariel 2 kg, lavande' where id = 'pos-13046' and name_en is null;
update public.products set name_en = 'Farida fabric softener 1 L', name_fr = 'Adoucissant Farida 1 L' where id = 'pos-13127' and name_en is null;
update public.products set name_en = 'Farida spring breeze fabric softener 2 L', name_fr = 'Adoucissant Farida brise de printemps 2 L' where id = 'pos-13126' and name_en is null;
update public.products set name_en = 'Tide automatic washing powder 3.5 kg + 500 g gift', name_fr = 'Lessive automatique Tide 3,5 kg + 500 g offerts' where id = 'pos-13267' and name_en is null;
update public.products set name_en = 'Lux hand soap 165 g', name_fr = 'Savon pour les mains Lux 165 g' where id = 'pos-13530' and name_en is null;
update public.products set name_en = 'Farida freshness fabric softener 4 L', name_fr = 'Adoucissant Farida fraîcheur 4 L' where id = 'pos-13924' and name_en is null;
update public.products set name_en = 'Downy vanilla and musk fabric softener 1 L', name_fr = 'Adoucissant Downy vanille et musc 1 L' where id = 'pos-14023' and name_en is null;
update public.products set name_en = 'Pril liquid soap 4 kg', name_fr = 'Savon liquide Pril 4 kg' where id = 'pos-14119' and name_en is null;
update public.products set name_en = 'Care Dr. Clean soap 120 g', name_fr = 'Savon Care Dr. Clean 120 g' where id = 'pos-14172' and name_en is null;
update public.products set name_en = 'Vanish stain remover 450 ml, colours, 25% off', name_fr = 'Détachant Vanish 450 ml, couleurs, -25%' where id = 'pos-1420' and name_en is null;
update public.products set name_en = 'Vanish liquid stain remover 900 ml', name_fr = 'Détachant liquide Vanish 900 ml' where id = 'pos-1423' and name_en is null;
update public.products set name_en = 'Ariel Downy automatic washing powder 2.9 kg', name_fr = 'Lessive automatique Ariel Downy 2,9 kg' where id = 'pos-14415' and name_en is null;
update public.products set name_en = 'Tide automatic washing powder 2.5 kg, Downy', name_fr = 'Lessive automatique Tide 2,5 kg, Downy' where id = 'pos-14416' and name_en is null;
update public.products set name_en = 'Dove pomegranate and lemon verbena hand soap 90 g', name_fr = 'Savon pour les mains Dove grenade et verveine 90 g' where id = 'pos-14502' and name_en is null;
update public.products set name_en = 'Comfort cactus flower fabric softener 3 L, discount', name_fr = 'Adoucissant Comfort fleur de cactus 3 L, remise' where id = 'pos-14507' and name_en is null;
update public.products set name_en = 'Lux orchid flower magic soap 75 g', name_fr = 'Savon Lux magie fleur d''orchidée 75 g' where id = 'pos-14557' and name_en is null;
update public.products set name_en = 'Ariel washing powder', name_fr = 'Lessive Ariel' where id = 'pos-14580' and name_en is null;
update public.products set name_en = 'Nour liquorice soap', name_fr = 'Savon à la réglisse Nour' where id = 'pos-14595' and name_en is null;
update public.products set name_en = 'Nour frankincense soap', name_fr = 'Savon à l''encens Nour' where id = 'pos-14596' and name_en is null;
update public.products set name_en = 'Joy hand soap 110 g, natural flower scent', name_fr = 'Savon pour les mains Joy 110 g, parfum fleurs naturelles' where id = 'pos-14768' and name_en is null;
update public.products set name_en = 'Chloril bleach 1 L', name_fr = 'Eau de javel Chloril 1 L' where id = 'pos-1496' and name_en is null;
update public.products set name_en = 'Oxi fabric softener 1 L', name_fr = 'Adoucissant Oxi 1 L' where id = 'pos-15152' and name_en is null;
update public.products set name_en = 'Oxi fabric softener 2 L', name_fr = 'Adoucissant Oxi 2 L' where id = 'pos-15154' and name_en is null;
update public.products set name_en = 'Ariel Downy automatic gel 3.6 L', name_fr = 'Gel automatique Ariel Downy 3,6 L' where id = 'pos-15219' and name_en is null;
update public.products set name_en = 'Duru soap cup offer, 4 pieces', name_fr = 'Offre savon Duru, 4 pièces' where id = 'pos-15293' and name_en is null;
update public.products set name_en = 'Persil washing powder', name_fr = 'Lessive Persil' where id = 'pos-15419' and name_en is null;
update public.products set name_en = 'Lifebuoy lemon freshness soap 75 g', name_fr = 'Savon Lifebuoy fraîcheur citron 75 g' where id = 'pos-15483' and name_en is null;
update public.products set name_en = 'Lifebuoy cool freshness soap 165 g', name_fr = 'Savon Lifebuoy fraîcheur glaciale 165 g' where id = 'pos-15668' and name_en is null;
update public.products set name_en = 'Ariel Downy automatic washing powder 9 kg', name_fr = 'Lessive automatique Ariel Downy 9 kg' where id = 'pos-15799' and name_en is null;
update public.products set name_en = 'Imperial Laser soap 175 g', name_fr = 'Savon Imperial Laser 175 g' where id = 'pos-15827' and name_en is null;
update public.products set name_en = 'Imperial Laser soap 125 g', name_fr = 'Savon Imperial Laser 125 g' where id = 'pos-15828' and name_en is null;
update public.products set name_en = 'Ariel automatic gel 2.35 L + 400 g automatic powder gift', name_fr = 'Gel automatique Ariel 2,35 L + 400 g de lessive offerts' where id = 'pos-15933' and name_en is null;
update public.products set name_en = 'Ariel Downy automatic washing powder 4 kg', name_fr = 'Lessive automatique Ariel Downy 4 kg' where id = 'pos-15934' and name_en is null;
update public.products set name_en = 'Tide automatic washing powder 900 g, Downy', name_fr = 'Lessive automatique Tide 900 g, Downy' where id = 'pos-16185' and name_en is null;
update public.products set name_en = 'Tide regular washing powder 1 kg, Downy', name_fr = 'Lessive ordinaire Tide 1 kg, Downy' where id = 'pos-16186' and name_en is null;
update public.products set name_en = 'Ariel automatic laundry capsules, 15 capsules, Downy', name_fr = 'Capsules de lessive Ariel, 15 capsules, Downy' where id = 'pos-16196' and name_en is null;
update public.products set name_en = 'Persil gel 3.9 L + 800 ml bottle, black', name_fr = 'Gel Persil 3,9 L + flacon 800 ml, noir' where id = 'pos-16402' and name_en is null;
update public.products set name_en = 'Ariel automatic washing powder 900 g, bukhoor', name_fr = 'Lessive automatique Ariel 900 g, bakhour' where id = 'pos-16543' and name_en is null;
update public.products set name_en = 'Ariel automatic gel 3 kg', name_fr = 'Gel automatique Ariel 3 kg' where id = 'pos-16721' and name_en is null;
update public.products set name_en = 'Ariel automatic washing powder 900 g, Downy', name_fr = 'Lessive automatique Ariel 900 g, Downy' where id = 'pos-16722' and name_en is null;
update public.products set name_en = 'Farida gardenia fabric softener 1 L', name_fr = 'Adoucissant Farida gardénia 1 L' where id = 'pos-16986' and name_en is null;
update public.products set name_en = 'Oxi liquid soap 350 g', name_fr = 'Savon liquide Oxi 350 g' where id = 'pos-17121' and name_en is null;
update public.products set name_en = 'Ariel hand-wash powder 285 g + 55 g gift', name_fr = 'Lessive à la main Ariel 285 g + 55 g offerts' where id = 'pos-17131' and name_en is null;
update public.products set name_en = 'Imperial Laser soap 175 g', name_fr = 'Savon Imperial Laser 175 g' where id = 'pos-17171' and name_en is null;
update public.products set name_en = 'Imperial Laser Rose Elegance soap 125 g', name_fr = 'Savon Imperial Laser élégance rose 125 g' where id = 'pos-17274' and name_en is null;
update public.products set name_en = 'Oxi lavender fabric softener 1.5 L', name_fr = 'Adoucissant Oxi lavande 1,5 L' where id = 'pos-17443' and name_en is null;
update public.products set name_en = 'Wafir yellow liquid soap 4 kg', name_fr = 'Savon liquide Wafir jaune 4 kg' where id = 'pos-17523' and name_en is null;
update public.products set name_en = 'Lux happiness dream soap 115 g', name_fr = 'Savon Lux rêve de bonheur 115 g' where id = 'pos-17790' and name_en is null;
update public.products set name_en = 'Ariel washing powder 170 g', name_fr = 'Lessive Ariel 170 g' where id = 'pos-18152' and name_en is null;
update public.products set name_en = 'Tide regular hand-wash powder 2 kg', name_fr = 'Lessive ordinaire Tide à la main 2 kg' where id = 'pos-18153' and name_en is null;
update public.products set name_en = 'Persil Rose automatic lavender washing powder 2.5 kg', name_fr = 'Lessive automatique Persil Rose lavande 2,5 kg' where id = 'pos-18159' and name_en is null;
update public.products set name_en = 'Oxi liquid soap 1 kg', name_fr = 'Savon liquide Oxi 1 kg' where id = 'pos-18180' and name_en is null;
update public.products set name_en = 'Cameo elegance soap 110 g', name_fr = 'Savon Cameo élégance 110 g' where id = 'pos-18185' and name_en is null;
update public.products set name_en = 'Cameo romance soap 110 g', name_fr = 'Savon Cameo romantique 110 g' where id = 'pos-18187' and name_en is null;
