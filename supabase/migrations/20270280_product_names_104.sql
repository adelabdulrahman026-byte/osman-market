-- 20270280_product_names_104.sql
--
-- Product names: the 46 unnamed rows of «مخللات», in id order, one batch.
--
-- Same rules as the batches before it. مخلل is pickle, زيتون olives, كلاماتا Kalamata, محشي stuffed.
-- Every statement carries the live Arabic name it was built from, and is
-- guarded with "and name_en is null". Safe to re-run.

-- pos-12288 | هير واكس 100 ملل منك بزيت الزيتون و زيت اللوز
update public.products set name_en = 'Mink hair wax with olive oil and almond oil 100 ml', name_fr = 'Cire coiffante Mink huile d''olive et amande 100 ml' where id = 'pos-12288' and name_en is null;
-- pos-12393 | استكس فان داى زيتون 40 جم
update public.products set name_en = 'Van Day Sticks olives 40 g', name_fr = 'Van Day Sticks olives 40 g' where id = 'pos-12393' and name_en is null;
-- pos-16182 | مشوي زيتون أخضر بزيت الزيتون
update public.products set name_en = 'Grilled green olives in olive oil', name_fr = 'Olives vertes grillées à l''huile d''olive' where id = 'pos-16182' and name_en is null;
-- pos-17228 | مخلل شهيه بصل 454 جم
update public.products set name_en = 'Shahia onion pickle 454 g', name_fr = 'Pickles oignon Shahia 454 g' where id = 'pos-17228' and name_en is null;
-- pos-17229 | مخلل شهيه بوليف 454 جم
update public.products set name_en = 'Shahia bolif pickle 454 g', name_fr = 'Pickles bolif Shahia 454 g' where id = 'pos-17229' and name_en is null;
-- pos-17230 | مخلل شهيه قشطه 454 جم
update public.products set name_en = 'Shahia cream pickle 454 g', name_fr = 'Pickles à la crème Shahia 454 g' where id = 'pos-17230' and name_en is null;
-- pos-17231 | مخلل شهيه فلفل مكسيكى 454 جم
update public.products set name_en = 'Shahia Mexican pepper pickle 454 g', name_fr = 'Pickles piment mexicain Shahia 454 g' where id = 'pos-17231' and name_en is null;
-- pos-17232 | مخلل شهيه مشكل 454 جم
update public.products set name_en = 'Shahia mixed pickle 454 g', name_fr = 'Pickles mélangés Shahia 454 g' where id = 'pos-17232' and name_en is null;
-- pos-17620 | كيتل كوكد تايجر طعم المخلل والجبنة ب 20 ج
update public.products set name_en = 'Big Kettle Tiger pickle and cheese flavour', name_fr = 'Big Kettle Tiger saveur pickles et fromage' where id = 'pos-17620' and name_en is null;
-- pos-17875 | فيتا جولد زيتون دومتي 500 جم
update public.products set name_en = 'Domty Feta Gold olives 500 g', name_fr = 'Olives Feta Gold Domty 500 g' where id = 'pos-17875' and name_en is null;
-- pos-18015 | عائلي 90 جرام بيك رولز بالزيتون
update public.products set name_en = 'Bake Rolls with olives family 90 g', name_fr = 'Bake Rolls aux olives familial 90 g' where id = 'pos-18015' and name_en is null;
-- pos-18869 | هير واكس منك زيتون 125 ملل
update public.products set name_en = 'Mink olive hair wax 125 ml', name_fr = 'Cire coiffante Mink olive 125 ml' where id = 'pos-18869' and name_en is null;
-- pos-3202 | بوليف مخلل
update public.products set name_en = 'Bolif pickle', name_fr = 'Pickles bolif' where id = 'pos-3202' and name_en is null;
-- pos-3203 | لوكس مخلل
update public.products set name_en = 'Lux pickle', name_fr = 'Pickles Lux' where id = 'pos-3203' and name_en is null;
-- pos-3204 | ليمون مخلل
update public.products set name_en = 'Pickled lemon', name_fr = 'Citron confit' where id = 'pos-3204' and name_en is null;
-- pos-3205 | مكسيكى فلفل
update public.products set name_en = 'Mexican pepper', name_fr = 'Piment mexicain' where id = 'pos-3205' and name_en is null;
-- pos-3206 | اسبانى زيتون
update public.products set name_en = 'Spanish olives', name_fr = 'Olives espagnoles' where id = 'pos-3206' and name_en is null;
-- pos-3207 | كلاماتا جامبو زيتون
update public.products set name_en = 'Jumbo Kalamata olives', name_fr = 'Olives Kalamata jumbo' where id = 'pos-3207' and name_en is null;
-- pos-3208 | اخضر زيتون
update public.products set name_en = 'Green olives', name_fr = 'Olives vertes' where id = 'pos-3208' and name_en is null;
-- pos-3209 | شرائح زيتون أخضر/اسود
update public.products set name_en = 'Green or black olive slices', name_fr = 'Olives vertes ou noires en rondelles' where id = 'pos-3209' and name_en is null;
-- pos-3210 | بصل مخلل
update public.products set name_en = 'Pickled onion', name_fr = 'Oignons confits' where id = 'pos-3210' and name_en is null;
-- pos-3211 | قشه خيار
update public.products set name_en = 'Pickling cucumbers', name_fr = 'Concombres à confire' where id = 'pos-3211' and name_en is null;
-- pos-4075 | مشكل مخلل
update public.products set name_en = 'Mixed pickle', name_fr = 'Pickles mélangés' where id = 'pos-4075' and name_en is null;
-- pos-4618 | كالاماتا زيتون دولس
update public.products set name_en = 'Kalamata Dolce olives', name_fr = 'Olives Kalamata Dolce' where id = 'pos-4618' and name_en is null;
-- pos-5382 | باذنجان مخلل
update public.products set name_en = 'Pickled aubergine', name_fr = 'Aubergines confites' where id = 'pos-5382' and name_en is null;
-- pos-7305 | زيتون ورق
update public.products set name_en = 'Olive leaves', name_fr = 'Feuilles d''olivier' where id = 'pos-7305' and name_en is null;
-- pos-7570 | مشكل مخلل 250جم
update public.products set name_en = 'Mixed pickle 250 g', name_fr = 'Pickles mélangés 250 g' where id = 'pos-7570' and name_en is null;
-- pos-7572 | لوكس مخلل 250جم
update public.products set name_en = 'Lux pickle 250 g', name_fr = 'Pickles Lux 250 g' where id = 'pos-7572' and name_en is null;
-- pos-7573 | بوليف مخلل 250جم
update public.products set name_en = 'Bolif pickle 250 g', name_fr = 'Pickles bolif 250 g' where id = 'pos-7573' and name_en is null;
-- pos-7574 | بصل مخلل 250جم
update public.products set name_en = 'Pickled onion 250 g', name_fr = 'Oignons confits 250 g' where id = 'pos-7574' and name_en is null;
-- pos-7575 | باذنجان مخلل 250جم
update public.products set name_en = 'Pickled aubergine 250 g', name_fr = 'Aubergines confites 250 g' where id = 'pos-7575' and name_en is null;
-- pos-7576 | مكسيكي فلفل 250جم
update public.products set name_en = 'Mexican pepper 250 g', name_fr = 'Piment mexicain 250 g' where id = 'pos-7576' and name_en is null;
-- pos-7577 | كلاماتا زيتون جامبو 250جم
update public.products set name_en = 'Jumbo Kalamata olives 250 g', name_fr = 'Olives Kalamata jumbo 250 g' where id = 'pos-7577' and name_en is null;
-- pos-7578 | كلاماتا زيتون دولس 250جم
update public.products set name_en = 'Kalamata Dolce olives 250 g', name_fr = 'Olives Kalamata Dolce 250 g' where id = 'pos-7578' and name_en is null;
-- pos-7579 | اسود زيتون شرائح 250جم
update public.products set name_en = 'Black olive slices 250 g', name_fr = 'Olives noires en rondelles 250 g' where id = 'pos-7579' and name_en is null;
-- pos-7580 | اسباني زيتون 250جم
update public.products set name_en = 'Spanish olives 250 g', name_fr = 'Olives espagnoles 250 g' where id = 'pos-7580' and name_en is null;
-- pos-7581 | اخضر زيتون شرائح 250جم
update public.products set name_en = 'Green olive slices 250 g', name_fr = 'Olives vertes en rondelles 250 g' where id = 'pos-7581' and name_en is null;
-- pos-7583 | قشة خيار 250جم
update public.products set name_en = 'Pickling cucumbers 250 g', name_fr = 'Concombres à confire 250 g' where id = 'pos-7583' and name_en is null;
-- pos-7886 | اخضر زيتون محشى جزر
update public.products set name_en = 'Green olives stuffed with carrot', name_fr = 'Olives vertes farcies à la carotte' where id = 'pos-7886' and name_en is null;
-- pos-7984 | مشكل زيتون
update public.products set name_en = 'Mixed olives', name_fr = 'Olives mélangées' where id = 'pos-7984' and name_en is null;
-- pos-8189 | مخلل خيار
update public.products set name_en = 'Pickled cucumber', name_fr = 'Concombres confits' where id = 'pos-8189' and name_en is null;
-- pos-9016 | بلدي خيار 250جم
update public.products set name_en = 'Local cucumber pickle 250 g', name_fr = 'Concombres confits locaux 250 g' where id = 'pos-9016' and name_en is null;
-- pos-9018 | اخضر زيتون محشي فلفل 250جم
update public.products set name_en = 'Green olives stuffed with pepper 250 g', name_fr = 'Olives vertes farcies au piment 250 g' where id = 'pos-9018' and name_en is null;
-- pos-9019 | اخضر زيتون محشي فلفل 250جم
update public.products set name_en = 'Green olives stuffed with pepper 250 g', name_fr = 'Olives vertes farcies au piment 250 g' where id = 'pos-9019' and name_en is null;
-- pos-9020 | هاليبينو فلفل 250جم
update public.products set name_en = 'Jalapeño pepper 250 g', name_fr = 'Piment jalapeño 250 g' where id = 'pos-9020' and name_en is null;
-- pos-9021 | بلدي فلفل 250جم
update public.products set name_en = 'Local pepper pickle 250 g', name_fr = 'Piments confits locaux 250 g' where id = 'pos-9021' and name_en is null;
