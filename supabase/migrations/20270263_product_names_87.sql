-- 20270263_product_names_87.sql
--
-- Product names, batch 87: the first 80 unnamed rows of «شاور جيل», in id order.
-- The department is read as coalesce(category_override, category_id).
--
-- Same rules as batches 1 to 86. شاور جل is shower gel, موف شاور shower mousse.
-- The scent or the line name is the name, and a discount stays out.
-- Every statement carries the live Arabic name it was built from.
--
-- Safe to re-run.

-- pos-12978 | خلطة شاورما دجاج الضحى 30 جم
update public.products set name_en = 'El Dahha chicken shawarma mix 30 g', name_fr = 'Mélange chawarma poulet El Dahha 30 g' where id = 'pos-12978' and name_en is null;
-- pos-13307 | شاور مود برفيوم 750 مل انواع
update public.products set name_en = 'Mood perfume shower 750 ml, assorted', name_fr = 'Gel douche parfumé Mood 750 ml, assortis' where id = 'pos-13307' and name_en is null;
-- pos-13686 | شاور جل لتر كامى برائحة العود
update public.products set name_en = 'Kami shower gel 1 L oud scent', name_fr = 'Gel douche Kami 1 L parfum oud' where id = 'pos-13686' and name_en is null;
-- pos-14014 | موف شاور ريفولى 3 لتر
update public.products set name_en = 'Revoly shower mousse 3 L', name_fr = 'Mousse de douche Revoly 3 L' where id = 'pos-14014' and name_en is null;
-- pos-14154 | شاور لوكس جريت فروت 500 ملل
update public.products set name_en = 'Lux grapefruit shower 500 ml', name_fr = 'Gel douche Lux pamplemousse 500 ml' where id = 'pos-14154' and name_en is null;
-- pos-14155 | شاور جل 3 لتر كامى لافندر فانيليا
update public.products set name_en = 'Kami shower gel 3 L lavender vanilla', name_fr = 'Gel douche Kami 3 L lavande vanille' where id = 'pos-14155' and name_en is null;
-- pos-14558 | شاور جل لتر كامى خصم 10 ج
update public.products set name_en = 'Kami shower gel 1 L', name_fr = 'Gel douche Kami 1 L' where id = 'pos-14558' and name_en is null;
-- pos-15327 | شاور جل ريفولى 3 لتر
update public.products set name_en = 'Revoly shower gel 3 L', name_fr = 'Gel douche Revoly 3 L' where id = 'pos-15327' and name_en is null;
-- pos-15335 | شاور جيل روزال كوين 1 لتر
update public.products set name_en = 'Rosal Queen shower gel 1 L', name_fr = 'Gel douche Rosal Queen 1 L' where id = 'pos-15335' and name_en is null;
-- pos-15400 | شاور 250 ملل لوكس سحر زهرة الاوركيد
update public.products set name_en = 'Lux orchid magic shower 250 ml', name_fr = 'Gel douche Lux magie d''orchidée 250 ml' where id = 'pos-15400' and name_en is null;
-- pos-15896 | شاور جل دوش 1.8 لتر
update public.products set name_en = 'Doush shower gel 1.8 L', name_fr = 'Gel douche Doush 1,8 L' where id = 'pos-15896' and name_en is null;
-- pos-16356 | شاور جل 3 لتر فريدة سويت داى
update public.products set name_en = 'Farida Sweet Day shower gel 3 L', name_fr = 'Gel douche Farida Sweet Day 3 L' where id = 'pos-16356' and name_en is null;
-- pos-17046 | لتدليك الظهر حزام شاور
update public.products set name_en = 'Shower back-scrub belt', name_fr = 'Ceinture de douche pour le dos' where id = 'pos-17046' and name_en is null;
-- pos-17515 | شاور جل موف دوش 1.8 لتر
update public.products set name_en = 'Doush shower mousse 1.8 L', name_fr = 'Mousse de douche Doush 1,8 L' where id = 'pos-17515' and name_en is null;
-- pos-17524 | شاور جل ريفولى اسود 1 لتر
update public.products set name_en = 'Revoly shower gel black 1 L', name_fr = 'Gel douche Revoly noir 1 L' where id = 'pos-17524' and name_en is null;
-- pos-17525 | شاور جل ريفولى اسود 500 ملى
update public.products set name_en = 'Revoly shower gel black 500 ml', name_fr = 'Gel douche Revoly noir 500 ml' where id = 'pos-17525' and name_en is null;
-- pos-17526 | شاور جل ريفولى روز 500 ملى
update public.products set name_en = 'Revoly shower gel rose 500 ml', name_fr = 'Gel douche Revoly rose 500 ml' where id = 'pos-17526' and name_en is null;
-- pos-17527 | شاور جل ريفولى موف 2 لتر
update public.products set name_en = 'Revoly shower gel purple 2 L', name_fr = 'Gel douche Revoly violet 2 L' where id = 'pos-17527' and name_en is null;
-- pos-17528 | شاور جل ريفولى اسود 2 لتر
update public.products set name_en = 'Revoly shower gel black 2 L', name_fr = 'Gel douche Revoly noir 2 L' where id = 'pos-17528' and name_en is null;
-- pos-17529 | شاور جل ريفولى ابيض 1 لتر
update public.products set name_en = 'Revoly shower gel white 1 L', name_fr = 'Gel douche Revoly blanc 1 L' where id = 'pos-17529' and name_en is null;
-- pos-17661 | شاورما لحم تايجر ب 10ج
update public.products set name_en = 'Tiger meat shawarma', name_fr = 'Chawarma de viande Tiger' where id = 'pos-17661' and name_en is null;
-- pos-17711 | شاور جل 650 مل Frida جوز هند وأرجان
update public.products set name_en = 'Frida coconut and argan shower gel 650 ml', name_fr = 'Gel douche Frida coco et argan 650 ml' where id = 'pos-17711' and name_en is null;
-- pos-17787 | شاور جل لتر كامى جوز هند
update public.products set name_en = 'Kami coconut shower gel 1 L', name_fr = 'Gel douche Kami coco 1 L' where id = 'pos-17787' and name_en is null;
-- pos-18009 | شاور جل جوي 500 مل برتقالي
update public.products set name_en = 'Joy shower gel 500 ml, orange', name_fr = 'Gel douche Joy 500 ml, orange' where id = 'pos-18009' and name_en is null;
-- pos-18010 | شاور جل جوي 1 لتر.
update public.products set name_en = 'Joy shower gel 1 L', name_fr = 'Gel douche Joy 1 L' where id = 'pos-18010' and name_en is null;
-- pos-18096 | شاور جل 3 لتر كامى عود
update public.products set name_en = 'Kami shower gel 3 L oud', name_fr = 'Gel douche Kami 3 L oud' where id = 'pos-18096' and name_en is null;
-- pos-18097 | شاور جل 3 لتر كامى جوز هند
update public.products set name_en = 'Kami shower gel 3 L coconut', name_fr = 'Gel douche Kami 3 L coco' where id = 'pos-18097' and name_en is null;
-- pos-18098 | شاور جل 3 لتر كامى ياسمين
update public.products set name_en = 'Kami shower gel 3 L jasmine', name_fr = 'Gel douche Kami 3 L jasmin' where id = 'pos-18098' and name_en is null;
-- pos-18099 | شاور جل 3لتر ريفولى بالصبار وزهرة البابونج
update public.products set name_en = 'Revoly shower gel 3 L aloe and chamomile', name_fr = 'Gel douche Revoly 3 L aloès et camomille' where id = 'pos-18099' and name_en is null;
-- pos-18100 | شاور جل 3 لتر فريدة جوز هند وارجان
update public.products set name_en = 'Farida shower gel 3 L coconut and argan', name_fr = 'Gel douche Farida 3 L coco et argan' where id = 'pos-18100' and name_en is null;
-- pos-18101 | شاور جل 3 لتر فريدة كلين سكاي
update public.products set name_en = 'Farida shower gel 3 L Clean Sky', name_fr = 'Gel douche Farida 3 L Clean Sky' where id = 'pos-18101' and name_en is null;
-- pos-18108 | شاور جل 1.2 لتر فريدة صن شاين
update public.products set name_en = 'Farida Sunshine shower gel 1.2 L', name_fr = 'Gel douche Farida Sunshine 1,2 L' where id = 'pos-18108' and name_en is null;
-- pos-18109 | شاور جل 650 ملل كلين سكاي فريدة
update public.products set name_en = 'Farida Clean Sky shower gel 650 ml', name_fr = 'Gel douche Farida Clean Sky 650 ml' where id = 'pos-18109' and name_en is null;
-- pos-18110 | شاور جل 650 ملل مون لايت فريدة
update public.products set name_en = 'Farida Moonlight shower gel 650 ml', name_fr = 'Gel douche Farida Moonlight 650 ml' where id = 'pos-18110' and name_en is null;
-- pos-18207 | شاور جل فانيليا كامى لتر
update public.products set name_en = 'Kami vanilla shower gel 1 L', name_fr = 'Gel douche Kami vanille 1 L' where id = 'pos-18207' and name_en is null;
-- pos-18208 | شاور جل لتر كامى عود
update public.products set name_en = 'Kami oud shower gel 1 L', name_fr = 'Gel douche Kami oud 1 L' where id = 'pos-18208' and name_en is null;
-- pos-18553 | شاور جل بلو لاين خوخ 1000 مللى
update public.products set name_en = 'Blue Line peach shower gel 1000 ml', name_fr = 'Gel douche Blue Line pêche 1000 ml' where id = 'pos-18553' and name_en is null;
-- pos-18554 | شاور جل بلو لاين كيوى 1000 مللى
update public.products set name_en = 'Blue Line kiwi shower gel 1000 ml', name_fr = 'Gel douche Blue Line kiwi 1000 ml' where id = 'pos-18554' and name_en is null;
-- pos-18555 | شاور جل بلو لاين بطيخ 1000 مللى
update public.products set name_en = 'Blue Line watermelon shower gel 1000 ml', name_fr = 'Gel douche Blue Line pastèque 1000 ml' where id = 'pos-18555' and name_en is null;
-- pos-18556 | شاور جل بلو لاين كريزى 1000 مللى
update public.products set name_en = 'Blue Line cherry shower gel 1000 ml', name_fr = 'Gel douche Blue Line cerise 1000 ml' where id = 'pos-18556' and name_en is null;
-- pos-18557 | شاور جل بلو لاين اناناس 1000 مللى
update public.products set name_en = 'Blue Line pineapple shower gel 1000 ml', name_fr = 'Gel douche Blue Line ananas 1000 ml' where id = 'pos-18557' and name_en is null;
-- pos-18558 | شاور جل بلو لاين كنتالوب 1000 مللى
update public.products set name_en = 'Blue Line cantaloupe shower gel 1000 ml', name_fr = 'Gel douche Blue Line melon cantaloup 1000 ml' where id = 'pos-18558' and name_en is null;
-- pos-18559 | شاور جل بلو لاين توت برى 1000 مللى
update public.products set name_en = 'Blue Line berry shower gel 1000 ml', name_fr = 'Gel douche Blue Line fruits rouges 1000 ml' where id = 'pos-18559' and name_en is null;
-- pos-18560 | شاور جل بلو لاين كريزى بينك 1000 مللى
update public.products set name_en = 'Blue Line Cherry Pink shower gel 1000 ml', name_fr = 'Gel douche Blue Line Cherry Pink 1000 ml' where id = 'pos-18560' and name_en is null;
-- pos-18561 | شاور جل بلو لاين انتعاش اليوم 1000 مللى
update public.products set name_en = 'Blue Line daily fresh shower gel 1000 ml', name_fr = 'Gel douche Blue Line fraîcheur du jour 1000 ml' where id = 'pos-18561' and name_en is null;
-- pos-18562 | شاور جل بلو لاين عطور شرقيه 1000 مللى
update public.products set name_en = 'Blue Line oriental perfumes shower gel 1000 ml', name_fr = 'Gel douche Blue Line parfums orientaux 1000 ml' where id = 'pos-18562' and name_en is null;
-- pos-18563 | شاور جل بلو لاين جنجل سبلاش 1000 مللى
update public.products set name_en = 'Blue Line Jungle Splash shower gel 1000 ml', name_fr = 'Gel douche Blue Line Jungle Splash 1000 ml' where id = 'pos-18563' and name_en is null;
-- pos-18762 | سبراي 150 ملل ريكسونا حريمى شاور فريش
update public.products set name_en = 'Rexona women shower fresh spray 150 ml', name_fr = 'Spray Rexona femme shower fresh 150 ml' where id = 'pos-18762' and name_en is null;
-- pos-18875 | شاور جل مود سانتورينى 750 جم
update public.products set name_en = 'Mood Santorini shower gel 750 g', name_fr = 'Gel douche Mood Santorini 750 g' where id = 'pos-18875' and name_en is null;
-- pos-18876 | شاور جل مود شيرى برست 750 جم
update public.products set name_en = 'Mood Cherry Burst shower gel 750 g', name_fr = 'Gel douche Mood Cherry Burst 750 g' where id = 'pos-18876' and name_en is null;
-- pos-18877 | شاور جل مود فلاور بليس 750 جم
update public.products set name_en = 'Mood Flower Bliss shower gel 750 g', name_fr = 'Gel douche Mood Flower Bliss 750 g' where id = 'pos-18877' and name_en is null;
-- pos-18878 | شاور جل مود بالى 750 جم
update public.products set name_en = 'Mood Bali shower gel 750 g', name_fr = 'Gel douche Mood Bali 750 g' where id = 'pos-18878' and name_en is null;
-- pos-18879 | شاور جل مود خليجى 750 جم
update public.products set name_en = 'Mood Khaleeji shower gel 750 g', name_fr = 'Gel douche Mood Khaleeji 750 g' where id = 'pos-18879' and name_en is null;
-- pos-18880 | شاور جل مود بولد 750 جم
update public.products set name_en = 'Mood Bold shower gel 750 g', name_fr = 'Gel douche Mood Bold 750 g' where id = 'pos-18880' and name_en is null;
-- pos-18881 | شاور جل مود شوجر راش 750 جم
update public.products set name_en = 'Mood Sugar Rush shower gel 750 g', name_fr = 'Gel douche Mood Sugar Rush 750 g' where id = 'pos-18881' and name_en is null;
-- pos-18882 | شاور جل مود هاواى 750 جم
update public.products set name_en = 'Mood Hawaii shower gel 750 g', name_fr = 'Gel douche Mood Hawaii 750 g' where id = 'pos-18882' and name_en is null;
-- pos-18883 | شاور جل مود كايرو 750 جم
update public.products set name_en = 'Mood Cairo shower gel 750 g', name_fr = 'Gel douche Mood Cairo 750 g' where id = 'pos-18883' and name_en is null;
-- pos-18884 | شاور جل مود فيينا 750 جم
update public.products set name_en = 'Mood Vienna shower gel 750 g', name_fr = 'Gel douche Mood Vienne 750 g' where id = 'pos-18884' and name_en is null;
-- pos-18885 | شاور جل مود دارك 750 جم
update public.products set name_en = 'Mood Dark shower gel 750 g', name_fr = 'Gel douche Mood Dark 750 g' where id = 'pos-18885' and name_en is null;
-- pos-18886 | شاور جل مود ويلد روز 750 جم
update public.products set name_en = 'Mood Wild Rose shower gel 750 g', name_fr = 'Gel douche Mood Wild Rose 750 g' where id = 'pos-18886' and name_en is null;
-- pos-18887 | شاور جل مود تاهيتى 750 جم
update public.products set name_en = 'Mood Tahiti shower gel 750 g', name_fr = 'Gel douche Mood Tahiti 750 g' where id = 'pos-18887' and name_en is null;
-- pos-18888 | شاور جل مود وورم فانيلا 750 جم
update public.products set name_en = 'Mood Warm Vanilla shower gel 750 g', name_fr = 'Gel douche Mood Warm Vanilla 750 g' where id = 'pos-18888' and name_en is null;
-- pos-18889 | شاور جل مود نايت 750 جم
update public.products set name_en = 'Mood Night shower gel 750 g', name_fr = 'Gel douche Mood Night 750 g' where id = 'pos-18889' and name_en is null;
-- pos-18950 | شاور جل لتر كامى بجوز الهند
update public.products set name_en = 'Kami coconut shower gel 1 L', name_fr = 'Gel douche Kami coco 1 L' where id = 'pos-18950' and name_en is null;
-- pos-18951 | شاور جل لتر كامى برائحة الياسمين
update public.products set name_en = 'Kami jasmine shower gel 1 L', name_fr = 'Gel douche Kami jasmin 1 L' where id = 'pos-18951' and name_en is null;
-- pos-19215 | شاور جل 1.2 لتر فريدة سويت داي
update public.products set name_en = 'Farida Sweet Day shower gel 1.2 L', name_fr = 'Gel douche Farida Sweet Day 1,2 L' where id = 'pos-19215' and name_en is null;
-- pos-19216 | شاور جل 1.2 لتر فريدة كلير سكاي
update public.products set name_en = 'Farida Clear Sky shower gel 1.2 L', name_fr = 'Gel douche Farida Clear Sky 1,2 L' where id = 'pos-19216' and name_en is null;
-- pos-19217 | شاور جل 3 لتر فريدة بجوز الهند والارجان
update public.products set name_en = 'Farida shower gel 3 L coconut and argan', name_fr = 'Gel douche Farida 3 L coco et argan' where id = 'pos-19217' and name_en is null;
-- pos-19248 | شاور جيل لتر روزال كوين .
update public.products set name_en = 'Rosal Queen shower gel 1 L', name_fr = 'Gel douche Rosal Queen 1 L' where id = 'pos-19248' and name_en is null;
-- pos-19249 | شاور جيل لتر روزال كوين ..
update public.products set name_en = 'Rosal Queen shower gel 1 L', name_fr = 'Gel douche Rosal Queen 1 L' where id = 'pos-19249' and name_en is null;
-- pos-19261 | شاور جل لتر كامى لافندر
update public.products set name_en = 'Kami lavender shower gel 1 L', name_fr = 'Gel douche Kami lavande 1 L' where id = 'pos-19261' and name_en is null;
-- pos-19283 | شاور جل ريفولى ورده البنفسج 3 لتر
update public.products set name_en = 'Revoly violet shower gel 3 L', name_fr = 'Gel douche Revoly violette 3 L' where id = 'pos-19283' and name_en is null;
-- pos-19284 | شاور جل ريفولى صبار و زهره بابونج 2 لتر
update public.products set name_en = 'Revoly aloe and chamomile shower gel 2 L', name_fr = 'Gel douche Revoly aloès et camomille 2 L' where id = 'pos-19284' and name_en is null;
-- pos-19285 | شاور جل ريفولى ورده البنفسج 2 لتر
update public.products set name_en = 'Revoly violet shower gel 2 L', name_fr = 'Gel douche Revoly violette 2 L' where id = 'pos-19285' and name_en is null;
-- pos-19286 | شاور جل ريفولى مسك الروم وفانيليا 500 ملل
update public.products set name_en = 'Revoly pomegranate blossom and vanilla shower gel 500 ml', name_fr = 'Gel douche Revoly fleur de grenadier et vanille 500 ml' where id = 'pos-19286' and name_en is null;
-- pos-19287 | شاور جل ريفولى ورده البنفسج 1 لتر
update public.products set name_en = 'Revoly violet shower gel 1 L', name_fr = 'Gel douche Revoly violette 1 L' where id = 'pos-19287' and name_en is null;
-- pos-19389 | رول اون ريكسونا شاور فريش 20 مل
update public.products set name_en = 'Rexona shower fresh roll-on 20 ml', name_fr = 'Roll-on Rexona shower fresh 20 ml' where id = 'pos-19389' and name_en is null;
-- pos-19393 | شاور دوف تغذيه بعمق 500 ملل
update public.products set name_en = 'Dove deep nourishment shower 500 ml', name_fr = 'Gel douche Dove nutrition profonde 500 ml' where id = 'pos-19393' and name_en is null;
-- pos-19394 | شاور دوف الافوكادو 500 ملل
update public.products set name_en = 'Dove avocado shower 500 ml', name_fr = 'Gel douche Dove avocat 500 ml' where id = 'pos-19394' and name_en is null;
