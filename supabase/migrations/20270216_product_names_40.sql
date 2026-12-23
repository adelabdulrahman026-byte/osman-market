-- 20270216_product_names_40.sql
--
-- Product names, batch 40: the first 80 unnamed rows of «بسكويت», in id order.
-- The department is read as coalesce(category_override, category_id), so a row
-- the office moved into biscuits is covered here and a row moved out is not.
--
-- Same rules as batches 1 to 39, including your rule from tonight: broken
-- Arabic gets a clean English name, terse or misspelled Arabic stays faithful.
-- A price inside the source name stays in the price column. Every statement is
-- guarded with "and name_en is null".
--
-- Safe to re-run.

update public.products set name_en = 'Oreo biscuit, 2 pieces', name_fr = 'Biscuit Oreo, 2 pièces' where id = 'pos-11326' and name_en is null;
update public.products set name_en = 'Hale biscuit, 3 pieces', name_fr = 'Biscuit Hale, 3 pièces' where id = 'pos-11408' and name_en is null;
update public.products set name_en = 'Ahlawy biscuit, small', name_fr = 'Biscuit Ahlawy, petit' where id = 'pos-11592' and name_en is null;
update public.products set name_en = 'Fun Day Bubo fish crackers 40 g', name_fr = 'Crackers poisson Fun Day Bubo 40 g' where id = 'pos-11862' and name_en is null;
update public.products set name_en = 'Fun Day salt crackers 40 g', name_fr = 'Crackers salés Fun Day 40 g' where id = 'pos-11863' and name_en is null;
update public.products set name_en = 'Biscuit, Munch Abanch butter flavour, 65 g', name_fr = 'Biscuit Munch Abanch saveur beurre 65 g' where id = 'pos-11998' and name_en is null;
update public.products set name_en = 'Biscreme Dio biscuit, 10 pieces, cocoa cream', name_fr = 'Biscuit Biscreme Dio, 10 pièces, crème cacao' where id = 'pos-12132' and name_en is null;
update public.products set name_en = 'Fun Day cheese crackers 40 g', name_fr = 'Crackers fromage Fun Day 40 g' where id = 'pos-12161' and name_en is null;
update public.products set name_en = 'Bisco Misr vanilla wafer biscuit, larger size', name_fr = 'Biscuit gaufrette vanille Bisco Misr, grand format' where id = 'pos-12204' and name_en is null;
update public.products set name_en = 'McVitie''s dark wheat chocolate biscuit', name_fr = 'Biscuit McVitie''s chocolat blé noir' where id = 'pos-1240' and name_en is null;
update public.products set name_en = 'McVitie''s plain wheat digestive biscuit', name_fr = 'Biscuit digestif McVitie''s blé nature' where id = 'pos-1246' and name_en is null;
update public.products set name_en = 'Bimbo Vision biscuit, single piece', name_fr = 'Biscuit Bimbo Vision, une pièce' where id = 'pos-12513' and name_en is null;
update public.products set name_en = 'Hale marshmallow biscuit, 4 pieces', name_fr = 'Biscuit guimauve Hale, 4 pièces' where id = 'pos-1254' and name_en is null;
update public.products set name_en = 'Ülker Finger biscuit 50 g, 9 pieces', name_fr = 'Biscuit Ülker Finger 50 g, 9 pièces' where id = 'pos-1258' and name_en is null;
update public.products set name_en = 'Fitness oats biscuit, apple and cinnamon', name_fr = 'Biscuit Fitness avoine, pomme et cannelle' where id = 'pos-12744' and name_en is null;
update public.products set name_en = 'Cocoa Lovers chocolate sandwich', name_fr = 'Sandwich chocolat Cocoa Lovers' where id = 'pos-1276' and name_en is null;
update public.products set name_en = 'Biscreme biscuit, 6 pieces', name_fr = 'Biscuit Biscreme, 6 pièces' where id = 'pos-13056' and name_en is null;
update public.products set name_en = 'Lambada covered biscuit', name_fr = 'Biscuit enrobé Lambada' where id = 'pos-13058' and name_en is null;
update public.products set name_en = 'Oreo family biscuit, 14 pieces', name_fr = 'Biscuit Oreo familial, 14 pièces' where id = 'pos-13176' and name_en is null;
update public.products set name_en = 'Oreo biscuit, 3 pieces', name_fr = 'Biscuit Oreo, 3 pièces' where id = 'pos-13277' and name_en is null;
update public.products set name_en = 'Cocoa Lovers wafer', name_fr = 'Gaufrette Cocoa Lovers' where id = 'pos-13452' and name_en is null;
update public.products set name_en = 'Ülker tea biscuit, 12 pieces', name_fr = 'Biscuit Ülker thé, 12 pièces' where id = 'pos-13495' and name_en is null;
update public.products set name_en = 'Blocks wafer', name_fr = 'Gaufrette Blocks' where id = 'pos-13496' and name_en is null;
update public.products set name_en = 'Blocks chocolate wafer', name_fr = 'Gaufrette chocolat Blocks' where id = 'pos-13497' and name_en is null;
update public.products set name_en = 'Max One biscuit filled with hazelnut cream 185 g', name_fr = 'Biscuit Max One fourré crème noisette 185 g' where id = 'pos-13576' and name_en is null;
update public.products set name_en = 'Golden Crispy wafer, 3 pieces', name_fr = 'Gaufrette Golden Crispy, 3 pièces' where id = 'pos-13630' and name_en is null;
update public.products set name_en = 'Bimbo stevia raisin biscuit, single piece', name_fr = 'Biscuit Bimbo stévia raisin, une pièce' where id = 'pos-13635' and name_en is null;
update public.products set name_en = 'Maxi One covered biscuit, 2 pieces', name_fr = 'Biscuit enrobé Maxi One, 2 pièces' where id = 'pos-13846' and name_en is null;
update public.products set name_en = 'Abu Auf letter-shaped biscuits, Atam', name_fr = 'Biscuits en forme de lettres Abu Auf, Atam' where id = 'pos-13882' and name_en is null;
update public.products set name_en = 'Lino oat biscuit 30 g, assorted flavours', name_fr = 'Biscuit avoine Lino 30 g, saveurs assorties' where id = 'pos-13913' and name_en is null;
update public.products set name_en = 'Blocks wafer biscuit 24 g, 8 pieces', name_fr = 'Biscuit gaufrette Blocks 24 g, 8 pièces' where id = 'pos-13994' and name_en is null;
update public.products set name_en = 'Torin Turkish wafer biscuit, Atam', name_fr = 'Biscuit gaufrette turc Torin, Atam' where id = 'pos-14219' and name_en is null;
update public.products set name_en = 'Coffee Joy biscuit', name_fr = 'Biscuit Coffee Joy' where id = 'pos-14220' and name_en is null;
update public.products set name_en = 'Ülker tea biscuit, 20 pieces', name_fr = 'Biscuit Ülker thé, 20 pièces' where id = 'pos-14464' and name_en is null;
update public.products set name_en = 'Taotao filled biscuit, 2 pieces', name_fr = 'Biscuit fourré Taotao, 2 pièces' where id = 'pos-14512' and name_en is null;
update public.products set name_en = '5x5 Gold wafer biscuit, 5 fingers', name_fr = 'Biscuit gaufrette 5x5 Gold, 5 doigts' where id = 'pos-14515' and name_en is null;
update public.products set name_en = 'Onero plain biscuit, 9 pieces', name_fr = 'Biscuit nature Onero, 9 pièces' where id = 'pos-14653' and name_en is null;
update public.products set name_en = 'Corona lantern, 7 pieces, biscuit and chocolate', name_fr = 'Lanterne Corona, 7 pièces, biscuit et chocolat' where id = 'pos-14706' and name_en is null;
update public.products set name_en = 'Fitness oats chocolate biscuit', name_fr = 'Biscuit Fitness avoine chocolat' where id = 'pos-14797' and name_en is null;
update public.products set name_en = 'Himto bar biscuit, single piece', name_fr = 'Biscuit barre Himto, une pièce' where id = 'pos-14846' and name_en is null;
update public.products set name_en = 'Hale biscuit, 5 pieces', name_fr = 'Biscuit Hale, 5 pièces' where id = 'pos-14911' and name_en is null;
update public.products set name_en = 'Blocks chocolate wafer, 8 pieces', name_fr = 'Gaufrette chocolat Blocks, 8 pièces' where id = 'pos-14963' and name_en is null;
update public.products set name_en = 'Lambada wafer, family', name_fr = 'Gaufrette Lambada, familial' where id = 'pos-14989' and name_en is null;
update public.products set name_en = 'Butter DO biscuit 185 g', name_fr = 'Biscuit Butter DO 185 g' where id = 'pos-15059' and name_en is null;
update public.products set name_en = 'Hamb Master Bite biscuit, single piece', name_fr = 'Biscuit Hamb Master Bite, une pièce' where id = 'pos-15061' and name_en is null;
update public.products set name_en = 'Bounty wafer 23 g', name_fr = 'Gaufrette Bounty 23 g' where id = 'pos-15085' and name_en is null;
update public.products set name_en = 'Oreo vanilla biscuit, 5 pieces', name_fr = 'Biscuit Oreo vanille, 5 pièces' where id = 'pos-15105' and name_en is null;
update public.products set name_en = 'Oreo biscuit, 8 pieces', name_fr = 'Biscuit Oreo, 8 pièces' where id = 'pos-15106' and name_en is null;
update public.products set name_en = 'Boreo biscuit, 8 pieces', name_fr = 'Biscuit Boreo, 8 pièces' where id = 'pos-15108' and name_en is null;
update public.products set name_en = 'Boreo biscuit, 5 pieces', name_fr = 'Biscuit Boreo, 5 pièces' where id = 'pos-15239' and name_en is null;
update public.products set name_en = 'Bounty wafer 11.7 g', name_fr = 'Gaufrette Bounty 11,7 g' where id = 'pos-15351' and name_en is null;
update public.products set name_en = 'El Bela white chocolate wafer', name_fr = 'Gaufrette chocolat blanc El Bela' where id = 'pos-15564' and name_en is null;
update public.products set name_en = 'El Bela white chocolate wafer', name_fr = 'Gaufrette chocolat blanc El Bela' where id = 'pos-15565' and name_en is null;
update public.products set name_en = 'Ahlawy biscuit', name_fr = 'Biscuit Ahlawy' where id = 'pos-15611' and name_en is null;
update public.products set name_en = 'Hello Panda imported biscuit 25 g', name_fr = 'Biscuit importé Hello Panda 25 g' where id = 'pos-15729' and name_en is null;
update public.products set name_en = 'Onero plain biscuit, 18 pieces', name_fr = 'Biscuit nature Onero, 18 pièces' where id = 'pos-15784' and name_en is null;
update public.products set name_en = 'Abu Auf date biscuit, 4 pieces', name_fr = 'Biscuit aux dattes Abu Auf, 4 pièces' where id = 'pos-15805' and name_en is null;
update public.products set name_en = 'El Tahhan date biscuit, 4 pieces', name_fr = 'Biscuit aux dattes El Tahhan, 4 pièces' where id = 'pos-15917' and name_en is null;
update public.products set name_en = 'Butter chocolate biscuit', name_fr = 'Biscuit beurre chocolat' where id = 'pos-15996' and name_en is null;
update public.products set name_en = 'Mandolin wafer biscuit 33 g', name_fr = 'Biscuit gaufrette Mandoline 33 g' where id = 'pos-16000' and name_en is null;
update public.products set name_en = 'Mandolin wafer 16 g', name_fr = 'Gaufrette Mandoline 16 g' where id = 'pos-16001' and name_en is null;
update public.products set name_en = 'Biscreme tiramisu biscuit, 8 pieces', name_fr = 'Biscuit Biscreme tiramisu, 8 pièces' where id = 'pos-16021' and name_en is null;
update public.products set name_en = 'Biscreme cocoa filled biscuit, 9 + 2 pieces', name_fr = 'Biscuit Biscreme fourré cacao, 9 + 2 pièces' where id = 'pos-16174' and name_en is null;
update public.products set name_en = 'Blocks Max plain biscuit, 24 pieces', name_fr = 'Biscuit nature Blocks Max, 24 pièces' where id = 'pos-16292' and name_en is null;
update public.products set name_en = 'Ahlawy chocolate biscuit', name_fr = 'Biscuit chocolat Ahlawy' where id = 'pos-16313' and name_en is null;
update public.products set name_en = 'Friska vegetarian wafer biscuit, 10 pieces', name_fr = 'Biscuit gaufrette végétal Friska, 10 pièces' where id = 'pos-16357' and name_en is null;
update public.products set name_en = 'Nice sugar and coconut biscuit', name_fr = 'Biscuit sucre et coco Nice' where id = 'pos-16362' and name_en is null;
update public.products set name_en = 'El Shamadan chocolate wafer, large', name_fr = 'Gaufrette chocolat El Shamadan, grande' where id = 'pos-16407' and name_en is null;
update public.products set name_en = 'Biscreme tiramisu biscuit, 6 pieces', name_fr = 'Biscuit Biscreme tiramisu, 6 pièces' where id = 'pos-16417' and name_en is null;
update public.products set name_en = 'Biscreme caramel biscuit, 6 pieces', name_fr = 'Biscuit Biscreme caramel, 6 pièces' where id = 'pos-16495' and name_en is null;
update public.products set name_en = 'Biscreme cinnamon flavour biscuit, 6 pieces', name_fr = 'Biscuit Biscreme saveur cannelle, 6 pièces' where id = 'pos-16496' and name_en is null;
update public.products set name_en = 'Loker vanilla wafer 25 g', name_fr = 'Gaufrette vanille Loker 25 g' where id = 'pos-16504' and name_en is null;
update public.products set name_en = 'Healthy Meal kleija biscuit with cardamom 70 g', name_fr = 'Biscuit kleija Healthy Meal à la cardamome 70 g' where id = 'pos-16618' and name_en is null;
update public.products set name_en = 'Healthy Meal bran kleija biscuit 70 g', name_fr = 'Biscuit kleija au son Healthy Meal 70 g' where id = 'pos-16619' and name_en is null;
update public.products set name_en = 'Lambada Daddy sandwich', name_fr = 'Sandwich Lambada Daddy' where id = 'pos-16666' and name_en is null;
update public.products set name_en = 'Lambada strawberry wafer', name_fr = 'Gaufrette fraise Lambada' where id = 'pos-16667' and name_en is null;
update public.products set name_en = 'Lambada coconut wafer', name_fr = 'Gaufrette coco Lambada' where id = 'pos-16668' and name_en is null;
update public.products set name_en = 'Lambada biscuit, large', name_fr = 'Biscuit Lambada, grand' where id = 'pos-16669' and name_en is null;
update public.products set name_en = 'Lambada sugar biscuit', name_fr = 'Biscuit au sucre Lambada' where id = 'pos-16670' and name_en is null;
update public.products set name_en = 'Loker chocolate cream wafer 30 g', name_fr = 'Gaufrette crème chocolat Loker 30 g' where id = 'pos-16684' and name_en is null;
