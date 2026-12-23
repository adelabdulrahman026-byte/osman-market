-- 20270278_product_names_102.sql
--
-- Product names: the 48 unnamed rows of «ملح», in id order, one batch.
--
-- Same rules as the batches before it. ملح is salt, خشن coarse, ناعم fine, خفيف the low-sodium line.
-- Every statement carries the live Arabic name it was built from, and is
-- guarded with "and name_en is null". Safe to re-run.

-- pos-10621 | خشن ملح
update public.products set name_en = 'Coarse salt', name_fr = 'Sel gros' where id = 'pos-10621' and name_en is null;
-- pos-11398 | فشار ابو عوف بطعم الكراميل المملح
update public.products set name_en = 'Abu Auf salted caramel popcorn', name_fr = 'Pop-corn caramel salé Abu Auf' where id = 'pos-11398' and name_en is null;
-- pos-11611 | ملح ابو عوف هيمالايا خشن 440جم
update public.products set name_en = 'Abu Auf coarse Himalayan salt 440 g', name_fr = 'Sel de l''Himalaya gros Abu Auf 440 g' where id = 'pos-11611' and name_en is null;
-- pos-12041 | استكس فان داى ملح40 جم
update public.products set name_en = 'Van Day Sticks salted 40 g', name_fr = 'Van Day Sticks salés 40 g' where id = 'pos-12041' and name_en is null;
-- pos-12231 | ملح نور 700 جم عرض
update public.products set name_en = 'Nour salt 700 g, pack of 2', name_fr = 'Sel Nour 700 g, lot de 2' where id = 'pos-12231' and name_en is null;
-- pos-12539 | ملح خفيف جبنة طبيعي
update public.products set name_en = 'Light cheese salt', name_fr = 'Sel allégé pour fromage' where id = 'pos-12539' and name_en is null;
-- pos-12892 | ملح كوكس 700 جم
update public.products set name_en = 'Cox salt 700 g', name_fr = 'Sel Cox 700 g' where id = 'pos-12892' and name_en is null;
-- pos-14709 | فشار فان داي بالملح
update public.products set name_en = 'Van Day salted popcorn', name_fr = 'Pop-corn salé Van Day' where id = 'pos-14709' and name_en is null;
-- pos-14726 | ملح خفيف قتيلو وزن
update public.products set name_en = 'Ketilo light salt', name_fr = 'Sel allégé Ketilo' where id = 'pos-14726' and name_en is null;
-- pos-14728 | ملح خفيف قتيلو 250 جم
update public.products set name_en = 'Ketilo light salt 250 g', name_fr = 'Sel allégé Ketilo 250 g' where id = 'pos-14728' and name_en is null;
-- pos-15212 | ملح كوكس 400 جرام
update public.products set name_en = 'Cox salt 400 g', name_fr = 'Sel Cox 400 g' where id = 'pos-15212' and name_en is null;
-- pos-15213 | ملح هيمالايا صخري كوكس 200 جرام
update public.products set name_en = 'Cox rock Himalayan salt 200 g', name_fr = 'Sel de roche de l''Himalaya Cox 200 g' where id = 'pos-15213' and name_en is null;
-- pos-15654 | ملح خفيف قتيلو 500 جم
update public.products set name_en = 'Ketilo light salt 500 g', name_fr = 'Sel allégé Ketilo 500 g' where id = 'pos-15654' and name_en is null;
-- pos-15663 | مخبوزات 125 جم لايف جرين بالملح البحري
update public.products set name_en = 'Life Green sea salt baked bites 125 g', name_fr = 'Bouchées cuites Life Green au sel marin 125 g' where id = 'pos-15663' and name_en is null;
-- pos-16038 | ملح باليود درة 250 جرام
update public.products set name_en = 'Dorrah iodised salt 250 g', name_fr = 'Sel iodé Dorrah 250 g' where id = 'pos-16038' and name_en is null;
-- pos-16632 | ملح هيمالايا ناعم دوبيلا 600جم
update public.products set name_en = 'Dubela fine Himalayan salt 600 g', name_fr = 'Sel de l''Himalaya fin Dubela 600 g' where id = 'pos-16632' and name_en is null;
-- pos-16633 | ملح هيمالايا خشن دوبيلا 600 جم
update public.products set name_en = 'Dubela coarse Himalayan salt 600 g', name_fr = 'Sel de l''Himalaya gros Dubela 600 g' where id = 'pos-16633' and name_en is null;
-- pos-16810 | رقائق مقلية 40 جرام فريتا ملح البحر
update public.products set name_en = 'Frita sea salt fried chips 40 g', name_fr = 'Chips frites Frita sel marin 40 g' where id = 'pos-16810' and name_en is null;
-- pos-17590 | بملح البحر والخل تايجر اكسلانس ب 15 ج
update public.products set name_en = 'Tiger Excellence sea salt and vinegar', name_fr = 'Tiger Excellence sel marin et vinaigre' where id = 'pos-17590' and name_en is null;
-- pos-17621 | كيتل كوكد تايجر خل وملح ب20 ج
update public.products set name_en = 'Big Kettle Tiger salt and vinegar', name_fr = 'Big Kettle Tiger sel et vinaigre' where id = 'pos-17621' and name_en is null;
-- pos-17681 | مينى ماجنم 78 جرام مولتو كراميل مملح وكريمة
update public.products set name_en = 'Molto Mini Magnum salted caramel and cream', name_fr = 'Molto Mini Magnum caramel salé et crème' where id = 'pos-17681' and name_en is null;
-- pos-17757 | ملح برنجلز 40 جرام
update public.products set name_en = 'Pringles salt 40 g', name_fr = 'Pringles sel 40 g' where id = 'pos-17757' and name_en is null;
-- pos-17952 | ب 10 ج(50 جرام) بيك رولز خل وملح
update public.products set name_en = 'Bake Rolls salt and vinegar 50 g', name_fr = 'Bake Rolls sel et vinaigre 50 g' where id = 'pos-17952' and name_en is null;
-- pos-17953 | ب 10 ج(50 جرام) بيك رولز ملح
update public.products set name_en = 'Bake Rolls salt 50 g', name_fr = 'Bake Rolls sel 50 g' where id = 'pos-17953' and name_en is null;
-- pos-17998 | سناكس ب 10ج (70 جرام) صن بايتس ثوم وملح البحر
update public.products set name_en = 'Sun Bites garlic and sea salt 70 g', name_fr = 'Sun Bites ail et sel marin 70 g' where id = 'pos-17998' and name_en is null;
-- pos-18027 | بريتزلس مخبوزات ابو عوف بالملح البحري 75جم
update public.products set name_en = 'Abu Auf sea salt baked pretzels 75 g', name_fr = 'Bretzels cuits Abu Auf sel marin 75 g' where id = 'pos-18027' and name_en is null;
-- pos-18029 | بريتزلس مخبوزات 54 جرام ابو عوف خل وملح
update public.products set name_en = 'Abu Auf salt and vinegar baked pretzels 54 g', name_fr = 'Bretzels cuits Abu Auf sel et vinaigre 54 g' where id = 'pos-18029' and name_en is null;
-- pos-18051 | بريتزلس مخبوزات 200جم ابو عوف ملح بحري
update public.products set name_en = 'Abu Auf sea salt baked pretzels 200 g', name_fr = 'Bretzels cuits Abu Auf sel marin 200 g' where id = 'pos-18051' and name_en is null;
-- pos-18063 | بوب كورن جاكوار بطعم الملح
update public.products set name_en = 'Jaguar pop corn salted', name_fr = 'Pop-corn salé Jaguar' where id = 'pos-18063' and name_en is null;
-- pos-18490 | ملح نور 350 جم
update public.products set name_en = 'Nour salt 350 g', name_fr = 'Sel Nour 350 g' where id = 'pos-18490' and name_en is null;
-- pos-18626 | بريتزل ملح بحرى ابو عوف 35 جم
update public.products set name_en = 'Abu Auf sea salt pretzel 35 g', name_fr = 'Bretzel Abu Auf sel marin 35 g' where id = 'pos-18626' and name_en is null;
-- pos-19129 | ملح خفيف طبيعى الاصدقاء
update public.products set name_en = 'El Asdeqaa natural light salt', name_fr = 'Sel allégé naturel El Asdeqaa' where id = 'pos-19129' and name_en is null;
-- pos-19448 | ستروب وافل بالكراميل المملح كلاس ايه 240 جم
update public.products set name_en = 'Class A stroop waffle salted caramel 240 g', name_fr = 'Gaufre stroop caramel salé Class A 240 g' where id = 'pos-19448' and name_en is null;
-- pos-19461 | خل و ملح برنجلز 165 جم
update public.products set name_en = 'Pringles salt and vinegar 165 g', name_fr = 'Pringles sel et vinaigre 165 g' where id = 'pos-19461' and name_en is null;
-- pos-19463 | ملح الاصلي برنجلز 165جم
update public.products set name_en = 'Pringles original salt 165 g', name_fr = 'Pringles sel original 165 g' where id = 'pos-19463' and name_en is null;
-- pos-19467 | خل و ملح برنجلز 40جم
update public.products set name_en = 'Pringles salt and vinegar 40 g', name_fr = 'Pringles sel et vinaigre 40 g' where id = 'pos-19467' and name_en is null;
-- pos-19575 | توستد بيكر ملح وفلفل 70 جم
update public.products set name_en = 'Baker toasted salt and pepper 70 g', name_fr = 'Baker toasté sel et poivre 70 g' where id = 'pos-19575' and name_en is null;
-- pos-19658 | بطعم الملح بيك رولز 110 جم
update public.products set name_en = 'Bake Rolls salted 110 g', name_fr = 'Bake Rolls salés 110 g' where id = 'pos-19658' and name_en is null;
-- pos-20226 | بونبون كراميل مملح ميمكس ب 10ج
update public.products set name_en = 'MiMix salted caramel bonbon', name_fr = 'Bonbon caramel salé MiMix' where id = 'pos-20226' and name_en is null;
-- pos-20249 | ملح 900 جرام الخير
update public.products set name_en = 'El Khair salt 900 g', name_fr = 'Sel El Khair 900 g' where id = 'pos-20249' and name_en is null;
-- pos-2619 | ملح الخير 230 جرام
update public.products set name_en = 'El Khair salt 230 g', name_fr = 'Sel El Khair 230 g' where id = 'pos-2619' and name_en is null;
-- pos-2621 | ملح الخير 420جرام
update public.products set name_en = 'El Khair salt 420 g', name_fr = 'Sel El Khair 420 g' where id = 'pos-2621' and name_en is null;
-- pos-2628 | ملح د. سولت 200جم
update public.products set name_en = 'Dr Salt salt 200 g', name_fr = 'Sel Dr Salt 200 g' where id = 'pos-2628' and name_en is null;
-- pos-4663 | عطارة ملح ليمون
update public.products set name_en = 'Lemon salt', name_fr = 'Sel citronné' where id = 'pos-4663' and name_en is null;
-- pos-7204 | ملح ابو عوف هيمالايا ناعم 400 جم
update public.products set name_en = 'Abu Auf fine Himalayan salt 400 g', name_fr = 'Sel de l''Himalaya fin Abu Auf 400 g' where id = 'pos-7204' and name_en is null;
-- pos-8480 | ملح نور 350جم 3ق عرض
update public.products set name_en = 'Nour salt 350 g, pack of 3', name_fr = 'Sel Nour 350 g, lot de 3' where id = 'pos-8480' and name_en is null;
-- pos-9133 | ملح كوكس 200جم
update public.products set name_en = 'Cox salt 200 g', name_fr = 'Sel Cox 200 g' where id = 'pos-9133' and name_en is null;
-- pos-9580 | ناعم ملح هيمالايا
update public.products set name_en = 'Fine Himalayan salt', name_fr = 'Sel de l''Himalaya fin' where id = 'pos-9580' and name_en is null;
