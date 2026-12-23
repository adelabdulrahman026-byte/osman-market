-- 20270252_product_names_76.sql
--
-- Product names, batch 76: the first 80 unnamed rows of «لحوم بلدي», in id order.
-- This is the butcher counter, so the cut is the name and the kilo stays in the
-- unit column, never in the name.
--
-- شمبري, نيفا, دوش, طرب and سدق are counter cuts with no English word, so they
-- stay as the counter says them. موزة is moza, ريش is chops, كوارع trotters,
-- مخاصي makhasi and عصعوص the osso buco cut.
--
-- Every statement carries the live Arabic name it was built from, and is
-- guarded with "and name_en is null". Safe to re-run.

-- hany-1 | شمبري بالعظم
update public.products set name_en = 'Shimbri with bone', name_fr = 'Shimbri avec os' where id = 'hany-1' and name_en is null;
-- hany-10 | فلتو صافي
update public.products set name_en = 'Pure fillet', name_fr = 'Filet pur' where id = 'hany-10' and name_en is null;
-- hany-101 | برام أرز سادة
update public.products set name_en = 'Plain rice bram', name_fr = 'Bram de riz nature' where id = 'hany-101' and name_en is null;
-- hany-102 | برام تورلي
update public.products set name_en = 'Torly bram', name_fr = 'Bram torly' where id = 'hany-102' and name_en is null;
-- hany-103 | تورلي + صدر
update public.products set name_en = 'Torly with chicken breast', name_fr = 'Torly au blanc de poulet' where id = 'hany-103' and name_en is null;
-- hany-104 | تورلي + ورك
update public.products set name_en = 'Torly with chicken thigh', name_fr = 'Torly à la cuisse de poulet' where id = 'hany-104' and name_en is null;
-- hany-105 | مكرونة بشاميل وسط
update public.products set name_en = 'Bechamel pasta, medium', name_fr = 'Pâtes béchamel, moyen' where id = 'hany-105' and name_en is null;
-- hany-107 | رقاق باللحمة
update public.products set name_en = 'Rakakat with meat', name_fr = 'Rakakat à la viande' where id = 'hany-107' and name_en is null;
-- hany-108 | محاشي مشكل وسط
update public.products set name_en = 'Mixed mahshi, medium', name_fr = 'Mahshi mixte, moyen' where id = 'hany-108' and name_en is null;
-- hany-11 | مفروم
update public.products set name_en = 'Minced meat', name_fr = 'Viande hachée' where id = 'hany-11' and name_en is null;
-- hany-110 | محاشي ورق عنب وسط
update public.products set name_en = 'Vine leaf mahshi, medium', name_fr = 'Mahshi feuilles de vigne, moyen' where id = 'hany-110' and name_en is null;
-- hany-112 | برام أرز باللحمة وسط
update public.products set name_en = 'Meat rice bram, medium', name_fr = 'Bram riz à la viande, moyen' where id = 'hany-112' and name_en is null;
-- hany-114 | كبدة مشوي
update public.products set name_en = 'Grilled liver', name_fr = 'Foie grillé' where id = 'hany-114' and name_en is null;
-- hany-115 | فرخة مشوية
update public.products set name_en = 'Grilled chicken', name_fr = 'Poulet grillé' where id = 'hany-115' and name_en is null;
-- hany-116 | ريش بتلو مشوي
update public.products set name_en = 'Grilled veal chops', name_fr = 'Côtes de veau grillées' where id = 'hany-116' and name_en is null;
-- hany-117 | كفتة ضاني
update public.products set name_en = 'Lamb kofta', name_fr = 'Kofta d''agneau' where id = 'hany-117' and name_en is null;
-- hany-118 | فرد حمام مشوي
update public.products set name_en = 'Grilled pigeon', name_fr = 'Pigeon grillé' where id = 'hany-118' and name_en is null;
-- hany-119 | نيفا مشوي
update public.products set name_en = 'Grilled nifa', name_fr = 'Nifa grillée' where id = 'hany-119' and name_en is null;
-- hany-12 | مفروم أحمر
update public.products set name_en = 'Red minced meat', name_fr = 'Viande hachée rouge' where id = 'hany-12' and name_en is null;
-- hany-120 | طاجن لحمة بامية صغير
update public.products set name_en = 'Meat and okra tagine, small', name_fr = 'Tajine viande et gombo, petit' where id = 'hany-120' and name_en is null;
-- hany-121 | طاجن مسقعة سادة نص
update public.products set name_en = 'Plain moussaka tagine, half', name_fr = 'Tajine moussaka nature, demi' where id = 'hany-121' and name_en is null;
-- hany-122 | طاجن برام ارز كيلو سادة
update public.products set name_en = 'Plain rice bram tagine, 1 kg', name_fr = 'Tajine bram de riz nature, 1 kg' where id = 'hany-122' and name_en is null;
-- hany-123 | طبق بطاطس محمرة
update public.products set name_en = 'Plate of fried potatoes', name_fr = 'Assiette de pommes de terre frites' where id = 'hany-123' and name_en is null;
-- hany-13 | عصعوص شمبري
update public.products set name_en = 'Shimbri osso buco', name_fr = 'Osso buco de shimbri' where id = 'hany-13' and name_en is null;
-- hany-14 | كبدة شمبري
update public.products set name_en = 'Shimbri liver', name_fr = 'Foie de shimbri' where id = 'hany-14' and name_en is null;
-- hany-15 | قلوب
update public.products set name_en = 'Hearts', name_fr = 'Cœurs' where id = 'hany-15' and name_en is null;
-- hany-16 | كلاوي
update public.products set name_en = 'Kidneys', name_fr = 'Rognons' where id = 'hany-16' and name_en is null;
-- hany-17 | مخاصي
update public.products set name_en = 'Makhasi (lamb fries)', name_fr = 'Makhasi (animelles d''agneau)' where id = 'hany-17' and name_en is null;
-- hany-18 | ضاني أوزي
update public.products set name_en = 'Lamb ouzi', name_fr = 'Agneau ouzi' where id = 'hany-18' and name_en is null;
-- hany-19 | دوش ضاني
update public.products set name_en = 'Lamb doush', name_fr = 'Agneau doush' where id = 'hany-19' and name_en is null;
-- hany-2 | شمبري مكعبات ملبس
update public.products set name_en = 'Shimbri coated cubes', name_fr = 'Cubes de shimbri panés' where id = 'hany-2' and name_en is null;
-- hany-20 | ريش ضاني
update public.products set name_en = 'Lamb chops', name_fr = 'Côtelettes d''agneau' where id = 'hany-20' and name_en is null;
-- hany-21 | لية ضاني
update public.products set name_en = 'Lamb fat', name_fr = 'Gras d''agneau' where id = 'hany-21' and name_en is null;
-- hany-22 | علاقة ضاني
update public.products set name_en = 'Lamb neck', name_fr = 'Collier d''agneau' where id = 'hany-22' and name_en is null;
-- hany-23 | سجق فاخر
update public.products set name_en = 'Premium sausage', name_fr = 'Saucisse premium' where id = 'hany-23' and name_en is null;
-- hany-24 | برجر فاخر
update public.products set name_en = 'Premium burger', name_fr = 'Burger premium' where id = 'hany-24' and name_en is null;
-- hany-25 | كفتة
update public.products set name_en = 'Kofta', name_fr = 'Kofta' where id = 'hany-25' and name_en is null;
-- hany-26 | كفتة طرب
update public.products set name_en = 'Tarb kofta', name_fr = 'Kofta tarb' where id = 'hany-26' and name_en is null;
-- hany-27 | عصبان
update public.products set name_en = 'Osban', name_fr = 'Osban' where id = 'hany-27' and name_en is null;
-- hany-28 | كوارع عجمية
update public.products set name_en = 'Ajami trotters', name_fr = 'Pieds à l''ajami' where id = 'hany-28' and name_en is null;
-- hany-29 | كوارع بقري
update public.products set name_en = 'Beef trotters', name_fr = 'Pieds de bœuf' where id = 'hany-29' and name_en is null;
-- hany-3 | مكعبات خضار
update public.products set name_en = 'Vegetable cubes', name_fr = 'Cubes de légumes' where id = 'hany-3' and name_en is null;
-- hany-30 | مخ طازج
update public.products set name_en = 'Fresh brain', name_fr = 'Cervelle fraîche' where id = 'hany-30' and name_en is null;
-- hany-31 | بتلو بالعظم
update public.products set name_en = 'Veal with bone', name_fr = 'Veau avec os' where id = 'hany-31' and name_en is null;
-- hany-32 | اسكالوب بتلو
update public.products set name_en = 'Veal escalope', name_fr = 'Escalope de veau' where id = 'hany-32' and name_en is null;
-- hany-33 | ريش بتلو
update public.products set name_en = 'Veal chops', name_fr = 'Côtes de veau' where id = 'hany-33' and name_en is null;
-- hany-34 | كباب بتلو
update public.products set name_en = 'Veal kebab', name_fr = 'Kebab de veau' where id = 'hany-34' and name_en is null;
-- hany-35 | كبدة بتلو
update public.products set name_en = 'Veal liver', name_fr = 'Foie de veau' where id = 'hany-35' and name_en is null;
-- hany-36 | سمبوسك
update public.products set name_en = 'Samosas', name_fr = 'Samoussas' where id = 'hany-36' and name_en is null;
-- hany-37 | كفتة أرز
update public.products set name_en = 'Rice kofta', name_fr = 'Kofta de riz' where id = 'hany-37' and name_en is null;
-- hany-38 | طبق ممبار محشي
update public.products set name_en = 'Stuffed mumbar plate', name_fr = 'Assiette de mumbar farci' where id = 'hany-38' and name_en is null;
-- hany-39 | كبيبة
update public.products set name_en = 'Kibbeh', name_fr = 'Kibbé' where id = 'hany-39' and name_en is null;
-- hany-4 | موزة
update public.products set name_en = 'Moza', name_fr = 'Moza' where id = 'hany-4' and name_en is null;
-- hany-40 | برجر فراخ
update public.products set name_en = 'Chicken burger', name_fr = 'Burger de poulet' where id = 'hany-40' and name_en is null;
-- hany-41 | سدق فراخ
update public.products set name_en = 'Chicken sadeq', name_fr = 'Poulet sadeq' where id = 'hany-41' and name_en is null;
-- hany-42 | شيش فراخ
update public.products set name_en = 'Chicken shish', name_fr = 'Chich taouk' where id = 'hany-42' and name_en is null;
-- hany-43 | كفتة فراخ
update public.products set name_en = 'Chicken kofta', name_fr = 'Kofta de poulet' where id = 'hany-43' and name_en is null;
-- hany-44 | بسطرمة بلدي
update public.products set name_en = 'Baladi pastirma', name_fr = 'Pastirma baladi' where id = 'hany-44' and name_en is null;
-- hany-45 | مشويات مشكل
update public.products set name_en = 'Mixed grill', name_fr = 'Grillade mixte' where id = 'hany-45' and name_en is null;
-- hany-46 | كفتة سيخ
update public.products set name_en = 'Skewer kofta', name_fr = 'Kofta en brochette' where id = 'hany-46' and name_en is null;
-- hany-47 | كفتة شامي
update public.products set name_en = 'Shami kofta', name_fr = 'Kofta chami' where id = 'hany-47' and name_en is null;
-- hany-48 | روزبيف
update public.products set name_en = 'Roast beef', name_fr = 'Rosbif' where id = 'hany-48' and name_en is null;
-- hany-49 | فلتو
update public.products set name_en = 'Fillet', name_fr = 'Filet' where id = 'hany-49' and name_en is null;
-- hany-5 | كباب حلة
update public.products set name_en = 'Kebab hala', name_fr = 'Kebab hala' where id = 'hany-5' and name_en is null;
-- hany-50 | كباب بتلو
update public.products set name_en = 'Veal kebab', name_fr = 'Kebab de veau' where id = 'hany-50' and name_en is null;
-- hany-51 | ريش ضاني
update public.products set name_en = 'Lamb chops', name_fr = 'Côtelettes d''agneau' where id = 'hany-51' and name_en is null;
-- hany-52 | مكس جريل
update public.products set name_en = 'Mix grill', name_fr = 'Mix grill' where id = 'hany-52' and name_en is null;
-- hany-53 | طرب
update public.products set name_en = 'Tarb', name_fr = 'Tarb' where id = 'hany-53' and name_en is null;
-- hany-54 | سدق مشوي
update public.products set name_en = 'Grilled sadeq', name_fr = 'Sadeq grillé' where id = 'hany-54' and name_en is null;
-- hany-55 | فرخة مشوية
update public.products set name_en = 'Grilled chicken', name_fr = 'Poulet grillé' where id = 'hany-55' and name_en is null;
-- hany-56 | فرخة شيش
update public.products set name_en = 'Chicken shish', name_fr = 'Chich taouk' where id = 'hany-56' and name_en is null;
-- hany-57 | وجبة ١/٤ فرخة
update public.products set name_en = 'Quarter chicken meal', name_fr = 'Repas quart de poulet' where id = 'hany-57' and name_en is null;
-- hany-58 | وجبة صدر فرخة
update public.products set name_en = 'Chicken breast meal', name_fr = 'Repas blanc de poulet' where id = 'hany-58' and name_en is null;
-- hany-6 | بفتيك شمبري
update public.products set name_en = 'Shimbri beeftek', name_fr = 'Beeftek de shimbri' where id = 'hany-6' and name_en is null;
-- hany-60 | كفتة
update public.products set name_en = 'Kofta', name_fr = 'Kofta' where id = 'hany-60' and name_en is null;
-- hany-61 | شرائح روزبيف
update public.products set name_en = 'Roast beef slices', name_fr = 'Tranches de rosbif' where id = 'hany-61' and name_en is null;
-- hany-62 | شرائح فلتو
update public.products set name_en = 'Fillet slices', name_fr = 'Tranches de filet' where id = 'hany-62' and name_en is null;
-- hany-63 | مشكل ميكس
update public.products set name_en = 'Mix platter', name_fr = 'Assiette mixte' where id = 'hany-63' and name_en is null;
-- hany-64 | طرب
update public.products set name_en = 'Tarb', name_fr = 'Tarb' where id = 'hany-64' and name_en is null;
-- hany-65 | سدق
update public.products set name_en = 'Sadeq', name_fr = 'Sadeq' where id = 'hany-65' and name_en is null;
