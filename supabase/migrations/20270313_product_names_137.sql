-- 20270313_product_names_137.sql
--
-- Product names: the 53 remaining unnamed rows of «طحينة» + «صلصة» + «مبيد حشري» + «مشروم», in id order.
--
-- Same rules as the batches before it. Tahini, tomato sauces, insecticides and mushrooms.
-- Every statement carries the live Arabic name it was built from, and is
-- guarded with "and name_en is null". Safe to re-run.

-- pos-16868 | طحينة الفارس 125 جرام
update public.products set name_en = 'El Fares tahini 125 g', name_fr = 'Tahini El Fares 125 g' where id = 'pos-16868' and name_en is null;
-- pos-16869 | طحينة الفارس 250 جرام
update public.products set name_en = 'El Fares tahini 250 g', name_fr = 'Tahini El Fares 250 g' where id = 'pos-16869' and name_en is null;
-- pos-16870 | عرض طحينة 500 جرام الفارس + علبة فول
update public.products set name_en = 'El Fares tahini 500 g offer plus a tin of fava beans', name_fr = 'Offre tahini El Fares 500 g plus une boîte de fèves' where id = 'pos-16870' and name_en is null;
-- pos-1829 | طحينه الرشيدى الميزان عبوة 475 جم
update public.products set name_en = 'El Rashidi El Mizan tahini 475 g', name_fr = 'Tahini El Rashidi El Mizan 475 g' where id = 'pos-1829' and name_en is null;
-- pos-1830 | طحينه الرشيدى الميزان عبوة 250 جم
update public.products set name_en = 'El Rashidi El Mizan tahini 250 g', name_fr = 'Tahini El Rashidi El Mizan 250 g' where id = 'pos-1830' and name_en is null;
-- pos-1832 | طحينه الرشيدى الميزان عبوة 120 جم
update public.products set name_en = 'El Rashidi El Mizan tahini 120 g', name_fr = 'Tahini El Rashidi El Mizan 120 g' where id = 'pos-1832' and name_en is null;
-- pos-1833 | طحينه الرشيدى الميزان ظرف
update public.products set name_en = 'El Rashidi El Mizan tahini sachet', name_fr = 'Tahini El Rashidi El Mizan sachet' where id = 'pos-1833' and name_en is null;
-- pos-370 | طحينه البوادى ظرف 23 جم
update public.products set name_en = 'El Bawadi tahini sachet 23 g', name_fr = 'Tahini El Bawadi sachet 23 g' where id = 'pos-370' and name_en is null;
-- pos-371 | طحينه البوادى 125 جم
update public.products set name_en = 'El Bawadi tahini 125 g', name_fr = 'Tahini El Bawadi 125 g' where id = 'pos-371' and name_en is null;
-- pos-372 | طحينه البوادى 250 جم
update public.products set name_en = 'El Bawadi tahini 250 g', name_fr = 'Tahini El Bawadi 250 g' where id = 'pos-372' and name_en is null;
-- pos-373 | طحينه البوادى 490 جم
update public.products set name_en = 'El Bawadi tahini 490 g', name_fr = 'Tahini El Bawadi 490 g' where id = 'pos-373' and name_en is null;
-- pos-8672 | طحينه البوادى 46 جرام
update public.products set name_en = 'El Bawadi tahini 46 g', name_fr = 'Tahini El Bawadi 46 g' where id = 'pos-8672' and name_en is null;
-- pos-98 | طحينة حلواني 120 جم
update public.products set name_en = 'Helwany tahini 120 g', name_fr = 'Tahini Helwany 120 g' where id = 'pos-98' and name_en is null;
-- pos-99 | طحينة حلواني 710 جم
update public.products set name_en = 'Helwany tahini 710 g', name_fr = 'Tahini Helwany 710 g' where id = 'pos-99' and name_en is null;
-- pos-2701 | صلصة بيتزا هاينز 350جم
update public.products set name_en = 'Heinz pizza sauce 350 g', name_fr = 'Sauce pizza Heinz 350 g' where id = 'pos-2701' and name_en is null;
-- pos-2702 | صلصة مكرونة هاينز 365جم
update public.products set name_en = 'Heinz pasta sauce 365 g', name_fr = 'Sauce pâtes Heinz 365 g' where id = 'pos-2702' and name_en is null;
-- pos-2704 | صلصة هاينز 135جم
update public.products set name_en = 'Heinz sauce 135 g', name_fr = 'Sauce Heinz 135 g' where id = 'pos-2704' and name_en is null;
-- pos-395 | صلصه طماطم هارفست 375 جم
update public.products set name_en = 'Harvest tomato sauce 375 g', name_fr = 'Sauce tomate Harvest 375 g' where id = 'pos-395' and name_en is null;
-- pos-396 | صلصه طماطم هارفست بوريه 320 جم
update public.products set name_en = 'Harvest tomato puree 320 g', name_fr = 'Purée de tomate Harvest 320 g' where id = 'pos-396' and name_en is null;
-- pos-397 | صلصه طماطم هارفست ظرف 30 جم
update public.products set name_en = 'Harvest tomato sauce sachet 30 g', name_fr = 'Sauce tomate Harvest sachet 30 g' where id = 'pos-397' and name_en is null;
-- pos-398 | صلصه طماطم هارفست 800 جم
update public.products set name_en = 'Harvest tomato sauce 800 g', name_fr = 'Sauce tomate Harvest 800 g' where id = 'pos-398' and name_en is null;
-- pos-4236 | صلصة روسو 380 جم
update public.products set name_en = 'Rosso sauce 380 g', name_fr = 'Sauce Rosso 380 g' where id = 'pos-4236' and name_en is null;
-- pos-4237 | صلصة روسو 800جم
update public.products set name_en = 'Rosso sauce 800 g', name_fr = 'Sauce Rosso 800 g' where id = 'pos-4237' and name_en is null;
-- pos-5819 | صلصة كنور طماطم 360جم
update public.products set name_en = 'Knorr tomato sauce 360 g', name_fr = 'Sauce tomate Knorr 360 g' where id = 'pos-5819' and name_en is null;
-- pos-5820 | صلصة كنور طماطم ظرف
update public.products set name_en = 'Knorr tomato sauce sachet', name_fr = 'Sauce tomate Knorr sachet' where id = 'pos-5820' and name_en is null;
-- pos-5840 | عالطبخة ادد مي صلصة ملح وفلفل
update public.products set name_en = 'Al Tabkha Add Me salt and pepper sauce', name_fr = 'Sauce sel et poivre Al Tabkha Add Me' where id = 'pos-5840' and name_en is null;
-- pos-5841 | عالطبخة ادد مي صلصة طماطم متبله
update public.products set name_en = 'Al Tabkha Add Me seasoned tomato sauce', name_fr = 'Sauce tomate assaisonnée Al Tabkha Add Me' where id = 'pos-5841' and name_en is null;
-- pos-8249 | صلصة هاينز طماطم 360جم جديد
update public.products set name_en = 'Heinz tomato sauce 360 g, new', name_fr = 'Sauce tomate Heinz 360 g, nouveau' where id = 'pos-8249' and name_en is null;
-- pos-11221 | مبيد حشري بيرسول اصفر
update public.products set name_en = 'Persol yellow insecticide', name_fr = 'Insecticide Persol jaune' where id = 'pos-11221' and name_en is null;
-- pos-12434 | مبيد حشرات كيروكس زاحفة 500 مل
update public.products set name_en = 'Kirox crawling insect killer 500 ml', name_fr = 'Insecticide rampants Kirox 500 ml' where id = 'pos-12434' and name_en is null;
-- pos-13180 | مبيد الحشرات ريد طائر برائحة 269 مل
update public.products set name_en = 'Raid flying insect killer, scented 269 ml', name_fr = 'Insecticide volants Raid, parfumé 269 ml' where id = 'pos-13180' and name_en is null;
-- pos-15739 | جهاز ناموس باربار
update public.products set name_en = 'Barbar mosquito device', name_fr = 'Appareil anti-moustiques Barbar' where id = 'pos-15739' and name_en is null;
-- pos-1997 | مبيد حشرات طائرة بدون رائحة ريد 400 مل
update public.products set name_en = 'Raid flying insect killer, unscented 400 ml', name_fr = 'Insecticide volants Raid, sans parfum 400 ml' where id = 'pos-1997' and name_en is null;
-- pos-1998 | مبيد حشرات طائرة بدون رائحة ريد 300 مل
update public.products set name_en = 'Raid flying insect killer, unscented 300 ml', name_fr = 'Insecticide volants Raid, sans parfum 300 ml' where id = 'pos-1998' and name_en is null;
-- pos-1999 | مبيد ريد الحشرات الزاحفة 400 مل
update public.products set name_en = 'Raid crawling insect killer 400 ml', name_fr = 'Insecticide rampants Raid 400 ml' where id = 'pos-1999' and name_en is null;
-- pos-20004 | مبيد حشرات طائرة كيروكس 250 ملل ازرق
update public.products set name_en = 'Kirox flying insect killer 250 ml, blue', name_fr = 'Insecticide volants Kirox 250 ml, bleu' where id = 'pos-20004' and name_en is null;
-- pos-4296 | مبيد ريد الحشرات الزاحفه 300 مل
update public.products set name_en = 'Raid crawling insect killer 300 ml', name_fr = 'Insecticide rampants Raid 300 ml' where id = 'pos-4296' and name_en is null;
-- pos-5384 | سبراى اوف للناموس 200 مل
update public.products set name_en = 'Off mosquito spray 200 ml', name_fr = 'Spray anti-moustiques Off 200 ml' where id = 'pos-5384' and name_en is null;
-- pos-5660 | جهاز ريد سائل بدون رائحة + غيار سائل
update public.products set name_en = 'Raid liquid device, unscented, plus refill', name_fr = 'Appareil liquide Raid, sans parfum, plus recharge' where id = 'pos-5660' and name_en is null;
-- pos-5661 | جهاز ريد غيار سائل
update public.products set name_en = 'Raid liquid device refill', name_fr = 'Recharge liquide Raid' where id = 'pos-5661' and name_en is null;
-- pos-8626 | مبيد حشرات زاحفة بيروسول 300مل
update public.products set name_en = 'Berosol crawling insect killer 300 ml', name_fr = 'Insecticide rampants Berosol 300 ml' where id = 'pos-8626' and name_en is null;
-- pos-11993 | مشروم كنانه شرايح اويستر 800 جم
update public.products set name_en = 'Kanana oyster sliced mushrooms 800 g', name_fr = 'Champignons pleurotes tranchés Kanana 800 g' where id = 'pos-11993' and name_en is null;
-- pos-13698 | مشروم شرائح ثيو اويستر 400 جم
update public.products set name_en = 'Theo oyster sliced mushrooms 400 g', name_fr = 'Champignons pleurotes tranchés Theo 400 g' where id = 'pos-13698' and name_en is null;
-- pos-14310 | مشروم الكرمه فريش
update public.products set name_en = 'El Karma fresh mushrooms', name_fr = 'Champignons frais El Karma' where id = 'pos-14310' and name_en is null;
-- pos-14720 | مشروم ايه ام ار 800 جم
update public.products set name_en = 'AMR mushrooms 800 g', name_fr = 'Champignons AMR 800 g' where id = 'pos-14720' and name_en is null;
-- pos-15232 | مشروم قطع وشرائح دوبيلا 400 جم
update public.products set name_en = 'Dubela mushrooms, pieces and slices 400 g', name_fr = 'Champignons Dubela, morceaux et tranches 400 g' where id = 'pos-15232' and name_en is null;
-- pos-16164 | مشروم قطع ريتو 800 جم
update public.products set name_en = 'Rito mushrooms, pieces 800 g', name_fr = 'Champignons Rito, morceaux 800 g' where id = 'pos-16164' and name_en is null;
-- pos-16331 | مشروم ايه ام ار 400 قطع
update public.products set name_en = 'AMR mushrooms, pieces 400 g', name_fr = 'Champignons AMR, morceaux 400 g' where id = 'pos-16331' and name_en is null;
-- pos-18262 | ترافيل مشروم تايجر اكسلانس 20 ج
update public.products set name_en = 'Tiger Excellence truffle mushroom 20 g', name_fr = 'Tiger Excellence truffe champignon 20 g' where id = 'pos-18262' and name_en is null;
-- pos-3171 | مشروم AMR شرائح 400 جم
update public.products set name_en = 'AMR sliced mushrooms 400 g', name_fr = 'Champignons tranchés AMR 400 g' where id = 'pos-3171' and name_en is null;
-- pos-498 | مشروم كنانه شرائح 400 جم
update public.products set name_en = 'Kanana sliced mushrooms 400 g', name_fr = 'Champignons tranchés Kanana 400 g' where id = 'pos-498' and name_en is null;
-- pos-7416 | مشروم الطاهية حبة كاملة 400جم
update public.products set name_en = 'El Tahiya whole mushrooms 400 g', name_fr = 'Champignons entiers El Tahiya 400 g' where id = 'pos-7416' and name_en is null;
-- pos-7417 | مشروم الطاهية شرائح 400جم
update public.products set name_en = 'El Tahiya sliced mushrooms 400 g', name_fr = 'Champignons tranchés El Tahiya 400 g' where id = 'pos-7417' and name_en is null;
