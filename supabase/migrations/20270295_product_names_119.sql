-- 20270295_product_names_119.sql
--
-- Product names: the 33 unnamed rows of «دقيق», in id order, one batch.
--
-- Same rules as the batches before it. Flour and semolina, plus one chewing gum row and one tortilla bread row that sit here.
-- Every statement carries the live Arabic name it was built from, and is
-- guarded with "and name_en is null". Safe to re-run.

-- pos-11867 | دقيق الست الغالية 1 كجم
update public.products set name_en = 'El Sett El Ghalia flour 1 kg', name_fr = 'Farine El Sett El Ghalia 1 kg' where id = 'pos-11867' and name_en is null;
-- pos-12126 | دقيق القمح الكامل سنبلة الفرات 1كجم
update public.products set name_en = 'Senablet El Forat whole wheat flour 1 kg', name_fr = 'Farine de blé complet Senablet El Forat 1 kg' where id = 'pos-12126' and name_en is null;
-- pos-12465 | دقيق دوبيلا شوفان طبيعي 750 جم
update public.products set name_en = 'Dubela natural oat flour 750 g', name_fr = 'Farine d''avoine naturelle Dubela 750 g' where id = 'pos-12465' and name_en is null;
-- pos-12611 | دقيق ريليشو جميع الاستعمالات 1 كجم
update public.products set name_en = 'Relisho all-purpose flour 1 kg', name_fr = 'Farine tous usages Relisho 1 kg' where id = 'pos-12611' and name_en is null;
-- pos-12613 | دقيق ريليشو بيتزا ومخبوزات 1 كجم
update public.products set name_en = 'Relisho pizza and bakery flour 1 kg', name_fr = 'Farine pizza et boulangerie Relisho 1 kg' where id = 'pos-12613' and name_en is null;
-- pos-12615 | دقيق ريليشو دايت 1 كجم
update public.products set name_en = 'Relisho diet flour 1 kg', name_fr = 'Farine régime Relisho 1 kg' where id = 'pos-12615' and name_en is null;
-- pos-12616 | دقيق ريليشو كعك وبسكوست 1 كجم
update public.products set name_en = 'Relisho cake and biscuit flour 1 kg', name_fr = 'Farine gâteaux et biscuits Relisho 1 kg' where id = 'pos-12616' and name_en is null;
-- pos-12617 | دقيق ريليشو كيك 1كجم
update public.products set name_en = 'Relisho cake flour 1 kg', name_fr = 'Farine à gâteau Relisho 1 kg' where id = 'pos-12617' and name_en is null;
-- pos-12618 | دقيق ريليشو شوفان طبيعي 750 جم
update public.products set name_en = 'Relisho natural oat flour 750 g', name_fr = 'Farine d''avoine naturelle Relisho 750 g' where id = 'pos-12618' and name_en is null;
-- pos-13639 | دقيق شوفان ساين 500 جم
update public.products set name_en = 'Sine oat flour 500 g', name_fr = 'Farine d''avoine Sine 500 g' where id = 'pos-13639' and name_en is null;
-- pos-14613 | دقيق دوبيلا دقيق شعير 400 جرام شعير 750 جم
update public.products set name_en = 'Dubela barley flour', name_fr = 'Farine d''orge Dubela' where id = 'pos-14613' and name_en is null;
-- pos-14753 | خبز تورتيلا ريتش بيك دقيق القمح صغير
update public.products set name_en = 'Rich Bake whole wheat tortilla bread, small', name_fr = 'Galette tortilla blé complet Rich Bake, petite' where id = 'pos-14753' and name_en is null;
-- pos-16762 | لبان 7 قطعة ترايدنت 60 دقيقة
update public.products set name_en = 'Trident chewing gum, 7 pieces, 60 minutes', name_fr = 'Chewing-gum Trident, 7 pièces, 60 minutes' where id = 'pos-16762' and name_en is null;
-- pos-16822 | دقيق سميد البسبوسة ريليشو 1 كجم
update public.products set name_en = 'Relisho basbousa semolina flour 1 kg', name_fr = 'Semoule à basbousa Relisho 1 kg' where id = 'pos-16822' and name_en is null;
-- pos-172 | دقيق الضحى 1 كجم
update public.products set name_en = 'El Doha flour 1 kg', name_fr = 'Farine El Doha 1 kg' where id = 'pos-172' and name_en is null;
-- pos-17237 | دقيق دوبيلا فرى جلوتين 500 جم
update public.products set name_en = 'Dubela gluten-free flour 500 g', name_fr = 'Farine sans gluten Dubela 500 g' where id = 'pos-17237' and name_en is null;
-- pos-17253 | دقيق الخباز ابيض 1 ك
update public.products set name_en = 'El Khabbaz white flour 1 kg', name_fr = 'Farine blanche El Khabbaz 1 kg' where id = 'pos-17253' and name_en is null;
-- pos-17297 | الحبة الكاملة دقيق وزن
update public.products set name_en = 'Whole grain flour, by weight', name_fr = 'Farine de grains entiers, au poids' where id = 'pos-17297' and name_en is null;
-- pos-20111 | دقيق الحبه الكامله الضحى 1 كجم
update public.products set name_en = 'El Doha whole grain flour 1 kg', name_fr = 'Farine de grains entiers El Doha 1 kg' where id = 'pos-20111' and name_en is null;
-- pos-5455 | دقيق سنبلة الفرات لجميع الاستعمالات 1 كجم
update public.products set name_en = 'Senablet El Forat all-purpose flour 1 kg', name_fr = 'Farine tous usages Senablet El Forat 1 kg' where id = 'pos-5455' and name_en is null;
-- pos-5456 | دقيق سنبلة الفرات الكيك 1 كجم
update public.products set name_en = 'Senablet El Forat cake flour 1 kg', name_fr = 'Farine à gâteau Senablet El Forat 1 kg' where id = 'pos-5456' and name_en is null;
-- pos-5457 | دقيق سنبلة الفرات البيتزا والمخبوزات 1 كجم
update public.products set name_en = 'Senablet El Forat pizza and bakery flour 1 kg', name_fr = 'Farine pizza et boulangerie Senablet El Forat 1 kg' where id = 'pos-5457' and name_en is null;
-- pos-6252 | دقيق سنبلة الفرات سميد 1كجم
update public.products set name_en = 'Senablet El Forat semolina 1 kg', name_fr = 'Semoule Senablet El Forat 1 kg' where id = 'pos-6252' and name_en is null;
-- pos-870 | دقيق دوبيلا ذرة أصفر 1 كجم
update public.products set name_en = 'Dubela yellow corn flour 1 kg', name_fr = 'Farine de maïs jaune Dubela 1 kg' where id = 'pos-870' and name_en is null;
-- pos-890 | دقيق دوبيلا قمح دايت 1 كجم
update public.products set name_en = 'Dubela diet wheat flour 1 kg', name_fr = 'Farine de blé régime Dubela 1 kg' where id = 'pos-890' and name_en is null;
-- pos-891 | دقيق دوبيلا كعك و بسكويت 1ك
update public.products set name_en = 'Dubela cake and biscuit flour 1 kg', name_fr = 'Farine gâteaux et biscuits Dubela 1 kg' where id = 'pos-891' and name_en is null;
-- pos-896 | دقيق دوبيلا سميد البسبوسة 1 كجم
update public.products set name_en = 'Dubela basbousa semolina 1 kg', name_fr = 'Semoule à basbousa Dubela 1 kg' where id = 'pos-896' and name_en is null;
-- pos-897 | دقيق دوبيلا بيتزا و مخبوزات 1 كجم
update public.products set name_en = 'Dubela pizza and bakery flour 1 kg', name_fr = 'Farine pizza et boulangerie Dubela 1 kg' where id = 'pos-897' and name_en is null;
-- pos-898 | دقيق دوبيلا جميع الاستعمالات 1 كجم
update public.products set name_en = 'Dubela all-purpose flour 1 kg', name_fr = 'Farine tous usages Dubela 1 kg' where id = 'pos-898' and name_en is null;
-- pos-899 | دقيق دوبيلا كيك 1 كجم
update public.products set name_en = 'Dubela cake flour 1 kg', name_fr = 'Farine à gâteau Dubela 1 kg' where id = 'pos-899' and name_en is null;
-- pos-900 | دقيق دوبيلا ارز 1 كجم
update public.products set name_en = 'Dubela rice flour 1 kg', name_fr = 'Farine de riz Dubela 1 kg' where id = 'pos-900' and name_en is null;
-- pos-9178 | شعير دقيق تلبينة
update public.products set name_en = 'Barley flour for talbina, by weight', name_fr = 'Farine d''orge pour talbina, au poids' where id = 'pos-9178' and name_en is null;
-- pos-9231 | فاخر دقيق وزن
update public.products set name_en = 'Premium flour, by weight', name_fr = 'Farine supérieure, au poids' where id = 'pos-9231' and name_en is null;
