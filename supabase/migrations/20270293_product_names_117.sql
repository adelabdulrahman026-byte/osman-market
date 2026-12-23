-- 20270293_product_names_117.sql
--
-- Product names: the 34 unnamed rows of «منظفات مطهر», in id order, one batch.
--
-- Same rules as the batches before it. Dettol soap, Dettol and Clorox disinfectants, hand wash and one phenic cleaner.
-- Every statement carries the live Arabic name it was built from, and is
-- guarded with "and name_en is null". Safe to re-run.

-- pos-1046 | مطهر كلوركس 1.2لتر أبيض صاروخ
update public.products set name_en = 'Clorox white rocket disinfectant 1.2 L', name_fr = 'Désinfectant Clorox fusée blanche 1,2 L' where id = 'pos-1046' and name_en is null;
-- pos-10909 | صابون 85 جرام ديتول باللوز والعسل
update public.products set name_en = 'Dettol soap 85 g, almond and honey', name_fr = 'Savon Dettol 85 g, amande et miel' where id = 'pos-10909' and name_en is null;
-- pos-11431 | صابون ديتول 115 جم
update public.products set name_en = 'Dettol soap 115 g', name_fr = 'Savon Dettol 115 g' where id = 'pos-11431' and name_en is null;
-- pos-11712 | مطهر ديتول ارضيات اكوا 650 مل
update public.products set name_en = 'Dettol Aqua floor disinfectant 650 ml', name_fr = 'Désinfectant sol Dettol Aqua 650 ml' where id = 'pos-11712' and name_en is null;
-- pos-15741 | 475 ملل ديتول اسعار زمان ب175 ج
update public.products set name_en = 'Dettol 475 ml, old-price offer at 175 EGP', name_fr = 'Dettol 475 ml, offre ancien prix à 175 EGP' where id = 'pos-15741' and name_en is null;
-- pos-16380 | منظف اسطح ديتول 500 ملل
update public.products set name_en = 'Dettol surface cleaner 500 ml', name_fr = 'Nettoyant surfaces Dettol 500 ml' where id = 'pos-16380' and name_en is null;
-- pos-17282 | مطهر كلوركس الوان 2 لتر لافندر
update public.products set name_en = 'Clorox colours disinfectant 2 L, lavender', name_fr = 'Désinfectant couleurs Clorox 2 L, lavande' where id = 'pos-17282' and name_en is null;
-- pos-17362 | عرض مطابخ و حمام ديتول 2 ق 500 ملل
update public.products set name_en = 'Dettol kitchen and bathroom offer, 2 pieces 500 ml', name_fr = 'Offre cuisine et salle de bain Dettol, 2 pièces 500 ml' where id = 'pos-17362' and name_en is null;
-- pos-17385 | مطهر عام سيترس 500 ملل
update public.products set name_en = 'Citres general disinfectant 500 ml', name_fr = 'Désinfectant général Citres 500 ml' where id = 'pos-17385' and name_en is null;
-- pos-17885 | مطهر كلوركس الوان لتر زهور .
update public.products set name_en = 'Clorox colours disinfectant 1 L, flowers', name_fr = 'Désinfectant couleurs Clorox 1 L, fleurs' where id = 'pos-17885' and name_en is null;
-- pos-18423 | صابون ديتول 115 جم كول
update public.products set name_en = 'Dettol soap 115 g, cool', name_fr = 'Savon Dettol 115 g, fraîcheur' where id = 'pos-18423' and name_en is null;
-- pos-18424 | ماك ديتول 650مل 4*1
update public.products set name_en = 'Dettol Mac 650 ml, 4 in 1', name_fr = 'Dettol Mac 650 ml, 4 en 1' where id = 'pos-18424' and name_en is null;
-- pos-18803 | صابونه بالبرتقال ديتول 165 جم
update public.products set name_en = 'Dettol orange soap 165 g', name_fr = 'Savon Dettol orange 165 g' where id = 'pos-18803' and name_en is null;
-- pos-18804 | صابونه العنايه بالبشره ديتول 165 جم
update public.products set name_en = 'Dettol skin care soap 165 g', name_fr = 'Savon Dettol soin de la peau 165 g' where id = 'pos-18804' and name_en is null;
-- pos-18805 | صابونه اوريجنال ديتول 165 جم
update public.products set name_en = 'Dettol original soap 165 g', name_fr = 'Savon Dettol original 165 g' where id = 'pos-18805' and name_en is null;
-- pos-18806 | صابون كوول ازرق ديتول 165 جم
update public.products set name_en = 'Dettol cool blue soap 165 g', name_fr = 'Savon Dettol bleu fraîcheur 165 g' where id = 'pos-18806' and name_en is null;
-- pos-19088 | صابون 85 جرام ديتول .
update public.products set name_en = 'Dettol soap 85 g', name_fr = 'Savon Dettol 85 g' where id = 'pos-19088' and name_en is null;
-- pos-19089 | صابون 85 جرام ديتول ..
update public.products set name_en = 'Dettol soap 85 g', name_fr = 'Savon Dettol 85 g' where id = 'pos-19089' and name_en is null;
-- pos-19090 | صابون 85 جرام ديتول مضاد للبكتريا
update public.products set name_en = 'Dettol antibacterial soap 85 g', name_fr = 'Savon antibactérien Dettol 85 g' where id = 'pos-19090' and name_en is null;
-- pos-19091 | صابون 85 جرام ديتول جدد نشاطك
update public.products set name_en = 'Dettol soap 85 g, refreshing', name_fr = 'Savon Dettol 85 g, tonifiant' where id = 'pos-19091' and name_en is null;
-- pos-19092 | صابون 85 جرام ديتول الاصلي
update public.products set name_en = 'Dettol original soap 85 g', name_fr = 'Savon Dettol original 85 g' where id = 'pos-19092' and name_en is null;
-- pos-19093 | صابون 85 جرام ديتول كول (أزرق)
update public.products set name_en = 'Dettol cool soap 85 g, blue', name_fr = 'Savon Dettol fraîcheur 85 g, bleu' where id = 'pos-19093' and name_en is null;
-- pos-19817 | هاند ووش ديتول عنايه بشره200 مل
update public.products set name_en = 'Dettol skin care hand wash 200 ml', name_fr = 'Savon mains soin Dettol 200 ml' where id = 'pos-19817' and name_en is null;
-- pos-19818 | هاند ووش ديتول اصلى 200 مل
update public.products set name_en = 'Dettol original hand wash 200 ml', name_fr = 'Savon mains original Dettol 200 ml' where id = 'pos-19818' and name_en is null;
-- pos-20011 | مطهر و قاتل جراثيم ديتول 475 مل
update public.products set name_en = 'Dettol disinfectant and germ killer 475 ml', name_fr = 'Désinfectant et anti-germes Dettol 475 ml' where id = 'pos-20011' and name_en is null;
-- pos-20012 | ماك اكوا مطهر ديتول 650مل
update public.products set name_en = 'Dettol Mac Aqua disinfectant 650 ml', name_fr = 'Désinfectant Dettol Mac Aqua 650 ml' where id = 'pos-20012' and name_en is null;
-- pos-20236 | صابون 115 جرام ديتول بالعسل واللوز
update public.products set name_en = 'Dettol soap 115 g, honey and almond', name_fr = 'Savon Dettol 115 g, miel et amande' where id = 'pos-20236' and name_en is null;
-- pos-6828 | فنيك العاشر 350مل
update public.products set name_en = 'El Asher phenic disinfectant 350 ml', name_fr = 'Désinfectant phéniqué El Asher 350 ml' where id = 'pos-6828' and name_en is null;
-- pos-6829 | مطهر فايتر فلاش 945مل+25%مجانا
update public.products set name_en = 'Fighter Flash disinfectant 945 ml plus 25% free', name_fr = 'Désinfectant Fighter Flash 945 ml plus 25% gratuit' where id = 'pos-6829' and name_en is null;
-- pos-783 | مطهر ديتول 120 مل
update public.products set name_en = 'Dettol disinfectant 120 ml', name_fr = 'Désinfectant Dettol 120 ml' where id = 'pos-783' and name_en is null;
-- pos-784 | مطهر ديتول سائل 235 مل
update public.products set name_en = 'Dettol liquid disinfectant 235 ml', name_fr = 'Désinfectant liquide Dettol 235 ml' where id = 'pos-784' and name_en is null;
-- pos-786 | مطهر ديتول سائل 50 مل
update public.products set name_en = 'Dettol liquid disinfectant 50 ml', name_fr = 'Désinfectant liquide Dettol 50 ml' where id = 'pos-786' and name_en is null;
-- pos-798 | مطهر ديتول ماك كيس 200 مل لافندر
update public.products set name_en = 'Dettol Mac sachet 200 ml, lavender', name_fr = 'Sachet Dettol Mac 200 ml, lavande' where id = 'pos-798' and name_en is null;
-- pos-808 | صابون ديتول 165 جم
update public.products set name_en = 'Dettol soap 165 g', name_fr = 'Savon Dettol 165 g' where id = 'pos-808' and name_en is null;
