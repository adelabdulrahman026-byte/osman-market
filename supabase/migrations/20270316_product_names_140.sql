-- 20270316_product_names_140.sql
--
-- Product names: the 39 remaining unnamed rows of «لحوم - أسماك» + «مجمدات» + «بكر تواليت» + «زيت اطفال» + «شوربة» + «مجمدات اسماك» + «زبدة الفول السوداني» + «عناية شخصية» + «حلويات», in id order.
--
-- Same rules as the batches before it. The long tail: fish, frozen goods, toilet tissue, baby oil, soups, peanut butter and two single rows.
-- Every statement carries the live Arabic name it was built from, and is
-- guarded with "and name_en is null". Safe to re-run.

-- pos-1049 | سردين صن شاين حار 125جم
update public.products set name_en = 'Sunshine spicy sardines 125 g', name_fr = 'Sardines épicées Sunshine 125 g' where id = 'pos-1049' and name_en is null;
-- pos-3885 | ماكريل صن شاين 145 جم
update public.products set name_en = 'Sunshine mackerel 145 g', name_fr = 'Maquereau Sunshine 145 g' where id = 'pos-3885' and name_en is null;
-- pos-3886 | ماكريل صن شاين 350 جم
update public.products set name_en = 'Sunshine mackerel 350 g', name_fr = 'Maquereau Sunshine 350 g' where id = 'pos-3886' and name_en is null;
-- pos-7934 | سردين صن شاين 125جم
update public.products set name_en = 'Sunshine sardines 125 g', name_fr = 'Sardines Sunshine 125 g' where id = 'pos-7934' and name_en is null;
-- pos-9214 | لحم لانشون بوردن بقري 320جم
update public.products set name_en = 'Borden beef luncheon meat 320 g', name_fr = 'Luncheon de bœuf Borden 320 g' where id = 'pos-9214' and name_en is null;
-- pos-9504 | مفتت امريكانا 140 جم
update public.products set name_en = 'Americana flaked tuna 140 g', name_fr = 'Thon émietté Americana 140 g' where id = 'pos-9504' and name_en is null;
-- pos-10814 | فراولة مجمده كاملة بسمة 400جم
update public.products set name_en = 'Basma frozen whole strawberries 400 g', name_fr = 'Fraises entières surgelées Basma 400 g' where id = 'pos-10814' and name_en is null;
-- pos-14593 | بطاطس مجمده بوتيتو 2.5 كيلو
update public.products set name_en = 'Potato frozen potatoes 2.5 kg', name_fr = 'Pommes de terre surgelées Potato 2,5 kg' where id = 'pos-14593' and name_en is null;
-- pos-14967 | بطاطس مجمده بوتيتو 1 كيلو
update public.products set name_en = 'Potato frozen potatoes 1 kg', name_fr = 'Pommes de terre surgelées Potato 1 kg' where id = 'pos-14967' and name_en is null;
-- pos-16660 | بط مجمد العاصي وزن
update public.products set name_en = 'El Assi frozen duck, by weight', name_fr = 'Canard surgelé El Assi, au poids' where id = 'pos-16660' and name_en is null;
-- pos-19848 | فراخ مجمد شهد 1100-1200 جم
update public.products set name_en = 'Shahd frozen chicken 1100 to 1200 g', name_fr = 'Poulet surgelé Shahd 1100 à 1200 g' where id = 'pos-19848' and name_en is null;
-- pos-20211 | فراخ مجمد شهد 1000 -1100 جم
update public.products set name_en = 'Shahd frozen chicken 1000 to 1100 g', name_fr = 'Poulet surgelé Shahd 1000 à 1100 g' where id = 'pos-20211' and name_en is null;
-- pos-11461 | مناديل تواليت وايت 2 رول مضغوط
update public.products set name_en = 'White toilet tissue, 2 compressed rolls', name_fr = 'Papier toilette White, 2 rouleaux compressés' where id = 'pos-11461' and name_en is null;
-- pos-2143 | مناديل تواليت فاين سمارت جامبو
update public.products set name_en = 'Fine Smart jumbo toilet tissue', name_fr = 'Papier toilette Fine Smart jumbo' where id = 'pos-2143' and name_en is null;
-- pos-4006 | مناديل تواليت زينة مضغوط 6 ق
update public.products set name_en = 'Zeina compressed toilet tissue, 6 rolls', name_fr = 'Papier toilette Zeina compressé, 6 rouleaux' where id = 'pos-4006' and name_en is null;
-- pos-6450 | مناديل وايت تواليت مضغوط 6ق
update public.products set name_en = 'White compressed toilet tissue, 6 rolls', name_fr = 'Papier toilette White compressé, 6 rouleaux' where id = 'pos-6450' and name_en is null;
-- pos-6635 | مناديل تواليت فاين سمارت 6 رول
update public.products set name_en = 'Fine Smart toilet tissue, 6 rolls', name_fr = 'Papier toilette Fine Smart, 6 rouleaux' where id = 'pos-6635' and name_en is null;
-- pos-9400 | مناديل تواليت فاين كومفورت 20+4ق
update public.products set name_en = 'Fine Comfort toilet tissue, 20 plus 4 rolls', name_fr = 'Papier toilette Fine Comfort, 20 plus 4 rouleaux' where id = 'pos-9400' and name_en is null;
-- pos-13169 | جيل زيت اطفال جونسون بالصبار 200 مل
update public.products set name_en = 'Johnson''s baby oil gel with aloe 200 ml', name_fr = 'Gel huile bébé Johnson''s à l''aloès 200 ml' where id = 'pos-13169' and name_en is null;
-- pos-2387 | زيت اطفال جونسون 75 مل عادي اطفال
update public.products set name_en = 'Johnson''s baby oil 75 ml, regular', name_fr = 'Huile bébé Johnson''s 75 ml, classique' where id = 'pos-2387' and name_en is null;
-- pos-2388 | زيت اطفال جونسون 75 مل بالصبار
update public.products set name_en = 'Johnson''s baby oil 75 ml, aloe', name_fr = 'Huile bébé Johnson''s 75 ml, aloès' where id = 'pos-2388' and name_en is null;
-- pos-2389 | زيت اطفال جونسون 75مل وقت النوم بالافندر
update public.products set name_en = 'Johnson''s baby oil 75 ml, bedtime lavender', name_fr = 'Huile bébé Johnson''s 75 ml, lavande avant dodo' where id = 'pos-2389' and name_en is null;
-- pos-2390 | زيت اطفال جونسون 200 مللى
update public.products set name_en = 'Johnson''s baby oil 200 ml', name_fr = 'Huile bébé Johnson''s 200 ml' where id = 'pos-2390' and name_en is null;
-- pos-2468 | زيت اطفال جونسون وقت النوم 200 مل
update public.products set name_en = 'Johnson''s baby oil bedtime 200 ml', name_fr = 'Huile bébé Johnson''s avant dodo 200 ml' where id = 'pos-2468' and name_en is null;
-- pos-15306 | شوربة جيفركس خضار
update public.products set name_en = 'Geefrex vegetable soup', name_fr = 'Soupe de légumes Geefrex' where id = 'pos-15306' and name_en is null;
-- pos-4042 | شوربة كنور كريمه الدجاج 60 جم
update public.products set name_en = 'Knorr chicken cream soup 60 g', name_fr = 'Soupe crème de poulet Knorr 60 g' where id = 'pos-4042' and name_en is null;
-- pos-4587 | شوربة كنور كريمه الخضروات 70 جم
update public.products set name_en = 'Knorr vegetable cream soup 70 g', name_fr = 'Soupe crème de légumes Knorr 70 g' where id = 'pos-4587' and name_en is null;
-- pos-4712 | شوربة بهارات فراخ
update public.products set name_en = 'Chicken seasoning soup, by weight', name_fr = 'Soupe d''assaisonnement au poulet, au poids' where id = 'pos-4712' and name_en is null;
-- pos-6395 | شوربة كنور دجاج بالشعرية 56 جم
update public.products set name_en = 'Knorr chicken noodle soup 56 g', name_fr = 'Soupe poulet aux vermicelles Knorr 56 g' where id = 'pos-6395' and name_en is null;
-- pos-1606 | كابوريا اتش ام صوابع 250 جم
update public.products set name_en = 'HM crab sticks 250 g', name_fr = 'Bâtonnets de crabe HM 250 g' where id = 'pos-1606' and name_en is null;
-- pos-1607 | جمبرى اتش ام 400 جم 40/20
update public.products set name_en = 'HM shrimp 400 g, 40/20', name_fr = 'Crevettes HM 400 g, 40/20' where id = 'pos-1607' and name_en is null;
-- pos-3285 | بطارخ رنجة
update public.products set name_en = 'Herring roe, by weight', name_fr = 'Œufs de hareng, au poids' where id = 'pos-3285' and name_en is null;
-- pos-4150 | جمبرى اماراتي صناره 400 جم 120/80
update public.products set name_en = 'Emirati hook-caught shrimp 400 g, 120/80', name_fr = 'Crevettes émiraties à l''hameçon 400 g, 120/80' where id = 'pos-4150' and name_en is null;
-- pos-4922 | اصابع كابوريا سوريمى الركن الازرق 250 جم
update public.products set name_en = 'Blue Corner surimi crab sticks 250 g', name_fr = 'Bâtonnets de surimi Blue Corner 250 g' where id = 'pos-4922' and name_en is null;
-- pos-7205 | زبدة ابو عوف فول سوداني 330جم
update public.products set name_en = 'Abu Auf peanut butter 330 g', name_fr = 'Beurre de cacahuète Abu Auf 330 g' where id = 'pos-7205' and name_en is null;
-- pos-883 | زبدة الفول السودانى دوبيلا ناعمة 340جم
update public.products set name_en = 'Dubela smooth peanut butter 340 g', name_fr = 'Beurre de cacahuète lisse Dubela 340 g' where id = 'pos-883' and name_en is null;
-- pos-888 | زبدة الفول السودانى دوبيلا خشنة 340 جم
update public.products set name_en = 'Dubela crunchy peanut butter 340 g', name_fr = 'Beurre de cacahuète crunchy Dubela 340 g' where id = 'pos-888' and name_en is null;
-- pos-2462 | كريم جونسون مرطب بالجلسرين 100 جم
update public.products set name_en = 'Johnson''s glycerin moisturising cream 100 g', name_fr = 'Crème hydratante à la glycérine Johnson''s 100 g' where id = 'pos-2462' and name_en is null;
-- pos-2835 | جيلى هاريبو كولا 17 جم
update public.products set name_en = 'Haribo cola jelly 17 g', name_fr = 'Gelée cola Haribo 17 g' where id = 'pos-2835' and name_en is null;
