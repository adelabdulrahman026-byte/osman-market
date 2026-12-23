-- 20270283_product_names_107.sql
--
-- Product names: the 44 unnamed rows of «ألوان ومكسبات طعام», in id order, one batch.
--
-- Same rules as the batches before it. The department holds burger and dessert sauces, pomegranate molasses (دبس رمان) and food colours, not only colours.
-- Every statement carries the live Arabic name it was built from, and is
-- guarded with "and name_en is null". Safe to re-run.

-- pos-2176 | صوص ماجيك شيكولاتة 25جم
update public.products set name_en = 'Magic chocolate sauce 25 g', name_fr = 'Sauce chocolat Magic 25 g' where id = 'pos-2176' and name_en is null;
-- pos-2177 | صوص ماجيك توت ازرق 25جم
update public.products set name_en = 'Magic blueberry sauce 25 g', name_fr = 'Sauce myrtille Magic 25 g' where id = 'pos-2177' and name_en is null;
-- pos-2178 | صوص ماجيك كراميل 25جم
update public.products set name_en = 'Magic caramel sauce 25 g', name_fr = 'Sauce caramel Magic 25 g' where id = 'pos-2178' and name_en is null;
-- pos-2179 | صوص ماجيك فراولة 25جم
update public.products set name_en = 'Magic strawberry sauce 25 g', name_fr = 'Sauce fraise Magic 25 g' where id = 'pos-2179' and name_en is null;
-- pos-2181 | صوص ايلليو تكساس برجر 400 جم
update public.products set name_en = 'Elleyo Texas burger sauce 400 g', name_fr = 'Sauce burger Texas Elleyo 400 g' where id = 'pos-2181' and name_en is null;
-- pos-2182 | صوص ايلليو شيدر 400 جم
update public.products set name_en = 'Elleyo cheddar sauce 400 g', name_fr = 'Sauce cheddar Elleyo 400 g' where id = 'pos-2182' and name_en is null;
-- pos-2185 | صوص ايلليو نيويورك برجر 400 جم
update public.products set name_en = 'Elleyo New York burger sauce 400 g', name_fr = 'Sauce burger New York Elleyo 400 g' where id = 'pos-2185' and name_en is null;
-- pos-2186 | صوص ايلليو رانش 400 جم
update public.products set name_en = 'Elleyo ranch sauce 400 g', name_fr = 'Sauce ranch Elleyo 400 g' where id = 'pos-2186' and name_en is null;
-- pos-2187 | صوص ايلليو سويت شيللي 400 جم
update public.products set name_en = 'Elleyo sweet chilli sauce 400 g', name_fr = 'Sauce sweet chilli Elleyo 400 g' where id = 'pos-2187' and name_en is null;
-- pos-2189 | صوص ايلليو مايونيز كلاسيك 400 جم
update public.products set name_en = 'Elleyo classic mayonnaise 400 g', name_fr = 'Mayonnaise classique Elleyo 400 g' where id = 'pos-2189' and name_en is null;
-- pos-2190 | صوص ايلليو باربيكيو 400 جم
update public.products set name_en = 'Elleyo barbecue sauce 400 g', name_fr = 'Sauce barbecue Elleyo 400 g' where id = 'pos-2190' and name_en is null;
-- pos-2191 | صوص ايلليو ثوميه 400جم
update public.products set name_en = 'Elleyo garlic sauce 400 g', name_fr = 'Sauce à l''ail Elleyo 400 g' where id = 'pos-2191' and name_en is null;
-- pos-2213 | صوص ماجيك كراميل 700 جم
update public.products set name_en = 'Magic caramel sauce 700 g', name_fr = 'Sauce caramel Magic 700 g' where id = 'pos-2213' and name_en is null;
-- pos-2216 | صوص ماجيك شيكولاتة 640 جم
update public.products set name_en = 'Magic chocolate sauce 640 g', name_fr = 'Sauce chocolat Magic 640 g' where id = 'pos-2216' and name_en is null;
-- pos-2218 | صوص ماجيك توت 675 جم
update public.products set name_en = 'Magic berry sauce 675 g', name_fr = 'Sauce fruits rouges Magic 675 g' where id = 'pos-2218' and name_en is null;
-- pos-2219 | صوص ماجيك شيكولاتة 170 جم
update public.products set name_en = 'Magic chocolate sauce 170 g', name_fr = 'Sauce chocolat Magic 170 g' where id = 'pos-2219' and name_en is null;
-- pos-2220 | صوص ماجيك كراميل 180 جم
update public.products set name_en = 'Magic caramel sauce 180 g', name_fr = 'Sauce caramel Magic 180 g' where id = 'pos-2220' and name_en is null;
-- pos-2221 | صوص ماجيك فراولة 180 جم
update public.products set name_en = 'Magic strawberry sauce 180 g', name_fr = 'Sauce fraise Magic 180 g' where id = 'pos-2221' and name_en is null;
-- pos-2222 | صوص ماجيك توت 180 جم
update public.products set name_en = 'Magic berry sauce 180 g', name_fr = 'Sauce fruits rouges Magic 180 g' where id = 'pos-2222' and name_en is null;
-- pos-2223 | صوص ماجيك شيكولاتة بيضاء 170 جم
update public.products set name_en = 'Magic white chocolate sauce 170 g', name_fr = 'Sauce chocolat blanc Magic 170 g' where id = 'pos-2223' and name_en is null;
-- pos-2225 | صوص ماجيك دارك 170جم
update public.products set name_en = 'Magic dark chocolate sauce 170 g', name_fr = 'Sauce chocolat noir Magic 170 g' where id = 'pos-2225' and name_en is null;
-- pos-2709 | باربيكيو هاينز 200جم
update public.products set name_en = 'Heinz barbecue sauce 200 g', name_fr = 'Sauce barbecue Heinz 200 g' where id = 'pos-2709' and name_en is null;
-- pos-4192 | صويا صوص هاداى فاتح 150 مل
update public.products set name_en = 'Haday light soy sauce 150 ml', name_fr = 'Sauce soja claire Haday 150 ml' where id = 'pos-4192' and name_en is null;
-- pos-4194 | دبس رمان العراب 350 مل
update public.products set name_en = 'El Arrab pomegranate molasses 350 ml', name_fr = 'Mélasse de grenade El Arrab 350 ml' where id = 'pos-4194' and name_en is null;
-- pos-4388 | صوص ايلليو تكساس برجر حار 400 جم
update public.products set name_en = 'Elleyo hot Texas burger sauce 400 g', name_fr = 'Sauce burger Texas piquante Elleyo 400 g' where id = 'pos-4388' and name_en is null;
-- pos-4455 | صوص ديكسى ميلز بوسطن برجر 250 مل
update public.products set name_en = 'Dixie Mills Boston burger sauce 250 ml', name_fr = 'Sauce burger Boston Dixie Mills 250 ml' where id = 'pos-4455' and name_en is null;
-- pos-4457 | صوص ديكسى ميلز تكساس برجر 250 مل
update public.products set name_en = 'Dixie Mills Texas burger sauce 250 ml', name_fr = 'Sauce burger Texas Dixie Mills 250 ml' where id = 'pos-4457' and name_en is null;
-- pos-5446 | دبس رمان يمامه 300 مل
update public.products set name_en = 'Yamama pomegranate molasses 300 ml', name_fr = 'Mélasse de grenade Yamama 300 ml' where id = 'pos-5446' and name_en is null;
-- pos-6548 | صوص ايلليو مايونيز ساندوتش 400 جم
update public.products set name_en = 'Elleyo sandwich mayonnaise 400 g', name_fr = 'Mayonnaise sandwich Elleyo 400 g' where id = 'pos-6548' and name_en is null;
-- pos-6549 | صوص ايلليو مستردة 400جم
update public.products set name_en = 'Elleyo mustard 400 g', name_fr = 'Moutarde Elleyo 400 g' where id = 'pos-6549' and name_en is null;
-- pos-6551 | صوص ايلليو كاوبوي باربيكيو 400جم
update public.products set name_en = 'Elleyo cowboy barbecue sauce 400 g', name_fr = 'Sauce barbecue cowboy Elleyo 400 g' where id = 'pos-6551' and name_en is null;
-- pos-6663 | صوص ماجيك موكا 170جم
update public.products set name_en = 'Magic mocha sauce 170 g', name_fr = 'Sauce mocha Magic 170 g' where id = 'pos-6663' and name_en is null;
-- pos-7775 | صوص ايلليو البيج برجر 400جم
update public.products set name_en = 'Elleyo Big Burger sauce 400 g', name_fr = 'Sauce Big Burger Elleyo 400 g' where id = 'pos-7775' and name_en is null;
-- pos-7776 | مايونيز ايلليو ساندويتش 200جم
update public.products set name_en = 'Elleyo sandwich mayonnaise 200 g', name_fr = 'Mayonnaise sandwich Elleyo 200 g' where id = 'pos-7776' and name_en is null;
-- pos-7777 | مستردة ايلليو امريكي 200جم
update public.products set name_en = 'Elleyo American mustard 200 g', name_fr = 'Moutarde américaine Elleyo 200 g' where id = 'pos-7777' and name_en is null;
-- pos-7780 | صوص ايلليو تكساس برجر 200جم
update public.products set name_en = 'Elleyo Texas burger sauce 200 g', name_fr = 'Sauce burger Texas Elleyo 200 g' where id = 'pos-7780' and name_en is null;
-- pos-7781 | صوص ايلليو باربكيو 200جم
update public.products set name_en = 'Elleyo barbecue sauce 200 g', name_fr = 'Sauce barbecue Elleyo 200 g' where id = 'pos-7781' and name_en is null;
-- pos-9125 | باربيكيو ديكسى ميلز 290مل
update public.products set name_en = 'Dixie Mills barbecue sauce 290 ml', name_fr = 'Sauce barbecue Dixie Mills 290 ml' where id = 'pos-9125' and name_en is null;
-- pos-9136 | صوص ديكسى ميلز كراميل 330مل
update public.products set name_en = 'Dixie Mills caramel sauce 330 ml', name_fr = 'Sauce caramel Dixie Mills 330 ml' where id = 'pos-9136' and name_en is null;
-- pos-927 | دبس رمان دوبيلا 350مم
update public.products set name_en = 'Dubela pomegranate molasses 350 ml', name_fr = 'Mélasse de grenade Dubela 350 ml' where id = 'pos-927' and name_en is null;
-- pos-942 | ألوان طعام دوبيلا أحمر 30مل
update public.products set name_en = 'Dubela red food colour 30 ml', name_fr = 'Colorant alimentaire rouge Dubela 30 ml' where id = 'pos-942' and name_en is null;
-- pos-943 | ألوان طعام دوبيلا أزرق 30مل
update public.products set name_en = 'Dubela blue food colour 30 ml', name_fr = 'Colorant alimentaire bleu Dubela 30 ml' where id = 'pos-943' and name_en is null;
-- pos-944 | ألوان طعام دوبيلا أخضر 30مل
update public.products set name_en = 'Dubela green food colour 30 ml', name_fr = 'Colorant alimentaire vert Dubela 30 ml' where id = 'pos-944' and name_en is null;
-- pos-945 | ألوان طعام دوبيلا أصفر 30مل
update public.products set name_en = 'Dubela yellow food colour 30 ml', name_fr = 'Colorant alimentaire jaune Dubela 30 ml' where id = 'pos-945' and name_en is null;
