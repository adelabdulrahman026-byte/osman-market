-- 20270298_product_names_122.sql
--
-- Product names: the 28 unnamed rows of «المراعي», in id order, one batch.
--
-- Same rules as the batches before it. An Almarai brand department: yoghurt, Yogo and Treats yoghurt drinks, Greek yoghurt and juices.
-- Every statement carries the live Arabic name it was built from, and is
-- guarded with "and name_en is null". Safe to re-run.

-- pos-2373 | مشروب زبادى المراعي يوجو فراولة 220 مل
update public.products set name_en = 'Almarai Yogo strawberry yoghurt drink 220 ml', name_fr = 'Boisson lactée Yogo fraise Almarai 220 ml' where id = 'pos-2373' and name_en is null;
-- pos-2374 | مشروب زبادى المراعي يوجو فراولة 440 مل
update public.products set name_en = 'Almarai Yogo strawberry yoghurt drink 440 ml', name_fr = 'Boisson lactée Yogo fraise Almarai 440 ml' where id = 'pos-2374' and name_en is null;
-- pos-2376 | زبادي المراعي لايت 170جم
update public.products set name_en = 'Almarai light yoghurt 170 g', name_fr = 'Yaourt light Almarai 170 g' where id = 'pos-2376' and name_en is null;
-- pos-2377 | زبادي المراعي كامل الدسم 170 جم
update public.products set name_en = 'Almarai full-fat yoghurt 170 g', name_fr = 'Yaourt entier Almarai 170 g' where id = 'pos-2377' and name_en is null;
-- pos-2378 | زبادي المراعي 3+1 ستار فراولة
update public.products set name_en = 'Almarai Star strawberry yoghurt 3 plus 1', name_fr = 'Yaourt Star fraise Almarai 3 plus 1' where id = 'pos-2378' and name_en is null;
-- pos-2379 | زبادي المراعي تريتس تارت فراولة
update public.products set name_en = 'Almarai Treats strawberry tart yoghurt', name_fr = 'Yaourt Treats fraise tartelettes Almarai' where id = 'pos-2379' and name_en is null;
-- pos-2381 | زبادي المراعي تريتس توت 3+1
update public.products set name_en = 'Almarai Treats berry yoghurt 3 plus 1', name_fr = 'Yaourt Treats fruits rouges Almarai 3 plus 1' where id = 'pos-2381' and name_en is null;
-- pos-2382 | زبادي المراعي تريتس خوخ
update public.products set name_en = 'Almarai Treats peach yoghurt', name_fr = 'Yaourt Treats pêche Almarai' where id = 'pos-2382' and name_en is null;
-- pos-2385 | زبادي المراعي 5+1 لايت 105 جم
update public.products set name_en = 'Almarai light yoghurt 5 plus 1, 105 g', name_fr = 'Yaourt light Almarai 5 plus 1, 105 g' where id = 'pos-2385' and name_en is null;
-- pos-2386 | زبادي المراعي 5+1سادة 105 جم
update public.products set name_en = 'Almarai plain yoghurt 5 plus 1, 105 g', name_fr = 'Yaourt nature Almarai 5 plus 1, 105 g' where id = 'pos-2386' and name_en is null;
-- pos-3258 | مشروب زبادى المراعي يوجو خوخ 440 مل
update public.products set name_en = 'Almarai Yogo peach yoghurt drink 440 ml', name_fr = 'Boisson lactée Yogo pêche Almarai 440 ml' where id = 'pos-3258' and name_en is null;
-- pos-3363 | زبادى المراعي تريتس مانجو 105 جم
update public.products set name_en = 'Almarai Treats mango yoghurt 105 g', name_fr = 'Yaourt Treats mangue Almarai 105 g' where id = 'pos-3363' and name_en is null;
-- pos-3665 | مشروب زبادى المراعي يوجو خوخ 220 مل
update public.products set name_en = 'Almarai Yogo peach yoghurt drink 220 ml', name_fr = 'Boisson lactée Yogo pêche Almarai 220 ml' where id = 'pos-3665' and name_en is null;
-- pos-4521 | زبادى المراعي يونانى 5% دسم 170جم
update public.products set name_en = 'Almarai Greek yoghurt 5% fat 170 g', name_fr = 'Yaourt grec Almarai 5% de matière grasse 170 g' where id = 'pos-4521' and name_en is null;
-- pos-4522 | زبادى المراعي يونانى فراوله 170 جم
update public.products set name_en = 'Almarai Greek strawberry yoghurt 170 g', name_fr = 'Yaourt grec fraise Almarai 170 g' where id = 'pos-4522' and name_en is null;
-- pos-4523 | زبادى المراعي يونانى 2% دسم 170 جم
update public.products set name_en = 'Almarai Greek yoghurt 2% fat 170 g', name_fr = 'Yaourt grec Almarai 2% de matière grasse 170 g' where id = 'pos-4523' and name_en is null;
-- pos-6161 | زبادى المراعي 1 كجم وفر 30%
update public.products set name_en = 'Almarai yoghurt 1 kg, 30% saving', name_fr = 'Yaourt Almarai 1 kg, 30% d''économie' where id = 'pos-6161' and name_en is null;
-- pos-6721 | زبادي المراعي 9+3 سادة 105 جم
update public.products set name_en = 'Almarai plain yoghurt 9 plus 3, 105 g', name_fr = 'Yaourt nature Almarai 9 plus 3, 105 g' where id = 'pos-6721' and name_en is null;
-- pos-8523 | عصير برتقال المراعي 235مل
update public.products set name_en = 'Almarai orange juice 235 ml', name_fr = 'Jus d''orange Almarai 235 ml' where id = 'pos-8523' and name_en is null;
-- pos-8524 | عصير جوافة المراعي 235مل
update public.products set name_en = 'Almarai guava juice 235 ml', name_fr = 'Jus de goyave Almarai 235 ml' where id = 'pos-8524' and name_en is null;
-- pos-8525 | عصير تفاح المراعي 235مل
update public.products set name_en = 'Almarai apple juice 235 ml', name_fr = 'Jus de pomme Almarai 235 ml' where id = 'pos-8525' and name_en is null;
-- pos-8526 | عصير مانجو المراعي 235مل
update public.products set name_en = 'Almarai mango juice 235 ml', name_fr = 'Jus de mangue Almarai 235 ml' where id = 'pos-8526' and name_en is null;
-- pos-8527 | عصير جوافة المراعي 1لتر كرتون
update public.products set name_en = 'Almarai guava juice 1 L carton', name_fr = 'Jus de goyave Almarai 1 L carton' where id = 'pos-8527' and name_en is null;
-- pos-8550 | زبادى المراعي يوناني توت 170جم
update public.products set name_en = 'Almarai Greek berry yoghurt 170 g', name_fr = 'Yaourt grec fruits rouges Almarai 170 g' where id = 'pos-8550' and name_en is null;
-- pos-8615 | عصير مانجو المراعي 1لتر كرتون
update public.products set name_en = 'Almarai mango juice 1 L carton', name_fr = 'Jus de mangue Almarai 1 L carton' where id = 'pos-8615' and name_en is null;
-- pos-8803 | زبادى المراعي تريتس 3+1 فراولة 105جم
update public.products set name_en = 'Almarai Treats strawberry yoghurt 3 plus 1, 105 g', name_fr = 'Yaourt Treats fraise Almarai 3 plus 1, 105 g' where id = 'pos-8803' and name_en is null;
-- pos-9055 | عصير تفاح المراعي 1لتر كرتون
update public.products set name_en = 'Almarai apple juice 1 L carton', name_fr = 'Jus de pomme Almarai 1 L carton' where id = 'pos-9055' and name_en is null;
-- pos-9056 | عصير برتقال المراعي 1لتر كرتون
update public.products set name_en = 'Almarai orange juice 1 L carton', name_fr = 'Jus d''orange Almarai 1 L carton' where id = 'pos-9056' and name_en is null;
