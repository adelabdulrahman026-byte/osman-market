-- 20270236_product_names_60.sql
--
-- Product names, batch 60: the first 80 unnamed rows of «زبادى», in id order.
-- The department is read as coalesce(category_override, category_id).
--
-- Same rules as batches 1 to 59. زبادي is yoghurt, رايب is rayeb, مشروب زبادى a
-- yoghurt drink, and سوبيا is sobia. A pack deal printed in the till name stays
-- when it is what the customer buys (pack of 6, pack of 5+1); a saving in
-- pounds is price and is not repeated.
-- Every statement is guarded with "and name_en is null".
--
-- Safe to re-run.

update public.products set name_en = 'Dina Farms natural plain yoghurt 170 g', name_fr = 'Yaourt nature Dina Farms 170 g' where id = 'pos-10677' and name_en is null;
update public.products set name_en = 'Almarai Treats strawberry yoghurt 150 g', name_fr = 'Yaourt fraise Treats Almarai 150 g' where id = 'pos-11075' and name_en is null;
update public.products set name_en = 'Juhayna fruit pieces yoghurt peach 105 g', name_fr = 'Yaourt aux morceaux de fruits Juhayna pêche 105 g' where id = 'pos-11651' and name_en is null;
update public.products set name_en = 'Juhayna fruit pieces yoghurt berry 105 g', name_fr = 'Yaourt aux morceaux de fruits Juhayna fruits rouges 105 g' where id = 'pos-11652' and name_en is null;
update public.products set name_en = 'Juhayna fruit pieces yoghurt mango 105 g', name_fr = 'Yaourt aux morceaux de fruits Juhayna mangue 105 g' where id = 'pos-11653' and name_en is null;
update public.products set name_en = 'Danone Light 5+1 yoghurt 105 g', name_fr = 'Yaourt Danone Light 5+1 105 g' where id = 'pos-11870' and name_en is null;
update public.products set name_en = 'Danone Super natural yoghurt, pack of 6', name_fr = 'Yaourt nature Danone Super, lot de 6' where id = 'pos-11950' and name_en is null;
update public.products set name_en = 'Danone strawberry yoghurt 85 g, pack of 6', name_fr = 'Yaourt fraise Danone 85 g, lot de 6' where id = 'pos-11956' and name_en is null;
update public.products set name_en = 'Juhayna Greek yoghurt vanilla 170 g', name_fr = 'Yaourt grec Juhayna vanille 170 g' where id = 'pos-12025' and name_en is null;
update public.products set name_en = 'Almarai Greek yoghurt plain 0.2% fat', name_fr = 'Yaourt grec Almarai nature 0,2 % de matière grasse' where id = 'pos-12121' and name_en is null;
update public.products set name_en = 'Juhayna Rayeb Light 440 g', name_fr = 'Rayeb Light Juhayna 440 g' where id = 'pos-12836' and name_en is null;
update public.products set name_en = 'Juhayna Rayeb Light 220 g', name_fr = 'Rayeb Light Juhayna 220 g' where id = 'pos-12837' and name_en is null;
update public.products set name_en = 'Greek yoghurt 2% fat 150 g', name_fr = 'Yaourt grec 2 % de matière grasse 150 g' where id = 'pos-12994' and name_en is null;
update public.products set name_en = 'Greek yoghurt 0% fat 150 g', name_fr = 'Yaourt grec 0 % de matière grasse 150 g' where id = 'pos-12995' and name_en is null;
update public.products set name_en = 'Greek yoghurt 5% fat 150 g', name_fr = 'Yaourt grec 5 % de matière grasse 150 g' where id = 'pos-12996' and name_en is null;
update public.products set name_en = 'Almarai Greek strawberry tart yoghurt 170 g', name_fr = 'Yaourt grec tarte fraise Almarai 170 g' where id = 'pos-13616' and name_en is null;
update public.products set name_en = 'Juhayna Greek yoghurt oats 170 g', name_fr = 'Yaourt grec Juhayna avoine 170 g' where id = 'pos-13744' and name_en is null;
update public.products set name_en = 'Juhayna Greek yoghurt pineapple 170 g', name_fr = 'Yaourt grec Juhayna ananas 170 g' where id = 'pos-13745' and name_en is null;
update public.products set name_en = 'Juhayna Greek yoghurt acai 170 g', name_fr = 'Yaourt grec Juhayna açaï 170 g' where id = 'pos-13746' and name_en is null;
update public.products set name_en = 'Juhayna Greek yoghurt apple 170 g', name_fr = 'Yaourt grec Juhayna pomme 170 g' where id = 'pos-14142' and name_en is null;
update public.products set name_en = 'Juhayna natural yoghurt 180 g', name_fr = 'Yaourt nature Juhayna 180 g' where id = 'pos-14259' and name_en is null;
update public.products set name_en = 'Juhayna Rayeb sobia mango 220 ml', name_fr = 'Rayeb sobia mangue Juhayna 220 ml' where id = 'pos-14863' and name_en is null;
update public.products set name_en = 'Juhayna Rayeb sobia mango 440 ml', name_fr = 'Rayeb sobia mangue Juhayna 440 ml' where id = 'pos-14865' and name_en is null;
update public.products set name_en = 'Juhayna yoghurt 1 kg', name_fr = 'Yaourt Juhayna 1 kg' where id = 'pos-14876' and name_en is null;
update public.products set name_en = 'Danone Light yoghurt 160 g', name_fr = 'Yaourt Danone Light 160 g' where id = 'pos-14976' and name_en is null;
update public.products set name_en = 'Almarai mango yoghurt drink 425 g', name_fr = 'Boisson yaourt mangue Almarai 425 g' where id = 'pos-15682' and name_en is null;
update public.products set name_en = 'Almarai Yogo Mix berry yoghurt drink 220 ml', name_fr = 'Boisson yaourt Yogo Mix fruits rouges Almarai 220 ml' where id = 'pos-16112' and name_en is null;
update public.products set name_en = 'Almarai Yogo Mix berry yoghurt drink 440 ml', name_fr = 'Boisson yaourt Yogo Mix fruits rouges Almarai 440 ml' where id = 'pos-16113' and name_en is null;
update public.products set name_en = 'Danone Light yoghurt 85 g, pack of 6', name_fr = 'Yaourt Danone Light 85 g, lot de 6' where id = 'pos-16311' and name_en is null;
update public.products set name_en = 'Almarai Treats apple tart yoghurt 105 g', name_fr = 'Yaourt tarte pomme Treats Almarai 105 g' where id = 'pos-16348' and name_en is null;
update public.products set name_en = 'Almarai Treats banoffee yoghurt 105 g', name_fr = 'Yaourt banoffee Treats Almarai 105 g' where id = 'pos-16349' and name_en is null;
update public.products set name_en = 'Almarai Greek mango yoghurt 170 g', name_fr = 'Yaourt grec mangue Almarai 170 g' where id = 'pos-16418' and name_en is null;
update public.products set name_en = 'Almarai caramel oats yoghurt 170 g', name_fr = 'Yaourt avoine caramel Almarai 170 g' where id = 'pos-16419' and name_en is null;
update public.products set name_en = 'Danone peach yoghurt 100 g, pack of 4', name_fr = 'Yaourt pêche Danone 100 g, lot de 4' where id = 'pos-16423' and name_en is null;
update public.products set name_en = 'Danone strawberry yoghurt 100 g, pack of 4', name_fr = 'Yaourt fraise Danone 100 g, lot de 4' where id = 'pos-16424' and name_en is null;
update public.products set name_en = 'Almarai lemon rayeb 220 g', name_fr = 'Rayeb citron Almarai 220 g' where id = 'pos-16494' and name_en is null;
update public.products set name_en = 'Activia yoghurt 85 g, pack', name_fr = 'Yaourt Activia 85 g, lot' where id = 'pos-16510' and name_en is null;
update public.products set name_en = 'Almarai lemon rayeb 400 g', name_fr = 'Rayeb citron Almarai 400 g' where id = 'pos-16522' and name_en is null;
update public.products set name_en = 'Greco Greek yoghurt peach 150 g', name_fr = 'Yaourt grec Greco pêche 150 g' where id = 'pos-16601' and name_en is null;
update public.products set name_en = 'Juhayna plain yoghurt 105 g, pack of 5+1', name_fr = 'Yaourt nature Juhayna 105 g, lot de 5+1' where id = 'pos-16687' and name_en is null;
update public.products set name_en = 'Yobolis Greek yoghurt salted caramel 165 g', name_fr = 'Yaourt grec Yobolis caramel salé 165 g' where id = 'pos-16760' and name_en is null;
update public.products set name_en = 'Juhayna date and almond rayeb 220 g', name_fr = 'Rayeb dattes et amandes Juhayna 220 g' where id = 'pos-16846' and name_en is null;
update public.products set name_en = 'Juhayna date and almond rayeb 440 g', name_fr = 'Rayeb dattes et amandes Juhayna 440 g' where id = 'pos-16861' and name_en is null;
update public.products set name_en = 'Juhayna Greek yoghurt dates 170 g', name_fr = 'Yaourt grec Juhayna dattes 170 g' where id = 'pos-16862' and name_en is null;
update public.products set name_en = 'Yobolis Greek yoghurt strawberry 150 g', name_fr = 'Yaourt grec Yobolis fraise 150 g' where id = 'pos-16894' and name_en is null;
update public.products set name_en = 'Yobolis Greek yoghurt pineapple 150 g', name_fr = 'Yaourt grec Yobolis ananas 150 g' where id = 'pos-16895' and name_en is null;
update public.products set name_en = 'Almarai plain yoghurt 130 g', name_fr = 'Yaourt nature Almarai 130 g' where id = 'pos-16896' and name_en is null;
update public.products set name_en = 'Danone yoghurt 85 g, pack of 12 cups', name_fr = 'Yaourt Danone 85 g, lot de 12 pots' where id = 'pos-17112' and name_en is null;
update public.products set name_en = 'Greco Greek yoghurt plain 150 g', name_fr = 'Yaourt grec Greco nature 150 g' where id = 'pos-17115' and name_en is null;
update public.products set name_en = 'Greco Greek yoghurt strawberry 150 g', name_fr = 'Yaourt grec Greco fraise 150 g' where id = 'pos-17116' and name_en is null;
update public.products set name_en = 'Yobolis Greek yoghurt berry mix 150 g', name_fr = 'Yaourt grec Yobolis fruits rouges 150 g' where id = 'pos-17117' and name_en is null;
update public.products set name_en = 'Labenita natural yoghurt 105 g, pack of 5+1 free', name_fr = 'Yaourt nature Labenita 105 g, lot de 5+1 gratuits' where id = 'pos-17375' and name_en is null;
update public.products set name_en = 'Almarai Treats peach yoghurt 150 g', name_fr = 'Yaourt pêche Treats Almarai 150 g' where id = 'pos-17563' and name_en is null;
update public.products set name_en = 'Almarai Treats berry yoghurt 150 g', name_fr = 'Yaourt fruits rouges Treats Almarai 150 g' where id = 'pos-17564' and name_en is null;
update public.products set name_en = 'Almarai mango yoghurt drink 220 ml', name_fr = 'Boisson yaourt mangue Almarai 220 ml' where id = 'pos-17565' and name_en is null;
update public.products set name_en = 'Greco Greek yoghurt vanilla 150 g', name_fr = 'Yaourt grec Greco vanille 150 g' where id = 'pos-18299' and name_en is null;
update public.products set name_en = 'Greco Greek yoghurt strawberry 150 g', name_fr = 'Yaourt grec Greco fraise 150 g' where id = 'pos-18300' and name_en is null;
update public.products set name_en = 'Greco Greek yoghurt peach 150 g', name_fr = 'Yaourt grec Greco pêche 150 g' where id = 'pos-18301' and name_en is null;
update public.products set name_en = 'Greco Greek yoghurt berry mix 150 g, zero fat', name_fr = 'Yaourt grec Greco fruits rouges 150 g, zéro matière grasse' where id = 'pos-18302' and name_en is null;
update public.products set name_en = 'Almarai creamy sweet yoghurt 105 g', name_fr = 'Yaourt doux crémeux Almarai 105 g' where id = 'pos-18368' and name_en is null;
update public.products set name_en = 'Almarai peach yoghurt 105 g', name_fr = 'Yaourt pêche Almarai 105 g' where id = 'pos-18369' and name_en is null;
update public.products set name_en = 'Danone Super yoghurt 85 g', name_fr = 'Yaourt Danone Super 85 g' where id = 'pos-18392' and name_en is null;
update public.products set name_en = 'Danone Super yoghurt 85 g', name_fr = 'Yaourt Danone Super 85 g' where id = 'pos-18393' and name_en is null;
update public.products set name_en = 'Danone Super yoghurt 85 g', name_fr = 'Yaourt Danone Super 85 g' where id = 'pos-18394' and name_en is null;
update public.products set name_en = 'Danone Tasty strawberry yoghurt 120 g', name_fr = 'Yaourt fraise Danone Tasty 120 g' where id = 'pos-18395' and name_en is null;
update public.products set name_en = 'Danone Tasty peach yoghurt 120 g', name_fr = 'Yaourt pêche Danone Tasty 120 g' where id = 'pos-18396' and name_en is null;
update public.products set name_en = 'Juhayna sweetened yoghurt 75 g', name_fr = 'Yaourt sucré Juhayna 75 g' where id = 'pos-18397' and name_en is null;
update public.products set name_en = 'Danone natural yoghurt 160 g', name_fr = 'Yaourt nature Danone 160 g' where id = 'pos-18398' and name_en is null;
update public.products set name_en = 'Danone Max peach yoghurt drink 220 g', name_fr = 'Boisson yaourt pêche Danone Max 220 g' where id = 'pos-18403' and name_en is null;
update public.products set name_en = 'Danone Max mango yoghurt drink 220 g', name_fr = 'Boisson yaourt mangue Danone Max 220 g' where id = 'pos-18404' and name_en is null;
update public.products set name_en = 'Yobolis Greek yoghurt strawberry biscuit 165 g', name_fr = 'Yaourt grec Yobolis biscuit fraise 165 g' where id = 'pos-18405' and name_en is null;
update public.products set name_en = 'Yobolis Greek yoghurt plain 165 g', name_fr = 'Yaourt grec Yobolis nature 165 g' where id = 'pos-18406' and name_en is null;
update public.products set name_en = 'Yobolis Greek yoghurt vanilla 165 g', name_fr = 'Yaourt grec Yobolis vanille 165 g' where id = 'pos-18407' and name_en is null;
update public.products set name_en = 'Danone Max peach yoghurt drink 400 g', name_fr = 'Boisson yaourt pêche Danone Max 400 g' where id = 'pos-18409' and name_en is null;
update public.products set name_en = 'Abu Auf beetroot and yoghurt snacks 40 g', name_fr = 'Snacks betterave et yaourt Abu Auf 40 g' where id = 'pos-18631' and name_en is null;
update public.products set name_en = 'Juhayna Greek yoghurt lemon 180 g', name_fr = 'Yaourt grec Juhayna citron 180 g' where id = 'pos-18755' and name_en is null;
update public.products set name_en = 'Juhayna Greek yoghurt mango and coconut 180 g', name_fr = 'Yaourt grec Juhayna mangue et coco 180 g' where id = 'pos-18756' and name_en is null;
update public.products set name_en = 'Almarai pina colada rayeb 220 g', name_fr = 'Rayeb piña colada Almarai 220 g' where id = 'pos-18778' and name_en is null;
update public.products set name_en = 'Almarai pina colada rayeb 425 g', name_fr = 'Rayeb piña colada Almarai 425 g' where id = 'pos-18779' and name_en is null;
update public.products set name_en = 'Almarai Greek strawberry matcha yoghurt 170 g', name_fr = 'Yaourt grec fraise matcha Almarai 170 g' where id = 'pos-19816' and name_en is null;
