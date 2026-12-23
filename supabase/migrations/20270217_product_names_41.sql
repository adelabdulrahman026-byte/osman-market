-- 20270217_product_names_41.sql
--
-- Product names, batch 41: the next 80 unnamed rows of «بسكويت», in id order.
-- Same department reading as batch 40, coalesce(category_override, category_id).
--
-- Same rules as batches 1 to 40. Every statement is guarded with
-- "and name_en is null", so a hand correction is never overwritten.
--
-- Safe to re-run.

update public.products set name_en = 'OG chocolate wafer, large', name_fr = 'Gaufrette chocolat OG, grande' where id = 'pos-16723' and name_en is null;
update public.products set name_en = 'Bimbo King', name_fr = 'Bimbo King' where id = 'pos-16848' and name_en is null;
update public.products set name_en = 'Oreo biscuit 2+1, 24 g', name_fr = 'Biscuit Oreo 2+1, 24 g' where id = 'pos-16949' and name_en is null;
update public.products set name_en = 'Oreo chocolate cream biscuit, 5+1 pieces', name_fr = 'Biscuit Oreo crème chocolat, 5+1 pièces' where id = 'pos-16950' and name_en is null;
update public.products set name_en = 'Oreo cocoa biscuit, 8+2 pieces', name_fr = 'Biscuit Oreo cacao, 8+2 pièces' where id = 'pos-16951' and name_en is null;
update public.products set name_en = 'Oreo hazelnut biscuit, 5+1', name_fr = 'Biscuit Oreo noisette, 5+1' where id = 'pos-16960' and name_en is null;
update public.products set name_en = 'Bimbo Max Gold biscuit, 3 pieces', name_fr = 'Biscuit Bimbo Max Gold, 3 pièces' where id = 'pos-16982' and name_en is null;
update public.products set name_en = 'Pletos chocolate biscuit', name_fr = 'Biscuit chocolat Pletos' where id = 'pos-17044' and name_en is null;
update public.products set name_en = 'Friska Square chocolate wafer', name_fr = 'Gaufrette chocolat Friska Square' where id = 'pos-17130' and name_en is null;
update public.products set name_en = 'Latte plain biscuit, family', name_fr = 'Biscuit nature Latte, familial' where id = 'pos-17155' and name_en is null;
update public.products set name_en = 'Bimbo berry yoghurt biscuit', name_fr = 'Biscuit Bimbo yaourt fruits rouges' where id = 'pos-17160' and name_en is null;
update public.products set name_en = 'Dedos hazelnut wafer, 4 fingers', name_fr = 'Gaufrette noisette Dedos, 4 doigts' where id = 'pos-17200' and name_en is null;
update public.products set name_en = 'Lux biscuit, 18 pieces', name_fr = 'Biscuit Lux, 18 pièces' where id = 'pos-17206' and name_en is null;
update public.products set name_en = 'Boreo biscuit, 6 pieces', name_fr = 'Biscuit Boreo, 6 pièces' where id = 'pos-1728' and name_en is null;
update public.products set name_en = 'Munch Abanch plain biscuit 500 g', name_fr = 'Biscuit nature Munch Abanch 500 g' where id = 'pos-17286' and name_en is null;
update public.products set name_en = 'Ion chocolate wafer biscuit 38 g', name_fr = 'Biscuit gaufrette chocolat Ion 38 g' where id = 'pos-17315' and name_en is null;
update public.products set name_en = 'Bisco Misr chocolate wafer, 6 pieces', name_fr = 'Gaufrette chocolat Bisco Misr, 6 pièces' where id = 'pos-17353' and name_en is null;
update public.products set name_en = 'Bisco Misr strawberry wafer, 6 pieces', name_fr = 'Gaufrette fraise Bisco Misr, 6 pièces' where id = 'pos-17354' and name_en is null;
update public.products set name_en = 'Ahlawy Star chocolate biscuit, 8 pieces', name_fr = 'Biscuit chocolat Ahlawy Star, 8 pièces' where id = 'pos-17378' and name_en is null;
update public.products set name_en = 'Oreo vanilla biscuit, 8+2 pieces', name_fr = 'Biscuit Oreo vanille, 8+2 pièces' where id = 'pos-17583' and name_en is null;
update public.products set name_en = 'Oreo vanilla biscuit, 5+1 pieces', name_fr = 'Biscuit Oreo vanille, 5+1 pièces' where id = 'pos-17584' and name_en is null;
update public.products set name_en = 'Molto King 124 g, biscuit spread and cream', name_fr = 'Molto King 124 g, biscuit à tartiner et crème' where id = 'pos-17677' and name_en is null;
update public.products set name_en = 'Blocks vanilla wafer biscuit 24 g', name_fr = 'Biscuit gaufrette vanille Blocks 24 g' where id = 'pos-17775' and name_en is null;
update public.products set name_en = 'Bimbo oats biscuit, single piece', name_fr = 'Biscuit Bimbo avoine, une pièce' where id = 'pos-17780' and name_en is null;
update public.products set name_en = 'Bimbo oats and raisin biscuit, single piece', name_fr = 'Biscuit Bimbo avoine et raisin, une pièce' where id = 'pos-17781' and name_en is null;
update public.products set name_en = 'Bimbo cocoa and hazelnut cream biscuit 40 g, single piece', name_fr = 'Biscuit Bimbo crème cacao et noisette 40 g, une pièce' where id = 'pos-17782' and name_en is null;
update public.products set name_en = 'Bimbo Choco Max cocoa 40 g', name_fr = 'Bimbo Choco Max cacao 40 g' where id = 'pos-17783' and name_en is null;
update public.products set name_en = 'Bimbo Gold biscuit 40 g, single piece', name_fr = 'Biscuit Bimbo Gold 40 g, une pièce' where id = 'pos-17784' and name_en is null;
update public.products set name_en = 'Bimbo matcha and coconut biscuit, single piece', name_fr = 'Biscuit Bimbo matcha et coco, une pièce' where id = 'pos-17785' and name_en is null;
update public.products set name_en = 'Bimbo stevia oats biscuit, single piece', name_fr = 'Biscuit Bimbo avoine stévia, une pièce' where id = 'pos-17793' and name_en is null;
update public.products set name_en = 'Tock salt biscuit 23 g', name_fr = 'Biscuit Tock sel 23 g' where id = 'pos-17794' and name_en is null;
update public.products set name_en = 'Tock cheese biscuit 23 g', name_fr = 'Biscuit Tock fromage 23 g' where id = 'pos-17795' and name_en is null;
update public.products set name_en = 'Dedos wafer fingers biscuit', name_fr = 'Biscuit gaufrette doigts Dedos' where id = 'pos-17797' and name_en is null;
update public.products set name_en = 'Friska block, single piece, biscuit spread', name_fr = 'Bloc Friska, une pièce, pâte de biscuit' where id = 'pos-17801' and name_en is null;
update public.products set name_en = 'Fitness biscuit 30 g, oats and whole grains', name_fr = 'Biscuit Fitness 30 g, avoine et céréales complètes' where id = 'pos-17805' and name_en is null;
update public.products set name_en = 'Coco Lover biscuit, 6 pieces, hazelnut cream', name_fr = 'Biscuit Coco Lover, 6 pièces, crème noisette' where id = 'pos-17809' and name_en is null;
update public.products set name_en = 'Lambada 5x chocolate wafer biscuit', name_fr = 'Biscuit gaufrette chocolat Lambada 5x' where id = 'pos-17810' and name_en is null;
update public.products set name_en = 'Lambada 5x chocolate pyramids biscuit', name_fr = 'Biscuit pyramides chocolat Lambada 5x' where id = 'pos-17811' and name_en is null;
update public.products set name_en = 'Lambada 5x coconut wafer biscuit', name_fr = 'Biscuit gaufrette coco Lambada 5x' where id = 'pos-17812' and name_en is null;
update public.products set name_en = 'Lambada 5x chocolate and hazelnut wafer biscuit', name_fr = 'Biscuit gaufrette chocolat noisette Lambada 5x' where id = 'pos-17813' and name_en is null;
update public.products set name_en = 'Lambada flat wafer biscuit', name_fr = 'Biscuit gaufrette plat Lambada' where id = 'pos-17814' and name_en is null;
update public.products set name_en = 'Lambada 5x chocolate hazelnut pyramids biscuit', name_fr = 'Biscuit pyramides chocolat noisette Lambada 5x' where id = 'pos-17815' and name_en is null;
update public.products set name_en = 'Lambada dark chocolate wafer', name_fr = 'Gaufrette chocolat noir Lambada' where id = 'pos-17816' and name_en is null;
update public.products set name_en = 'Lambada covered wafer biscuit with coconut', name_fr = 'Biscuit gaufrette enrobé coco Lambada' where id = 'pos-17818' and name_en is null;
update public.products set name_en = 'Lambada covered chocolate biscuit', name_fr = 'Biscuit enrobé chocolat Lambada' where id = 'pos-17819' and name_en is null;
update public.products set name_en = 'Lambada chocolate covered sandwich', name_fr = 'Sandwich enrobé chocolat Lambada' where id = 'pos-17820' and name_en is null;
update public.products set name_en = 'McVitie''s golden oats biscuit 24 g', name_fr = 'Biscuit avoine dorée McVitie''s 24 g' where id = 'pos-17821' and name_en is null;
update public.products set name_en = 'Pletos white chocolate biscuit', name_fr = 'Biscuit chocolat blanc Pletos' where id = 'pos-17873' and name_en is null;
update public.products set name_en = 'Pletos coffee biscuit', name_fr = 'Biscuit café Pletos' where id = 'pos-17874' and name_en is null;
update public.products set name_en = 'Corona Manchi vanilla wafer, 4 pieces', name_fr = 'Gaufrette vanille Corona Manchi, 4 pièces' where id = 'pos-17882' and name_en is null;
update public.products set name_en = 'Corona Manchi cocoa vegetarian wafer, 4 pieces', name_fr = 'Gaufrette cacao végétale Corona Manchi, 4 pièces' where id = 'pos-17883' and name_en is null;
update public.products set name_en = 'Biscreme Dio biscuit, 4 pieces, cocoa cream', name_fr = 'Biscuit Biscreme Dio, 4 pièces, crème cacao' where id = 'pos-17928' and name_en is null;
update public.products set name_en = 'Lux plain biscuit, 12 pieces', name_fr = 'Biscuit nature Lux, 12 pièces' where id = 'pos-17929' and name_en is null;
update public.products set name_en = 'Fun Day salt crackers 40 g', name_fr = 'Crackers salés Fun Day 40 g' where id = 'pos-18216' and name_en is null;
update public.products set name_en = 'Hale marshmallow biscuit, 3 pieces', name_fr = 'Biscuit guimauve Hale, 3 pièces' where id = 'pos-18234' and name_en is null;
update public.products set name_en = 'Abu Auf cheese biscuit 80 g', name_fr = 'Biscuit au fromage Abu Auf 80 g' where id = 'pos-18338' and name_en is null;
update public.products set name_en = 'Mari vegetarian plain biscuit, 20 pieces', name_fr = 'Biscuit nature Mari végétal, 20 pièces' where id = 'pos-18366' and name_en is null;
update public.products set name_en = 'Abu Auf fish-shaped biscuit 80 g, salt flavour', name_fr = 'Biscuit en forme de poisson Abu Auf 80 g, saveur sel' where id = 'pos-18413' and name_en is null;
update public.products set name_en = 'Onero Choco Lava white chocolate biscuit, 3 pieces', name_fr = 'Biscuit chocolat blanc Onero Choco Lava, 3 pièces' where id = 'pos-18414' and name_en is null;
update public.products set name_en = 'Lux plain biscuit, 8 pieces', name_fr = 'Biscuit nature Lux, 8 pièces' where id = 'pos-18417' and name_en is null;
update public.products set name_en = 'Todo brownie cake, biscuit spread', name_fr = 'Cake brownie Todo, pâte de biscuit' where id = 'pos-18420' and name_en is null;
update public.products set name_en = 'Biscreme biscuit 6+2', name_fr = 'Biscuit Biscreme 6+2' where id = 'pos-18493' and name_en is null;
update public.products set name_en = 'Biscreme Dio biscuit 6+2', name_fr = 'Biscuit Biscreme Dio 6+2' where id = 'pos-18494' and name_en is null;
update public.products set name_en = 'Biscreme Dio biscuit 3+1', name_fr = 'Biscuit Biscreme Dio 3+1' where id = 'pos-18495' and name_en is null;
update public.products set name_en = 'El Shamadan white chocolate wafer, large', name_fr = 'Gaufrette chocolat blanc El Shamadan, grande' where id = 'pos-18501' and name_en is null;
update public.products set name_en = 'Corona Manchi coconut wafer, 4 pieces', name_fr = 'Gaufrette coco Corona Manchi, 4 pièces' where id = 'pos-18511' and name_en is null;
update public.products set name_en = 'Corona Manchi hazelnut wafer, 4 pieces', name_fr = 'Gaufrette noisette Corona Manchi, 4 pièces' where id = 'pos-18512' and name_en is null;
update public.products set name_en = 'Rich Bake milk biscuit', name_fr = 'Biscuit au lait Rich Bake' where id = 'pos-18607' and name_en is null;
update public.products set name_en = 'Rich Bake coconut biscuit', name_fr = 'Biscuit coco Rich Bake' where id = 'pos-18608' and name_en is null;
update public.products set name_en = 'Abu Auf wafer biscuit filled with chocolate', name_fr = 'Biscuit gaufrette Abu Auf fourré chocolat' where id = 'pos-18623' and name_en is null;
update public.products set name_en = 'Abu Auf wafer biscuit filled with hazelnut cream', name_fr = 'Biscuit gaufrette Abu Auf fourré crème noisette' where id = 'pos-18624' and name_en is null;
update public.products set name_en = 'Lambada wafer mix, coconut and chocolate', name_fr = 'Gaufrette Lambada mix coco et chocolat' where id = 'pos-19049' and name_en is null;
update public.products set name_en = 'Lambada chocolate and halawa mix', name_fr = 'Mix chocolat et halawa Lambada' where id = 'pos-19050' and name_en is null;
update public.products set name_en = 'Lambada wafer filled with strawberry cream', name_fr = 'Gaufrette Lambada fourrée crème fraise' where id = 'pos-19051' and name_en is null;
update public.products set name_en = 'Lambada vanilla cream wafer', name_fr = 'Gaufrette crème vanille Lambada' where id = 'pos-19052' and name_en is null;
update public.products set name_en = 'Latte tea biscuit', name_fr = 'Biscuit thé Latte' where id = 'pos-19053' and name_en is null;
update public.products set name_en = 'Munch Abanch plain biscuit 24 g, with cinnamon', name_fr = 'Biscuit nature Munch Abanch 24 g, à la cannelle' where id = 'pos-19058' and name_en is null;
update public.products set name_en = 'Hale marshmallow biscuit, 6 pieces, cocoa covered', name_fr = 'Biscuit guimauve Hale, 6 pièces, enrobé cacao' where id = 'pos-19059' and name_en is null;
update public.products set name_en = 'OG chocolate biscuit, 3 pieces', name_fr = 'Biscuit chocolat OG, 3 pièces' where id = 'pos-19336' and name_en is null;
update public.products set name_en = 'Rich Bake plain coconut biscuit', name_fr = 'Biscuit nature coco Rich Bake' where id = 'pos-19381' and name_en is null;
