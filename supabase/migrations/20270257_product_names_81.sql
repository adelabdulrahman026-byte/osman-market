-- 20270257_product_names_81.sql
--
-- Product names, batch 81: the first 80 unnamed rows of «بقوليات», in id order.
-- The department is read as coalesce(category_override, category_id).
--
-- Same rules as batches 1 to 80. فول is fava beans, مدمس the cooked fava dish,
-- مقشور peeled, مدشوش crushed, لوبيا black-eyed beans, بجبة brown lentils. The
-- خلطة mixes are named by which mix they are: Egyptian, Lebanese, Saudi.
-- A pack of 2 stays in the name; a discount does not.
-- Every statement carries the live Arabic name it was built from.
--
-- Safe to re-run.

-- pos-10553 | فول امريكانا بالزيت والليمون والكمون
update public.products set name_en = 'Americana fava beans with oil, lemon and cumin', name_fr = 'Fèves Americana à l''huile, citron et cumin' where id = 'pos-10553' and name_en is null;
-- pos-11053 | هاند ووش ريفولى العود العربى
update public.products set name_en = 'Revoly hand wash Arabian oud', name_fr = 'Savon mains Revoly oud arabe' where id = 'pos-11053' and name_en is null;
-- pos-11246 | زبده فول سوداني كلاس ايه 300 جم
update public.products set name_en = 'Class A peanut butter 300 g', name_fr = 'Beurre de cacahuète Class A 300 g' where id = 'pos-11246' and name_en is null;
-- pos-11926 | مستورده لوبيا
update public.products set name_en = 'Imported black-eyed beans', name_fr = 'Cornilles importées' where id = 'pos-11926' and name_en is null;
-- pos-12154 | فول مدمس هارفست بالخلطة اللبنانيه بالحمص وزيت الزيتون
update public.products set name_en = 'Harvest fava beans Lebanese mix with chickpeas and olive oil', name_fr = 'Fèves Harvest mélange libanais aux pois chiches et huile d''olive' where id = 'pos-12154' and name_en is null;
-- pos-12326 | مشروب طاقة فولت 200 مل مصري
update public.products set name_en = 'Volt energy drink 200 ml, Egyptian', name_fr = 'Boisson énergisante Volt 200 ml, égyptienne' where id = 'pos-12326' and name_en is null;
-- pos-12396 | فاصوليا حمراء محلى حدائق كاليفورنيا 400 جم
update public.products set name_en = 'California Gardens local red kidney beans 400 g', name_fr = 'Haricots rouges locaux California Gardens 400 g' where id = 'pos-12396' and name_en is null;
-- pos-12505 | زبده فول سوداني كلاس ايه خشنة 300 جم
update public.products set name_en = 'Class A crunchy peanut butter 300 g', name_fr = 'Beurre de cacahuète croustillant Class A 300 g' where id = 'pos-12505' and name_en is null;
-- pos-12535 | فول امريكانا مشور حار 400 جم
update public.products set name_en = 'Americana spicy fava beans 400 g', name_fr = 'Fèves épicées Americana 400 g' where id = 'pos-12535' and name_en is null;
-- pos-12714 | فول مدمس هارفست بالخلطة المصريه 400 جم
update public.products set name_en = 'Harvest fava beans Egyptian mix 400 g', name_fr = 'Fèves Harvest mélange égyptien 400 g' where id = 'pos-12714' and name_en is null;
-- pos-12778 | عدس الزعيم 500 جم
update public.products set name_en = 'El Zaem lentils 500 g', name_fr = 'Lentilles El Zaem 500 g' where id = 'pos-12778' and name_en is null;
-- pos-12779 | لوبيا الزعيم 500 جم
update public.products set name_en = 'El Zaem black-eyed beans 500 g', name_fr = 'Cornilles El Zaem 500 g' where id = 'pos-12779' and name_en is null;
-- pos-12792 | فول مجروش الزعيم 500 جم
update public.products set name_en = 'El Zaem crushed fava beans 500 g', name_fr = 'Fèves concassées El Zaem 500 g' where id = 'pos-12792' and name_en is null;
-- pos-12938 | فول ساده عرض 2 قطعه امريكانا وفر 20%
update public.products set name_en = 'Americana plain fava beans, pack of 2', name_fr = 'Fèves nature Americana, lot de 2' where id = 'pos-12938' and name_en is null;
-- pos-14378 | غزل بنات فولي فولي 11جم
update public.products set name_en = 'Folly Folly candy floss 11 g', name_fr = 'Barbe à papa Folly Folly 11 g' where id = 'pos-14378' and name_en is null;
-- pos-14630 | حمص بالطحينة هارفست 400 جرام
update public.products set name_en = 'Harvest hummus with tahini 400 g', name_fr = 'Houmous au tahini Harvest 400 g' where id = 'pos-14630' and name_en is null;
-- pos-14631 | حمص سادة هارفست 400 جرام
update public.products set name_en = 'Harvest plain hummus 400 g', name_fr = 'Houmous nature Harvest 400 g' where id = 'pos-14631' and name_en is null;
-- pos-14632 | فول مدمس هارفست بزيت الزيتون 400 جرام
update public.products set name_en = 'Harvest fava beans with olive oil 400 g', name_fr = 'Fèves Harvest à l''huile d''olive 400 g' where id = 'pos-14632' and name_en is null;
-- pos-15086 | فلافل بسمة بالحمص 400 جم
update public.products set name_en = 'Basma falafel with chickpeas 400 g', name_fr = 'Falafel aux pois chiches Basma 400 g' where id = 'pos-15086' and name_en is null;
-- pos-15592 | زبده فول سودانى ايه ام ار كرانشي 340 جم
update public.products set name_en = 'AMR crunchy peanut butter 340 g', name_fr = 'Beurre de cacahuète croustillant AMR 340 g' where id = 'pos-15592' and name_en is null;
-- pos-15593 | زبده فول سودانى ايه ام ار كريمي 340 جم
update public.products set name_en = 'AMR creamy peanut butter 340 g', name_fr = 'Beurre de cacahuète crémeux AMR 340 g' where id = 'pos-15593' and name_en is null;
-- pos-15826 | فاصوليا حمراء AMR 400 جم
update public.products set name_en = 'AMR red kidney beans 400 g', name_fr = 'Haricots rouges AMR 400 g' where id = 'pos-15826' and name_en is null;
-- pos-15969 | عدس بجبة دايمه 500 جم
update public.products set name_en = 'Dayma brown lentils 500 g', name_fr = 'Lentilles brunes Dayma 500 g' where id = 'pos-15969' and name_en is null;
-- pos-15976 | لوبيا دايمه 500 جم
update public.products set name_en = 'Dayma black-eyed beans 500 g', name_fr = 'Cornilles Dayma 500 g' where id = 'pos-15976' and name_en is null;
-- pos-16020 | شوفان وفول سوداني مينيز 8 قطع
update public.products set name_en = 'Minis oats and peanut, 8 pieces', name_fr = 'Minis avoine et cacahuète, 8 pièces' where id = 'pos-16020' and name_en is null;
-- pos-16095 | سناكس عدس مسطردة ابو عوف بالعسل 60 جرام
update public.products set name_en = 'Abu Auf lentil mustard snacks with honey 60 g', name_fr = 'Snacks lentilles moutarde au miel Abu Auf 60 g' where id = 'pos-16095' and name_en is null;
-- pos-16099 | مستورد فول
update public.products set name_en = 'Imported fava beans', name_fr = 'Fèves importées' where id = 'pos-16099' and name_en is null;
-- pos-16167 | فول مهروس حدائق كاليفورنيا 400 جرام
update public.products set name_en = 'California Gardens mashed fava beans 400 g', name_fr = 'Fèves écrasées California Gardens 400 g' where id = 'pos-16167' and name_en is null;
-- pos-16215 | فول تدميس الزعيم 500 جم
update public.products set name_en = 'El Zaem fava beans 500 g', name_fr = 'Fèves El Zaem 500 g' where id = 'pos-16215' and name_en is null;
-- pos-16216 | فاصوليا بيضاء الزعيم 500 جم
update public.products set name_en = 'El Zaem white beans 500 g', name_fr = 'Haricots blancs El Zaem 500 g' where id = 'pos-16216' and name_en is null;
-- pos-16217 | عدس بجبه الزعيم 500 جم
update public.products set name_en = 'El Zaem brown lentils 500 g', name_fr = 'Lentilles brunes El Zaem 500 g' where id = 'pos-16217' and name_en is null;
-- pos-16709 | فول هارفست عرض
update public.products set name_en = 'Harvest fava beans, pack of 2', name_fr = 'Fèves Harvest, lot de 2' where id = 'pos-16709' and name_en is null;
-- pos-16924 | فول مصري حدائق كاليفورنيا 330 جرام عرض
update public.products set name_en = 'California Gardens Egyptian fava beans 330 g, pack of 2', name_fr = 'Fèves égyptiennes California Gardens 330 g, lot de 2' where id = 'pos-16924' and name_en is null;
-- pos-16967 | مشروب طاقة فولت 300 ملل
update public.products set name_en = 'Volt energy drink 300 ml', name_fr = 'Boisson énergisante Volt 300 ml' where id = 'pos-16967' and name_en is null;
-- pos-17226 | فول مقشور حار حدائق كاليفورنيا 400 جرام
update public.products set name_en = 'California Gardens spicy peeled fava beans 400 g', name_fr = 'Fèves pelées épicées California Gardens 400 g' where id = 'pos-17226' and name_en is null;
-- pos-17227 | فاصولياء بيضاء حدائق كاليفورنيا 400 جرام
update public.products set name_en = 'California Gardens white beans 400 g', name_fr = 'Haricots blancs California Gardens 400 g' where id = 'pos-17227' and name_en is null;
-- pos-17380 | فول مدشوش الضحى 500 جم
update public.products set name_en = 'El Dahha crushed fava beans 500 g', name_fr = 'Fèves concassées El Dahha 500 g' where id = 'pos-17380' and name_en is null;
-- pos-17492 | فول مقشور ساده حدائق كاليفورنيا 400 جم
update public.products set name_en = 'California Gardens plain peeled fava beans 400 g', name_fr = 'Fèves pelées nature California Gardens 400 g' where id = 'pos-17492' and name_en is null;
-- pos-17519 | هاند ووش ريفولى روز 450 ملى
update public.products set name_en = 'Revoly hand wash rose 450 ml', name_fr = 'Savon mains Revoly rose 450 ml' where id = 'pos-17519' and name_en is null;
-- pos-17520 | هاند ووش ريفولى اسود 450 ملى
update public.products set name_en = 'Revoly hand wash black 450 ml', name_fr = 'Savon mains Revoly noir 450 ml' where id = 'pos-17520' and name_en is null;
-- pos-17826 | بروتين ادفانسد كوكيز فول سودانى
update public.products set name_en = 'Advanced Protein peanut cookie', name_fr = 'Cookie protéiné Advanced cacahuète' where id = 'pos-17826' and name_en is null;
-- pos-17895 | فول مدمس هارفست بالطحينه 400 جم خصم 15%
update public.products set name_en = 'Harvest fava beans with tahini 400 g', name_fr = 'Fèves Harvest au tahini 400 g' where id = 'pos-17895' and name_en is null;
-- pos-17896 | فول مصفى 400 جم هارفست بالطحينة
update public.products set name_en = 'Harvest strained fava beans with tahini 400 g', name_fr = 'Fèves filtrées Harvest au tahini 400 g' where id = 'pos-17896' and name_en is null;
-- pos-17897 | فول مصفى 400 جم هارفست بالطحينة خصم 15%
update public.products set name_en = 'Harvest strained fava beans with tahini 400 g', name_fr = 'Fèves filtrées Harvest au tahini 400 g' where id = 'pos-17897' and name_en is null;
-- pos-17898 | فول مصفى 400 جم هارفست سادة
update public.products set name_en = 'Harvest strained fava beans plain 400 g', name_fr = 'Fèves filtrées Harvest nature 400 g' where id = 'pos-17898' and name_en is null;
-- pos-183 | فاصوليا الضحى 500 جم
update public.products set name_en = 'El Dahha beans 500 g', name_fr = 'Haricots El Dahha 500 g' where id = 'pos-183' and name_en is null;
-- pos-184 | لوبيا الضحى 500 جم
update public.products set name_en = 'El Dahha black-eyed beans 500 g', name_fr = 'Cornilles El Dahha 500 g' where id = 'pos-184' and name_en is null;
-- pos-18496 | هاند ووش ريفولى مسك الروم 450 ملى
update public.products set name_en = 'Revoly hand wash pomegranate blossom 450 ml', name_fr = 'Savon mains Revoly fleur de grenadier 450 ml' where id = 'pos-18496' and name_en is null;
-- pos-18497 | هاند ووش ريفولى زهره بابونج 450 ملى
update public.products set name_en = 'Revoly hand wash chamomile 450 ml', name_fr = 'Savon mains Revoly camomille 450 ml' where id = 'pos-18497' and name_en is null;
-- pos-185 | عدس اصفر الضحى 500 جم
update public.products set name_en = 'El Dahha yellow lentils 500 g', name_fr = 'Lentilles jaunes El Dahha 500 g' where id = 'pos-185' and name_en is null;
-- pos-186 | عدس بجبه الضحى 500 جم
update public.products set name_en = 'El Dahha brown lentils 500 g', name_fr = 'Lentilles brunes El Dahha 500 g' where id = 'pos-186' and name_en is null;
-- pos-187 | فول تدميس الضحى 500 جم
update public.products set name_en = 'El Dahha fava beans 500 g', name_fr = 'Fèves El Dahha 500 g' where id = 'pos-187' and name_en is null;
-- pos-19556 | فول مدمس مقشور بالخلطه السعوديه حدائق كاليفورنيا 400 جم
update public.products set name_en = 'California Gardens peeled fava beans Saudi mix 400 g', name_fr = 'Fèves pelées mélange saoudien California Gardens 400 g' where id = 'pos-19556' and name_en is null;
-- pos-19675 | فول هارفست دندراوى 400 جم
update public.products set name_en = 'Harvest Dendera fava beans 400 g', name_fr = 'Fèves Dendera Harvest 400 g' where id = 'pos-19675' and name_en is null;
-- pos-199 | فريك الضحى 500 جم
update public.products set name_en = 'El Dahha freekeh 500 g', name_fr = 'Freekeh El Dahha 500 g' where id = 'pos-199' and name_en is null;
-- pos-19944 | فاصوليا السنبلة 400 جم
update public.products set name_en = 'El Sanabla beans 400 g', name_fr = 'Haricots El Sanabla 400 g' where id = 'pos-19944' and name_en is null;
-- pos-19982 | فول امريكانا مقشور ساده 400 جم
update public.products set name_en = 'Americana plain peeled fava beans 400 g', name_fr = 'Fèves pelées nature Americana 400 g' where id = 'pos-19982' and name_en is null;
-- pos-20075 | اسبلاش 260 ملل ريفوللي ازرق ميد نايت
update public.products set name_en = 'Revoly body splash 260 ml, Blue Midnight', name_fr = 'Body splash Revoly 260 ml, Blue Midnight' where id = 'pos-20075' and name_en is null;
-- pos-20076 | اسبلاش 260 ملل ريفوللي ليت نايت
update public.products set name_en = 'Revoly body splash 260 ml, Light Night', name_fr = 'Body splash Revoly 260 ml, Light Night' where id = 'pos-20076' and name_en is null;
-- pos-20077 | اسبلاش 95 ملل ريفوللي ميستكال اورينت
update public.products set name_en = 'Revoly body splash 95 ml, Mystical Orient', name_fr = 'Body splash Revoly 95 ml, Mystical Orient' where id = 'pos-20077' and name_en is null;
-- pos-20078 | اسبلاش 95 ملل ريفوللي يس فور ايفر
update public.products set name_en = 'Revoly body splash 95 ml, Yes For Ever', name_fr = 'Body splash Revoly 95 ml, Yes For Ever' where id = 'pos-20078' and name_en is null;
-- pos-20079 | اسبلاش 95 ملل ريفوللي ليت نايت
update public.products set name_en = 'Revoly body splash 95 ml, Light Night', name_fr = 'Body splash Revoly 95 ml, Light Night' where id = 'pos-20079' and name_en is null;
-- pos-20080 | اسبلاش 95 ملل ريفوللي دايلي دايزي
update public.products set name_en = 'Revoly body splash 95 ml, Daily Daisy', name_fr = 'Body splash Revoly 95 ml, Daily Daisy' where id = 'pos-20080' and name_en is null;
-- pos-20139 | فول مدمس ساده ايه ام ار 400 جم
update public.products set name_en = 'AMR plain fava beans 400 g', name_fr = 'Fèves nature AMR 400 g' where id = 'pos-20139' and name_en is null;
-- pos-20140 | فاصوليا بيضاء ايه ام ار 400 جم
update public.products set name_en = 'AMR white beans 400 g', name_fr = 'Haricots blancs AMR 400 g' where id = 'pos-20140' and name_en is null;
-- pos-202 | حمص الشام الضحى 500 جم
update public.products set name_en = 'El Dahha chickpeas 500 g', name_fr = 'Pois chiches El Dahha 500 g' where id = 'pos-202' and name_en is null;
-- pos-231 | قمح مقشور الضحى 500 جم
update public.products set name_en = 'El Dahha peeled wheat 500 g', name_fr = 'Blé pelé El Dahha 500 g' where id = 'pos-231' and name_en is null;
-- pos-2773 | فول حدائق كاليفورنيا ساده 400 جم
update public.products set name_en = 'California Gardens plain fava beans 400 g', name_fr = 'Fèves nature California Gardens 400 g' where id = 'pos-2773' and name_en is null;
-- pos-2797 | حمص حدائق كاليفورنيا مسلوق 400 جم
update public.products set name_en = 'California Gardens boiled chickpeas 400 g', name_fr = 'Pois chiches cuits California Gardens 400 g' where id = 'pos-2797' and name_en is null;
-- pos-2800 | فول حدائق كاليفورنيا سعودي 400 جم
update public.products set name_en = 'California Gardens Saudi fava beans 400 g', name_fr = 'Fèves saoudiennes California Gardens 400 g' where id = 'pos-2800' and name_en is null;
-- pos-2802 | فول حدائق كاليفورنيا مدمس لبناني 400 جم
update public.products set name_en = 'California Gardens Lebanese fava beans 400 g', name_fr = 'Fèves libanaises California Gardens 400 g' where id = 'pos-2802' and name_en is null;
-- pos-2805 | فول حدائق كاليفورنيا الخلطه المصريه 400 جم
update public.products set name_en = 'California Gardens Egyptian mix fava beans 400 g', name_fr = 'Fèves mélange égyptien California Gardens 400 g' where id = 'pos-2805' and name_en is null;
-- pos-2807 | فول حدائق كاليفورنيا مقشور 400 جم
update public.products set name_en = 'California Gardens peeled fava beans 400 g', name_fr = 'Fèves pelées California Gardens 400 g' where id = 'pos-2807' and name_en is null;
-- pos-2809 | فول حدائق كاليفورنيا مدمس بالطحينه 400جم
update public.products set name_en = 'California Gardens fava beans with tahini 400 g', name_fr = 'Fèves au tahini California Gardens 400 g' where id = 'pos-2809' and name_en is null;
-- pos-2810 | فول حدائق كاليفورنيا مقشور 400 جرام حار
update public.products set name_en = 'California Gardens spicy peeled fava beans 400 g, pack of 2', name_fr = 'Fèves pelées épicées California Gardens 400 g, lot de 2' where id = 'pos-2810' and name_en is null;
-- pos-2811 | فول حدائق كاليفورنيا مقشور بالخلطه المصريه 400 جم
update public.products set name_en = 'California Gardens peeled fava beans Egyptian mix 400 g', name_fr = 'Fèves pelées mélange égyptien California Gardens 400 g' where id = 'pos-2811' and name_en is null;
-- pos-401 | فول مدمس هارفست بزيت الزيتون
update public.products set name_en = 'Harvest fava beans with olive oil', name_fr = 'Fèves Harvest à l''huile d''olive' where id = 'pos-401' and name_en is null;
-- pos-403 | فول مدمس هارفست بالطحينه 400 جم
update public.products set name_en = 'Harvest fava beans with tahini 400 g', name_fr = 'Fèves Harvest au tahini 400 g' where id = 'pos-403' and name_en is null;
-- pos-4706 | صويا فول
update public.products set name_en = 'Soy beans', name_fr = 'Fèves de soja' where id = 'pos-4706' and name_en is null;
-- pos-4717 | محمص سمسم
update public.products set name_en = 'Roasted sesame', name_fr = 'Sésame grillé' where id = 'pos-4717' and name_en is null;
