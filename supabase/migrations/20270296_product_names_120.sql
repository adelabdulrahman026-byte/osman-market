-- 20270296_product_names_120.sql
--
-- Product names: the 31 unnamed rows of «سكر», in id order, one batch.
--
-- Same rules as the batches before it. This department was filled by the word سكر, so it holds sugar, sweeteners and dates, but also Biscreem ice cream, sugar-free bread, sweetcorn, a sun screen and two Sakkary fruit rows. Each is named as the product it is.
-- Every statement carries the live Arabic name it was built from, and is
-- guarded with "and name_en is null". Safe to re-run.

-- pos-11106 | توست ريتش بيك بالرده بدون سكر
update public.products set name_en = 'Rich Bake bran toast, sugar-free', name_fr = 'Pain de mie au son Rich Bake, sans sucre' where id = 'pos-11106' and name_en is null;
-- pos-11874 | سكر الست غاليه 1كجم
update public.products set name_en = 'El Sett Ghalia sugar 1 kg', name_fr = 'Sucre El Sett Ghalia 1 kg' where id = 'pos-11874' and name_en is null;
-- pos-11920 | سكر سويتال 60 كيس
update public.products set name_en = 'Swetal sweetener 60 sachets', name_fr = 'Édulcorant Swetal 60 sachets' where id = 'pos-11920' and name_en is null;
-- pos-12363 | رطب الطحان سكري 450جم
update public.products set name_en = 'El Tahhan Sakkary dates 450 g', name_fr = 'Dattes Sakkary El Tahhan 450 g' where id = 'pos-12363' and name_en is null;
-- pos-12418 | فينو بالرده ريتش بيك بدون سكر
update public.products set name_en = 'Rich Bake bran fino bread, sugar-free', name_fr = 'Pain fino au son Rich Bake, sans sucre' where id = 'pos-12418' and name_en is null;
-- pos-13555 | مانجو الكرمه سكرى
update public.products set name_en = 'El Karma Sakkary mango, by weight', name_fr = 'Mangue Sakkary El Karma, au poids' where id = 'pos-13555' and name_en is null;
-- pos-13594 | سكر غزال 1ك
update public.products set name_en = 'Ghazal sugar 1 kg', name_fr = 'Sucre Ghazal 1 kg' where id = 'pos-13594' and name_en is null;
-- pos-13646 | سكر بني دايموند 500 جم
update public.products set name_en = 'Diamond brown sugar 500 g', name_fr = 'Sucre roux Diamond 500 g' where id = 'pos-13646' and name_en is null;
-- pos-13647 | سكر بني دايموند 250 جم
update public.products set name_en = 'Diamond brown sugar 250 g', name_fr = 'Sucre roux Diamond 250 g' where id = 'pos-13647' and name_en is null;
-- pos-13648 | سكر ظرف دايموند ابيض 100 ظرف
update public.products set name_en = 'Diamond white sugar sachets, 100 sachets', name_fr = 'Sucre blanc en sachets Diamond, 100 sachets' where id = 'pos-13648' and name_en is null;
-- pos-13649 | سكر ظرف دايموند بني 100 ظرف
update public.products set name_en = 'Diamond brown sugar sachets, 100 sachets', name_fr = 'Sucre roux en sachets Diamond, 100 sachets' where id = 'pos-13649' and name_en is null;
-- pos-13650 | سكر مكعبات دايموند 1 كجم
update public.products set name_en = 'Diamond sugar cubes 1 kg', name_fr = 'Sucre en morceaux Diamond 1 kg' where id = 'pos-13650' and name_en is null;
-- pos-13651 | سكر مكعبات دايموند ابيض 1 كجم
update public.products set name_en = 'Diamond white sugar cubes 1 kg', name_fr = 'Sucre blanc en morceaux Diamond 1 kg' where id = 'pos-13651' and name_en is null;
-- pos-14749 | 4 قطع سنجل بسكريم 3+1
update public.products set name_en = 'Biscreem single 4 pieces, 3 plus 1', name_fr = 'Biscreem single 4 pièces, 3 plus 1' where id = 'pos-14749' and name_en is null;
-- pos-15411 | صن سكرين ايفا 200 ملل
update public.products set name_en = 'Eva sun screen 200 ml', name_fr = 'Écran solaire Eva 200 ml' where id = 'pos-15411' and name_en is null;
-- pos-15609 | رطب الطحان سكري 1 ك
update public.products set name_en = 'El Tahhan Sakkary dates 1 kg', name_fr = 'Dattes Sakkary El Tahhan 1 kg' where id = 'pos-15609' and name_en is null;
-- pos-15771 | ستيرد (طبيعى-سكر-لايت) جهينه 105 جرام **
update public.products set name_en = 'Juhayna stirred yoghurt, plain, sugar, light 105 g', name_fr = 'Yaourt brassé Juhayna, nature, sucré, light 105 g' where id = 'pos-15771' and name_en is null;
-- pos-16394 | سكر ابيض المطبخ 1 كجم
update public.products set name_en = 'El Matbakh white sugar 1 kg', name_fr = 'Sucre blanc El Matbakh 1 kg' where id = 'pos-16394' and name_en is null;
-- pos-17359 | قمح كامل بدون سكر ريتش بيك 5 ق
update public.products set name_en = 'Rich Bake whole wheat sugar-free bread, 5 pieces', name_fr = 'Pain complet sans sucre Rich Bake, 5 pièces' where id = 'pos-17359' and name_en is null;
-- pos-17683 | ذره سكريه هارفست 400 جم
update public.products set name_en = 'Harvest sweetcorn 400 g', name_fr = 'Maïs doux Harvest 400 g' where id = 'pos-17683' and name_en is null;
-- pos-17899 | ذرة سكرية حدائق كاليفورنيا 330 جرام
update public.products set name_en = 'California Gardens sweetcorn 330 g', name_fr = 'Maïs doux California Gardens 330 g' where id = 'pos-17899' and name_en is null;
-- pos-17933 | 6 قطع بسكريم ديو بكريمة الكاكاو
update public.products set name_en = 'Biscreem Duo 6 pieces with cocoa cream', name_fr = 'Biscreem Duo 6 pièces à la crème de cacao' where id = 'pos-17933' and name_en is null;
-- pos-18574 | سكر بنى حفصه 250 جم
update public.products set name_en = 'Hafsa brown sugar 250 g', name_fr = 'Sucre roux Hafsa 250 g' where id = 'pos-18574' and name_en is null;
-- pos-19593 | ميكس جهينه شوكلاته اقل سكر
update public.products set name_en = 'Juhayna chocolate mix, less sugar', name_fr = 'Mix chocolaté Juhayna, moins de sucre' where id = 'pos-19593' and name_en is null;
-- pos-19847 | 3 قطع بسكريم بكريمة الكاكاو
update public.products set name_en = 'Biscreem 3 pieces with cocoa cream', name_fr = 'Biscreem 3 pièces à la crème de cacao' where id = 'pos-19847' and name_en is null;
-- pos-20191 | مومنت صوص الكراميل خالى من السكر ماجيك 170 جم
update public.products set name_en = 'Magic Moment sugar-free caramel sauce 170 g', name_fr = 'Sauce caramel sans sucre Magic Moment 170 g' where id = 'pos-20191' and name_en is null;
-- pos-359 | سكر الضحى 1 كجم
update public.products set name_en = 'El Doha sugar 1 kg', name_fr = 'Sucre El Doha 1 kg' where id = 'pos-359' and name_en is null;
-- pos-4890 | خوخ سكري الكرمه
update public.products set name_en = 'El Karma Sakkary peach, by weight', name_fr = 'Pêche Sakkary El Karma, au poids' where id = 'pos-4890' and name_en is null;
-- pos-6624 | سكر دوبيلا بني كيس 600جم
update public.products set name_en = 'Dubela brown sugar bag 600 g', name_fr = 'Sucre roux Dubela sachet 600 g' where id = 'pos-6624' and name_en is null;
-- pos-7895 | بودر سكر
update public.products set name_en = 'Icing sugar, by weight', name_fr = 'Sucre glace, au poids' where id = 'pos-7895' and name_en is null;
-- pos-9443 | نبات سكر
update public.products set name_en = 'Rock sugar', name_fr = 'Sucre candi' where id = 'pos-9443' and name_en is null;
