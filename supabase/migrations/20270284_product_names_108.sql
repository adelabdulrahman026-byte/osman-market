-- 20270284_product_names_108.sql
--
-- Product names: the 43 unnamed rows of «منظفات اطباق», in id order, one batch.
--
-- Same rules as the batches before it. Dish soap, dishwasher tablets, powder, salt and rinse aid, plus the aluminium tray line that sits here.
-- Every statement carries the live Arabic name it was built from, and is
-- guarded with "and name_en is null". Safe to re-run.

-- pos-11782 | اقراص غسالات اطباق ماكس وان 30 قرص
update public.products set name_en = 'Max One dishwasher tablets 30 tablets', name_fr = 'Pastilles lave-vaisselle Max One 30 pastilles' where id = 'pos-11782' and name_en is null;
-- pos-11784 | مسحوق غسالات اطباق فيبا دش 1 كجم
update public.products set name_en = 'Veba Dish dishwasher powder 1 kg', name_fr = 'Poudre lave-vaisselle Veba Dish 1 kg' where id = 'pos-11784' and name_en is null;
-- pos-11785 | زيت شطف غسالات اطباق فيبا رينز 285 ملل ملمع
update public.products set name_en = 'Veba Rinse dishwasher rinse aid 285 ml', name_fr = 'Liquide de rinçage Veba Rinse 285 ml' where id = 'pos-11785' and name_en is null;
-- pos-11786 | ملح غسالات اطباق فيبا 1.5 كيلو
update public.products set name_en = 'Veba dishwasher salt 1.5 kg', name_fr = 'Sel lave-vaisselle Veba 1,5 kg' where id = 'pos-11786' and name_en is null;
-- pos-12414 | ساده فيري صغير
update public.products set name_en = 'Fairy plain dish soap, small', name_fr = 'Liquide vaisselle nature Fairy, petit' where id = 'pos-12414' and name_en is null;
-- pos-12757 | صابون سائل للصحون فيري 2 لتر
update public.products set name_en = 'Fairy liquid dish soap 2 L', name_fr = 'Liquide vaisselle Fairy 2 L' where id = 'pos-12757' and name_en is null;
-- pos-12879 | اقراص غسالات اطباق ماكس وان 15 قرص
update public.products set name_en = 'Max One dishwasher tablets 15 tablets', name_fr = 'Pastilles lave-vaisselle Max One 15 pastilles' where id = 'pos-12879' and name_en is null;
-- pos-13949 | صابون سائل للصحون اوكسى 1 لتر مندرين
update public.products set name_en = 'Oxi liquid dish soap 1 L, mandarin', name_fr = 'Liquide vaisselle Oxi 1 L, mandarine' where id = 'pos-13949' and name_en is null;
-- pos-14141 | بسكويت فيري ب 10ج
update public.products set name_en = 'Fairy biscuit 10 EGP', name_fr = 'Biscuit Fairy 10 EGP' where id = 'pos-14141' and name_en is null;
-- pos-1425 | زيت فينيش عادى 400 جم
update public.products set name_en = 'Finish regular rinse aid 400 g', name_fr = 'Liquide de rinçage Finish classique 400 g' where id = 'pos-1425' and name_en is null;
-- pos-14254 | منظف اطباق فيبا 2 كجم ليمون
update public.products set name_en = 'Veba lemon dish cleaner 2 kg', name_fr = 'Détergent vaisselle citron Veba 2 kg' where id = 'pos-14254' and name_en is null;
-- pos-1427 | ملح فينيش 2 كجم
update public.products set name_en = 'Finish salt 2 kg', name_fr = 'Sel Finish 2 kg' where id = 'pos-1427' and name_en is null;
-- pos-1428 | مسحوق فينيش 1 كجم عادى
update public.products set name_en = 'Finish regular powder 1 kg', name_fr = 'Poudre Finish classique 1 kg' where id = 'pos-1428' and name_en is null;
-- pos-14412 | اطباق فيري كبسولات 50 ق
update public.products set name_en = 'Fairy dish capsules, 50 capsules', name_fr = 'Capsules vaisselle Fairy, 50 capsules' where id = 'pos-14412' and name_en is null;
-- pos-14600 | صابون سائل للصحون اوكسى 35 جم
update public.products set name_en = 'Oxi liquid dish soap 35 g', name_fr = 'Liquide vaisselle Oxi 35 g' where id = 'pos-14600' and name_en is null;
-- pos-1494 | صابون فيبا سائل لتر 4.600
update public.products set name_en = 'Veba liquid soap 4.6 L', name_fr = 'Savon liquide Veba 4,6 L' where id = 'pos-1494' and name_en is null;
-- pos-15999 | جل ماكس وان لغسالات الاطباق 1 ك
update public.products set name_en = 'Max One dishwasher gel 1 kg', name_fr = 'Gel lave-vaisselle Max One 1 kg' where id = 'pos-15999' and name_en is null;
-- pos-16206 | بسكويت بالشيكولاته فيري ب 10ج
update public.products set name_en = 'Fairy chocolate biscuit 10 EGP', name_fr = 'Biscuit Fairy au chocolat 10 EGP' where id = 'pos-16206' and name_en is null;
-- pos-16783 | اطباق المونيوم مستر فويل مقاس 11*35 سم
update public.products set name_en = 'Mr Foil aluminium trays 11 x 35 cm', name_fr = 'Barquettes aluminium Mr Foil 11 x 35 cm' where id = 'pos-16783' and name_en is null;
-- pos-16784 | اطباق المونيوم مستر فويل مقاس 19*80
update public.products set name_en = 'Mr Foil aluminium trays 19 x 80', name_fr = 'Barquettes aluminium Mr Foil 19 x 80' where id = 'pos-16784' and name_en is null;
-- pos-16785 | اطباق المونيوم مستر فويل مقاس 2400
update public.products set name_en = 'Mr Foil aluminium trays size 2400', name_fr = 'Barquettes aluminium Mr Foil taille 2400' where id = 'pos-16785' and name_en is null;
-- pos-16786 | اطباق المونيوم مستر فويل مقاس 35 87
update public.products set name_en = 'Mr Foil aluminium trays size 35 x 87', name_fr = 'Barquettes aluminium Mr Foil taille 35 x 87' where id = 'pos-16786' and name_en is null;
-- pos-17109 | صابون سائل للصحون اوكسى 100 ملل
update public.products set name_en = 'Oxi liquid dish soap 100 ml', name_fr = 'Liquide vaisselle Oxi 100 ml' where id = 'pos-17109' and name_en is null;
-- pos-17165 | اطباق المونيوم مستر فويل فويل 5 قطع
update public.products set name_en = 'Mr Foil aluminium trays, 5 pieces', name_fr = 'Barquettes aluminium Mr Foil, 5 pièces' where id = 'pos-17165' and name_en is null;
-- pos-17364 | اطباق سافونير 4 لتر
update public.products set name_en = 'Savonier bowls 4 L', name_fr = 'Bols Savonier 4 L' where id = 'pos-17364' and name_en is null;
-- pos-17456 | صابون للصحون فيبا 730 ملل لافندر
update public.products set name_en = 'Veba lavender dish soap 730 ml', name_fr = 'Liquide vaisselle lavande Veba 730 ml' where id = 'pos-17456' and name_en is null;
-- pos-18092 | اطباق المونيوم مستر فويل مربع 5 قطع
update public.products set name_en = 'Mr Foil square aluminium trays, 5 pieces', name_fr = 'Barquettes aluminium carrées Mr Foil, 5 pièces' where id = 'pos-18092' and name_en is null;
-- pos-18177 | صابون سائل للصحون اوكسى اخضر 600 ملل
update public.products set name_en = 'Oxi green liquid dish soap 600 ml', name_fr = 'Liquide vaisselle vert Oxi 600 ml' where id = 'pos-18177' and name_en is null;
-- pos-18633 | بسكويت فيري ب 5 ج
update public.products set name_en = 'Fairy biscuit 5 EGP', name_fr = 'Biscuit Fairy 5 EGP' where id = 'pos-18633' and name_en is null;
-- pos-19453 | صابون سائل للصحون اوكسى ليمون اصفر 4 كجم
update public.products set name_en = 'Oxi yellow lemon liquid dish soap 4 kg', name_fr = 'Liquide vaisselle jaune citron Oxi 4 kg' where id = 'pos-19453' and name_en is null;
-- pos-435 | صابون سائل للصحون اوكسى 2.5 لتر
update public.products set name_en = 'Oxi liquid dish soap 2.5 L', name_fr = 'Liquide vaisselle Oxi 2,5 L' where id = 'pos-435' and name_en is null;
-- pos-586 | صابون سائل بريل ليمون اخضر 600 جم
update public.products set name_en = 'Pril green lemon liquid soap 600 g', name_fr = 'Savon liquide citron vert Pril 600 g' where id = 'pos-586' and name_en is null;
-- pos-588 | صابون سائل بريل 1 لتر ليمون اخضر
update public.products set name_en = 'Pril green lemon liquid soap 1 L', name_fr = 'Savon liquide citron vert Pril 1 L' where id = 'pos-588' and name_en is null;
-- pos-626 | صابون سائل وفير 4 لتر ليمون أخضر
update public.products set name_en = 'Wafir green lemon liquid soap 4 L', name_fr = 'Savon liquide citron vert Wafir 4 L' where id = 'pos-626' and name_en is null;
-- pos-6386 | صابون للصحون فيبا 730مل ليمون أخضر
update public.products set name_en = 'Veba green lemon dish soap 730 ml', name_fr = 'Liquide vaisselle citron vert Veba 730 ml' where id = 'pos-6386' and name_en is null;
-- pos-6899 | كبسولات فيري غسالة أطباق 20ك
update public.products set name_en = 'Fairy dishwasher capsules, 20 capsules', name_fr = 'Capsules lave-vaisselle Fairy, 20 capsules' where id = 'pos-6899' and name_en is null;
-- pos-7062 | صابون للصحون فيبا 730ملل ليمون
update public.products set name_en = 'Veba lemon dish soap 730 ml', name_fr = 'Liquide vaisselle citron Veba 730 ml' where id = 'pos-7062' and name_en is null;
-- pos-7063 | صابون للصحون فيبا 730مل تفاح اخضر
update public.products set name_en = 'Veba green apple dish soap 730 ml', name_fr = 'Liquide vaisselle pomme verte Veba 730 ml' where id = 'pos-7063' and name_en is null;
-- pos-7589 | صابون سائل للصحون فيري أصفر 620 جم خصم
update public.products set name_en = 'Fairy yellow liquid dish soap 620 g, discount', name_fr = 'Liquide vaisselle jaune Fairy 620 g, remise' where id = 'pos-7589' and name_en is null;
-- pos-7993 | صابون سائل للصحون فيري مركز ليمون 420جم خصم
update public.products set name_en = 'Fairy concentrated lemon liquid dish soap 420 g, discount', name_fr = 'Liquide vaisselle citron concentré Fairy 420 g, remise' where id = 'pos-7993' and name_en is null;
-- pos-8419 | صابون سائل للصحون فيري مركز الترا اصلي 420جم
update public.products set name_en = 'Fairy Ultra original concentrated liquid dish soap 420 g', name_fr = 'Liquide vaisselle concentré Fairy Ultra original 420 g' where id = 'pos-8419' and name_en is null;
-- pos-8790 | مزيل دهون ماكسيل 700مل
update public.products set name_en = 'Maxil degreaser 700 ml', name_fr = 'Dégraissant Maxil 700 ml' where id = 'pos-8790' and name_en is null;
-- pos-9102 | صابون سائل بريل 2.55 كجم
update public.products set name_en = 'Pril liquid soap 2.55 kg', name_fr = 'Savon liquide Pril 2,55 kg' where id = 'pos-9102' and name_en is null;
