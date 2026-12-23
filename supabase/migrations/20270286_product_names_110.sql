-- 20270286_product_names_110.sql
--
-- Product names: the 41 unnamed rows of «نودلز», in id order, one batch.
--
-- Same rules as the batches before it. اندومي Indomie, كيلوجز Kilog's and ساميانج Samyang are the three brands; جامبو jumbo, اكواب cup, رامن ramen.
-- Every statement carries the live Arabic name it was built from, and is
-- guarded with "and name_en is null". Safe to re-run.

-- pos-10551 | نودلز كيلوجز شطة جامبو
update public.products set name_en = 'Kilog''s jumbo chilli noodles', name_fr = 'Nouilles jumbo piment Kilog''s' where id = 'pos-10551' and name_en is null;
-- pos-13280 | فراخ متبلة 75 جم اندومي
update public.products set name_en = 'Indomie seasoned chicken 75 g', name_fr = 'Poulet assaisonné Indomie 75 g' where id = 'pos-13280' and name_en is null;
-- pos-13378 | نودلز كيلوجز فراخ جامبو 110 جم
update public.products set name_en = 'Kilog''s jumbo chicken noodles 110 g', name_fr = 'Nouilles jumbo poulet Kilog''s 110 g' where id = 'pos-13378' and name_en is null;
-- pos-14195 | لحمة اندومي ب 5ج
update public.products set name_en = 'Indomie beef noodles 5 EGP', name_fr = 'Nouilles bœuf Indomie 5 EGP' where id = 'pos-14195' and name_en is null;
-- pos-14196 | خضار اندومي ب 5ج
update public.products set name_en = 'Indomie vegetable noodles 5 EGP', name_fr = 'Nouilles légumes Indomie 5 EGP' where id = 'pos-14196' and name_en is null;
-- pos-14217 | كوب 80 جم نودلز كوري دجاج حار
update public.products set name_en = 'Korean cup noodles 80 g, spicy chicken', name_fr = 'Nouilles coréennes en pot 80 g, poulet épicé' where id = 'pos-14217' and name_en is null;
-- pos-14223 | كوري نودلز 140جم
update public.products set name_en = 'Korean noodles 140 g', name_fr = 'Nouilles coréennes 140 g' where id = 'pos-14223' and name_en is null;
-- pos-14318 | فراخ اندومي ب 5ج
update public.products set name_en = 'Indomie chicken noodles 5 EGP', name_fr = 'Nouilles poulet Indomie 5 EGP' where id = 'pos-14318' and name_en is null;
-- pos-14383 | كوب 105 جم نودلز كوري أطعم مختلفة
update public.products set name_en = 'Korean cup noodles 105 g, assorted flavours', name_fr = 'Nouilles coréennes en pot 105 g, saveurs assorties' where id = 'pos-14383' and name_en is null;
-- pos-15813 | خضار اندومي كبير حار
update public.products set name_en = 'Indomie large vegetable noodles, spicy', name_fr = 'Grandes nouilles légumes Indomie, épicées' where id = 'pos-15813' and name_en is null;
-- pos-15963 | نودلز كيلوجز خضار حار
update public.products set name_en = 'Kilog''s spicy vegetable noodles', name_fr = 'Nouilles légumes épicées Kilog''s' where id = 'pos-15963' and name_en is null;
-- pos-15964 | نودلز كيلوجز فراخ حار
update public.products set name_en = 'Kilog''s spicy chicken noodles', name_fr = 'Nouilles poulet épicées Kilog''s' where id = 'pos-15964' and name_en is null;
-- pos-15979 | خضار اندومي حار ب5 ج
update public.products set name_en = 'Indomie spicy vegetable noodles 5 EGP', name_fr = 'Nouilles légumes épicées Indomie 5 EGP' where id = 'pos-15979' and name_en is null;
-- pos-17064 | نودلز كب جيللى جيمي ستيك
update public.products set name_en = 'Cup Jelly Jimmy Stick noodles', name_fr = 'Nouilles Cup Jelly Jimmy Stick' where id = 'pos-17064' and name_en is null;
-- pos-17891 | اندومي كوري 145 جرام ساميانج دجاج حار
update public.products set name_en = 'Samyang Korean noodles 145 g, spicy chicken', name_fr = 'Nouilles coréennes Samyang 145 g, poulet épicé' where id = 'pos-17891' and name_en is null;
-- pos-17892 | اندومي كوري 145 جرام ساميانج رامن بنكهة الدجاج الحار
update public.products set name_en = 'Samyang Korean ramen 145 g, spicy chicken', name_fr = 'Ramen coréen Samyang 145 g, poulet épicé' where id = 'pos-17892' and name_en is null;
-- pos-17893 | اندومي كوري 145 جرام ساميانج نكهة دجاج حار وجبنة
update public.products set name_en = 'Samyang Korean noodles 145 g, spicy chicken and cheese', name_fr = 'Nouilles coréennes Samyang 145 g, poulet épicé et fromage' where id = 'pos-17893' and name_en is null;
-- pos-17894 | اندومي كوري 145 جرام ساميانج اصلي حار
update public.products set name_en = 'Samyang Korean noodles 145 g, original hot', name_fr = 'Nouilles coréennes Samyang 145 g, original piquant' where id = 'pos-17894' and name_en is null;
-- pos-18433 | كوبايه اندومي بطعم الكارى
update public.products set name_en = 'Indomie cup, curry flavour', name_fr = 'Pot Indomie, saveur curry' where id = 'pos-18433' and name_en is null;
-- pos-19361 | اندومي بهارات وزن
update public.products set name_en = 'Indomie seasoning, by weight', name_fr = 'Assaisonnement Indomie, au poids' where id = 'pos-19361' and name_en is null;
-- pos-19512 | نودلز كورى بنكهه الدجاج الحار رامن 70 جم
update public.products set name_en = 'Korean ramen noodles 70 g, spicy chicken', name_fr = 'Ramen coréen 70 g, poulet épicé' where id = 'pos-19512' and name_en is null;
-- pos-19513 | نودلز كورى حار رامن اكسترا جبنه 70 جم
update public.products set name_en = 'Korean hot ramen noodles 70 g, extra cheese', name_fr = 'Ramen coréen piquant 70 g, extra fromage' where id = 'pos-19513' and name_en is null;
-- pos-19541 | نودلز كورى رامن حار كاربونارا 130 جم
update public.products set name_en = 'Korean hot ramen noodles 130 g, carbonara', name_fr = 'Ramen coréen piquant 130 g, carbonara' where id = 'pos-19541' and name_en is null;
-- pos-19720 | نودلز كيلوجز دجاج كارى 70 جم
update public.products set name_en = 'Kilog''s chicken curry noodles 70 g', name_fr = 'Nouilles poulet curry Kilog''s 70 g' where id = 'pos-19720' and name_en is null;
-- pos-20049 | اندومي كوري ساميانج حلو وحار 130 جم
update public.products set name_en = 'Samyang Korean noodles 130 g, sweet and spicy', name_fr = 'Nouilles coréennes Samyang 130 g, sucré-piquant' where id = 'pos-20049' and name_en is null;
-- pos-20050 | رامن نودلز كوري ليمون موف 135 جم
update public.products set name_en = 'Korean ramen noodles 135 g, lime', name_fr = 'Ramen coréen 135 g, citron vert' where id = 'pos-20050' and name_en is null;
-- pos-20051 | رامن نودلز كوري نكهه دجاج حار 140 جم
update public.products set name_en = 'Korean ramen noodles 140 g, spicy chicken', name_fr = 'Ramen coréen 140 g, poulet épicé' where id = 'pos-20051' and name_en is null;
-- pos-20052 | رامن نودلز كوري جمبرى 140 جم
update public.products set name_en = 'Korean ramen noodles 140 g, shrimp', name_fr = 'Ramen coréen 140 g, crevettes' where id = 'pos-20052' and name_en is null;
-- pos-20121 | لحمة اندومي ب 7ج
update public.products set name_en = 'Indomie beef noodles 7 EGP', name_fr = 'Nouilles bœuf Indomie 7 EGP' where id = 'pos-20121' and name_en is null;
-- pos-3300 | نودلز اندومي لحم بقري 70جم
update public.products set name_en = 'Indomie beef noodles 70 g', name_fr = 'Nouilles bœuf Indomie 70 g' where id = 'pos-3300' and name_en is null;
-- pos-3305 | نودلز اندومي جامبو خضار 110جم
update public.products set name_en = 'Indomie jumbo vegetable noodles 110 g', name_fr = 'Nouilles jumbo légumes Indomie 110 g' where id = 'pos-3305' and name_en is null;
-- pos-3306 | نودلز اندومي جامبو فراخ 110جم
update public.products set name_en = 'Indomie jumbo chicken noodles 110 g', name_fr = 'Nouilles jumbo poulet Indomie 110 g' where id = 'pos-3306' and name_en is null;
-- pos-3307 | نودلز اندومي جامبو لحم 110جم
update public.products set name_en = 'Indomie jumbo beef noodles 110 g', name_fr = 'Nouilles jumbo bœuf Indomie 110 g' where id = 'pos-3307' and name_en is null;
-- pos-3310 | نودلز اندومي اكواب فراخ 60جم
update public.products set name_en = 'Indomie cup noodles chicken 60 g', name_fr = 'Nouilles en pot poulet Indomie 60 g' where id = 'pos-3310' and name_en is null;
-- pos-4974 | نودلز اندومي الفراخ بالكارى 75 جم
update public.products set name_en = 'Indomie chicken curry noodles 75 g', name_fr = 'Nouilles poulet curry Indomie 75 g' where id = 'pos-4974' and name_en is null;
-- pos-5225 | نودلز اندومي اكواب لحم بقرى 60جم
update public.products set name_en = 'Indomie cup noodles beef 60 g', name_fr = 'Nouilles en pot bœuf Indomie 60 g' where id = 'pos-5225' and name_en is null;
-- pos-5397 | نودلز اندومي شعرية مقليه 70جم
update public.products set name_en = 'Indomie fried noodles 70 g', name_fr = 'Nouilles sautées Indomie 70 g' where id = 'pos-5397' and name_en is null;
-- pos-5595 | نودلز كيلوجز جامبو سجق شرقي 110جم
update public.products set name_en = 'Kilog''s jumbo oriental sausage noodles 110 g', name_fr = 'Nouilles jumbo saucisse orientale Kilog''s 110 g' where id = 'pos-5595' and name_en is null;
-- pos-5596 | نودلز كيلوجز جامبو خضروات 110جم
update public.products set name_en = 'Kilog''s jumbo vegetable noodles 110 g', name_fr = 'Nouilles jumbo légumes Kilog''s 110 g' where id = 'pos-5596' and name_en is null;
-- pos-5597 | نودلز كيلوجز جامبو لحم 110جم
update public.products set name_en = 'Kilog''s jumbo beef noodles 110 g', name_fr = 'Nouilles jumbo bœuf Kilog''s 110 g' where id = 'pos-5597' and name_en is null;
-- pos-6988 | نودلز اندومي طعم الخضار 75جم
update public.products set name_en = 'Indomie vegetable flavour noodles 75 g', name_fr = 'Nouilles saveur légumes Indomie 75 g' where id = 'pos-6988' and name_en is null;
