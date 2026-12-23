-- 20270276_product_names_100.sql
--
-- Product names, batch 100: the 52 unnamed rows of «عسل», in id order.
-- With this file «عسل» is complete: 52 rows in one batch.
--
-- Same rules as batches 1 to 99. عسل نحل is honey, برسيم clover, موالح citrus,
-- زهور الربيع spring blossom, حبه البركه black seed, شهد honeycomb, عسل اسود
-- black honey. A discount stays out; the jar size stays in.
-- Every statement carries the live Arabic name it was built from.
--
-- Safe to re-run.

-- pos-10902 | عسل هيرو زهور ربيع 225 جم
update public.products set name_en = 'Hero spring blossom honey 225 g', name_fr = 'Miel de fleurs de printemps Hero 225 g' where id = 'pos-10902' and name_en is null;
-- pos-11527 | عسل نحل البوادى موالح 435جم
update public.products set name_en = 'El Bawadi citrus honey 435 g', name_fr = 'Miel d''agrumes El Bawadi 435 g' where id = 'pos-11527' and name_en is null;
-- pos-11528 | عسل نحل البوادى موالح 235جم
update public.products set name_en = 'El Bawadi citrus honey 235 g', name_fr = 'Miel d''agrumes El Bawadi 235 g' where id = 'pos-11528' and name_en is null;
-- pos-11753 | عسل هيرو 225 جم زهرة برسيم
update public.products set name_en = 'Hero clover honey 225 g', name_fr = 'Miel de trèfle Hero 225 g' where id = 'pos-11753' and name_en is null;
-- pos-12353 | عسل زهور الموالح الرحيق المختوم 450 جم
update public.products set name_en = 'Ar-Raheeq Al-Makhtum citrus blossom honey 450 g', name_fr = 'Miel de fleurs d''agrumes Ar-Raheeq Al-Makhtum 450 g' where id = 'pos-12353' and name_en is null;
-- pos-12838 | عسل بورشن امتنان 20 جم
update public.products set name_en = 'Emtenan portion honey 20 g', name_fr = 'Miel en portion Emtenan 20 g' where id = 'pos-12838' and name_en is null;
-- pos-13388 | عسل نحل الاصدقاء برسيم 800 جرام
update public.products set name_en = 'El Asdeqaa clover honey 800 g', name_fr = 'Miel de trèfle El Asdeqaa 800 g' where id = 'pos-13388' and name_en is null;
-- pos-13389 | عسل نحل الاصدقاء برسيم250 كجم
update public.products set name_en = 'El Asdeqaa clover honey 250 g', name_fr = 'Miel de trèfle El Asdeqaa 250 g' where id = 'pos-13389' and name_en is null;
-- pos-13390 | عسل نحل الاصدقاء برسيم 390جم
update public.products set name_en = 'El Asdeqaa clover honey 390 g', name_fr = 'Miel de trèfle El Asdeqaa 390 g' where id = 'pos-13390' and name_en is null;
-- pos-13621 | عسل نحل الاصدقاء 250 جم زهور موالح
update public.products set name_en = 'El Asdeqaa citrus blossom honey 250 g', name_fr = 'Miel de fleurs d''agrumes El Asdeqaa 250 g' where id = 'pos-13621' and name_en is null;
-- pos-13622 | عسل نحل مكسرات الاصدقاء كانز 500 جم
update public.products set name_en = 'El Asdeqaa honey with nuts can 500 g', name_fr = 'Miel aux fruits secs El Asdeqaa boîte 500 g' where id = 'pos-13622' and name_en is null;
-- pos-13907 | عسل زهرة البرسيم هيرو 450 جم
update public.products set name_en = 'Hero clover blossom honey 450 g', name_fr = 'Miel de fleur de trèfle Hero 450 g' where id = 'pos-13907' and name_en is null;
-- pos-14086 | عسل نواره برسيم امتنان 125 جم
update public.products set name_en = 'Emtenan clover blossom honey 125 g', name_fr = 'Miel de fleur de trèfle Emtenan 125 g' where id = 'pos-14086' and name_en is null;
-- pos-14548 | عسل زهور الربيع امتنان 125 جم
update public.products set name_en = 'Emtenan spring blossom honey 125 g', name_fr = 'Miel de fleurs de printemps Emtenan 125 g' where id = 'pos-14548' and name_en is null;
-- pos-14620 | عسل الرحيق المختوم موالح250 جم
update public.products set name_en = 'Ar-Raheeq Al-Makhtum citrus honey 250 g', name_fr = 'Miel d''agrumes Ar-Raheeq Al-Makhtum 250 g' where id = 'pos-14620' and name_en is null;
-- pos-14643 | بالعسل بالانس بروتين مقرمشات 70 جرام
update public.products set name_en = 'Balance Protein honey crisps 70 g', name_fr = 'Crisps au miel Balance Protein 70 g' where id = 'pos-14643' and name_en is null;
-- pos-15617 | عسل هيرو 650 جرام
update public.products set name_en = 'Hero honey 650 g', name_fr = 'Miel Hero 650 g' where id = 'pos-15617' and name_en is null;
-- pos-16002 | عسل نواره برسيم الرحيق المختوم 380 جم شهد
update public.products set name_en = 'Ar-Raheeq Al-Makhtum clover blossom honeycomb 380 g', name_fr = 'Miel de trèfle en rayon Ar-Raheeq Al-Makhtum 380 g' where id = 'pos-16002' and name_en is null;
-- pos-17338 | مستردة عسل ايلليو 400 ملل
update public.products set name_en = 'Elio honey mustard 400 ml', name_fr = 'Moutarde au miel Elio 400 ml' where id = 'pos-17338' and name_en is null;
-- pos-17878 | باربيكيو ديكسى ميلز بالعسل 300 جم
update public.products set name_en = 'Dixy Mills honey barbecue 300 g', name_fr = 'Barbecue au miel Dixy Mills 300 g' where id = 'pos-17878' and name_en is null;
-- pos-18261 | ترافيل عسل تايجر اكسلانس 20 ج
update public.products set name_en = 'Tiger Excellence truffle honey', name_fr = 'Miel à la truffe Tiger Excellence' where id = 'pos-18261' and name_en is null;
-- pos-18637 | عسل زهرة البرسيم 650 جرام هيرو خصم 15%
update public.products set name_en = 'Hero clover blossom honey 650 g', name_fr = 'Miel de fleur de trèfle Hero 650 g' where id = 'pos-18637' and name_en is null;
-- pos-18638 | عسل زهرة البرسيم 365 جرام هيرو خصم 15%
update public.products set name_en = 'Hero clover blossom honey 365 g', name_fr = 'Miel de fleur de trèfle Hero 365 g' where id = 'pos-18638' and name_en is null;
-- pos-18652 | سيراتشا بالعسل بيج كاتيل 20 ج
update public.products set name_en = 'Big Kettle honey sriracha', name_fr = 'Sriracha au miel Big Kettle' where id = 'pos-18652' and name_en is null;
-- pos-18868 | هير واكس منك عسل 125 ملل
update public.products set name_en = 'Mink honey hair wax 125 ml', name_fr = 'Cire coiffante au miel Mink 125 ml' where id = 'pos-18868' and name_en is null;
-- pos-18870 | هير واكس منك عسل و زيت ارجان 100 ملل
update public.products set name_en = 'Mink honey and argan oil hair wax 100 ml', name_fr = 'Cire coiffante miel et argan Mink 100 ml' where id = 'pos-18870' and name_en is null;
-- pos-19030 | مكسرات بعسل النحل الرحيق المختوم 500 جم
update public.products set name_en = 'Ar-Raheeq Al-Makhtum honey with nuts 500 g', name_fr = 'Miel aux fruits secs Ar-Raheeq Al-Makhtum 500 g' where id = 'pos-19030' and name_en is null;
-- pos-19413 | عسل نحل برسيم رحيق الملوك 500 جم
update public.products set name_en = 'Rahiq El Molouk clover honey 500 g', name_fr = 'Miel de trèfle Rahiq El Molouk 500 g' where id = 'pos-19413' and name_en is null;
-- pos-19414 | عسل نحل موالح رحيق الملوك 500 جم
update public.products set name_en = 'Rahiq El Molouk citrus honey 500 g', name_fr = 'Miel d''agrumes Rahiq El Molouk 500 g' where id = 'pos-19414' and name_en is null;
-- pos-19450 | ستروب وافل بالعسل الطبيعى كلاس ايه 240 جم
update public.products set name_en = 'Class A stroop waffle with natural honey 240 g', name_fr = 'Gaufre stroop au miel naturel Class A 240 g' where id = 'pos-19450' and name_en is null;
-- pos-19770 | رايس تورتيلا جاكوار ترافيل وعسل ب 10 ج
update public.products set name_en = 'Jaguar rice tortilla truffle and honey', name_fr = 'Tortilla de riz Jaguar truffe et miel' where id = 'pos-19770' and name_en is null;
-- pos-20066 | شهد العسل الرحيق المختوم 500 جم
update public.products set name_en = 'Ar-Raheeq Al-Makhtum honeycomb 500 g', name_fr = 'Rayon de miel Ar-Raheeq Al-Makhtum 500 g' where id = 'pos-20066' and name_en is null;
-- pos-387 | عسل اسود البوادى 355جم
update public.products set name_en = 'El Bawadi black honey 355 g', name_fr = 'Miel noir El Bawadi 355 g' where id = 'pos-387' and name_en is null;
-- pos-388 | عسل اسود البوادى 680جم
update public.products set name_en = 'El Bawadi black honey 680 g', name_fr = 'Miel noir El Bawadi 680 g' where id = 'pos-388' and name_en is null;
-- pos-404 | عسل نواره برسيم امتنان 800 جم
update public.products set name_en = 'Emtenan clover blossom honey 800 g', name_fr = 'Miel de fleur de trèfle Emtenan 800 g' where id = 'pos-404' and name_en is null;
-- pos-405 | عسل نواره برسيم امتنان 250 جم
update public.products set name_en = 'Emtenan clover blossom honey 250 g', name_fr = 'Miel de fleur de trèfle Emtenan 250 g' where id = 'pos-405' and name_en is null;
-- pos-406 | عسل حبه البركه امتنان 450 جم
update public.products set name_en = 'Emtenan black seed honey 450 g', name_fr = 'Miel de nigelle Emtenan 450 g' where id = 'pos-406' and name_en is null;
-- pos-407 | عسل حبه البركه امتنان 250 جم
update public.products set name_en = 'Emtenan black seed honey 250 g', name_fr = 'Miel de nigelle Emtenan 250 g' where id = 'pos-407' and name_en is null;
-- pos-408 | عسل موالح امتنان 450 جم
update public.products set name_en = 'Emtenan citrus honey 450 g', name_fr = 'Miel d''agrumes Emtenan 450 g' where id = 'pos-408' and name_en is null;
-- pos-409 | عسل موالح امتنان 250 جم
update public.products set name_en = 'Emtenan citrus honey 250 g', name_fr = 'Miel d''agrumes Emtenan 250 g' where id = 'pos-409' and name_en is null;
-- pos-416 | عسل زهور الربيع امتنان 800 جم
update public.products set name_en = 'Emtenan spring blossom honey 800 g', name_fr = 'Miel de fleurs de printemps Emtenan 800 g' where id = 'pos-416' and name_en is null;
-- pos-417 | عسل نواره برسيم امتنان 450 جم
update public.products set name_en = 'Emtenan clover blossom honey 450 g', name_fr = 'Miel de fleur de trèfle Emtenan 450 g' where id = 'pos-417' and name_en is null;
-- pos-4238 | عسل مجدى 250جم
update public.products set name_en = 'Magdy honey 250 g', name_fr = 'Miel Magdy 250 g' where id = 'pos-4238' and name_en is null;
-- pos-4239 | عسل مجدى 500جم
update public.products set name_en = 'Magdy honey 500 g', name_fr = 'Miel Magdy 500 g' where id = 'pos-4239' and name_en is null;
-- pos-425 | عسل زهور الربيع امتنان 250 جم
update public.products set name_en = 'Emtenan spring blossom honey 250 g', name_fr = 'Miel de fleurs de printemps Emtenan 250 g' where id = 'pos-425' and name_en is null;
-- pos-426 | عسل زهور الربيع امتنان 450 جم
update public.products set name_en = 'Emtenan spring blossom honey 450 g', name_fr = 'Miel de fleurs de printemps Emtenan 450 g' where id = 'pos-426' and name_en is null;
-- pos-4881 | عسل اسود البوادى 190جم
update public.products set name_en = 'El Bawadi black honey 190 g', name_fr = 'Miel noir El Bawadi 190 g' where id = 'pos-4881' and name_en is null;
-- pos-5563 | عسل قطفة البرسيم الرحيق المختوم 170جم
update public.products set name_en = 'Ar-Raheeq Al-Makhtum clover drop honey 170 g', name_fr = 'Miel de trèfle Ar-Raheeq Al-Makhtum 170 g' where id = 'pos-5563' and name_en is null;
-- pos-6223 | عسل اسود الرشيدى الميزان 700جم
update public.products set name_en = 'El Rashidi El Mizan black honey 700 g', name_fr = 'Miel noir El Rashidi El Mizan 700 g' where id = 'pos-6223' and name_en is null;
-- pos-6419 | عسل اسود الرشيدى الميزان 350جم
update public.products set name_en = 'El Rashidi El Mizan black honey 350 g', name_fr = 'Miel noir El Rashidi El Mizan 350 g' where id = 'pos-6419' and name_en is null;
-- pos-6741 | عسل مكسرات الرحيق المختوم 370جم
update public.products set name_en = 'Ar-Raheeq Al-Makhtum honey with nuts 370 g', name_fr = 'Miel aux fruits secs Ar-Raheeq Al-Makhtum 370 g' where id = 'pos-6741' and name_en is null;
-- pos-7213 | عسل هيرو نوارة البرسيم 20جم
update public.products set name_en = 'Hero clover blossom honey 20 g', name_fr = 'Miel de fleur de trèfle Hero 20 g' where id = 'pos-7213' and name_en is null;
