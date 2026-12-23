-- 20270255_product_names_79.sql
--
-- Product names, batch 79: the first 80 unnamed rows of «عصائر», in id order.
-- The department is read as coalesce(category_override, category_id).
--
-- Same rules as batches 1 to 78. بيور on Lamar is the Pure line, مشروب is the
-- drink line, عرض 3 قطع is a pack of 3 and stays in the name.
-- Every statement carries the live Arabic name it was built from, and is
-- guarded with "and name_en is null". Safe to re-run.

-- pos-11294 | فروتي عصير مانجو
update public.products set name_en = 'Frooty mango juice', name_fr = 'Jus de mangue Frooty' where id = 'pos-11294' and name_en is null;
-- pos-12123 | عصير مانجو المراعي عرض 3 قطع
update public.products set name_en = 'Almarai mango juice, pack of 3', name_fr = 'Jus de mangue Almarai, lot de 3' where id = 'pos-12123' and name_en is null;
-- pos-12229 | عرض عصير 3قطع المراعي
update public.products set name_en = 'Almarai juice, pack of 3', name_fr = 'Jus Almarai, lot de 3' where id = 'pos-12229' and name_en is null;
-- pos-1301 | تفاح لمار بيور 1 لتر
update public.products set name_en = 'Lamar Pure apple 1 L', name_fr = 'Lamar Pure pomme 1 L' where id = 'pos-1301' and name_en is null;
-- pos-1302 | برتقال لمار بيور 1 لتر
update public.products set name_en = 'Lamar Pure orange 1 L', name_fr = 'Lamar Pure orange 1 L' where id = 'pos-1302' and name_en is null;
-- pos-1303 | عنب لمار بيور 1 لتر
update public.products set name_en = 'Lamar Pure grape 1 L', name_fr = 'Lamar Pure raisin 1 L' where id = 'pos-1303' and name_en is null;
-- pos-1304 | توت لمار بيور 1 لتر
update public.products set name_en = 'Lamar Pure berry 1 L', name_fr = 'Lamar Pure fruits rouges 1 L' where id = 'pos-1304' and name_en is null;
-- pos-1305 | اناناس لمار بيور 1 لتر
update public.products set name_en = 'Lamar Pure pineapple 1 L', name_fr = 'Lamar Pure ananas 1 L' where id = 'pos-1305' and name_en is null;
-- pos-1306 | مانجو لمار بيور 1 لتر
update public.products set name_en = 'Lamar Pure mango 1 L', name_fr = 'Lamar Pure mangue 1 L' where id = 'pos-1306' and name_en is null;
-- pos-1307 | رمان لمار بيور 1 لتر
update public.products set name_en = 'Lamar Pure pomegranate 1 L', name_fr = 'Lamar Pure grenade 1 L' where id = 'pos-1307' and name_en is null;
-- pos-1310 | برتقال لمار بيور 200 مل
update public.products set name_en = 'Lamar Pure orange 200 ml', name_fr = 'Lamar Pure orange 200 ml' where id = 'pos-1310' and name_en is null;
-- pos-1311 | مانجو لمار بيور 200 مل
update public.products set name_en = 'Lamar Pure mango 200 ml', name_fr = 'Lamar Pure mangue 200 ml' where id = 'pos-1311' and name_en is null;
-- pos-1312 | تفاح لمار بيور 200 مل
update public.products set name_en = 'Lamar Pure apple 200 ml', name_fr = 'Lamar Pure pomme 200 ml' where id = 'pos-1312' and name_en is null;
-- pos-1313 | رمان لمار بيور 200 مل
update public.products set name_en = 'Lamar Pure pomegranate 200 ml', name_fr = 'Lamar Pure grenade 200 ml' where id = 'pos-1313' and name_en is null;
-- pos-1314 | اناناس لمار بيور 200 مل
update public.products set name_en = 'Lamar Pure pineapple 200 ml', name_fr = 'Lamar Pure ananas 200 ml' where id = 'pos-1314' and name_en is null;
-- pos-1315 | جوافه لمار مشروب 1 لتر
update public.products set name_en = 'Lamar drink guava 1 L', name_fr = 'Boisson Lamar goyave 1 L' where id = 'pos-1315' and name_en is null;
-- pos-1316 | اناناس لمار مشروب 1 لتر
update public.products set name_en = 'Lamar drink pineapple 1 L', name_fr = 'Boisson Lamar ananas 1 L' where id = 'pos-1316' and name_en is null;
-- pos-1317 | برتقال لمار مشروب 1 لتر
update public.products set name_en = 'Lamar drink orange 1 L', name_fr = 'Boisson Lamar orange 1 L' where id = 'pos-1317' and name_en is null;
-- pos-1318 | مانجو لمار مشروب 1 لتر
update public.products set name_en = 'Lamar drink mango 1 L', name_fr = 'Boisson Lamar mangue 1 L' where id = 'pos-1318' and name_en is null;
-- pos-1319 | خوخ لمار مشروب 1 لتر
update public.products set name_en = 'Lamar drink peach 1 L', name_fr = 'Boisson Lamar pêche 1 L' where id = 'pos-1319' and name_en is null;
-- pos-1320 | تفاح لمار مشروب 1 لتر
update public.products set name_en = 'Lamar drink apple 1 L', name_fr = 'Boisson Lamar pomme 1 L' where id = 'pos-1320' and name_en is null;
-- pos-1321 | كوكتيل لمار مشروب 1 لتر
update public.products set name_en = 'Lamar drink cocktail 1 L', name_fr = 'Boisson Lamar cocktail 1 L' where id = 'pos-1321' and name_en is null;
-- pos-1322 | ليمون نعناع لمار مشروب 1 لتر
update public.products set name_en = 'Lamar drink lemon mint 1 L', name_fr = 'Boisson Lamar citron menthe 1 L' where id = 'pos-1322' and name_en is null;
-- pos-1323 | جوافه لمار مشروب 200 مل
update public.products set name_en = 'Lamar drink guava 200 ml', name_fr = 'Boisson Lamar goyave 200 ml' where id = 'pos-1323' and name_en is null;
-- pos-1324 | مانجو لمار مشروب 200 مل
update public.products set name_en = 'Lamar drink mango 200 ml', name_fr = 'Boisson Lamar mangue 200 ml' where id = 'pos-1324' and name_en is null;
-- pos-1325 | برتقال لمار مشروب 200 مل
update public.products set name_en = 'Lamar drink orange 200 ml', name_fr = 'Boisson Lamar orange 200 ml' where id = 'pos-1325' and name_en is null;
-- pos-1326 | تفاح لمار مشروب 200 مل
update public.products set name_en = 'Lamar drink apple 200 ml', name_fr = 'Boisson Lamar pomme 200 ml' where id = 'pos-1326' and name_en is null;
-- pos-1328 | كوكتيل لمار مشروب 200 مل
update public.products set name_en = 'Lamar drink cocktail 200 ml', name_fr = 'Boisson Lamar cocktail 200 ml' where id = 'pos-1328' and name_en is null;
-- pos-1329 | اناناس لمار مشروب 200 مل
update public.products set name_en = 'Lamar drink pineapple 200 ml', name_fr = 'Boisson Lamar ananas 200 ml' where id = 'pos-1329' and name_en is null;
-- pos-13486 | عصير جوز هند جهينه 235 ملل
update public.products set name_en = 'Juhayna coconut juice 235 ml', name_fr = 'Jus de coco Juhayna 235 ml' where id = 'pos-13486' and name_en is null;
-- pos-13544 | عصير جوز هند جهينه 1 لتر
update public.products set name_en = 'Juhayna coconut juice 1 L', name_fr = 'Jus de coco Juhayna 1 L' where id = 'pos-13544' and name_en is null;
-- pos-14075 | عرض عصير 3قطع المراعي جوافه
update public.products set name_en = 'Almarai guava juice, pack of 3', name_fr = 'Jus de goyave Almarai, lot de 3' where id = 'pos-14075' and name_en is null;
-- pos-14311 | عصير مون شيري جهينه 235 ملل
update public.products set name_en = 'Juhayna Mon Cherry juice 235 ml', name_fr = 'Jus Mon Cherry Juhayna 235 ml' where id = 'pos-14311' and name_en is null;
-- pos-14552 | عصير مزارع دينا اناناس 250 ملل
update public.products set name_en = 'Dina Farms pineapple juice 250 ml', name_fr = 'Jus d''ananas Dina Farms 250 ml' where id = 'pos-14552' and name_en is null;
-- pos-14616 | عصير مزارع دينا اناناس 850 ملل
update public.products set name_en = 'Dina Farms pineapple juice 850 ml', name_fr = 'Jus d''ananas Dina Farms 850 ml' where id = 'pos-14616' and name_en is null;
-- pos-14707 | عصير سريع التحضير 400 جرام ابو عوف برتقال
update public.products set name_en = 'Abu Auf instant orange juice 400 g', name_fr = 'Jus d''orange instantané Abu Auf 400 g' where id = 'pos-14707' and name_en is null;
-- pos-14796 | عصير بودر عمان وزن
update public.products set name_en = 'Oman juice powder by weight', name_fr = 'Poudre de jus Oman au poids' where id = 'pos-14796' and name_en is null;
-- pos-15521 | عصير روتس انواع
update public.products set name_en = 'Roots juice, assorted', name_fr = 'Jus Roots, assortis' where id = 'pos-15521' and name_en is null;
-- pos-15966 | عصير توت بالليمون فيمتو 240 ملل
update public.products set name_en = 'Vimto berry and lemon juice 240 ml', name_fr = 'Jus Vimto fruits rouges et citron 240 ml' where id = 'pos-15966' and name_en is null;
-- pos-16006 | عصير مانجو ياس 200 ملل
update public.products set name_en = 'Yas mango juice 200 ml', name_fr = 'Jus de mangue Yas 200 ml' where id = 'pos-16006' and name_en is null;
-- pos-16007 | عصير تفاح ياس 200 ملل
update public.products set name_en = 'Yas apple juice 200 ml', name_fr = 'Jus de pomme Yas 200 ml' where id = 'pos-16007' and name_en is null;
-- pos-16151 | عصير سن توب دراجون 250 مل
update public.products set name_en = 'Sun Top dragon fruit juice 250 ml', name_fr = 'Jus fruit du dragon Sun Top 250 ml' where id = 'pos-16151' and name_en is null;
-- pos-16152 | عصير سن توب يوسفى 250 مل
update public.products set name_en = 'Sun Top tangerine juice 250 ml', name_fr = 'Jus mandarine Sun Top 250 ml' where id = 'pos-16152' and name_en is null;
-- pos-16367 | عصير اصلان 235 مل
update public.products set name_en = 'Aslan juice 235 ml', name_fr = 'Jus Aslan 235 ml' where id = 'pos-16367' and name_en is null;
-- pos-16368 | عصير اصلان مانجا 235 مل
update public.products set name_en = 'Aslan mango juice 235 ml', name_fr = 'Jus de mangue Aslan 235 ml' where id = 'pos-16368' and name_en is null;
-- pos-16369 | عصير اصلان مانجا خوخ 235 مل
update public.products set name_en = 'Aslan mango peach juice 235 ml', name_fr = 'Jus mangue pêche Aslan 235 ml' where id = 'pos-16369' and name_en is null;
-- pos-16371 | عصير اصلان جوافه 235 ملل
update public.products set name_en = 'Aslan guava juice 235 ml', name_fr = 'Jus de goyave Aslan 235 ml' where id = 'pos-16371' and name_en is null;
-- pos-16483 | عصير بودر تانج 40 جم
update public.products set name_en = 'Tang juice powder 40 g', name_fr = 'Poudre de jus Tang 40 g' where id = 'pos-16483' and name_en is null;
-- pos-16694 | عصير اناناس اصلان 235 مل
update public.products set name_en = 'Aslan pineapple juice 235 ml', name_fr = 'Jus d''ananas Aslan 235 ml' where id = 'pos-16694' and name_en is null;
-- pos-16702 | عصير اصلان برتقال لتر
update public.products set name_en = 'Aslan orange juice 1 L', name_fr = 'Jus d''orange Aslan 1 L' where id = 'pos-16702' and name_en is null;
-- pos-16703 | عصير اصلان تفاح لتر
update public.products set name_en = 'Aslan apple juice 1 L', name_fr = 'Jus de pomme Aslan 1 L' where id = 'pos-16703' and name_en is null;
-- pos-16802 | عصير بودر تانج برتقال 20 جرام
update public.products set name_en = 'Tang orange juice powder 20 g', name_fr = 'Poudre de jus Tang orange 20 g' where id = 'pos-16802' and name_en is null;
-- pos-16803 | عصير بودر تانج مانجو 20 جرام
update public.products set name_en = 'Tang mango juice powder 20 g', name_fr = 'Poudre de jus Tang mangue 20 g' where id = 'pos-16803' and name_en is null;
-- pos-16957 | عصير 225 ملل كل يوم جوافة
update public.products set name_en = 'Kol Yom guava juice 225 ml', name_fr = 'Jus de goyave Kol Yom 225 ml' where id = 'pos-16957' and name_en is null;
-- pos-16958 | عصير 225 ملل كل يوم كوكتيل
update public.products set name_en = 'Kol Yom cocktail juice 225 ml', name_fr = 'Jus cocktail Kol Yom 225 ml' where id = 'pos-16958' and name_en is null;
-- pos-1733 | عصير بودر تانج برتقال 25 جم
update public.products set name_en = 'Tang orange juice powder 25 g', name_fr = 'Poudre de jus Tang orange 25 g' where id = 'pos-1733' and name_en is null;
-- pos-1734 | عصير بودر تانج مانجو 25 جم
update public.products set name_en = 'Tang mango juice powder 25 g', name_fr = 'Poudre de jus Tang mangue 25 g' where id = 'pos-1734' and name_en is null;
-- pos-18421 | عصير سريع التحضير 400 جرام ابو عوف قمر الدين
update public.products set name_en = 'Abu Auf qamar al-din instant juice 400 g', name_fr = 'Jus instantané qamar al-din Abu Auf 400 g' where id = 'pos-18421' and name_en is null;
-- pos-18422 | عصير سريع التحضير 400 جرام ابو عوف مانجو
update public.products set name_en = 'Abu Auf mango instant juice 400 g', name_fr = 'Jus instantané mangue Abu Auf 400 g' where id = 'pos-18422' and name_en is null;
-- pos-18672 | عصير انبوبه برلين ليكر 25 مللى
update public.products set name_en = 'Berlin Licker juice tube 25 ml', name_fr = 'Tube de jus Berlin Licker 25 ml' where id = 'pos-18672' and name_en is null;
-- pos-18677 | عصير بطعم الراسبيرى موجو موجو 320 مللى
update public.products set name_en = 'Mojo Mojo raspberry juice 320 ml', name_fr = 'Jus Mojo Mojo framboise 320 ml' where id = 'pos-18677' and name_en is null;
-- pos-18679 | عصير بطعم الليتشى موجو موجو 320 مللى
update public.products set name_en = 'Mojo Mojo lychee juice 320 ml', name_fr = 'Jus Mojo Mojo litchi 320 ml' where id = 'pos-18679' and name_en is null;
-- pos-18680 | عصير بطعم الكشمش الاسود موجو موجو 320 مللى
update public.products set name_en = 'Mojo Mojo blackcurrant juice 320 ml', name_fr = 'Jus Mojo Mojo cassis 320 ml' where id = 'pos-18680' and name_en is null;
-- pos-18681 | عصير بطعم الفراوله موجو موجو 320 مللى
update public.products set name_en = 'Mojo Mojo strawberry juice 320 ml', name_fr = 'Jus Mojo Mojo fraise 320 ml' where id = 'pos-18681' and name_en is null;
-- pos-18682 | عصير بطعم الباشن فروت موجو موجو 320 مللى
update public.products set name_en = 'Mojo Mojo passion fruit juice 320 ml', name_fr = 'Jus Mojo Mojo fruit de la passion 320 ml' where id = 'pos-18682' and name_en is null;
-- pos-18683 | عصير بطعم الاناناس موجو موجو 320 مللى
update public.products set name_en = 'Mojo Mojo pineapple juice 320 ml', name_fr = 'Jus Mojo Mojo ananas 320 ml' where id = 'pos-18683' and name_en is null;
-- pos-19522 | عصير بطعم البطيخ موجو موجو 320 مللى
update public.products set name_en = 'Mojo Mojo watermelon juice 320 ml', name_fr = 'Jus Mojo Mojo pastèque 320 ml' where id = 'pos-19522' and name_en is null;
-- pos-19523 | عصير بطعم العنب موجو موجو 320 مللى
update public.products set name_en = 'Mojo Mojo grape juice 320 ml', name_fr = 'Jus Mojo Mojo raisin 320 ml' where id = 'pos-19523' and name_en is null;
-- pos-2100 | شربات فيتراك نعناع 650 مل
update public.products set name_en = 'Vitrac mint sherbet 650 ml', name_fr = 'Sorbet menthe Vitrac 650 ml' where id = 'pos-2100' and name_en is null;
-- pos-2102 | شربات فيتراك ورد650 مل
update public.products set name_en = 'Vitrac rose sherbet 650 ml', name_fr = 'Sorbet rose Vitrac 650 ml' where id = 'pos-2102' and name_en is null;
-- pos-2104 | شربات فيتراك فراوله 650مل
update public.products set name_en = 'Vitrac strawberry sherbet 650 ml', name_fr = 'Sorbet fraise Vitrac 650 ml' where id = 'pos-2104' and name_en is null;
-- pos-246 | عصير بيتى كوكتيل 235 مل
update public.products set name_en = 'Betty cocktail juice 235 ml', name_fr = 'Jus cocktail Betty 235 ml' where id = 'pos-246' and name_en is null;
-- pos-247 | عصير بيتى مانجو 235 مل
update public.products set name_en = 'Betty mango juice 235 ml', name_fr = 'Jus de mangue Betty 235 ml' where id = 'pos-247' and name_en is null;
-- pos-248 | عصير بيتى تفاح 235 مل
update public.products set name_en = 'Betty apple juice 235 ml', name_fr = 'Jus de pomme Betty 235 ml' where id = 'pos-248' and name_en is null;
-- pos-249 | عصير بيتى جوافه 235 مل
update public.products set name_en = 'Betty guava juice 235 ml', name_fr = 'Jus de goyave Betty 235 ml' where id = 'pos-249' and name_en is null;
-- pos-250 | عصير بيتى برتقال 235مل
update public.products set name_en = 'Betty orange juice 235 ml', name_fr = 'Jus d''orange Betty 235 ml' where id = 'pos-250' and name_en is null;
-- pos-255 | عصير بيتى برتقال 1 لتر
update public.products set name_en = 'Betty orange juice 1 L', name_fr = 'Jus d''orange Betty 1 L' where id = 'pos-255' and name_en is null;
-- pos-256 | عصير بيتى تفاح 1 لتر
update public.products set name_en = 'Betty apple juice 1 L', name_fr = 'Jus de pomme Betty 1 L' where id = 'pos-256' and name_en is null;
-- pos-257 | عصير بيتى مانجو 1 لتر
update public.products set name_en = 'Betty mango juice 1 L', name_fr = 'Jus de mangue Betty 1 L' where id = 'pos-257' and name_en is null;
-- pos-258 | عصير بيتى كوكتيل 1 لتر
update public.products set name_en = 'Betty cocktail juice 1 L', name_fr = 'Jus cocktail Betty 1 L' where id = 'pos-258' and name_en is null;
