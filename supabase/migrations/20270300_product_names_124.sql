-- 20270300_product_names_124.sql
--
-- Product names: the 24 unnamed rows of «زبدة», in id order, one batch.
--
-- Same rules as the batches before it. Mostly peanut butter (زبدة فول سوداني), plus real butter, cocoa butter and a few snacks with butter in the name.
-- Every statement carries the live Arabic name it was built from, and is
-- guarded with "and name_en is null". Safe to re-run.

-- pos-10906 | زبدة فول سودانى هيرو 350جم
update public.products set name_en = 'Hero peanut butter 350 g', name_fr = 'Beurre de cacahuète Hero 350 g' where id = 'pos-10906' and name_en is null;
-- pos-12095 | بزبدة الفول السوداني سنيكرز قطعتين 36.5 جم
update public.products set name_en = 'Snickers with peanut butter, 2 pieces 36.5 g', name_fr = 'Snickers au beurre de cacahuète, 2 pièces 36,5 g' where id = 'pos-12095' and name_en is null;
-- pos-12755 | زبدة كاكاو لونا مشكل
update public.products set name_en = 'Luna cocoa butter, assorted', name_fr = 'Beurre de cacao Luna, assorti' where id = 'pos-12755' and name_en is null;
-- pos-13435 | سناكس ب 10ج (70 جرام) صن بايتس زبدة وملح البحر
update public.products set name_en = 'Sun Bites butter and sea salt snacks 70 g, 10 EGP', name_fr = 'Snacks beurre et sel marin Sun Bites 70 g, 10 EGP' where id = 'pos-13435' and name_en is null;
-- pos-13916 | زبدة فول سوداني لينو 340 جم
update public.products set name_en = 'Lino peanut butter 340 g', name_fr = 'Beurre de cacahuète Lino 340 g' where id = 'pos-13916' and name_en is null;
-- pos-13917 | زبدة فول سوداني لينو 340 جم لايت
update public.products set name_en = 'Lino peanut butter 340 g, light', name_fr = 'Beurre de cacahuète Lino 340 g, light' where id = 'pos-13917' and name_en is null;
-- pos-13918 | زبدة فول سوداني لينو 340 جم بروتين
update public.products set name_en = 'Lino peanut butter 340 g, protein', name_fr = 'Beurre de cacahuète Lino 340 g, protéiné' where id = 'pos-13918' and name_en is null;
-- pos-14931 | زبدة فول سوداني الرحيق المختوم 200 جم
update public.products set name_en = 'Sealed Nectar peanut butter 200 g', name_fr = 'Beurre de cacahuète Le Nectar Scellé 200 g' where id = 'pos-14931' and name_en is null;
-- pos-14990 | زبدة الفول السودانى دوبيلا بالدايت 340 جم
update public.products set name_en = 'Dubela peanut butter, diet 340 g', name_fr = 'Beurre de cacahuète Dubela, régime 340 g' where id = 'pos-14990' and name_en is null;
-- pos-14991 | زبدة الفول السودانى دوبيلا بالعسل 340 جم
update public.products set name_en = 'Dubela peanut butter with honey 340 g', name_fr = 'Beurre de cacahuète au miel Dubela 340 g' where id = 'pos-14991' and name_en is null;
-- pos-15567 | زبدة الفول السودانى دوبيلا 510 جم ناعمة ازرق
update public.products set name_en = 'Dubela smooth peanut butter 510 g, blue', name_fr = 'Beurre de cacahuète lisse Dubela 510 g, bleu' where id = 'pos-15567' and name_en is null;
-- pos-15568 | زبدة الفول السودانى دوبيلا 510 جم خشنة أحمر
update public.products set name_en = 'Dubela crunchy peanut butter 510 g, red', name_fr = 'Beurre de cacahuète crunchy Dubela 510 g, rouge' where id = 'pos-15568' and name_en is null;
-- pos-15777 | زبدة الفول السودانى دوبيلا خشنة 340 جم دايت
update public.products set name_en = 'Dubela crunchy peanut butter 340 g, diet', name_fr = 'Beurre de cacahuète crunchy Dubela 340 g, régime' where id = 'pos-15777' and name_en is null;
-- pos-16620 | بطاطا حلوة ب 15 ج سبدز بالزبدة والعسل
update public.products set name_en = 'Spudz sweet potato 15 EGP, butter and honey', name_fr = 'Patate douce Spudz 15 EGP, beurre et miel' where id = 'pos-16620' and name_en is null;
-- pos-17223 | زبدة فول سوداني مود 300 جرام
update public.products set name_en = 'Mood peanut butter 300 g', name_fr = 'Beurre de cacahuète Mood 300 g' where id = 'pos-17223' and name_en is null;
-- pos-17357 | زبدة فول سوداني بالشيكولاتة ابو عوف 300 جرام
update public.products set name_en = 'Abu Auf chocolate peanut butter 300 g', name_fr = 'Beurre de cacahuète au chocolat Abu Auf 300 g' where id = 'pos-17357' and name_en is null;
-- pos-17676 | كينج 124 جرام مولتو زبدة سوداني وشيكولاتة
update public.products set name_en = 'Molto King 124 g, peanut butter and chocolate', name_fr = 'Molto King 124 g, beurre de cacahuète et chocolat' where id = 'pos-17676' and name_en is null;
-- pos-17870 | توفي 9 قطع ميمكس كراميل زبدة فول سوداني
update public.products set name_en = 'MiMix toffee 9 pieces, caramel peanut butter', name_fr = 'Toffee MiMix 9 pièces, caramel beurre de cacahuète' where id = 'pos-17870' and name_en is null;
-- pos-17950 | ب 10 ج(50 جرام) بيك رولز بالزبدة
update public.products set name_en = 'Bake Rolls with butter 50 g, 10 EGP', name_fr = 'Bake Rolls au beurre 50 g, 10 EGP' where id = 'pos-17950' and name_en is null;
-- pos-20094 | زبدة فول سودانى هيرو كرانشى 300 جم
update public.products set name_en = 'Hero Crunchy peanut butter 300 g', name_fr = 'Beurre de cacahuète crunchy Hero 300 g' where id = 'pos-20094' and name_en is null;
-- pos-20246 | تورتيلا زبدة الثوم بريد واى عرض خاص ب 40 ج
update public.products set name_en = 'Breadway garlic butter tortilla, special offer 40 EGP', name_fr = 'Tortilla beurre à l''ail Breadway, offre spéciale 40 EGP' where id = 'pos-20246' and name_en is null;
-- pos-3277 | روتانا زبدة نيوزلاندي
update public.products set name_en = 'Rotana New Zealand butter, by weight', name_fr = 'Beurre de Nouvelle-Zélande Rotana, au poids' where id = 'pos-3277' and name_en is null;
-- pos-5506 | زبده المراعي 200 جم
update public.products set name_en = 'Almarai butter 200 g', name_fr = 'Beurre Almarai 200 g' where id = 'pos-5506' and name_en is null;
-- pos-8701 | زبده المراعي 100جم
update public.products set name_en = 'Almarai butter 100 g', name_fr = 'Beurre Almarai 100 g' where id = 'pos-8701' and name_en is null;
