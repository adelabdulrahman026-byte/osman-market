-- 20270302_product_names_126.sql
--
-- Product names: the 23 unnamed rows of «عناية مزيل عرق», in id order, one batch.
--
-- Same rules as the batches before it. Deodorants: Vogue and Awsom sprays, Rexona roll-on, Popana, Vibex and Afofa. The scent names are kept as the brand spells them.
-- Every statement carries the live Arabic name it was built from, and is
-- guarded with "and name_en is null". Safe to re-run.

-- pos-13718 | مزيل عرق بوبانا 50 ملل
update public.products set name_en = 'Popana deodorant 50 ml', name_fr = 'Déodorant Popana 50 ml' where id = 'pos-13718' and name_en is null;
-- pos-15869 | مزيل عرق فيبكس 15 جم
update public.products set name_en = 'Vibex deodorant 15 g', name_fr = 'Déodorant Vibex 15 g' where id = 'pos-15869' and name_en is null;
-- pos-15870 | مزيل عرق فيبكس 10 جم
update public.products set name_en = 'Vibex deodorant 10 g', name_fr = 'Déodorant Vibex 10 g' where id = 'pos-15870' and name_en is null;
-- pos-16853 | مزيل عرق افوفا 50 جرام
update public.products set name_en = 'Afofa deodorant 50 g', name_fr = 'Déodorant Afofa 50 g' where id = 'pos-16853' and name_en is null;
-- pos-2354 | سبراى اوسوم 120مل ابيل حريمي
update public.products set name_en = 'Awsom spray 120 ml, Abel, women''s', name_fr = 'Spray Awsom 120 ml, Abel, femme' where id = 'pos-2354' and name_en is null;
-- pos-2356 | سبراى اوسوم 120مل تشيرش
update public.products set name_en = 'Awsom spray 120 ml, Church', name_fr = 'Spray Awsom 120 ml, Church' where id = 'pos-2356' and name_en is null;
-- pos-2358 | اسبراى اوسوم 120مل تيزير
update public.products set name_en = 'Awsom spray 120 ml, Teaser', name_fr = 'Spray Awsom 120 ml, Teaser' where id = 'pos-2358' and name_en is null;
-- pos-2359 | سبراى اوسوم 120مل ديزير
update public.products set name_en = 'Awsom spray 120 ml, Desire', name_fr = 'Spray Awsom 120 ml, Desire' where id = 'pos-2359' and name_en is null;
-- pos-2360 | سبراى فوج 120مل مطلق
update public.products set name_en = 'Vogue spray 120 ml, Motlaq', name_fr = 'Spray Vogue 120 ml, Motlaq' where id = 'pos-2360' and name_en is null;
-- pos-2362 | سبراى فوج 120مل اواك
update public.products set name_en = 'Vogue spray 120 ml, OAK', name_fr = 'Spray Vogue 120 ml, OAK' where id = 'pos-2362' and name_en is null;
-- pos-2363 | سبراى فوج 120مل ماركو
update public.products set name_en = 'Vogue spray 120 ml, Marco', name_fr = 'Spray Vogue 120 ml, Marco' where id = 'pos-2363' and name_en is null;
-- pos-2364 | سبراى فوج 120مل ديناميكي
update public.products set name_en = 'Vogue spray 120 ml, Dynamic', name_fr = 'Spray Vogue 120 ml, Dynamic' where id = 'pos-2364' and name_en is null;
-- pos-2365 | سبراى فوج 120مل ايسانس
update public.products set name_en = 'Vogue spray 120 ml, Essence', name_fr = 'Spray Vogue 120 ml, Essence' where id = 'pos-2365' and name_en is null;
-- pos-2366 | سبراى فوج 120مل مونارك
update public.products set name_en = 'Vogue spray 120 ml, Monarch', name_fr = 'Spray Vogue 120 ml, Monarch' where id = 'pos-2366' and name_en is null;
-- pos-2367 | سبراى فوج 120مل رويال
update public.products set name_en = 'Vogue spray 120 ml, Royal', name_fr = 'Spray Vogue 120 ml, Royal' where id = 'pos-2367' and name_en is null;
-- pos-2368 | سبراى فوج 120مل نابليون
update public.products set name_en = 'Vogue spray 120 ml, Napoleon', name_fr = 'Spray Vogue 120 ml, Napoleon' where id = 'pos-2368' and name_en is null;
-- pos-4464 | سبراى فوج 120مل احتفل
update public.products set name_en = 'Vogue spray 120 ml, Celebrate', name_fr = 'Spray Vogue 120 ml, Celebrate' where id = 'pos-4464' and name_en is null;
-- pos-4465 | سبراى فوج 120مل باراديس
update public.products set name_en = 'Vogue spray 120 ml, Paradise', name_fr = 'Spray Vogue 120 ml, Paradise' where id = 'pos-4465' and name_en is null;
-- pos-4466 | سبراى فوج 120مل فيكتور
update public.products set name_en = 'Vogue spray 120 ml, Victor', name_fr = 'Spray Vogue 120 ml, Victor' where id = 'pos-4466' and name_en is null;
-- pos-7933 | سبراى فوج 120مل فائق
update public.products set name_en = 'Vogue spray 120 ml, Superior', name_fr = 'Spray Vogue 120 ml, Superior' where id = 'pos-7933' and name_en is null;
-- pos-8317 | رول اون 20مل ريكسونا روائح مختلفة
update public.products set name_en = 'Rexona roll-on 20 ml, assorted scents', name_fr = 'Roll-on Rexona 20 ml, parfums assortis' where id = 'pos-8317' and name_en is null;
-- pos-8628 | سبراى فوج 120مل اجار
update public.products set name_en = 'Vogue spray 120 ml, Agar', name_fr = 'Spray Vogue 120 ml, Agar' where id = 'pos-8628' and name_en is null;
-- pos-9206 | سبراى فوج 120مل سيدار
update public.products set name_en = 'Vogue spray 120 ml, Cedar', name_fr = 'Spray Vogue 120 ml, Cedar' where id = 'pos-9206' and name_en is null;
