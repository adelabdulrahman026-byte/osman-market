-- 20270282_product_names_106.sql
--
-- Product names: the 44 unnamed rows of «سمنة», in id order, one batch.
--
-- Same rules as the batches before it. سمنة is ghee, أبيض white and أصفر yellow are the two Crystal grades, جاموسي buffalo and بقري cow the two milk sources.
-- Every statement carries the live Arabic name it was built from, and is
-- guarded with "and name_en is null". Safe to re-run.

-- pos-11223 | سمنة كريستال 1ك أبيض صافى
update public.products set name_en = 'Crystal pure white ghee 1 kg', name_fr = 'Smen blanc pur Crystal 1 kg' where id = 'pos-11223' and name_en is null;
-- pos-12501 | سمنة شيراتون 1.5كجم
update public.products set name_en = 'Sheraton ghee 1.5 kg', name_fr = 'Smen Sheraton 1,5 kg' where id = 'pos-12501' and name_en is null;
-- pos-12718 | سمنة جاموسي الفتح 400 جم
update public.products set name_en = 'El Fath buffalo ghee 400 g', name_fr = 'Smen de bufflonne El Fath 400 g' where id = 'pos-12718' and name_en is null;
-- pos-12719 | سمنة بقري الفتح 400 جم
update public.products set name_en = 'El Fath cow ghee 400 g', name_fr = 'Smen de vache El Fath 400 g' where id = 'pos-12719' and name_en is null;
-- pos-12971 | سمنة كريستال 2 كجم
update public.products set name_en = 'Crystal ghee 2 kg', name_fr = 'Smen Crystal 2 kg' where id = 'pos-12971' and name_en is null;
-- pos-12976 | سمنة نيوزلندي جنة 1.5ك طعم جديد
update public.products set name_en = 'Ganna New Zealand ghee 1.5 kg, new flavour', name_fr = 'Smen de Nouvelle-Zélande Ganna 1,5 kg, nouveau goût' where id = 'pos-12976' and name_en is null;
-- pos-13324 | سمنة نيوزلندي جنة 750 جم
update public.products set name_en = 'Ganna New Zealand ghee 750 g', name_fr = 'Smen de Nouvelle-Zélande Ganna 750 g' where id = 'pos-13324' and name_en is null;
-- pos-14131 | المراعى سمنه الزبد 800 جم.
update public.products set name_en = 'Almarai butter ghee 800 g', name_fr = 'Smen de beurre Almarai 800 g' where id = 'pos-14131' and name_en is null;
-- pos-14133 | المراعى سمنه الزبد 400 جم.
update public.products set name_en = 'Almarai butter ghee 400 g', name_fr = 'Smen de beurre Almarai 400 g' where id = 'pos-14133' and name_en is null;
-- pos-14658 | سمنة نيوزلندي جنة 350 جم
update public.products set name_en = 'Ganna New Zealand ghee 350 g', name_fr = 'Smen de Nouvelle-Zélande Ganna 350 g' where id = 'pos-14658' and name_en is null;
-- pos-14659 | سمنه قشطة روابى 350جم
update public.products set name_en = 'Rawaby cream ghee 350 g', name_fr = 'Smen à la crème Rawaby 350 g' where id = 'pos-14659' and name_en is null;
-- pos-15824 | سمنة ظرف قوت القلوب 350 جم
update public.products set name_en = 'Qut El Qulob sachet ghee 350 g', name_fr = 'Smen en sachet Qut El Qulob 350 g' where id = 'pos-15824' and name_en is null;
-- pos-16605 | بقري سمنة عثمان 900 جم
update public.products set name_en = 'Osman cow ghee 900 g', name_fr = 'Smen de vache Osman 900 g' where id = 'pos-16605' and name_en is null;
-- pos-16606 | بقري سمنة عثمان 450 جم
update public.products set name_en = 'Osman cow ghee 450 g', name_fr = 'Smen de vache Osman 450 g' where id = 'pos-16606' and name_en is null;
-- pos-16610 | جاموسى عثمان سمنة 450 جم
update public.products set name_en = 'Osman buffalo ghee 450 g', name_fr = 'Smen de bufflonne Osman 450 g' where id = 'pos-16610' and name_en is null;
-- pos-16611 | جاموسى عثمان سمنة 900 جم
update public.products set name_en = 'Osman buffalo ghee 900 g', name_fr = 'Smen de bufflonne Osman 900 g' where id = 'pos-16611' and name_en is null;
-- pos-16649 | سمنة نيوزلندي جنة 2.5 كيلو
update public.products set name_en = 'Ganna New Zealand ghee 2.5 kg', name_fr = 'Smen de Nouvelle-Zélande Ganna 2,5 kg' where id = 'pos-16649' and name_en is null;
-- pos-16737 | سمنة قوت القلوب 650 جرام
update public.products set name_en = 'Qut El Qulob ghee 650 g', name_fr = 'Smen Qut El Qulob 650 g' where id = 'pos-16737' and name_en is null;
-- pos-17860 | سمنة كريستال أصفر 700جم
update public.products set name_en = 'Crystal yellow ghee 700 g', name_fr = 'Smen jaune Crystal 700 g' where id = 'pos-17860' and name_en is null;
-- pos-17864 | سمنة كريستال أصفر 1 ك صافي
update public.products set name_en = 'Crystal pure yellow ghee 1 kg', name_fr = 'Smen jaune pur Crystal 1 kg' where id = 'pos-17864' and name_en is null;
-- pos-1858 | سمنة جنة 1.5 ك
update public.products set name_en = 'Ganna ghee 1.5 kg', name_fr = 'Smen Ganna 1,5 kg' where id = 'pos-1858' and name_en is null;
-- pos-1864 | سمنه روابى 1.5 ك
update public.products set name_en = 'Rawaby ghee 1.5 kg', name_fr = 'Smen Rawaby 1,5 kg' where id = 'pos-1864' and name_en is null;
-- pos-19722 | سمنة كريستال قشطه 700 جم
update public.products set name_en = 'Crystal cream ghee 700 g', name_fr = 'Smen à la crème Crystal 700 g' where id = 'pos-19722' and name_en is null;
-- pos-20 | سمنة فلاحي كريستال /زبدة صفرا 350 جم
update public.products set name_en = 'Crystal farmhouse ghee, yellow butter 350 g', name_fr = 'Smen fermier Crystal, beurre jaune 350 g' where id = 'pos-20' and name_en is null;
-- pos-20095 | سمنة كريستال قشطه 1.5 ك
update public.products set name_en = 'Crystal cream ghee 1.5 kg', name_fr = 'Smen à la crème Crystal 1,5 kg' where id = 'pos-20095' and name_en is null;
-- pos-20231 | سمنة جنة 50 جم .
update public.products set name_en = 'Ganna ghee 50 g', name_fr = 'Smen Ganna 50 g' where id = 'pos-20231' and name_en is null;
-- pos-22 | سمنة كريستال أبيض 750 جم
update public.products set name_en = 'Crystal white ghee 750 g', name_fr = 'Smen blanc Crystal 750 g' where id = 'pos-22' and name_en is null;
-- pos-24 | سمنة كريستال أصفر 2.5 ك
update public.products set name_en = 'Crystal yellow ghee 2.5 kg', name_fr = 'Smen jaune Crystal 2,5 kg' where id = 'pos-24' and name_en is null;
-- pos-242 | زبده فيرن 1 كجم
update public.products set name_en = 'Fern butter 1 kg', name_fr = 'Beurre Fern 1 kg' where id = 'pos-242' and name_en is null;
-- pos-25 | سمنة كريستال أبيض 2.5 ك
update public.products set name_en = 'Crystal white ghee 2.5 kg', name_fr = 'Smen blanc Crystal 2,5 kg' where id = 'pos-25' and name_en is null;
-- pos-27 | سمنة كريستال أبيض 1.5 ك
update public.products set name_en = 'Crystal white ghee 1.5 kg', name_fr = 'Smen blanc Crystal 1,5 kg' where id = 'pos-27' and name_en is null;
-- pos-28 | سمنة كريستال أصفر 1.5 ك
update public.products set name_en = 'Crystal yellow ghee 1.5 kg', name_fr = 'Smen jaune Crystal 1,5 kg' where id = 'pos-28' and name_en is null;
-- pos-2990 | سمنة بقري الفتح 900جم
update public.products set name_en = 'El Fath cow ghee 900 g', name_fr = 'Smen de vache El Fath 900 g' where id = 'pos-2990' and name_en is null;
-- pos-2991 | سمنة جاموسي الفتح 900جم
update public.products set name_en = 'El Fath buffalo ghee 900 g', name_fr = 'Smen de bufflonne El Fath 900 g' where id = 'pos-2991' and name_en is null;
-- pos-4070 | زبده كريستال 1 كجم
update public.products set name_en = 'Crystal butter 1 kg', name_fr = 'Beurre Crystal 1 kg' where id = 'pos-4070' and name_en is null;
-- pos-6257 | سمنة جنة 350جم
update public.products set name_en = 'Ganna ghee 350 g', name_fr = 'Smen Ganna 350 g' where id = 'pos-6257' and name_en is null;
-- pos-7046 | سمنه روابى 700جم
update public.products set name_en = 'Rawaby ghee 700 g', name_fr = 'Smen Rawaby 700 g' where id = 'pos-7046' and name_en is null;
-- pos-7047 | سمنة جنة 700جم
update public.products set name_en = 'Ganna ghee 700 g', name_fr = 'Smen Ganna 700 g' where id = 'pos-7047' and name_en is null;
-- pos-7458 | سمنة شيراتون طبيعي 800جم
update public.products set name_en = 'Sheraton natural ghee 800 g', name_fr = 'Smen naturel Sheraton 800 g' where id = 'pos-7458' and name_en is null;
-- pos-7459 | سمنة شيراتون طبيعي 400جم
update public.products set name_en = 'Sheraton natural ghee 400 g', name_fr = 'Smen naturel Sheraton 400 g' where id = 'pos-7459' and name_en is null;
-- pos-8171 | سمنة كامينا
update public.products set name_en = 'Kamena ghee, per kilo', name_fr = 'Smen Kamena, au kilo' where id = 'pos-8171' and name_en is null;
-- pos-8805 | سمنه روابى بطعم القشطة 700جم
update public.products set name_en = 'Rawaby cream-flavoured ghee 700 g', name_fr = 'Smen goût crème Rawaby 700 g' where id = 'pos-8805' and name_en is null;
-- pos-8806 | سمنه روابى بطعم القشطة 1.5كجم
update public.products set name_en = 'Rawaby cream-flavoured ghee 1.5 kg', name_fr = 'Smen goût crème Rawaby 1,5 kg' where id = 'pos-8806' and name_en is null;
-- pos-963 | سمنة الهانم 650 جم
update public.products set name_en = 'El Hanem ghee 650 g', name_fr = 'Smen El Hanem 650 g' where id = 'pos-963' and name_en is null;
