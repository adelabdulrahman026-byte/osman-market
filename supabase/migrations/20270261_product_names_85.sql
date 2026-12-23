-- 20270261_product_names_85.sql
--
-- Product names, batch 85: the first 80 unnamed rows of «لحوم مجمدة», in id order.
-- The department is read as coalesce(category_override, category_id).
--
-- Same rules as batches 1 to 84. لانشون is luncheon meat, سجق sausage, كفتة
-- kofta, مفروم minced meat, بسطرمة pastirma, سلامى salami. حلواني, اطياب,
-- اللحيمي, ريتش and وادي السعادة are the brands. ولعتين is the two-burner pack.
-- Every statement carries the live Arabic name it was built from.
--
-- Safe to re-run.

-- pos-10455 | خلطه ماجى برجر 30 جم
update public.products set name_en = 'Maggi burger mix 30 g', name_fr = 'Mélange Maggi burger 30 g' where id = 'pos-10455' and name_en is null;
-- pos-10495 | بيف برجر اللحيمي 1كجم 20قطعه
update public.products set name_en = 'El Lahimy beef burger 1 kg, 20 pieces', name_fr = 'Burger de bœuf El Lahimy 1 kg, 20 pièces' where id = 'pos-10495' and name_en is null;
-- pos-10751 | خبز بريد واى برجر بالسمسم 4 قطع
update public.products set name_en = 'Breadway sesame burger buns, 4 pieces', name_fr = 'Pains burger au sésame Breadway, 4 pièces' where id = 'pos-10751' and name_en is null;
-- pos-11159 | شرايح شيدر (برجر / ساندوتش )
update public.products set name_en = 'Cheddar slices (burger / sandwich)', name_fr = 'Tranches de cheddar (burger / sandwich)' where id = 'pos-11159' and name_en is null;
-- pos-11227 | كفتة بقرى التوابل الشرقيه 900 جم
update public.products set name_en = 'Beef kofta eastern spices 900 g', name_fr = 'Kofta de bœuf épices orientales 900 g' where id = 'pos-11227' and name_en is null;
-- pos-11229 | بيف برجر التوابل الشرقيه 10 ق
update public.products set name_en = 'Beef burger eastern spices, 10 pieces', name_fr = 'Burger de bœuf épices orientales, 10 pièces' where id = 'pos-11229' and name_en is null;
-- pos-1218 | بيف برجر كوكى 20 قطعه
update public.products set name_en = 'Cooky beef burger, 20 pieces', name_fr = 'Burger de bœuf Cooky, 20 pièces' where id = 'pos-1218' and name_en is null;
-- pos-12232 | خلطة ويلز كفتة حاتى 50 جم
update public.products set name_en = 'Wells Haty kofta mix 50 g', name_fr = 'Mélange kofta Haty Wells 50 g' where id = 'pos-12232' and name_en is null;
-- pos-12239 | خلطة ويلز البرجر 50 جم
update public.products set name_en = 'Wells burger mix 50 g', name_fr = 'Mélange burger Wells 50 g' where id = 'pos-12239' and name_en is null;
-- pos-1231 | بيف برجر 20% زياده التوابل الشرقيه 30 قطعه
update public.products set name_en = 'Beef burger eastern spices 20% extra, 30 pieces', name_fr = 'Burger de bœuf épices orientales 20 % en plus, 30 pièces' where id = 'pos-1231' and name_en is null;
-- pos-12565 | برجر دجاج ميزة 900 جم
update public.products set name_en = 'Miza chicken burger 900 g', name_fr = 'Burger de poulet Miza 900 g' where id = 'pos-12565' and name_en is null;
-- pos-1266 | بيف برجر اطياب 8 قطع
update public.products set name_en = 'Atyab beef burger, 8 pieces', name_fr = 'Burger de bœuf Atyab, 8 pièces' where id = 'pos-1266' and name_en is null;
-- pos-12666 | خبز برجر ريتش بيك جليزد
update public.products set name_en = 'Rich Bake glazed burger buns', name_fr = 'Pains burger glacés Rich Bake' where id = 'pos-12666' and name_en is null;
-- pos-1267 | برجر اطياب بقري 1كجم
update public.products set name_en = 'Atyab beef burger 1 kg', name_fr = 'Burger de bœuf Atyab 1 kg' where id = 'pos-1267' and name_en is null;
-- pos-1272 | بيفى اطياب
update public.products set name_en = 'Atyab beef patty', name_fr = 'Steak haché Atyab' where id = 'pos-1272' and name_en is null;
-- pos-13252 | برجر صوص ادد مي سكويز 370 جم
update public.products set name_en = 'Add Me squeeze burger sauce 370 g', name_fr = 'Sauce burger Add Me à presser 370 g' where id = 'pos-13252' and name_en is null;
-- pos-13513 | خلطة كفتة الضحى 30 جم
update public.products set name_en = 'El Dahha kofta mix 30 g', name_fr = 'Mélange kofta El Dahha 30 g' where id = 'pos-13513' and name_en is null;
-- pos-13539 | سبايسى تكساس ديكسى ميلز برجر
update public.products set name_en = 'Dixy Mills Spicy Texas burger', name_fr = 'Burger Spicy Texas Dixy Mills' where id = 'pos-13539' and name_en is null;
-- pos-13673 | صوص برجر هاينز 285جم
update public.products set name_en = 'Heinz burger sauce 285 g', name_fr = 'Sauce burger Heinz 285 g' where id = 'pos-13673' and name_en is null;
-- pos-14009 | مرقه لحمة بهارات
update public.products set name_en = 'Meat stock spice mix', name_fr = 'Mélange d''épices pour bouillon de viande' where id = 'pos-14009' and name_en is null;
-- pos-15087 | برجر لحم بريكة 1 كجم
update public.products set name_en = 'Brika beef burger 1 kg', name_fr = 'Burger de bœuf Brika 1 kg' where id = 'pos-15087' and name_en is null;
-- pos-15296 | لحمة بهارات ضاني
update public.products set name_en = 'Lamb spice mix', name_fr = 'Mélange d''épices pour agneau' where id = 'pos-15296' and name_en is null;
-- pos-15566 | شرائح برجر المراعي 10 ق
update public.products set name_en = 'Almarai burger slices, 10 pieces', name_fr = 'Tranches burger Almarai, 10 pièces' where id = 'pos-15566' and name_en is null;
-- pos-16043 | صوص برجر درة 380 جم
update public.products set name_en = 'Dorrah burger sauce 380 g', name_fr = 'Sauce burger Dorrah 380 g' where id = 'pos-16043' and name_en is null;
-- pos-16096 | سجق بقالي وادي السعادة 250 جرام
update public.products set name_en = 'Wadi El Saada grocery sausage 250 g', name_fr = 'Saucisse épicerie Wadi El Saada 250 g' where id = 'pos-16096' and name_en is null;
-- pos-1619 | سوسيس حلواني كوكتيل بقرى 350 جم
update public.products set name_en = 'Helwany beef cocktail sausage 350 g', name_fr = 'Saucisse cocktail de bœuf Helwany 350 g' where id = 'pos-1619' and name_en is null;
-- pos-1620 | كفته حلواني بقرى 350 جم
update public.products set name_en = 'Helwany beef kofta 350 g', name_fr = 'Kofta de bœuf Helwany 350 g' where id = 'pos-1620' and name_en is null;
-- pos-1623 | سجق حلواني شرقى 350 جم
update public.products set name_en = 'Helwany eastern sausage 350 g', name_fr = 'Saucisse orientale Helwany 350 g' where id = 'pos-1623' and name_en is null;
-- pos-1624 | برجر حلواني 8 قطع
update public.products set name_en = 'Helwany burger, 8 pieces', name_fr = 'Burger Helwany, 8 pièces' where id = 'pos-1624' and name_en is null;
-- pos-1625 | برجر حلواني 16 قطعه
update public.products set name_en = 'Helwany burger, 16 pieces', name_fr = 'Burger Helwany, 16 pièces' where id = 'pos-1625' and name_en is null;
-- pos-1626 | بيف برجر حلواني 1 كجم
update public.products set name_en = 'Helwany beef burger 1 kg', name_fr = 'Burger de bœuf Helwany 1 kg' where id = 'pos-1626' and name_en is null;
-- pos-1627 | ستيك برجر حلواني 4 قطع
update public.products set name_en = 'Helwany steak burger, 4 pieces', name_fr = 'Steak burger Helwany, 4 pièces' where id = 'pos-1627' and name_en is null;
-- pos-1629 | فرانكفورتر حلواني 6 قطع 200 جم
update public.products set name_en = 'Helwany frankfurter, 6 pieces 200 g', name_fr = 'Francfort Helwany, 6 pièces 200 g' where id = 'pos-1629' and name_en is null;
-- pos-1630 | مفروم حلواني 350 جم
update public.products set name_en = 'Helwany minced meat 350 g', name_fr = 'Viande hachée Helwany 350 g' where id = 'pos-1630' and name_en is null;
-- pos-1631 | هوت دوج حلواني 500 جم
update public.products set name_en = 'Helwany hot dog 500 g', name_fr = 'Hot dog Helwany 500 g' where id = 'pos-1631' and name_en is null;
-- pos-1632 | لانشون حلواني 250 جم دجاج
update public.products set name_en = 'Helwany chicken luncheon 250 g', name_fr = 'Luncheon de poulet Helwany 250 g' where id = 'pos-1632' and name_en is null;
-- pos-1633 | لانشون حلواني 250 جم
update public.products set name_en = 'Helwany luncheon 250 g', name_fr = 'Luncheon Helwany 250 g' where id = 'pos-1633' and name_en is null;
-- pos-1639 | لانشون حلواني ساده
update public.products set name_en = 'Helwany plain luncheon', name_fr = 'Luncheon nature Helwany' where id = 'pos-1639' and name_en is null;
-- pos-1640 | لانشون حلواني زيتون
update public.products set name_en = 'Helwany olive luncheon', name_fr = 'Luncheon aux olives Helwany' where id = 'pos-1640' and name_en is null;
-- pos-16481 | جينة شرايح برجر لا فاش كيري 200 جرام
update public.products set name_en = 'La Vache Qui Rit burger cheese slices 200 g', name_fr = 'Tranches de fromage burger La Vache Qui Rit 200 g' where id = 'pos-16481' and name_en is null;
-- pos-1649 | لانشون حلواني بهار
update public.products set name_en = 'Helwany spiced luncheon', name_fr = 'Luncheon épicé Helwany' where id = 'pos-1649' and name_en is null;
-- pos-16661 | سجق شرقي كيلوجز
update public.products set name_en = 'Eastern sausage', name_fr = 'Saucisse orientale' where id = 'pos-16661' and name_en is null;
-- pos-16671 | بيف برجر المراعى 25 قطعه
update public.products set name_en = 'Almarai beef burger, 25 pieces', name_fr = 'Burger de bœuf Almarai, 25 pièces' where id = 'pos-16671' and name_en is null;
-- pos-16825 | بيف برجر حلواني 1.5 كيلو
update public.products set name_en = 'Helwany beef burger 1.5 kg', name_fr = 'Burger de bœuf Helwany 1,5 kg' where id = 'pos-16825' and name_en is null;
-- pos-16828 | سمبوسك لحمة جريت فودز 8 قطع
update public.products set name_en = 'Great Foods meat samosas, 8 pieces', name_fr = 'Samoussas à la viande Great Foods, 8 pièces' where id = 'pos-16828' and name_en is null;
-- pos-16847 | برجر دجاج ولعتين 1 كيلو
update public.products set name_en = 'Chicken burger two-burner pack 1 kg', name_fr = 'Burger de poulet pack deux feux 1 kg' where id = 'pos-16847' and name_en is null;
-- pos-16918 | جينة شرايح برجر لا فاش كيري بطعم الشيدر 200 جرام
update public.products set name_en = 'La Vache Qui Rit cheddar burger cheese slices 200 g', name_fr = 'Tranches de fromage burger cheddar La Vache Qui Rit 200 g' where id = 'pos-16918' and name_en is null;
-- pos-17329 | صوص برجر جاردينيو 285 جرام
update public.products set name_en = 'Gardenio burger sauce 285 g', name_fr = 'Sauce burger Gardenio 285 g' where id = 'pos-17329' and name_en is null;
-- pos-17635 | جيلى يوبي برجر
update public.products set name_en = 'Ubee burger jelly', name_fr = 'Gelée burger Ubee' where id = 'pos-17635' and name_en is null;
-- pos-17659 | سجق حار كرانشي ب 10ج
update public.products set name_en = 'Crunchy spicy sausage', name_fr = 'Saucisse épicée Crunchy' where id = 'pos-17659' and name_en is null;
-- pos-17832 | جيللي برجر ماجيكال 80جم
update public.products set name_en = 'Magical burger jelly 80 g', name_fr = 'Gelée burger Magical 80 g' where id = 'pos-17832' and name_en is null;
-- pos-17859 | برجر جامبو اللحيمي 1.5 ك 15 قطعة *100 جرام
update public.products set name_en = 'El Lahimy jumbo burger 1.5 kg, 15 pieces x 100 g', name_fr = 'Burger jumbo El Lahimy 1,5 kg, 15 pièces x 100 g' where id = 'pos-17859' and name_en is null;
-- pos-1792 | لانشون حلواني روستو رومى
update public.products set name_en = 'Helwany smoked turkey roast luncheon', name_fr = 'Luncheon rôti de dinde fumé Helwany' where id = 'pos-1792' and name_en is null;
-- pos-1794 | مدخن حلواني فراخ (قشطة)
update public.products set name_en = 'Helwany smoked chicken luncheon (cream)', name_fr = 'Luncheon de poulet fumé Helwany (crème)' where id = 'pos-1794' and name_en is null;
-- pos-17955 | 55 جم بيك ستيكس سجق شرقي
update public.products set name_en = 'Bake Sticks eastern sausage 55 g', name_fr = 'Bake Sticks saucisse orientale 55 g' where id = 'pos-17955' and name_en is null;
-- pos-1796 | لانشون حلواني فراخ سادة
update public.products set name_en = 'Helwany plain chicken luncheon', name_fr = 'Luncheon de poulet nature Helwany' where id = 'pos-1796' and name_en is null;
-- pos-1799 | سلامى حلواني مدخن فلفل
update public.products set name_en = 'Helwany smoked pepper salami', name_fr = 'Salami fumé au poivre Helwany' where id = 'pos-1799' and name_en is null;
-- pos-1801 | لحم رومى حلواني خصوصى (فصوص)
update public.products set name_en = 'Helwany private turkey meat (pieces)', name_fr = 'Viande de dinde Helwany privée (morceaux)' where id = 'pos-1801' and name_en is null;
-- pos-18059 | 58 جرام جاكوار برايم تشيز برجر
update public.products set name_en = 'Jaguar Prime cheese burger 58 g', name_fr = 'Jaguar Prime cheese burger 58 g' where id = 'pos-18059' and name_en is null;
-- pos-19289 | برجر لوكس 20 ق 50جم اللحيمي
update public.products set name_en = 'El Lahimy Lux burger, 20 pieces x 50 g', name_fr = 'Burger Lux El Lahimy, 20 pièces x 50 g' where id = 'pos-19289' and name_en is null;
-- pos-19378 | باتيه 105 جرام برانش بطعم السجق
update public.products set name_en = 'Branch sausage patty 105 g', name_fr = 'Feuilleté Branch saucisse 105 g' where id = 'pos-19378' and name_en is null;
-- pos-19402 | سجق علام طبق 500 جم
update public.products set name_en = 'Allam sausage plate 500 g', name_fr = 'Assiette de saucisse Allam 500 g' where id = 'pos-19402' and name_en is null;
-- pos-19579 | بيجى برجر صوص ديكسى ميلز 250 ملل
update public.products set name_en = 'Dixy Mills Biggy Burger sauce 250 ml', name_fr = 'Sauce Biggy Burger Dixy Mills 250 ml' where id = 'pos-19579' and name_en is null;
-- pos-19996 | سجق كوكى 350 جم
update public.products set name_en = 'Cooky sausage 350 g', name_fr = 'Saucisse Cooky 350 g' where id = 'pos-19996' and name_en is null;
-- pos-20153 | شرايح بريزيدن برجر 12ق
update public.products set name_en = 'President burger slices, 12 pieces', name_fr = 'Tranches burger President, 12 pièces' where id = 'pos-20153' and name_en is null;
-- pos-20203 | برجر فراخ حار اطياب 6 قطع
update public.products set name_en = 'Atyab spicy chicken burger, 6 pieces', name_fr = 'Burger de poulet épicé Atyab, 6 pièces' where id = 'pos-20203' and name_en is null;
-- pos-3000 | لانشون اطياب فراخ ساده
update public.products set name_en = 'Atyab plain chicken luncheon', name_fr = 'Luncheon de poulet nature Atyab' where id = 'pos-3000' and name_en is null;
-- pos-3178 | لانشون بسطرمة
update public.products set name_en = 'Pastirma luncheon', name_fr = 'Luncheon de pastirma' where id = 'pos-3178' and name_en is null;
-- pos-3179 | لانشون تريبيانكو ساده
update public.products set name_en = 'Tribianco plain luncheon', name_fr = 'Luncheon nature Tribianco' where id = 'pos-3179' and name_en is null;
-- pos-3193 | . بسطرمه ثوم
update public.products set name_en = 'Garlic pastirma', name_fr = 'Pastirma à l''ail' where id = 'pos-3193' and name_en is null;
-- pos-4709 | لحمة بهارات طبيعي
update public.products set name_en = 'Natural meat spice mix', name_fr = 'Mélange d''épices viande nature' where id = 'pos-4709' and name_en is null;
-- pos-4710 | سجق بهارات
update public.products set name_en = 'Sausage spice mix', name_fr = 'Mélange d''épices pour saucisse' where id = 'pos-4710' and name_en is null;
-- pos-4810 | برجر بهارات
update public.products set name_en = 'Burger spice mix', name_fr = 'Mélange d''épices pour burger' where id = 'pos-4810' and name_en is null;
-- pos-4858 | سجق وادي السعادة برازيلى 500 جم
update public.products set name_en = 'Wadi El Saada Brazilian sausage 500 g', name_fr = 'Saucisse brésilienne Wadi El Saada 500 g' where id = 'pos-4858' and name_en is null;
-- pos-4859 | لحم وادي السعادة شرائح (بفتيك) 500جم
update public.products set name_en = 'Wadi El Saada beef slices (beeftek) 500 g', name_fr = 'Tranches de bœuf Wadi El Saada (beeftek) 500 g' where id = 'pos-4859' and name_en is null;
-- pos-4860 | كبدة وادي السعادة أمريكى 500 جم
update public.products set name_en = 'Wadi El Saada American liver 500 g', name_fr = 'Foie américain Wadi El Saada 500 g' where id = 'pos-4860' and name_en is null;
-- pos-4861 | مكعبات وادي السعادة برازيلى 500 جم
update public.products set name_en = 'Wadi El Saada Brazilian cubes 500 g', name_fr = 'Cubes brésiliens Wadi El Saada 500 g' where id = 'pos-4861' and name_en is null;
-- pos-4862 | مفروم وادي السعادة برازيلى 500 جم
update public.products set name_en = 'Wadi El Saada Brazilian minced meat 500 g', name_fr = 'Viande hachée brésilienne Wadi El Saada 500 g' where id = 'pos-4862' and name_en is null;
-- pos-5313 | لانشون اطياب ساده
update public.products set name_en = 'Atyab plain luncheon', name_fr = 'Luncheon nature Atyab' where id = 'pos-5313' and name_en is null;
-- pos-5600 | تكساس صوص برجر وزن
update public.products set name_en = 'Texas burger sauce by weight', name_fr = 'Sauce burger Texas au poids' where id = 'pos-5600' and name_en is null;
