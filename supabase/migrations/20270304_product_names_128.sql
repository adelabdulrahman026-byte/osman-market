-- 20270304_product_names_128.sql
--
-- Product names: the 20 unnamed rows of «منظفات اسطح», in id order, one batch.
--
-- Same rules as the batches before it. Surface cleaners: Maxil, Brex, Farida, Veba, plus one Popana face mask and one dried black lime row.
-- Every statement carries the live Arabic name it was built from, and is
-- guarded with "and name_en is null". Safe to re-run.

-- pos-12252 | منظف عام لجميع الاسطح ماكسيل 700 مل
update public.products set name_en = 'Maxil all-surface general cleaner 700 ml', name_fr = 'Nettoyant général toutes surfaces Maxil 700 ml' where id = 'pos-12252' and name_en is null;
-- pos-12884 | منظف مطابخ ماكسيل 700جم
update public.products set name_en = 'Maxil kitchen cleaner 700 g', name_fr = 'Nettoyant cuisine Maxil 700 g' where id = 'pos-12884' and name_en is null;
-- pos-13461 | توت برى منظف اسطح فريده 480ملل
update public.products set name_en = 'Farida berry surface cleaner 480 ml', name_fr = 'Nettoyant surfaces fruits rouges Farida 480 ml' where id = 'pos-13461' and name_en is null;
-- pos-13463 | جوز هند منظف اسطح فريده 480 ملل
update public.products set name_en = 'Farida coconut surface cleaner 480 ml', name_fr = 'Nettoyant surfaces coco Farida 480 ml' where id = 'pos-13463' and name_en is null;
-- pos-14597 | منظف تواليت ماكسيل 500 مل
update public.products set name_en = 'Maxil toilet cleaner 500 ml', name_fr = 'Nettoyant WC Maxil 500 ml' where id = 'pos-14597' and name_en is null;
-- pos-15153 | منظف ارضيات بريكس 3 لتر
update public.products set name_en = 'Brex floor cleaner 3 L carton', name_fr = 'Nettoyant sol Brex 3 L carton' where id = 'pos-15153' and name_en is null;
-- pos-18438 | منظف زجاج بريكس 500 ملل
update public.products set name_en = 'Brex glass cleaner 500 ml', name_fr = 'Nettoyant vitres Brex 500 ml' where id = 'pos-18438' and name_en is null;
-- pos-18570 | مزيل دهون فايتر فلاش ليمون 750 مللى 7*1
update public.products set name_en = 'Fighter Flash lemon degreaser 750 ml, 7 in 1', name_fr = 'Dégraissant citron Fighter Flash 750 ml, 7 en 1' where id = 'pos-18570' and name_en is null;
-- pos-18571 | مزيل دهون فايتر فلاش لافندر 750 مللى 7*1
update public.products set name_en = 'Fighter Flash lavender degreaser 750 ml, 7 in 1', name_fr = 'Dégraissant lavande Fighter Flash 750 ml, 7 en 1' where id = 'pos-18571' and name_en is null;
-- pos-19238 | ماسك 250 جرام بوبانا تفتيح البشرة الجافة
update public.products set name_en = 'Popana brightening mask for dry skin 250 g', name_fr = 'Masque éclaircissant peaux sèches Popana 250 g' where id = 'pos-19238' and name_en is null;
-- pos-19551 | منظف ارضيات تلج الشتاء ماكسيل ماجيك 1.8 لتر
update public.products set name_en = 'Maxil Magic winter snow floor cleaner 1.8 L', name_fr = 'Nettoyant sol neige d''hiver Maxil Magic 1,8 L' where id = 'pos-19551' and name_en is null;
-- pos-19807 | منظف متعدد بركس لافندر 1 لتر
update public.products set name_en = 'Brex lavender multi-purpose cleaner 1 L', name_fr = 'Nettoyant multi-usages lavande Brex 1 L' where id = 'pos-19807' and name_en is null;
-- pos-19855 | منظف زجاج ماكسيل ماجيك اعشاب 500+200 مل
update public.products set name_en = 'Maxil Magic herbs glass cleaner 500 plus 200 ml', name_fr = 'Nettoyant vitres aux herbes Maxil Magic 500 plus 200 ml' where id = 'pos-19855' and name_en is null;
-- pos-19906 | منظف ارضيات بريكس ازرق 730 جم
update public.products set name_en = 'Brex blue floor cleaner 730 g', name_fr = 'Nettoyant sol bleu Brex 730 g' where id = 'pos-19906' and name_en is null;
-- pos-19907 | منظف ارضيات بريكس موف 730 جم
update public.products set name_en = 'Brex purple floor cleaner 730 g', name_fr = 'Nettoyant sol violet Brex 730 g' where id = 'pos-19907' and name_en is null;
-- pos-20110 | منظف ايدى سائل الترا بلوم ديفا 500 مل
update public.products set name_en = 'Diva Ultra Bloom liquid hand cleaner 500 ml', name_fr = 'Nettoyant mains liquide Ultra Bloom Diva 500 ml' where id = 'pos-20110' and name_en is null;
-- pos-20303 | منظف أسطح فيبا ليمون 635 جم
update public.products set name_en = 'Veba lemon surface cleaner 635 g', name_fr = 'Nettoyant surfaces citron Veba 635 g' where id = 'pos-20303' and name_en is null;
-- pos-4686 | جاف ليمون اسود
update public.products set name_en = 'Dried black lime, by weight', name_fr = 'Citron noir séché, au poids' where id = 'pos-4686' and name_en is null;
-- pos-9550 | منظف استالس ماكسيل 700 جم
update public.products set name_en = 'Maxil stainless steel cleaner 700 g', name_fr = 'Nettoyant inox Maxil 700 g' where id = 'pos-9550' and name_en is null;
-- pos-9551 | منظف المونيوم ماكسيل 700 جم
update public.products set name_en = 'Maxil aluminium cleaner 700 g', name_fr = 'Nettoyant aluminium Maxil 700 g' where id = 'pos-9551' and name_en is null;
