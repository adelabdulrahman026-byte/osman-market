-- 20270230_product_names_54.sql
--
-- Product names, batch 54: the first 80 unnamed rows of «زيت للقلي», in id order.
-- The department is read as coalesce(category_override, category_id).
--
-- Same rules as batches 1 to 53. عباد and دوار شمس are both sunflower oil,
-- ذرة is corn oil, خليط is a blend, بكر is extra virgin, and the بديل الزيت
-- rows are the hair oil substitutes sold next to the cooking oil.
-- Every statement is guarded with "and name_en is null".
--
-- Safe to re-run.

update public.products set name_en = 'El Arish Original olive oil 250 g', name_fr = 'Huile d''olive El Arish Original 250 g' where id = 'pos-10917' and name_en is null;
update public.products set name_en = 'Premium blend oil 700 ml', name_fr = 'Huile mélange premium 700 ml' where id = 'pos-11' and name_en is null;
update public.products set name_en = 'Aloe oil', name_fr = 'Huile d''aloe vera' where id = 'pos-11071' and name_en is null;
update public.products set name_en = 'El Arish Original olive oil 500 g', name_fr = 'Huile d''olive El Arish Original 500 g' where id = 'pos-11097' and name_en is null;
update public.products set name_en = 'Rose oil', name_fr = 'Huile de rose' where id = 'pos-11134' and name_en is null;
update public.products set name_en = 'Mustard oil', name_fr = 'Huile de moutarde' where id = 'pos-11314' and name_en is null;
update public.products set name_en = 'Relisho olive oil 150 ml', name_fr = 'Huile d''olive Relisho 150 ml' where id = 'pos-11491' and name_en is null;
update public.products set name_en = 'El Aseel sunflower oil 700 ml', name_fr = 'Huile de tournesol El Aseel 700 ml' where id = 'pos-11675' and name_en is null;
update public.products set name_en = 'El Aseel sunflower oil 1.5 L', name_fr = 'Huile de tournesol El Aseel 1,5 L' where id = 'pos-11676' and name_en is null;
update public.products set name_en = 'El Aseel sunflower oil 2.25 L', name_fr = 'Huile de tournesol El Aseel 2,25 L' where id = 'pos-11677' and name_en is null;
update public.products set name_en = 'Relisho olive oil 250 ml', name_fr = 'Huile d''olive Relisho 250 ml' where id = 'pos-11876' and name_en is null;
update public.products set name_en = 'Fenugreek oil', name_fr = 'Huile de fenugrec' where id = 'pos-11952' and name_en is null;
update public.products set name_en = 'Crystal sunflower oil 5 L', name_fr = 'Huile de tournesol Crystal 5 L' where id = 'pos-12' and name_en is null;
update public.products set name_en = 'Orange oil', name_fr = 'Huile d''orange' where id = 'pos-12182' and name_en is null;
update public.products set name_en = 'Premium oil 2.5 L', name_fr = 'Huile premium 2,5 L' where id = 'pos-12968' and name_en is null;
update public.products set name_en = 'Crystal sunflower oil 1 L', name_fr = 'Huile de tournesol Crystal 1 L' where id = 'pos-12969' and name_en is null;
update public.products set name_en = 'Crystal corn oil 1 L', name_fr = 'Huile de maïs Crystal 1 L' where id = 'pos-12970' and name_en is null;
update public.products set name_en = 'Crystal sunflower oil 1.6 L', name_fr = 'Huile de tournesol Crystal 1,6 L' where id = 'pos-13' and name_en is null;
update public.products set name_en = 'El Arish Original olive oil 750 ml', name_fr = 'Huile d''olive El Arish Original 750 ml' where id = 'pos-13162' and name_en is null;
update public.products set name_en = 'Bopana black garlic oil mask 250 g', name_fr = 'Masque à l''huile d''ail noir Bopana 250 g' where id = 'pos-13717' and name_en is null;
update public.products set name_en = 'Afia sunflower oil 700 ml', name_fr = 'Huile de tournesol Afia 700 ml' where id = 'pos-14317' and name_en is null;
update public.products set name_en = 'Ar-Raheeq Al-Makhtum olive oil 140 ml', name_fr = 'Huile d''olive Ar-Raheeq Al-Makhtum 140 ml' where id = 'pos-14349' and name_en is null;
update public.products set name_en = 'Ar-Raheeq Al-Makhtum olive oil 280 ml', name_fr = 'Huile d''olive Ar-Raheeq Al-Makhtum 280 ml' where id = 'pos-14350' and name_en is null;
update public.products set name_en = 'Dove hand wash 500 ml with avocado oil', name_fr = 'Savon mains Dove 500 ml à l''huile d''avocat' where id = 'pos-14496' and name_en is null;
update public.products set name_en = 'Slate corn oil 2.25 L', name_fr = 'Huile de maïs Slate 2,25 L' where id = 'pos-14646' and name_en is null;
update public.products set name_en = 'Afia corn oil 1.6 L', name_fr = 'Huile de maïs Afia 1,6 L' where id = 'pos-14660' and name_en is null;
update public.products set name_en = 'El Sett Ghalia oil 1 L', name_fr = 'Huile El Sett Ghalia 1 L' where id = 'pos-14661' and name_en is null;
update public.products set name_en = 'Crystal corn oil 1.6 L', name_fr = 'Huile de maïs Crystal 1,6 L' where id = 'pos-15' and name_en is null;
update public.products set name_en = 'Egyptian camphor oil 30 ml', name_fr = 'Huile de camphre égyptienne 30 ml' where id = 'pos-15156' and name_en is null;
update public.products set name_en = 'El Tahhan olive oil 250 ml', name_fr = 'Huile d''olive El Tahhan 250 ml' where id = 'pos-15215' and name_en is null;
update public.products set name_en = 'Dubela olive oil 150 ml', name_fr = 'Huile d''olive Dubela 150 ml' where id = 'pos-15390' and name_en is null;
update public.products set name_en = 'Mastic oil', name_fr = 'Huile de mastic' where id = 'pos-15529' and name_en is null;
update public.products set name_en = 'Natural onion oil', name_fr = 'Huile d''oignon naturelle' where id = 'pos-15530' and name_en is null;
update public.products set name_en = 'Hala sunflower oil 700 ml', name_fr = 'Huile de tournesol Hala 700 ml' where id = 'pos-15657' and name_en is null;
update public.products set name_en = 'RS olive oil 250 ml', name_fr = 'Huile d''olive RS 250 ml' where id = 'pos-15811' and name_en is null;
update public.products set name_en = 'RS olive oil 500 ml', name_fr = 'Huile d''olive RS 500 ml' where id = 'pos-15812' and name_en is null;
update public.products set name_en = 'Crystal corn oil 2.2 L', name_fr = 'Huile de maïs Crystal 2,2 L' where id = 'pos-16' and name_en is null;
update public.products set name_en = 'Liquorice oil', name_fr = 'Huile de réglisse' where id = 'pos-16183' and name_en is null;
update public.products set name_en = 'El Hawag avocado oil 30 ml', name_fr = 'Huile d''avocat El Hawag 30 ml' where id = 'pos-16312' and name_en is null;
update public.products set name_en = 'Slate sunflower oil 2.1 L', name_fr = 'Huile de tournesol Slate 2,1 L' where id = 'pos-16351' and name_en is null;
update public.products set name_en = 'IMR olive oil 500 ml + 250 ml free', name_fr = 'Huile d''olive IMR 500 ml + 250 ml gratuits' where id = 'pos-16673' and name_en is null;
update public.products set name_en = 'El Sett Ghalia oil 600 ml', name_fr = 'Huile El Sett Ghalia 600 ml' where id = 'pos-16740' and name_en is null;
update public.products set name_en = 'Hanady blend oil 2.1 L', name_fr = 'Huile mélange Hanady 2,1 L' where id = 'pos-16789' and name_en is null;
update public.products set name_en = 'Crystal corn oil 3.5 L', name_fr = 'Huile de maïs Crystal 3,5 L' where id = 'pos-17' and name_en is null;
update public.products set name_en = 'Premium oil 4.5 L', name_fr = 'Huile premium 4,5 L' where id = 'pos-17309' and name_en is null;
update public.products set name_en = 'Massage oil blend', name_fr = 'Mélange d''huiles de massage' where id = 'pos-17381' and name_en is null;
update public.products set name_en = 'Afia sunflower oil 4.5 L', name_fr = 'Huile de tournesol Afia 4,5 L' where id = 'pos-18089' and name_en is null;
update public.products set name_en = 'Pantene royal care hair oil substitute 275 ml', name_fr = 'Substitut d''huile capillaire Pantene soin royal 275 ml' where id = 'pos-18150' and name_en is null;
update public.products set name_en = 'L''Oréal Elseve rich jojoba oil 400 ml', name_fr = 'Huile de jojoba riche L''Oréal Elseve 400 ml' where id = 'pos-18240' and name_en is null;
update public.products set name_en = 'Afia corn oil 2.2 L', name_fr = 'Huile de maïs Afia 2,2 L' where id = 'pos-1854' and name_en is null;
update public.products set name_en = 'Afia corn oil Plus 2.2 L', name_fr = 'Huile de maïs Afia Plus 2,2 L' where id = 'pos-1855' and name_en is null;
update public.products set name_en = 'Afia sunflower oil 2.2 L', name_fr = 'Huile de tournesol Afia 2,2 L' where id = 'pos-1856' and name_en is null;
update public.products set name_en = 'Premier olive oil 165 ml', name_fr = 'Huile d''olive Premier 165 ml' where id = 'pos-18572' and name_en is null;
update public.products set name_en = 'Helwa blend oil 2.25 L', name_fr = 'Huile mélange Helwa 2,25 L' where id = 'pos-1860' and name_en is null;
update public.products set name_en = 'Helwa blend oil 4.5 L', name_fr = 'Huile mélange Helwa 4,5 L' where id = 'pos-1861' and name_en is null;
update public.products set name_en = 'Helwa oil 700 ml', name_fr = 'Huile Helwa 700 ml' where id = 'pos-1862' and name_en is null;
update public.products set name_en = 'Afia corn oil 700 ml', name_fr = 'Huile de maïs Afia 700 ml' where id = 'pos-1867' and name_en is null;
update public.products set name_en = 'Afia sunflower oil 700 ml', name_fr = 'Huile de tournesol Afia 700 ml' where id = 'pos-1868' and name_en is null;
update public.products set name_en = 'Afia corn oil Plus 700 ml', name_fr = 'Huile de maïs Afia Plus 700 ml' where id = 'pos-1869' and name_en is null;
update public.products set name_en = 'Slate sunflower oil 675 ml', name_fr = 'Huile de tournesol Slate 675 ml' where id = 'pos-1870' and name_en is null;
update public.products set name_en = 'Sun Silk hair oil 250 ml, anti hair fall', name_fr = 'Huile capillaire Sun Silk 250 ml, anti-chute' where id = 'pos-18936' and name_en is null;
update public.products set name_en = 'Dove hand wash 500 ml with coconut oil', name_fr = 'Savon mains Dove 500 ml à l''huile de coco' where id = 'pos-19087' and name_en is null;
update public.products set name_en = 'Bopana coconut oil hair mask 500 g', name_fr = 'Masque capillaire à l''huile de coco Bopana 500 g' where id = 'pos-19239' and name_en is null;
update public.products set name_en = 'Bopana argan oil mask 250 g', name_fr = 'Masque à l''huile d''argan Bopana 250 g' where id = 'pos-19240' and name_en is null;
update public.products set name_en = 'Pantene hair oil substitute 180 ml', name_fr = 'Substitut d''huile capillaire Pantene 180 ml' where id = 'pos-19543' and name_en is null;
update public.products set name_en = 'Consol olive oil 250 ml', name_fr = 'Huile d''olive Consol 250 ml' where id = 'pos-19547' and name_en is null;
update public.products set name_en = 'Tayba Siwi olive oil 250 ml', name_fr = 'Huile d''olive Tayba Siwi 250 ml' where id = 'pos-19569' and name_en is null;
update public.products set name_en = 'Pantene silky and flowing hair oil substitute 180 ml', name_fr = 'Substitut d''huile capillaire Pantene soyeux 180 ml' where id = 'pos-19814' and name_en is null;
update public.products set name_en = 'Farmers olive oil 500 ml + 200 ml', name_fr = 'Huile d''olive Farmers 500 ml + 200 ml' where id = 'pos-19874' and name_en is null;
update public.products set name_en = 'Hala sunflower oil 5 L', name_fr = 'Huile de tournesol Hala 5 L' where id = 'pos-2620' and name_en is null;
update public.products set name_en = 'Hala sunflower oil 500 ml', name_fr = 'Huile de tournesol Hala 500 ml' where id = 'pos-2630' and name_en is null;
update public.products set name_en = 'Frying oil 700 ml', name_fr = 'Huile de friture 700 ml' where id = 'pos-2632' and name_en is null;
update public.products set name_en = 'Frying oil 1 L', name_fr = 'Huile de friture 1 L' where id = 'pos-2633' and name_en is null;
update public.products set name_en = 'Frying oil 2.1 L', name_fr = 'Huile de friture 2,1 L' where id = 'pos-2643' and name_en is null;
update public.products set name_en = 'Frying oil 4.5 L', name_fr = 'Huile de friture 4,5 L' where id = 'pos-2648' and name_en is null;
update public.products set name_en = 'Hala oil 2.25 L', name_fr = 'Huile Hala 2,25 L' where id = 'pos-2654' and name_en is null;
update public.products set name_en = 'Hala oil 1.5 L', name_fr = 'Huile Hala 1,5 L' where id = 'pos-2656' and name_en is null;
update public.products set name_en = 'Crystal sunflower oil 2.2 L', name_fr = 'Huile de tournesol Crystal 2,2 L' where id = 'pos-3400' and name_en is null;
update public.products set name_en = 'Sun Silk hair oil substitute 300 ml, anti split ends', name_fr = 'Substitut d''huile capillaire Sun Silk 300 ml, anti-fourches' where id = 'pos-4392' and name_en is null;
update public.products set name_en = 'Lemon oil', name_fr = 'Huile de citron' where id = 'pos-4737' and name_en is null;
