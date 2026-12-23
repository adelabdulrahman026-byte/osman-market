-- 20270259_product_names_83.sql
--
-- Product names, batch 83: the first 80 unnamed rows of «عطارة», in id order.
-- The department is read as coalesce(category_override, category_id).
--
-- Same rules as batches 1 to 82. ملاحة is the shaker jar, so it reads shaker.
-- The spiced crisp rows name the flavour, and a price in the till name stays out.
-- Every statement carries the live Arabic name it was built from.
--
-- Safe to re-run.

-- pos-10862 | كحك بهارات وزن
update public.products set name_en = 'Kahk spice mix by weight', name_fr = 'Mélange d''épices kahk au poids' where id = 'pos-10862' and name_en is null;
-- pos-11396 | بريتزلس مخبوزات 54 جرام ابو عوف زعتر
update public.products set name_en = 'Abu Auf thyme baked pretzels 54 g', name_fr = 'Bretzels cuits Abu Auf thym 54 g' where id = 'pos-11396' and name_en is null;
-- pos-11400 | فشار ابو عوف بطعم الكراميل والقرفة
update public.products set name_en = 'Abu Auf popcorn caramel and cinnamon flavour', name_fr = 'Pop-corn Abu Auf caramel et cannelle' where id = 'pos-11400' and name_en is null;
-- pos-11524 | ناجتس توابل شرقية 1كجم
update public.products set name_en = 'Nuggets with eastern spices 1 kg', name_fr = 'Nuggets aux épices orientales 1 kg' where id = 'pos-11524' and name_en is null;
-- pos-11878 | قرفة رويال 20 فتلة
update public.products set name_en = 'Royal cinnamon 20 tea bags', name_fr = 'Cannelle Royal 20 sachets' where id = 'pos-11878' and name_en is null;
-- pos-12492 | لانشون ليدر فلفل
update public.products set name_en = 'Leader pepper luncheon', name_fr = 'Luncheon Leader poivre' where id = 'pos-12492' and name_en is null;
-- pos-12965 | بالقشطة جبنة وزن
update public.products set name_en = 'Cream cheese by weight', name_fr = 'Fromage à la crème au poids' where id = 'pos-12965' and name_en is null;
-- pos-12979 | توابل البطاطس الضحى 25 جم
update public.products set name_en = 'El Dahha potato seasoning 25 g', name_fr = 'Assaisonnement pommes de terre El Dahha 25 g' where id = 'pos-12979' and name_en is null;
-- pos-12980 | توابل برجر الضحى 45 جم
update public.products set name_en = 'El Dahha burger seasoning 45 g', name_fr = 'Assaisonnement burger El Dahha 45 g' where id = 'pos-12980' and name_en is null;
-- pos-13256 | فشار فان داي بطعم الفلفل الحلو
update public.products set name_en = 'Van Day popcorn sweet pepper flavour', name_fr = 'Pop-corn Van Day saveur poivron doux' where id = 'pos-13256' and name_en is null;
-- pos-13402 | عالطبخة ادد مي بصل وثوم وفلفل
update public.products set name_en = 'Add Me Al Tabkha onion, garlic and pepper', name_fr = 'Add Me Al Tabkha oignon, ail et poivron' where id = 'pos-13402' and name_en is null;
-- pos-13654 | مطبوخ مزارع دينا قشطة 275 جم
update public.products set name_en = 'Dina Farms cooked cream 275 g', name_fr = 'Crème cuite Dina Farms 275 g' where id = 'pos-13654' and name_en is null;
-- pos-13655 | مطبوخ مزارع دينا قشطة 500 جم
update public.products set name_en = 'Dina Farms cooked cream 500 g', name_fr = 'Crème cuite Dina Farms 500 g' where id = 'pos-13655' and name_en is null;
-- pos-14008 | كفته بهارات بالوزن
update public.products set name_en = 'Kofta spice mix by weight', name_fr = 'Mélange d''épices kofta au poids' where id = 'pos-14008' and name_en is null;
-- pos-14274 | حواوشي بهارات
update public.products set name_en = 'Hawawshi spice mix by weight', name_fr = 'Mélange d''épices hawawshi au poids' where id = 'pos-14274' and name_en is null;
-- pos-15298 | كبدة بهارات
update public.products set name_en = 'Liver spice mix by weight', name_fr = 'Mélange d''épices pour foie au poids' where id = 'pos-15298' and name_en is null;
-- pos-15394 | مشاوي بهارات
update public.products set name_en = 'Grill spice mix by weight', name_fr = 'Mélange d''épices pour grillades au poids' where id = 'pos-15394' and name_en is null;
-- pos-15494 | معمول علبة 12 قطعه ابو عوف قرفة
update public.products set name_en = 'Abu Auf cinnamon maamoul, box of 12', name_fr = 'Maamoul cannelle Abu Auf, boîte de 12' where id = 'pos-15494' and name_en is null;
-- pos-15655 | شطة مطحونة الضحى ملاحة 55 جم
update public.products set name_en = 'El Dahha ground chilli shaker 55 g', name_fr = 'Piment moulu El Dahha saupoudreur 55 g' where id = 'pos-15655' and name_en is null;
-- pos-15808 | ملاحه زعتر الضحى 20 جم
update public.products set name_en = 'El Dahha thyme shaker 20 g', name_fr = 'Thym El Dahha saupoudreur 20 g' where id = 'pos-15808' and name_en is null;
-- pos-16036 | هريسة شطة درة 375 جم
update public.products set name_en = 'Dorrah chilli paste 375 g', name_fr = 'Pâte de piment Dorrah 375 g' where id = 'pos-16036' and name_en is null;
-- pos-16150 | شاى بالفانيليا والقرفة والتفاح احمد تى 20 ظرف
update public.products set name_en = 'Ahmad Tea vanilla, cinnamon and apple 20 sachets', name_fr = 'Thé vanille, cannelle et pomme Ahmad Tea 20 sachets' where id = 'pos-16150' and name_en is null;
-- pos-16353 | مخبوزات 125 جم لايف جرين بطعم الشطة والليمون
update public.products set name_en = 'Life Green chilli and lemon baked bites 125 g', name_fr = 'Bouchées cuites Life Green piment et citron 125 g' where id = 'pos-16353' and name_en is null;
-- pos-16627 | كمون مطحون فايز 40 جم
update public.products set name_en = 'Fayez ground cumin 40 g', name_fr = 'Cumin moulu Fayez 40 g' where id = 'pos-16627' and name_en is null;
-- pos-16650 | سمنه قشطة روابى 2.5 كيلو
update public.products set name_en = 'Rawabi cream ghee 2.5 kg', name_fr = 'Smen de crème Rawabi 2,5 kg' where id = 'pos-16650' and name_en is null;
-- pos-17180 | خلطه بهارات الضحى 70 جم
update public.products set name_en = 'El Dahha spice mix 70 g', name_fr = 'Mélange d''épices El Dahha 70 g' where id = 'pos-17180' and name_en is null;
-- pos-17468 | باتيه دومتي تشيزي بافس مشطشطة
update public.products set name_en = 'Domty Cheesy Puffs spicy patty', name_fr = 'Feuilleté Domty Cheesy Puffs épicé' where id = 'pos-17468' and name_en is null;
-- pos-17512 | ب 15 ج فورنو فلفل حلو
update public.products set name_en = 'Forno sweet pepper', name_fr = 'Forno poivron doux' where id = 'pos-17512' and name_en is null;
-- pos-17514 | ب 10 ج كرانشي شطة وليمون
update public.products set name_en = 'Crunchy chilli and lemon', name_fr = 'Crunchy piment et citron' where id = 'pos-17514' and name_en is null;
-- pos-17516 | ب 10 ج كرانشي فلفل حلو
update public.products set name_en = 'Crunchy sweet pepper', name_fr = 'Crunchy poivron doux' where id = 'pos-17516' and name_en is null;
-- pos-17535 | بروتين بار 70 جرام ابو عوف كراميل وقرفة
update public.products set name_en = 'Abu Auf protein bar caramel and cinnamon 70 g', name_fr = 'Barre protéinée Abu Auf caramel et cannelle 70 g' where id = 'pos-17535' and name_en is null;
-- pos-17594 | شطة وليمون جاكوار باف كورن ب 10ج
update public.products set name_en = 'Jaguar puff corn chilli and lemon', name_fr = 'Puff corn Jaguar piment et citron' where id = 'pos-17594' and name_en is null;
-- pos-17603 | بطعم الفلفل الحلو تايجر ب 10 ج
update public.products set name_en = 'Tiger sweet pepper flavour', name_fr = 'Tiger saveur poivron doux' where id = 'pos-17603' and name_en is null;
-- pos-17608 | شطة وليمون تايجر ب 10 ج
update public.products set name_en = 'Tiger chilli and lemon', name_fr = 'Tiger piment et citron' where id = 'pos-17608' and name_en is null;
-- pos-17619 | شطة حارة بالانس بروتين مقرمشات 70 جرام
update public.products set name_en = 'Balance Protein hot chilli crisps 70 g', name_fr = 'Crisps Balance Protein piment fort 70 g' where id = 'pos-17619' and name_en is null;
-- pos-17647 | بطعم الفلفل الحلو فلامنكو 29 جم
update public.products set name_en = 'Flamenco sweet pepper flavour 29 g', name_fr = 'Flamenco saveur poivron doux 29 g' where id = 'pos-17647' and name_en is null;
-- pos-17657 | بطعم الفلفل الحلو فلامنكو 63 جم
update public.products set name_en = 'Flamenco sweet pepper flavour 63 g', name_fr = 'Flamenco saveur poivron doux 63 g' where id = 'pos-17657' and name_en is null;
-- pos-17664 | فلفل حلو دوريتوس 60 جرام
update public.products set name_en = 'Doritos sweet pepper 60 g', name_fr = 'Doritos poivron doux 60 g' where id = 'pos-17664' and name_en is null;
-- pos-17740 | فلفل حار و ليمون برنجلز 40 جم
update public.products set name_en = 'Pringles hot pepper and lemon 40 g', name_fr = 'Pringles piment fort et citron 40 g' where id = 'pos-17740' and name_en is null;
-- pos-17748 | بطعم الفلفل الحلو صن بايتس 60 جم
update public.products set name_en = 'Sun Bites sweet pepper flavour 60 g', name_fr = 'Sun Bites saveur poivron doux 60 g' where id = 'pos-17748' and name_en is null;
-- pos-17904 | معمول ميني ابو عوف قرفة
update public.products set name_en = 'Abu Auf mini cinnamon maamoul', name_fr = 'Mini maamoul cannelle Abu Auf' where id = 'pos-17904' and name_en is null;
-- pos-17956 | ب 10 ج(50 جرام) بيك رولز شطة وليمون
update public.products set name_en = 'Bake Rolls chilli and lemon 50 g', name_fr = 'Bake Rolls piment et citron 50 g' where id = 'pos-17956' and name_en is null;
-- pos-17958 | ب 10 ج(50 جرام) بيك رولز بالزعتر
update public.products set name_en = 'Bake Rolls with thyme 50 g', name_fr = 'Bake Rolls au thym 50 g' where id = 'pos-17958' and name_en is null;
-- pos-18002 | رقائق مقلية 40 جرام فريتا توابل مخصوصة
update public.products set name_en = 'Frita special spice fried chips 40 g', name_fr = 'Chips frites Frita épices spéciales 40 g' where id = 'pos-18002' and name_en is null;
-- pos-18016 | عائلي 90 جرام بيك رولز فلفل حار وليمون
update public.products set name_en = 'Bake Rolls hot pepper and lemon family 90 g', name_fr = 'Bake Rolls piment fort et citron familial 90 g' where id = 'pos-18016' and name_en is null;
-- pos-18020 | عائلي 90 جرام بيك رولز بالفلفل الاسود الحلو
update public.products set name_en = 'Bake Rolls sweet black pepper family 90 g', name_fr = 'Bake Rolls poivre noir doux familial 90 g' where id = 'pos-18020' and name_en is null;
-- pos-18032 | بريتزلس مخبوزات 54 جرام ابو عوف شطة وليمون
update public.products set name_en = 'Abu Auf chilli and lemon baked pretzels 54 g', name_fr = 'Bretzels cuits Abu Auf piment et citron 54 g' where id = 'pos-18032' and name_en is null;
-- pos-18033 | يبسي لونج 75 جم بونكي سناكس فلفل حار
update public.products set name_en = 'Ponky Yipsy Long snacks hot pepper 75 g', name_fr = 'Snacks Ponky Yipsy Long piment fort 75 g' where id = 'pos-18033' and name_en is null;
-- pos-18056 | 58 جرام جاكوار برايم فلفل حلو
update public.products set name_en = 'Jaguar Prime sweet pepper 58 g', name_fr = 'Jaguar Prime poivron doux 58 g' where id = 'pos-18056' and name_en is null;
-- pos-18061 | 58 جرام ب 10 ج جاكوار برايم شطة حلوة
update public.products set name_en = 'Jaguar Prime sweet chilli 58 g', name_fr = 'Jaguar Prime piment doux 58 g' where id = 'pos-18061' and name_en is null;
-- pos-18065 | ستيكس جاكوار فلفل حلو
update public.products set name_en = 'Jaguar Sticks sweet pepper', name_fr = 'Jaguar Sticks poivron doux' where id = 'pos-18065' and name_en is null;
-- pos-18355 | ستربس بارد التوابل الشرقية 900 جم كرتون
update public.products set name_en = 'Strips mild eastern spices 900 g carton', name_fr = 'Aiguillettes douces aux épices orientales 900 g carton' where id = 'pos-18355' and name_en is null;
-- pos-18505 | سوداني 45 جرام بطعم جوناتس الفلفل الحلو
update public.products set name_en = 'GoNuts sweet pepper flavour 45 g', name_fr = 'GoNuts saveur poivron doux 45 g' where id = 'pos-18505' and name_en is null;
-- pos-18601 | فلفل حلو دوريتوس 80 جم
update public.products set name_en = 'Doritos sweet pepper 80 g', name_fr = 'Doritos poivron doux 80 g' where id = 'pos-18601' and name_en is null;
-- pos-18603 | طماطم و زعتر فورنو 15 ج
update public.products set name_en = 'Forno tomato and thyme', name_fr = 'Forno tomate et thym' where id = 'pos-18603' and name_en is null;
-- pos-18628 | بريتزل زعتر ابو عوف 35 جم
update public.products set name_en = 'Abu Auf thyme pretzel 35 g', name_fr = 'Bretzel Abu Auf thym 35 g' where id = 'pos-18628' and name_en is null;
-- pos-18651 | فلفل مدخن بيج كاتيل 20 ج
update public.products set name_en = 'Big Kettle smoked pepper', name_fr = 'Big Kettle poivre fumé' where id = 'pos-18651' and name_en is null;
-- pos-188 | ملاحه الضحى كزبره 50 جم
update public.products set name_en = 'El Dahha coriander shaker 50 g', name_fr = 'Coriandre El Dahha saupoudreur 50 g' where id = 'pos-188' and name_en is null;
-- pos-19123 | بطعم التوابل و الزبده بيك رولز 20 ج
update public.products set name_en = 'Bake Rolls spices and butter flavour', name_fr = 'Bake Rolls saveur épices et beurre' where id = 'pos-19123' and name_en is null;
-- pos-196 | ملاحه الضحى كركم ناعم 70 جم
update public.products set name_en = 'El Dahha ground turmeric shaker 70 g', name_fr = 'Curcuma moulu El Dahha saupoudreur 70 g' where id = 'pos-196' and name_en is null;
-- pos-19738 | فلفل حار بريك ب 10 ج
update public.products set name_en = 'Break hot pepper', name_fr = 'Break piment fort' where id = 'pos-19738' and name_en is null;
-- pos-19768 | رايس تورتيلا جاكوار ليمون وفلفل ب 10 ج
update public.products set name_en = 'Jaguar rice tortilla lemon and pepper', name_fr = 'Tortilla de riz Jaguar citron et poivre' where id = 'pos-19768' and name_en is null;
-- pos-19771 | بروتين تورتيلا بالانس فلفل مدخن ب 15 ج
update public.products set name_en = 'Balance Protein tortilla smoked pepper', name_fr = 'Tortilla protéinée Balance poivre fumé' where id = 'pos-19771' and name_en is null;
-- pos-19804 | بروتين كرانزو فلفل حار ب 15
update public.products set name_en = 'Cranzo Protein hot pepper', name_fr = 'Cranzo Protein piment fort' where id = 'pos-19804' and name_en is null;
-- pos-200 | ملاحه الضحى خلطه كارى 70 جم
update public.products set name_en = 'El Dahha curry mix shaker 70 g', name_fr = 'Mélange curry El Dahha saupoudreur 70 g' where id = 'pos-200' and name_en is null;
-- pos-20003 | فلفل حلو صن بايتس ب 15ج
update public.products set name_en = 'Sun Bites sweet pepper', name_fr = 'Sun Bites poivron doux' where id = 'pos-20003' and name_en is null;
-- pos-20276 | بروتين تورتيلا بالانس فلفل حلو مدخن 70 جم
update public.products set name_en = 'Balance Protein tortilla smoked sweet pepper 70 g', name_fr = 'Tortilla protéinée Balance poivron doux fumé 70 g' where id = 'pos-20276' and name_en is null;
-- pos-20278 | بروتين تورتيلا بالانس ليمون و فلفل اسود 70 جم
update public.products set name_en = 'Balance Protein tortilla lemon and black pepper 70 g', name_fr = 'Tortilla protéinée Balance citron et poivre noir 70 g' where id = 'pos-20278' and name_en is null;
-- pos-205 | ملوخيه جافه الضحى 100 جم
update public.products set name_en = 'El Dahha dried molokhia 100 g', name_fr = 'Mloukhia séchée El Dahha 100 g' where id = 'pos-205' and name_en is null;
-- pos-225 | ملاحه الضحى فلفل اسود ناعم 70 جم
update public.products set name_en = 'El Dahha ground black pepper shaker 70 g', name_fr = 'Poivre noir moulu El Dahha saupoudreur 70 g' where id = 'pos-225' and name_en is null;
-- pos-227 | ملاحه الضحى كمون ناعم 65 جم
update public.products set name_en = 'El Dahha ground cumin shaker 65 g', name_fr = 'Cumin moulu El Dahha saupoudreur 65 g' where id = 'pos-227' and name_en is null;
-- pos-4676 | عطارة زعتر برى
update public.products set name_en = 'Wild thyme', name_fr = 'Thym sauvage' where id = 'pos-4676' and name_en is null;
-- pos-4677 | عطارة زعتر ناعم
update public.products set name_en = 'Ground thyme', name_fr = 'Thym moulu' where id = 'pos-4677' and name_en is null;
-- pos-4697 | ناعم كركم
update public.products set name_en = 'Ground turmeric', name_fr = 'Curcuma moulu' where id = 'pos-4697' and name_en is null;
-- pos-4698 | ناعمة شطة
update public.products set name_en = 'Ground chilli', name_fr = 'Piment moulu' where id = 'pos-4698' and name_en is null;
-- pos-4700 | قرون شطة
update public.products set name_en = 'Chilli pods', name_fr = 'Piments entiers' where id = 'pos-4700' and name_en is null;
-- pos-4711 | كبسة بهارات
update public.products set name_en = 'Kabsa spice mix', name_fr = 'Mélange d''épices kabsa' where id = 'pos-4711' and name_en is null;
-- pos-4713 | سمك بهارات
update public.products set name_en = 'Fish spice mix', name_fr = 'Mélange d''épices pour poisson' where id = 'pos-4713' and name_en is null;
-- pos-4803 | أسود فلفل
update public.products set name_en = 'Black pepper', name_fr = 'Poivre noir' where id = 'pos-4803' and name_en is null;
-- pos-4809 | مشكلة بهارات (السبع بهارات)
update public.products set name_en = 'Mixed spices (seven spices)', name_fr = 'Épices mélangées (sept épices)' where id = 'pos-4809' and name_en is null;
