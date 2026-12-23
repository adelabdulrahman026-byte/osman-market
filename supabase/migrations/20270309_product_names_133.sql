-- 20270309_product_names_133.sql
--
-- Product names: the 61 unnamed rows of «ايس كريم», in id order, one batch.
--
-- Same rules as the batches before it. Ice cream: cones, sticks, cups and one ice cream drink. Friday is the dominant brand with Volcano, Witch, Five G and Fruitage lines.
-- Every statement carries the live Arabic name it was built from, and is
-- guarded with "and name_en is null". Safe to re-run.

-- pos-12541 | ايس كريم سوب ريبو شيكولاته
update public.products set name_en = 'Soop Rebo chocolate ice cream', name_fr = 'Glace chocolat Soop Rebo' where id = 'pos-12541' and name_en is null;
-- pos-12865 | تويست سكويز ايس كريم
update public.products set name_en = 'Twist Squeeze ice cream', name_fr = 'Glace Twist Squeeze' where id = 'pos-12865' and name_en is null;
-- pos-13115 | كوب ايس كريم 120 مل دولسي صوص فراولة
update public.products set name_en = 'Dolce ice cream cup 120 ml, strawberry sauce', name_fr = 'Coupe de glace Dolce 120 ml, sauce fraise' where id = 'pos-13115' and name_en is null;
-- pos-13228 | ايس كريم بسكوته دولس كريمة وشيكولاته
update public.products set name_en = 'Dolce biscuit ice cream, cream and chocolate', name_fr = 'Glace biscuit Dolce, crème et chocolat' where id = 'pos-13228' and name_en is null;
-- pos-1335 | ايس كريم كيمو كونو جميع الاطعم
update public.products set name_en = 'Kimo Cono ice cream, all flavours', name_fr = 'Glace Kimo Cono, tous parfums' where id = 'pos-1335' and name_en is null;
-- pos-1336 | ايس كريم كيمو كونو فانيليا
update public.products set name_en = 'Kimo Cono vanilla ice cream', name_fr = 'Glace vanille Kimo Cono' where id = 'pos-1336' and name_en is null;
-- pos-1338 | ايس كريم كيت كات فانيليا شيكولاته
update public.products set name_en = 'Kit Kat vanilla chocolate ice cream', name_fr = 'Glace vanille chocolat Kit Kat' where id = 'pos-1338' and name_en is null;
-- pos-13423 | ايس كريم دريم فانيليا عائلى 160 جم
update public.products set name_en = 'Dream family vanilla ice cream 160 g', name_fr = 'Glace vanille familiale Dream 160 g' where id = 'pos-13423' and name_en is null;
-- pos-1350 | ايس كريم 85 ملل ميجا بلاك بيري
update public.products set name_en = 'Mega blackberry ice cream 85 ml', name_fr = 'Glace mûre Mega 85 ml' where id = 'pos-1350' and name_en is null;
-- pos-15034 | ايس كريم ستيك ب 12ج فرايداي فولكانو / سنيكرز / لوتس
update public.products set name_en = 'Friday Volcano, Snickers or Lotus ice cream stick 12 EGP', name_fr = 'Bâtonnet de glace Friday Volcano, Snickers ou Lotus 12 EGP' where id = 'pos-15034' and name_en is null;
-- pos-15035 | ايس كريم ستيك فرايداي ويتش كوكيز ب
update public.products set name_en = 'Friday Witch cookies ice cream stick', name_fr = 'Bâtonnet de glace Friday Witch cookies' where id = 'pos-15035' and name_en is null;
-- pos-15037 | ايس كريم ستيك فرايداي مانجو زبدية
update public.products set name_en = 'Friday mango ice cream stick, bowl', name_fr = 'Bâtonnet de glace Friday mangue, coupe' where id = 'pos-15037' and name_en is null;
-- pos-15040 | ايس كريم ستيك فرايداي فريسكو ويتش ب 12
update public.products set name_en = 'Friday Fresco Witch ice cream stick 12 EGP', name_fr = 'Bâtonnet de glace Friday Fresco Witch 12 EGP' where id = 'pos-15040' and name_en is null;
-- pos-15041 | ايس كريم ستيك فرايداي بطيخ
update public.products set name_en = 'Friday watermelon ice cream stick', name_fr = 'Bâtonnet de glace Friday pastèque' where id = 'pos-15041' and name_en is null;
-- pos-15044 | ايس كريم كونو فرايداي فرايتاج شيكولاته بالبندق ب 15ج
update public.products set name_en = 'Friday Fruitage chocolate hazelnut cone 15 EGP', name_fr = 'Cornet Friday Fruitage chocolat noisette 15 EGP' where id = 'pos-15044' and name_en is null;
-- pos-15045 | ايس كريم ستيك فرايداي فروتي ميلك
update public.products set name_en = 'Friday Fruity Milk ice cream stick', name_fr = 'Bâtonnet de glace Friday Fruity Milk' where id = 'pos-15045' and name_en is null;
-- pos-15046 | ايس كريم كونو كومبو فرايداي فانيليا وكراميل
update public.products set name_en = 'Friday Combo cone, vanilla and caramel', name_fr = 'Cornet Friday Combo, vanille et caramel' where id = 'pos-15046' and name_en is null;
-- pos-15858 | ايس كريم فرايداي بوب كنتالوب
update public.products set name_en = 'Friday Pop cantaloupe ice cream', name_fr = 'Glace Friday Pop melon cantaloup' where id = 'pos-15858' and name_en is null;
-- pos-17458 | ايس كريم 60 ملل سكويز مانجو
update public.products set name_en = 'Squeeze mango ice cream 60 ml', name_fr = 'Glace mangue Squeeze 60 ml' where id = 'pos-17458' and name_en is null;
-- pos-17459 | ايس كريم 60 ملل سكويز توت
update public.products set name_en = 'Squeeze berry ice cream 60 ml', name_fr = 'Glace fruits rouges Squeeze 60 ml' where id = 'pos-17459' and name_en is null;
-- pos-17460 | ايس كريم كيمو كونو شيكولاته فانيليا
update public.products set name_en = 'Kimo Cono chocolate vanilla ice cream', name_fr = 'Glace chocolat vanille Kimo Cono' where id = 'pos-17460' and name_en is null;
-- pos-17461 | ايس كريم كيمو كونو شيكولاتة بالبندق
update public.products set name_en = 'Kimo Cono chocolate hazelnut ice cream', name_fr = 'Glace chocolat noisette Kimo Cono' where id = 'pos-17461' and name_en is null;
-- pos-17530 | ايس كريم 85 ملل ميجا فانيليا
update public.products set name_en = 'Mega vanilla ice cream 85 ml', name_fr = 'Glace vanille Mega 85 ml' where id = 'pos-17530' and name_en is null;
-- pos-17531 | ايس كريم 85 ملل ميجا شيكولاتة بيضاء
update public.products set name_en = 'Mega white chocolate ice cream 85 ml', name_fr = 'Glace chocolat blanc Mega 85 ml' where id = 'pos-17531' and name_en is null;
-- pos-17532 | ايس كريم 85 ملل ميجا مانجو
update public.products set name_en = 'Mega mango ice cream 85 ml', name_fr = 'Glace mangue Mega 85 ml' where id = 'pos-17532' and name_en is null;
-- pos-17533 | ايس كريم 85 ملل ميجا شيكولاتة
update public.products set name_en = 'Mega chocolate ice cream 85 ml', name_fr = 'Glace chocolat Mega 85 ml' where id = 'pos-17533' and name_en is null;
-- pos-17534 | ايس كريم 85 ملل ميجا فانيليا وفراولة
update public.products set name_en = 'Mega vanilla and strawberry ice cream 85 ml', name_fr = 'Glace vanille et fraise Mega 85 ml' where id = 'pos-17534' and name_en is null;
-- pos-17541 | كوب ايس كريم 140 جم كرنفاليتا شيكولاتة
update public.products set name_en = 'Carnavalita chocolate ice cream cup 140 g', name_fr = 'Coupe de glace chocolat Carnavalita 140 g' where id = 'pos-17541' and name_en is null;
-- pos-17542 | كوب ايس كريم 140 جم كرنفاليتا فراولة
update public.products set name_en = 'Carnavalita strawberry ice cream cup 140 g', name_fr = 'Coupe de glace fraise Carnavalita 140 g' where id = 'pos-17542' and name_en is null;
-- pos-17549 | صوص كراميل دولسي ايس كريم 85 ملل
update public.products set name_en = 'Dolce caramel sauce ice cream 85 ml', name_fr = 'Glace Dolce sauce caramel 85 ml' where id = 'pos-17549' and name_en is null;
-- pos-17555 | ايس كريم سنيكرز فرايداي 100 مل
update public.products set name_en = 'Friday Snickers ice cream 100 ml', name_fr = 'Glace Friday Snickers 100 ml' where id = 'pos-17555' and name_en is null;
-- pos-17556 | ايس كريم فولكانو دارك شوكليت فرايداي 100 مل
update public.products set name_en = 'Friday Volcano dark chocolate ice cream 100 ml', name_fr = 'Glace Friday Volcano chocolat noir 100 ml' where id = 'pos-17556' and name_en is null;
-- pos-17557 | ايس كريم فولكانو فرايداي شيكولاته 100 ملل
update public.products set name_en = 'Friday Volcano chocolate ice cream 100 ml', name_fr = 'Glace Friday Volcano chocolat 100 ml' where id = 'pos-17557' and name_en is null;
-- pos-17558 | ايس كريم فولكانو فرايداي فانيليا 100 مل
update public.products set name_en = 'Friday Volcano vanilla ice cream 100 ml', name_fr = 'Glace Friday Volcano vanille 100 ml' where id = 'pos-17558' and name_en is null;
-- pos-17559 | ايس كريم فايف جي 200 ملل فرايداي كوكيز
update public.products set name_en = 'Friday Five G cookies ice cream 200 ml', name_fr = 'Glace Friday Five G cookies 200 ml' where id = 'pos-17559' and name_en is null;
-- pos-17560 | ايس كريم فايف جي 200 ملل فرايداي كراميل بيسكت
update public.products set name_en = 'Friday Five G caramel biscuit ice cream 200 ml', name_fr = 'Glace Friday Five G caramel biscuit 200 ml' where id = 'pos-17560' and name_en is null;
-- pos-17561 | ايس كريم فايف جي 200 ملل فرايداي ميكس توت
update public.products set name_en = 'Friday Five G mixed berry ice cream 200 ml', name_fr = 'Glace Friday Five G fruits rouges 200 ml' where id = 'pos-17561' and name_en is null;
-- pos-17562 | ايس كريم فايف جي 200 ملل فرايداي شيكولاتة وكوكيز
update public.products set name_en = 'Friday Five G chocolate and cookies ice cream 200 ml', name_fr = 'Glace Friday Five G chocolat et cookies 200 ml' where id = 'pos-17562' and name_en is null;
-- pos-17569 | ايس كريم سنيكرز فرايداي كوكيز 100 ملل
update public.products set name_en = 'Friday Snickers cookies ice cream 100 ml', name_fr = 'Glace Friday Snickers cookies 100 ml' where id = 'pos-17569' and name_en is null;
-- pos-17570 | ايس كريم كونو فرايداي رويال شيكولاته
update public.products set name_en = 'Friday Royal chocolate cone', name_fr = 'Cornet Friday Royal chocolat' where id = 'pos-17570' and name_en is null;
-- pos-17763 | ايس كريم ويتش 120 مل دولسي كوكيز وفانيليا
update public.products set name_en = 'Dolce Witch ice cream 120 ml, cookies and vanilla', name_fr = 'Glace Dolce Witch 120 ml, cookies et vanille' where id = 'pos-17763' and name_en is null;
-- pos-17767 | ايس كريم فولكانو كونو فرايداي فانيليا وشيكولاتة
update public.products set name_en = 'Friday Volcano cone, vanilla and chocolate', name_fr = 'Cornet Friday Volcano, vanille et chocolat' where id = 'pos-17767' and name_en is null;
-- pos-17768 | ايس كريم فولكانو كونو فرايداي كوكيز كريم
update public.products set name_en = 'Friday Volcano cone, cookies cream', name_fr = 'Cornet Friday Volcano, crème cookies' where id = 'pos-17768' and name_en is null;
-- pos-17769 | ايس كريم كونو 110 جم كادبوري كراميل
update public.products set name_en = 'Cadbury caramel cone ice cream 110 g', name_fr = 'Cornet de glace Cadbury caramel 110 g' where id = 'pos-17769' and name_en is null;
-- pos-17886 | ايس كريم فايف جي 200 ملل فرايداي فراولة
update public.products set name_en = 'Friday Five G strawberry ice cream 200 ml', name_fr = 'Glace Friday Five G fraise 200 ml' where id = 'pos-17886' and name_en is null;
-- pos-18349 | ايس كريم كبير سكويز توت
update public.products set name_en = 'Squeeze berry ice cream, large', name_fr = 'Glace fruits rouges Squeeze, grand format' where id = 'pos-18349' and name_en is null;
-- pos-18412 | ايس كريم كونو كومبو فرايداي فانيليا
update public.products set name_en = 'Friday Combo cone, vanilla', name_fr = 'Cornet Friday Combo, vanille' where id = 'pos-18412' and name_en is null;
-- pos-18743 | كونو اوريو ايس كريم 110 جم
update public.products set name_en = 'Oreo cone ice cream 110 g', name_fr = 'Cornet de glace Oreo 110 g' where id = 'pos-18743' and name_en is null;
-- pos-19346 | اكس ايس كريم فرايداي زبادي توت
update public.products set name_en = 'Friday X ice cream, berry yoghurt', name_fr = 'Glace Friday X, yaourt fruits rouges' where id = 'pos-19346' and name_en is null;
-- pos-19899 | ايس كريم ماكس شيكولاته كيمو كونو
update public.products set name_en = 'Kimo Cono Max chocolate ice cream', name_fr = 'Glace chocolat Kimo Cono Max' where id = 'pos-19899' and name_en is null;
-- pos-4165 | ايس كريم كونو 110 جم كادبوري فانيليا
update public.products set name_en = 'Cadbury vanilla cone ice cream 110 g', name_fr = 'Cornet de glace Cadbury vanille 110 g' where id = 'pos-4165' and name_en is null;
-- pos-5326 | ايس كريم مورو ستيك
update public.products set name_en = 'Moro ice cream stick', name_fr = 'Bâtonnet de glace Moro' where id = 'pos-5326' and name_en is null;
-- pos-665 | ايس كريم دريم فانيليا 80 جم
update public.products set name_en = 'Dream vanilla ice cream 80 g', name_fr = 'Glace vanille Dream 80 g' where id = 'pos-665' and name_en is null;
-- pos-666 | ايس كريم دريم فراوله 80 جم
update public.products set name_en = 'Dream strawberry ice cream 80 g', name_fr = 'Glace fraise Dream 80 g' where id = 'pos-666' and name_en is null;
-- pos-667 | ايس كريم دريم شيكولاته 80 جم
update public.products set name_en = 'Dream chocolate ice cream 80 g', name_fr = 'Glace chocolat Dream 80 g' where id = 'pos-667' and name_en is null;
-- pos-668 | ايس كريم دريم مانجو 80 جم
update public.products set name_en = 'Dream mango ice cream 80 g', name_fr = 'Glace mangue Dream 80 g' where id = 'pos-668' and name_en is null;
-- pos-7392 | ايس كريم كيت كات ميني ستيك
update public.products set name_en = 'Kit Kat mini ice cream stick', name_fr = 'Bâtonnet de glace Kit Kat mini' where id = 'pos-7392' and name_en is null;
-- pos-8168 | ايس كريم ويتش كوكيز شيكولاته
update public.products set name_en = 'Witch cookies chocolate ice cream', name_fr = 'Glace Witch cookies chocolat' where id = 'pos-8168' and name_en is null;
-- pos-8436 | كوب ايس كريم 140 جم كرنفاليتا فانيليا ومانجو
update public.products set name_en = 'Carnavalita vanilla and mango ice cream cup 140 g', name_fr = 'Coupe de glace vanille et mangue Carnavalita 140 g' where id = 'pos-8436' and name_en is null;
-- pos-8450 | ايس كريم مشروب شيكولاته
update public.products set name_en = 'Chocolate ice cream drink', name_fr = 'Boisson glacée au chocolat' where id = 'pos-8450' and name_en is null;
-- pos-8917 | ايس كريم كرنفاليتا 850جم شيكولاته
update public.products set name_en = 'Carnavalita chocolate ice cream 850 g', name_fr = 'Glace chocolat Carnavalita 850 g' where id = 'pos-8917' and name_en is null;
