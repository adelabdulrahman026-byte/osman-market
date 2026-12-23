-- 20270218_product_names_42.sql
--
-- Product names, batch 42: the last 63 unnamed rows of «بسكويت», in id order.
-- With batches 40 and 41 that closes the department: 223 rows, read as
-- coalesce(category_override, category_id).
--
-- pos-19759 carries a campaign in its till name, BACK TO SCHOOL. That is part
-- of what he is selling on that row, so it stays in the English and French.
--
-- Safe to re-run.

update public.products set name_en = 'Onero orange biscuit', name_fr = 'Biscuit Onero orange' where id = 'pos-19434' and name_en is null;
update public.products set name_en = 'Munch Abanch coffee flavour biscuit 42 g', name_fr = 'Biscuit Munch Abanch saveur café 42 g' where id = 'pos-19444' and name_en is null;
update public.products set name_en = 'Rich Bake butter biscuit', name_fr = 'Biscuit au beurre Rich Bake' where id = 'pos-19452' and name_en is null;
update public.products set name_en = 'Mandolin chocolate biscuit 30 g', name_fr = 'Biscuit chocolat Mandoline 30 g' where id = 'pos-19531' and name_en is null;
update public.products set name_en = 'Osmo chocolate filled biscuit 40 g', name_fr = 'Biscuit Osmo fourré chocolat 40 g' where id = 'pos-19535' and name_en is null;
update public.products set name_en = 'Carmelina strawberry wafer 55 g', name_fr = 'Gaufrette Carmelina fraise 55 g' where id = 'pos-19536' and name_en is null;
update public.products set name_en = 'Carmelina pistachio wafer 55 g', name_fr = 'Gaufrette Carmelina pistache 55 g' where id = 'pos-19537' and name_en is null;
update public.products set name_en = 'Carmelina chocolate wafer 55 g', name_fr = 'Gaufrette Carmelina chocolat 55 g' where id = 'pos-19538' and name_en is null;
update public.products set name_en = 'Rich Bake orange biscuit, 12 pieces', name_fr = 'Biscuit orange Rich Bake, 12 pièces' where id = 'pos-19623' and name_en is null;
update public.products set name_en = 'Fitness oats biscuit with honey', name_fr = 'Biscuit Fitness avoine au miel' where id = 'pos-19624' and name_en is null;
update public.products set name_en = 'Dato ajwa date biscuit, 4 pieces', name_fr = 'Biscuit Dato aux dattes ajwa, 4 pièces' where id = 'pos-19661' and name_en is null;
update public.products set name_en = 'HD El Shamadan chocolate wafer', name_fr = 'Gaufrette chocolat HD El Shamadan' where id = 'pos-19664' and name_en is null;
update public.products set name_en = 'OG Fekka biscuit', name_fr = 'Biscuit OG Fekka' where id = 'pos-19740' and name_en is null;
update public.products set name_en = 'OG plain mango biscuit', name_fr = 'Biscuit nature mangue OG' where id = 'pos-19741' and name_en is null;
update public.products set name_en = 'Boreo biscuit 30 g', name_fr = 'Biscuit Boreo 30 g' where id = 'pos-19750' and name_en is null;
update public.products set name_en = 'Cadbury double chocolate biscuit 17 g', name_fr = 'Biscuit Cadbury double chocolat 17 g' where id = 'pos-19751' and name_en is null;
update public.products set name_en = 'Corona Manchi wafer, 12-pack offer, Back to School', name_fr = 'Gaufrette Corona Manchi, offre 12 paquets, Back to School' where id = 'pos-19759' and name_en is null;
update public.products set name_en = 'Oreo Marvel blue biscuit', name_fr = 'Biscuit Oreo Marvel bleu' where id = 'pos-19787' and name_en is null;
update public.products set name_en = 'Oreo biscuit, 9 pieces', name_fr = 'Biscuit Oreo, 9 pièces' where id = 'pos-20014' and name_en is null;
update public.products set name_en = 'Blizo cookies and cream biscuit', name_fr = 'Biscuit Blizo cookies and cream' where id = 'pos-20016' and name_en is null;
update public.products set name_en = 'Blizo Gold peanut butter biscuit', name_fr = 'Biscuit Blizo Gold beurre de cacahuète' where id = 'pos-20017' and name_en is null;
update public.products set name_en = 'Blizo Gold Crispy biscuit', name_fr = 'Biscuit Blizo Gold Crispy' where id = 'pos-20018' and name_en is null;
update public.products set name_en = 'Blizo peanut biscuit', name_fr = 'Biscuit Blizo cacahuète' where id = 'pos-20019' and name_en is null;
update public.products set name_en = 'Blizo coffee biscuit', name_fr = 'Biscuit Blizo café' where id = 'pos-20020' and name_en is null;
update public.products set name_en = 'Blizo caramel and chocolate biscuit', name_fr = 'Biscuit Blizo caramel et chocolat' where id = 'pos-20021' and name_en is null;
update public.products set name_en = 'Magic Fingers wafer filled with hazelnut cream, chocolate covered', name_fr = 'Gaufrette Magic Fingers fourrée crème noisette, enrobée chocolat' where id = 'pos-20023' and name_en is null;
update public.products set name_en = 'Magic Fingers wafer filled with hazelnut cream', name_fr = 'Gaufrette Magic Fingers fourrée crème noisette' where id = 'pos-20024' and name_en is null;
update public.products set name_en = 'Magic Fingers wafer filled with orange cream', name_fr = 'Gaufrette Magic Fingers fourrée crème orange' where id = 'pos-20025' and name_en is null;
update public.products set name_en = 'Magic Fingers wafer filled with chocolate cream', name_fr = 'Gaufrette Magic Fingers fourrée crème chocolat' where id = 'pos-20026' and name_en is null;
update public.products set name_en = 'Magic Fingers cocoa wafer filled with chocolate cream', name_fr = 'Gaufrette cacao Magic Fingers fourrée crème chocolat' where id = 'pos-20027' and name_en is null;
update public.products set name_en = 'Magic Fingers wafer filled with chocolate cream, chocolate covered', name_fr = 'Gaufrette Magic Fingers fourrée crème chocolat, enrobée chocolat' where id = 'pos-20028' and name_en is null;
update public.products set name_en = 'Magic Fingers wafer filled with strawberry cream', name_fr = 'Gaufrette Magic Fingers fourrée crème fraise' where id = 'pos-20029' and name_en is null;
update public.products set name_en = 'Break Tiffany wafer, large, 28 g', name_fr = 'Gaufrette Break Tiffany, grande, 28 g' where id = 'pos-20047' and name_en is null;
update public.products set name_en = 'Lambada More pyramid', name_fr = 'Pyramide More Lambada' where id = 'pos-20117' and name_en is null;
update public.products set name_en = 'Wafers vanilla wafer biscuit', name_fr = 'Biscuit gaufrette Wafers vanille' where id = 'pos-20214' and name_en is null;
update public.products set name_en = 'Wafers cherry wafer biscuit', name_fr = 'Biscuit gaufrette Wafers cerise' where id = 'pos-20215' and name_en is null;
update public.products set name_en = 'Wafers chocolate wafer biscuit', name_fr = 'Biscuit gaufrette Wafers chocolat' where id = 'pos-20216' and name_en is null;
update public.products set name_en = 'Wafers strawberry wafer biscuit', name_fr = 'Biscuit gaufrette Wafers fraise' where id = 'pos-20217' and name_en is null;
update public.products set name_en = 'Friska Crispy wafer, single piece', name_fr = 'Gaufrette Friska Crispy, une pièce' where id = 'pos-20234' and name_en is null;
update public.products set name_en = 'Friska Crispy peanut wafer, single piece', name_fr = 'Gaufrette Friska Crispy cacahuète, une pièce' where id = 'pos-20235' and name_en is null;
update public.products set name_en = 'HD El Shamadan hazelnut wafer', name_fr = 'Gaufrette noisette HD El Shamadan' where id = 'pos-20290' and name_en is null;
update public.products set name_en = 'HD El Shamadan vanilla wafer', name_fr = 'Gaufrette vanille HD El Shamadan' where id = 'pos-20291' and name_en is null;
update public.products set name_en = 'HD El Shamadan dark chocolate wafer', name_fr = 'Gaufrette chocolat noir HD El Shamadan' where id = 'pos-20292' and name_en is null;
update public.products set name_en = 'Loker hazelnut wafer 30 g', name_fr = 'Gaufrette noisette Loker 30 g' where id = 'pos-2815' and name_en is null;
update public.products set name_en = 'Loker milk wafer 30 g', name_fr = 'Gaufrette lait Loker 30 g' where id = 'pos-2818' and name_en is null;
update public.products set name_en = 'El Shamadan Nawaem plain biscuit', name_fr = 'Biscuit nature El Shamadan Nawaem' where id = 'pos-3768' and name_en is null;
update public.products set name_en = 'El Shamadan Ghost biscuit', name_fr = 'Biscuit El Shamadan Ghost' where id = 'pos-3771' and name_en is null;
update public.products set name_en = 'Katakito Mini biscuit', name_fr = 'Biscuit Katakito Mini' where id = 'pos-3772' and name_en is null;
update public.products set name_en = 'Katakito chocolate biscuit, 1 piece', name_fr = 'Biscuit Katakito chocolat, 1 pièce' where id = 'pos-3773' and name_en is null;
update public.products set name_en = 'Piscato Shorty biscuit', name_fr = 'Biscuit Piscato Shorty' where id = 'pos-3917' and name_en is null;
update public.products set name_en = 'Piscato Chateau biscuit', name_fr = 'Biscuit Piscato Chateau' where id = 'pos-3918' and name_en is null;
update public.products set name_en = 'Piscato Danish biscuit', name_fr = 'Biscuit Piscato Danish' where id = 'pos-3920' and name_en is null;
update public.products set name_en = 'Tock salt biscuit 23 g', name_fr = 'Biscuit Tock sel 23 g' where id = 'pos-4003' and name_en is null;
update public.products set name_en = 'Friska hazelnut wafer bar biscuit', name_fr = 'Biscuit barre gaufrette Friska noisette' where id = 'pos-4975' and name_en is null;
update public.products set name_en = 'Lux plain biscuit, 8 pieces', name_fr = 'Biscuit nature Lux, 8 pièces' where id = 'pos-5330' and name_en is null;
update public.products set name_en = 'Ülker date biscuit, 4 pieces', name_fr = 'Biscuit Ülker dattes, 4 pièces' where id = 'pos-5515' and name_en is null;
update public.products set name_en = 'Fitness plain oats biscuit 30 g', name_fr = 'Biscuit Fitness avoine nature 30 g' where id = 'pos-6335' and name_en is null;
update public.products set name_en = 'El Tahhan date maamoul, plain, 35 g', name_fr = 'Maamoul El Tahhan aux dattes, nature, 35 g' where id = 'pos-6938' and name_en is null;
update public.products set name_en = 'Mari plain biscuit', name_fr = 'Biscuit nature Mari' where id = 'pos-7958' and name_en is null;
update public.products set name_en = 'Mancho biscuit, 4 pieces, assorted flavours', name_fr = 'Biscuit Mancho, 4 pièces, saveurs assorties' where id = 'pos-8068' and name_en is null;
update public.products set name_en = 'Bimbo hazelnut chocolate biscuit', name_fr = 'Biscuit Bimbo chocolat noisette' where id = 'pos-8935' and name_en is null;
update public.products set name_en = 'Friska Finger biscuit, larger size, green', name_fr = 'Biscuit Friska Finger, grand format, vert' where id = 'pos-9951' and name_en is null;
update public.products set name_en = 'Friska Finger biscuit, larger size, red', name_fr = 'Biscuit Friska Finger, grand format, rouge' where id = 'pos-9952' and name_en is null;
