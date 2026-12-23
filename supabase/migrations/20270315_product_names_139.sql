-- 20270315_product_names_139.sql
--
-- Product names: the 35 remaining unnamed rows of «بطاريات» + «كريمة طهي / خفق» + «اطفال» + «مشروبات طاقة», in id order.
--
-- Same rules as the batches before it. Batteries, cooking and whipping cream, Cerelac baby cereal and energy drinks.
-- Every statement carries the live Arabic name it was built from, and is
-- guarded with "and name_en is null". Safe to re-run.

-- pos-18418 | بطاريات AA انرجيزر .
update public.products set name_en = 'Energizer AA batteries', name_fr = 'Piles AA Energizer' where id = 'pos-18418' and name_en is null;
-- pos-19909 | بطاريات AA انرجيزر قلم 3+1
update public.products set name_en = 'Energizer AA penlight batteries 3 plus 1', name_fr = 'Piles AA Energizer 3 plus 1' where id = 'pos-19909' and name_en is null;
-- pos-19910 | بطاريات AAA انرجيزر ريموت 3+1
update public.products set name_en = 'Energizer AAA remote batteries 3 plus 1', name_fr = 'Piles AAA Energizer 3 plus 1' where id = 'pos-19910' and name_en is null;
-- pos-20091 | بطاريات AAA ايفر ريدي نصف عرض
update public.products set name_en = 'Ever Ready AAA batteries, half-price offer', name_fr = 'Piles AAA Ever Ready, offre à moitié prix' where id = 'pos-20091' and name_en is null;
-- pos-20092 | بطاريات AA ايفر ريدي نصف عرض
update public.products set name_en = 'Ever Ready AA batteries, half-price offer', name_fr = 'Piles AA Ever Ready, offre à moitié prix' where id = 'pos-20092' and name_en is null;
-- pos-2862 | بطاريات AA ايفر ريدي اسود
update public.products set name_en = 'Ever Ready AA black batteries', name_fr = 'Piles AA noires Ever Ready' where id = 'pos-2862' and name_en is null;
-- pos-2863 | بطاريات AAA ايفر ريدي اسود
update public.products set name_en = 'Ever Ready AAA black batteries', name_fr = 'Piles AAA noires Ever Ready' where id = 'pos-2863' and name_en is null;
-- pos-2866 | بطاريات AAA ايفر ريدي احمر
update public.products set name_en = 'Ever Ready AAA red batteries', name_fr = 'Piles AAA rouges Ever Ready' where id = 'pos-2866' and name_en is null;
-- pos-2868 | بطاريات AA انرجيزر
update public.products set name_en = 'Energizer AA batteries', name_fr = 'Piles AA Energizer' where id = 'pos-2868' and name_en is null;
-- pos-2869 | بطاريات AAA انرجيزر اسود
update public.products set name_en = 'Energizer AAA black batteries', name_fr = 'Piles AAA noires Energizer' where id = 'pos-2869' and name_en is null;
-- pos-11907 | كريمة خفق جهينه 500 مل
update public.products set name_en = 'Juhayna whipping cream 500 ml', name_fr = 'Crème à fouetter Juhayna 500 ml' where id = 'pos-11907' and name_en is null;
-- pos-17114 | كريمة خفق المراعي 1 لتر
update public.products set name_en = 'Almarai whipping cream 1 L', name_fr = 'Crème à fouetter Almarai 1 L' where id = 'pos-17114' and name_en is null;
-- pos-2383 | كريمة المراعي خفق 200 جم
update public.products set name_en = 'Almarai whipping cream 200 g', name_fr = 'Crème à fouetter Almarai 200 g' where id = 'pos-2383' and name_en is null;
-- pos-2384 | كريمة المراعي طهي 200 جم
update public.products set name_en = 'Almarai cooking cream 200 g', name_fr = 'Crème à cuisiner Almarai 200 g' where id = 'pos-2384' and name_en is null;
-- pos-2530 | كريمة جهينه خفق 200مل
update public.products set name_en = 'Juhayna whipping cream 200 ml', name_fr = 'Crème à fouetter Juhayna 200 ml' where id = 'pos-2530' and name_en is null;
-- pos-2531 | كريمة جهينه طهي 200مل
update public.products set name_en = 'Juhayna cooking cream 200 ml', name_fr = 'Crème à cuisiner Juhayna 200 ml' where id = 'pos-2531' and name_en is null;
-- pos-4524 | كريمة المراعي طهى 500 ملل
update public.products set name_en = 'Almarai cooking cream 500 ml', name_fr = 'Crème à cuisiner Almarai 500 ml' where id = 'pos-4524' and name_en is null;
-- pos-4943 | كريمة المراعي خفق 500 مل
update public.products set name_en = 'Almarai whipping cream 500 ml', name_fr = 'Crème à fouetter Almarai 500 ml' where id = 'pos-4943' and name_en is null;
-- pos-6516 | كريمة المراعي طهي 1 لتر
update public.products set name_en = 'Almarai cooking cream 1 L', name_fr = 'Crème à cuisiner Almarai 1 L' where id = 'pos-6516' and name_en is null;
-- pos-14916 | ارز وخضار مع لبن سيريلاك 125 جم
update public.products set name_en = 'Cerelac rice and vegetables with milk 125 g', name_fr = 'Cerelac riz et légumes au lait 125 g' where id = 'pos-14916' and name_en is null;
-- pos-17909 | قمح ساده سيريلاك 150 جرام وفر 8ج
update public.products set name_en = 'Cerelac plain wheat 150 g, 8 EGP saving', name_fr = 'Cerelac blé nature 150 g, 8 EGP d''économie' where id = 'pos-17909' and name_en is null;
-- pos-19310 | قمح و تفاح بدون لبن سيريلاك 125 جم
update public.products set name_en = 'Cerelac wheat and apple, no milk 125 g', name_fr = 'Cerelac blé et pomme, sans lait 125 g' where id = 'pos-19310' and name_en is null;
-- pos-19311 | تمر و قمح مع لبن سيريلاك 125 جم
update public.products set name_en = 'Cerelac date and wheat with milk 125 g', name_fr = 'Cerelac datte et blé au lait 125 g' where id = 'pos-19311' and name_en is null;
-- pos-19312 | ارز بدون لبن سيريلاك 125 جم
update public.products set name_en = 'Cerelac rice, no milk 125 g', name_fr = 'Cerelac riz, sans lait 125 g' where id = 'pos-19312' and name_en is null;
-- pos-2853 | نستله سيريلاك قمح بدون لبن 125 جم
update public.products set name_en = 'Nestlé Cerelac wheat, no milk 125 g', name_fr = 'Cerelac blé Nestlé, sans lait 125 g' where id = 'pos-2853' and name_en is null;
-- pos-2855 | نستله سيريلاك قمح مع لبن 125 جم
update public.products set name_en = 'Nestlé Cerelac wheat with milk 125 g', name_fr = 'Cerelac blé au lait Nestlé 125 g' where id = 'pos-2855' and name_en is null;
-- pos-2856 | نستله سيريلاك فواكه وقمح مع لبن 125 جم
update public.products set name_en = 'Nestlé Cerelac fruit and wheat with milk 125 g', name_fr = 'Cerelac fruits et blé au lait Nestlé 125 g' where id = 'pos-2856' and name_en is null;
-- pos-2858 | نستله سيريلاك عسل وقمح مع اللبن 125 جم
update public.products set name_en = 'Nestlé Cerelac honey and wheat with milk 125 g', name_fr = 'Cerelac miel et blé au lait Nestlé 125 g' where id = 'pos-2858' and name_en is null;
-- pos-2737 | مشروب طاقة باور هورس 250ملل
update public.products set name_en = 'Power Horse energy drink 250 ml', name_fr = 'Boisson énergisante Power Horse 250 ml' where id = 'pos-2737' and name_en is null;
-- pos-4171 | مشروب هاى برو بروتين فانيليا 260 مل
update public.products set name_en = 'High Pro protein drink, vanilla 260 ml', name_fr = 'Boisson protéinée High Pro, vanille 260 ml' where id = 'pos-4171' and name_en is null;
-- pos-4213 | مشروب طاقه ريد بول أصلي 250 مل
update public.products set name_en = 'Red Bull original energy drink 250 ml', name_fr = 'Boisson énergisante Red Bull original 250 ml' where id = 'pos-4213' and name_en is null;
-- pos-4479 | مشروب هاى برو طاقة فراولة 260 مل
update public.products set name_en = 'High Pro strawberry energy drink 260 ml', name_fr = 'Boisson énergisante High Pro fraise 260 ml' where id = 'pos-4479' and name_en is null;
-- pos-5424 | مشروب طاقه ريد بول دايت 250 مل
update public.products set name_en = 'Red Bull Diet energy drink 250 ml', name_fr = 'Boisson énergisante Red Bull Diet 250 ml' where id = 'pos-5424' and name_en is null;
-- pos-5454 | مشروب طاقه ريد بول جوز هند وتوت 250 مل
update public.products set name_en = 'Red Bull coconut and berry energy drink 250 ml', name_fr = 'Boisson énergisante Red Bull coco et fruits rouges 250 ml' where id = 'pos-5454' and name_en is null;
-- pos-8680 | مشروب هاى برو كوكيز اند كريم 260 مل
update public.products set name_en = 'High Pro cookies and cream drink 260 ml', name_fr = 'Boisson High Pro cookies and cream 260 ml' where id = 'pos-8680' and name_en is null;
