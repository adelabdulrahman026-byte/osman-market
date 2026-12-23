-- 20270289_product_names_113.sql
--
-- Product names: the 39 unnamed rows of «أرز», in id order, one batch.
--
-- Same rules as the batches before it. Rice, its brands, the Easy Rice prepared lines and the Rich Bake rice cakes that sit here.
-- Every statement carries the live Arabic name it was built from, and is
-- guarded with "and name_en is null". Safe to re-run.

-- pos-10561 | أرز بسمتى دوبيلا كيس 1كجم
update public.products set name_en = 'Dubela basmati rice bag 1 kg', name_fr = 'Riz basmati Dubela sachet 1 kg' where id = 'pos-10561' and name_en is null;
-- pos-10860 | أرز بسمتى دوبيلا ذهبي فاخر 1 كجم اصفر
update public.products set name_en = 'Dubela premium golden basmati rice 1 kg, yellow', name_fr = 'Riz basmati doré premium Dubela 1 kg, jaune' where id = 'pos-10860' and name_en is null;
-- pos-11827 | ارز بسمتي الزعيم 1 كجم
update public.products set name_en = 'El Zaem basmati rice 1 kg', name_fr = 'Riz basmati El Zaem 1 kg' where id = 'pos-11827' and name_en is null;
-- pos-11865 | ارز طعم البيوت 1 كيلو
update public.products set name_en = 'Taam El Beout rice 1 kg', name_fr = 'Riz Taam El Beout 1 kg' where id = 'pos-11865' and name_en is null;
-- pos-12028 | Easy Rice الضحى ارز الخلطة السرية
update public.products set name_en = 'El Doha Easy Rice, secret blend rice', name_fr = 'Riz Easy Rice El Doha, mélange secret' where id = 'pos-12028' and name_en is null;
-- pos-12093 | ارز طعم البيوت 5 كيلو
update public.products set name_en = 'Taam El Beout rice 5 kg', name_fr = 'Riz Taam El Beout 5 kg' where id = 'pos-12093' and name_en is null;
-- pos-12094 | ارز غزال 1 كيلو
update public.products set name_en = 'Ghazal rice 1 kg', name_fr = 'Riz Ghazal 1 kg' where id = 'pos-12094' and name_en is null;
-- pos-12981 | Easy Rice الضحى أرز صيادية
update public.products set name_en = 'El Doha Easy Rice, sayadiya rice', name_fr = 'Riz sayadiya Easy Rice El Doha' where id = 'pos-12981' and name_en is null;
-- pos-12982 | Easy Rice الضحى ارز بالشعرية
update public.products set name_en = 'El Doha Easy Rice, rice with vermicelli', name_fr = 'Riz aux vermicelles Easy Rice El Doha' where id = 'pos-12982' and name_en is null;
-- pos-14153 | زعفران ارز
update public.products set name_en = 'Rice saffron, by weight', name_fr = 'Safran de riz, au poids' where id = 'pos-14153' and name_en is null;
-- pos-14185 | ارز ابيض أفندى 1 كجم
update public.products set name_en = 'Afandi white rice 1 kg', name_fr = 'Riz blanc Afandi 1 kg' where id = 'pos-14185' and name_en is null;
-- pos-14564 | دايمه ارز 1 كجم
update public.products set name_en = 'Dayma rice 1 kg', name_fr = 'Riz Dayma 1 kg' where id = 'pos-14564' and name_en is null;
-- pos-14565 | الزعيم ارز ابيض 1 كجم
update public.products set name_en = 'El Zaem white rice 1 kg', name_fr = 'Riz blanc El Zaem 1 kg' where id = 'pos-14565' and name_en is null;
-- pos-15000 | كفته ارز بدرى 450 جم
update public.products set name_en = 'Badry rice kofta 450 g', name_fr = 'Kofta de riz Badry 450 g' where id = 'pos-15000' and name_en is null;
-- pos-16628 | ارز فايز 1 كجم
update public.products set name_en = 'Fayez rice 1 kg', name_fr = 'Riz Fayez 1 kg' where id = 'pos-16628' and name_en is null;
-- pos-16683 | كفته ارز ويلز 50 جم
update public.products set name_en = 'Wells rice kofta 50 g', name_fr = 'Kofta de riz Wells 50 g' where id = 'pos-16683' and name_en is null;
-- pos-17184 | ارز الضحى شرقى اصلى
update public.products set name_en = 'El Doha original oriental rice', name_fr = 'Riz oriental original El Doha' where id = 'pos-17184' and name_en is null;
-- pos-17185 | ارز الضحى كشرى اسكندرانى
update public.products set name_en = 'El Doha Alexandrian koshary rice', name_fr = 'Riz koshary alexandrin El Doha' where id = 'pos-17185' and name_en is null;
-- pos-17186 | ارز الضحى مكسيكى
update public.products set name_en = 'El Doha Mexican rice', name_fr = 'Riz mexicain El Doha' where id = 'pos-17186' and name_en is null;
-- pos-17187 | ارز الضحى كشرى مصرى
update public.products set name_en = 'El Doha Egyptian koshary rice', name_fr = 'Riz koshary égyptien El Doha' where id = 'pos-17187' and name_en is null;
-- pos-17571 | ارز البرنس 1 كيلو
update public.products set name_en = 'El Prince rice 1 kg', name_fr = 'Riz El Prince 1 kg' where id = 'pos-17571' and name_en is null;
-- pos-18346 | ارز الطاهيه بسمتى 1 ك برطمان
update public.products set name_en = 'El Tahiya basmati rice 1 kg jar', name_fr = 'Riz basmati El Tahiya 1 kg en bocal' where id = 'pos-18346' and name_en is null;
-- pos-18386 | ارز المطبخ 1 ك
update public.products set name_en = 'El Matbakh rice 1 kg', name_fr = 'Riz El Matbakh 1 kg' where id = 'pos-18386' and name_en is null;
-- pos-18389 | كعك الارز ريتش بيك 15 قطعة
update public.products set name_en = 'Rich Bake rice cakes, 15 pieces', name_fr = 'Galettes de riz Rich Bake, 15 pièces' where id = 'pos-18389' and name_en is null;
-- pos-18609 | كعك ارز الشيا و ملح الهيمالايا ريتش بيك
update public.products set name_en = 'Rich Bake chia and Himalayan salt rice cakes', name_fr = 'Galettes de riz chia et sel de l''Himalaya Rich Bake' where id = 'pos-18609' and name_en is null;
-- pos-19560 | كعك ارز الشيا و حبه البركه ريتش بيك 15ق
update public.products set name_en = 'Rich Bake chia and nigella rice cakes, 15 pieces', name_fr = 'Galettes de riz chia et nigelle Rich Bake, 15 pièces' where id = 'pos-19560' and name_en is null;
-- pos-19561 | كعكه ارز بالشيا و الكمون ريتش باك 15 ق
update public.products set name_en = 'Rich Bake chia and cumin rice cakes, 15 pieces', name_fr = 'Galettes de riz chia et cumin Rich Bake, 15 pièces' where id = 'pos-19561' and name_en is null;
-- pos-19669 | ارز ذهبى الضحى 1 كجم
update public.products set name_en = 'El Doha golden rice 1 kg', name_fr = 'Riz doré El Doha 1 kg' where id = 'pos-19669' and name_en is null;
-- pos-19942 | كعك الارز ريتش بيك ملح الهيمالايا 3 ق
update public.products set name_en = 'Rich Bake Himalayan salt rice cakes, 3 pieces', name_fr = 'Galettes de riz sel de l''Himalaya Rich Bake, 3 pièces' where id = 'pos-19942' and name_en is null;
-- pos-19943 | كعك الارز ريتش بيك ساده 3 ق
update public.products set name_en = 'Rich Bake plain rice cakes, 3 pieces', name_fr = 'Galettes de riz nature Rich Bake, 3 pièces' where id = 'pos-19943' and name_en is null;
-- pos-229 | ارز الضحى 1 كجم
update public.products set name_en = 'El Doha rice 1 kg', name_fr = 'Riz El Doha 1 kg' where id = 'pos-229' and name_en is null;
-- pos-230 | ارز الضحى 5 ك
update public.products set name_en = 'El Doha rice 5 kg', name_fr = 'Riz El Doha 5 kg' where id = 'pos-230' and name_en is null;
-- pos-238 | ارز المطبخ 5 ك
update public.products set name_en = 'El Matbakh rice 5 kg', name_fr = 'Riz El Matbakh 5 kg' where id = 'pos-238' and name_en is null;
-- pos-30 | ارز الساعة 1 كجم
update public.products set name_en = 'El Saa rice 1 kg', name_fr = 'Riz El Saa 1 kg' where id = 'pos-30' and name_en is null;
-- pos-31 | ارز الساعة 5 كجم
update public.products set name_en = 'El Saa rice 5 kg', name_fr = 'Riz El Saa 5 kg' where id = 'pos-31' and name_en is null;
-- pos-4738 | بسمتى ارز هندي عالي
update public.products set name_en = 'Indian basmati rice, premium, by weight', name_fr = 'Riz basmati indien supérieur, au poids' where id = 'pos-4738' and name_en is null;
-- pos-5725 | ناعم ارز
update public.products set name_en = 'Fine rice, by weight', name_fr = 'Riz fin, au poids' where id = 'pos-5725' and name_en is null;
-- pos-921 | أرز بسمتى دوبيلا أبيض فاخر 1 كجم
update public.products set name_en = 'Dubela premium white basmati rice 1 kg', name_fr = 'Riz basmati blanc premium Dubela 1 kg' where id = 'pos-921' and name_en is null;
-- pos-922 | أرز بسمتى دوبيلا ذهبي فاخر 1 كجم
update public.products set name_en = 'Dubela premium golden basmati rice 1 kg', name_fr = 'Riz basmati doré premium Dubela 1 kg' where id = 'pos-922' and name_en is null;
