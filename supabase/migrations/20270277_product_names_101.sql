-- 20270276b_product_names_101.sql
--
-- Product names, batch 101: the 50 unnamed rows of «ياميش», in id order.
-- With this file «ياميش» is complete: 50 rows in one batch.
--
-- Same rules as batches 1 to 100. بندق is hazelnut, لوز almond, كاجو cashew,
-- فستق pistachio, عين جمل walnut kernels, قمر الدين qamar al-din, and the loose
-- nut rows are sold by kilo so the weight stays in the unit column.
-- Every statement carries the live Arabic name it was built from.
--
-- Safe to re-run.

-- pos-10531 | ني بندق بالكيلو
update public.products set name_en = 'Raw hazelnut by weight', name_fr = 'Noisettes crues au poids' where id = 'pos-10531' and name_en is null;
-- pos-10820 | كب كيك لوزين شيكولاته
update public.products set name_en = 'Luzien chocolate cupcake', name_fr = 'Cupcake chocolat Luzien' where id = 'pos-10820' and name_en is null;
-- pos-10870 | كب كيك لوزين فانيلا
update public.products set name_en = 'Luzien vanilla cupcake', name_fr = 'Cupcake vanille Luzien' where id = 'pos-10870' and name_en is null;
-- pos-12329 | لوز مر زيت
update public.products set name_en = 'Bitter almond oil', name_fr = 'Huile d''amande amère' where id = 'pos-12329' and name_en is null;
-- pos-13805 | كيس فواكة بندق الطحان 250 جم
update public.products set name_en = 'El Tahhan fruit and hazelnut bag 250 g', name_fr = 'Sachet fruits et noisettes El Tahhan 250 g' where id = 'pos-13805' and name_en is null;
-- pos-13993 | نخاع زيت بالوزن
update public.products set name_en = 'Marrow oil by weight', name_fr = 'Huile de moelle au poids' where id = 'pos-13993' and name_en is null;
-- pos-14814 | صوص فستق ماجيك 170 جم
update public.products set name_en = 'Magic pistachio sauce 170 g', name_fr = 'Sauce pistache Magic 170 g' where id = 'pos-14814' and name_en is null;
-- pos-16175 | مينيز ديجيستف شوفان وزبيب
update public.products set name_en = 'Minis Digestive oats and raisins', name_fr = 'Minis Digestive avoine et raisins' where id = 'pos-16175' and name_en is null;
-- pos-16298 | زيت جينسينج لوزالين 30 ملل
update public.products set name_en = 'Lozaline ginseng oil 30 ml', name_fr = 'Huile de ginseng Lozaline 30 ml' where id = 'pos-16298' and name_en is null;
-- pos-16390 | فستق مكسرات محمص
update public.products set name_en = 'Roasted pistachio by weight', name_fr = 'Pistaches grillées au poids' where id = 'pos-16390' and name_en is null;
-- pos-16751 | قمر الدين الاحلام 400 جم
update public.products set name_en = 'El Ahlam qamar al-din 400 g', name_fr = 'Qamar al-din El Ahlam 400 g' where id = 'pos-16751' and name_en is null;
-- pos-16752 | قمر الدين نزيه 400 جم
update public.products set name_en = 'Nazih qamar al-din 400 g', name_fr = 'Qamar al-din Nazih 400 g' where id = 'pos-16752' and name_en is null;
-- pos-16755 | قمر الدين وفير كبريته
update public.products set name_en = 'Qamar al-din without sulphur by weight', name_fr = 'Qamar al-din sans soufre au poids' where id = 'pos-16755' and name_en is null;
-- pos-16757 | بندق سبريد بلبن 180 جم
update public.products set name_en = 'Hazelnut spread with milk 180 g', name_fr = 'Pâte de noisette au lait 180 g' where id = 'pos-16757' and name_en is null;
-- pos-16811 | صوص فستق ماجيك 23 جرام
update public.products set name_en = 'Magic pistachio sauce 23 g', name_fr = 'Sauce pistache Magic 23 g' where id = 'pos-16811' and name_en is null;
-- pos-16841 | قمر الدين هيلثي 250 جرام
update public.products set name_en = 'Healthy qamar al-din 250 g', name_fr = 'Qamar al-din Healthy 250 g' where id = 'pos-16841' and name_en is null;
-- pos-17215 | طبق احمد حسنين بسبوسه لوز
update public.products set name_en = 'Ahmed Hassanein almond basbousa plate', name_fr = 'Assiette basbousa aux amandes Ahmed Hassanein' where id = 'pos-17215' and name_en is null;
-- pos-17306 | بندق شاهين 250 جم
update public.products set name_en = 'Shaheen hazelnut 250 g', name_fr = 'Noisettes Shaheen 250 g' where id = 'pos-17306' and name_en is null;
-- pos-17482 | بروتين بار ابو عوف لوز
update public.products set name_en = 'Abu Auf almond protein bar', name_fr = 'Barre protéinée amande Abu Auf' where id = 'pos-17482' and name_en is null;
-- pos-17789 | هاند ووش 500 ملل خصم 10% لوكس نقاء النعناع وزيت اللوز
update public.products set name_en = 'Lux mint purity and almond oil hand wash 500 ml', name_fr = 'Savon mains Lux pureté menthe et huile d''amande 500 ml' where id = 'pos-17789' and name_en is null;
-- pos-17856 | بومب تودو بندق
update public.products set name_en = 'Bomb Todo hazelnut', name_fr = 'Bomb Todo noisette' where id = 'pos-17856' and name_en is null;
-- pos-18211 | هاند ووش لوكس نقاء نعناع و زيت اللوز 500 مللى
update public.products set name_en = 'Lux mint purity and almond oil hand wash 500 ml', name_fr = 'Savon mains Lux pureté menthe et huile d''amande 500 ml' where id = 'pos-18211' and name_en is null;
-- pos-18465 | بندق جالاكسى 30 جم
update public.products set name_en = 'Galaxy hazelnut 30 g', name_fr = 'Galaxy noisette 30 g' where id = 'pos-18465' and name_en is null;
-- pos-18509 | كيس مكسرات 20 جرام سيلا فستق مملح
update public.products set name_en = 'Sella salted pistachio nuts bag 20 g', name_fr = 'Sachet de pistaches salées Sella 20 g' where id = 'pos-18509' and name_en is null;
-- pos-18510 | كيس مكسرات 20 جرام سيلا كاجو مملح
update public.products set name_en = 'Sella salted cashew nuts bag 20 g', name_fr = 'Sachet de noix de cajou salées Sella 20 g' where id = 'pos-18510' and name_en is null;
-- pos-18522 | طبق احمد حسنين كنافه سيجار بندق
update public.products set name_en = 'Ahmed Hassanein kunafa cigar hazelnut plate', name_fr = 'Assiette cigar kunafa noisette Ahmed Hassanein' where id = 'pos-18522' and name_en is null;
-- pos-18694 | فستق كونو فرايتاج
update public.products set name_en = 'Fraitag Cono pistachio', name_fr = 'Fraitag Cono pistache' where id = 'pos-18694' and name_en is null;
-- pos-19156 | هاند ووش 500 ملل لوكس برائحة الورد وزيت اللوز
update public.products set name_en = 'Lux rose and almond oil hand wash 500 ml', name_fr = 'Savon mains Lux rose et huile d''amande 500 ml' where id = 'pos-19156' and name_en is null;
-- pos-19300 | بروتين بار ابو عوف موز وكاجو .
update public.products set name_en = 'Abu Auf banana and cashew protein bar', name_fr = 'Barre protéinée banane et cajou Abu Auf' where id = 'pos-19300' and name_en is null;
-- pos-19753 | ميكس بندق الطحان كيس
update public.products set name_en = 'El Tahhan hazelnut mix bag', name_fr = 'Sachet mix noisettes El Tahhan' where id = 'pos-19753' and name_en is null;
-- pos-19776 | تويست مولتو شوكلاته وبندق ب 25 ج
update public.products set name_en = 'Molto twist chocolate and hazelnut', name_fr = 'Molto twist chocolat et noisette' where id = 'pos-19776' and name_en is null;
-- pos-19939 | شوكلاته بندق دانيت 50 جم
update public.products set name_en = 'Danette hazelnut chocolate 50 g', name_fr = 'Chocolat noisette Danette 50 g' where id = 'pos-19939' and name_en is null;
-- pos-20061 | بروتين بار زيرو بندق 70 جم
update public.products set name_en = 'Zero hazelnut protein bar 70 g', name_fr = 'Barre protéinée Zero noisette 70 g' where id = 'pos-20061' and name_en is null;
-- pos-20115 | بالوزن سوسيس
update public.products set name_en = 'Sausage by weight', name_fr = 'Saucisse au poids' where id = 'pos-20115' and name_en is null;
-- pos-20177 | شوكلاته ميلكا بندق 100 جم
update public.products set name_en = 'Milka hazelnut 100 g', name_fr = 'Milka noisette 100 g' where id = 'pos-20177' and name_en is null;
-- pos-20280 | سى دى ام بندق كادبوري 36 جم
update public.products set name_en = 'Cadbury Dairy Milk hazelnut 36 g', name_fr = 'Cadbury Dairy Milk noisette 36 g' where id = 'pos-20280' and name_en is null;
-- pos-7322 | بندق محمص مكسرات
update public.products set name_en = 'Roasted hazelnut by weight', name_fr = 'Noisettes grillées au poids' where id = 'pos-7322' and name_en is null;
-- pos-7323 | لوز مكسرات
update public.products set name_en = 'Almonds by weight', name_fr = 'Amandes au poids' where id = 'pos-7323' and name_en is null;
-- pos-7827 | كاجو مكسرات
update public.products set name_en = 'Cashews by weight', name_fr = 'Noix de cajou au poids' where id = 'pos-7827' and name_en is null;
-- pos-7828 | فستق مكسرات
update public.products set name_en = 'Pistachios by weight', name_fr = 'Pistaches au poids' where id = 'pos-7828' and name_en is null;
-- pos-7832 | لوزة كركديه
update public.products set name_en = 'Hibiscus pods by weight', name_fr = 'Cosses d''hibiscus au poids' where id = 'pos-7832' and name_en is null;
-- pos-7834 | إيرانى زبيب
update public.products set name_en = 'Iranian raisins by weight', name_fr = 'Raisins secs iraniens au poids' where id = 'pos-7834' and name_en is null;
-- pos-8224 | 125جم عين جمل
update public.products set name_en = 'Walnut kernels 125 g', name_fr = 'Cerneaux de noix 125 g' where id = 'pos-8224' and name_en is null;
-- pos-8228 | 250جم دوم بلدي
update public.products set name_en = 'Local doum 250 g', name_fr = 'Doum local 250 g' where id = 'pos-8228' and name_en is null;
-- pos-8229 | 125جم قراصيا جامبو
update public.products set name_en = 'Jumbo prunes 125 g', name_fr = 'Pruneaux jumbo 125 g' where id = 'pos-8229' and name_en is null;
-- pos-8230 | 125جم مشمشية جامبو
update public.products set name_en = 'Jumbo apricot 125 g', name_fr = 'Abricot jumbo 125 g' where id = 'pos-8230' and name_en is null;
-- pos-8233 | 125جم تين مجفف
update public.products set name_en = 'Dried figs 125 g', name_fr = 'Figues séchées 125 g' where id = 'pos-8233' and name_en is null;
-- pos-8471 | لوز حلو زيت طبيعي
update public.products set name_en = 'Natural sweet almond oil', name_fr = 'Huile d''amande douce naturelle' where id = 'pos-8471' and name_en is null;
-- pos-9709 | كابيتشينو بونجورنو بندق 14 جم
update public.products set name_en = 'Bonjourno cappuccino hazelnut 14 g', name_fr = 'Cappuccino Bonjourno noisette 14 g' where id = 'pos-9709' and name_en is null;
-- pos-9871 | ايس كوفى مستر براون 240 جم بندق
update public.products set name_en = 'Mr Brown ice coffee hazelnut 240 g', name_fr = 'Café glacé Mr Brown noisette 240 g' where id = 'pos-9871' and name_en is null;
