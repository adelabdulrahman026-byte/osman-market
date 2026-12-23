-- 20270314_product_names_138.sql
--
-- Product names: the 43 remaining unnamed rows of «منظف اسطح» + «متنوع» + «معلبات» + «مشروبات ساخنة», in id order.
--
-- Same rules as the batches before it. Surface and carpet cleaners, the mixed shelf (pasta, mortadella, roe), tinned goods and hot drinks.
-- Every statement carries the live Arabic name it was built from, and is
-- guarded with "and name_en is null". Safe to re-run.

-- pos-1768 | منظف اسطح سيترس 7*1 مسك 1 لتر
update public.products set name_en = 'Citres 7 in 1 musk surface cleaner 1 L', name_fr = 'Nettoyant surfaces musc 7 en 1 Citres 1 L' where id = 'pos-1768' and name_en is null;
-- pos-1769 | منظف اسطح سيترس 7*1 لافندر 1 لتر
update public.products set name_en = 'Citres 7 in 1 lavender surface cleaner 1 L', name_fr = 'Nettoyant surfaces lavande 7 en 1 Citres 1 L' where id = 'pos-1769' and name_en is null;
-- pos-1770 | منظف اسطح سيترس 7*1 ليمون 1 لتر
update public.products set name_en = 'Citres 7 in 1 lemon surface cleaner 1 L', name_fr = 'Nettoyant surfaces citron 7 en 1 Citres 1 L' where id = 'pos-1770' and name_en is null;
-- pos-1771 | منظف اسطح سيترس 7*1 برتقال 1 لتر
update public.products set name_en = 'Citres 7 in 1 orange surface cleaner 1 L', name_fr = 'Nettoyant surfaces orange 7 en 1 Citres 1 L' where id = 'pos-1771' and name_en is null;
-- pos-624 | منظف ارضيات بريكس 730مم أزرق
update public.products set name_en = 'Brex blue floor cleaner 730 ml', name_fr = 'Nettoyant sol bleu Brex 730 ml' where id = 'pos-624' and name_en is null;
-- pos-7372 | مزيل دهون فايتر فلاش خوخ 750مل 7*1
update public.products set name_en = 'Fighter Flash peach degreaser 750 ml, 7 in 1', name_fr = 'Dégraissant pêche Fighter Flash 750 ml, 7 en 1' where id = 'pos-7372' and name_en is null;
-- pos-8115 | منظف ارضيات كلوركس 5*1 ليمون 700مل
update public.products set name_en = 'Clorox 5 in 1 lemon floor cleaner 700 ml', name_fr = 'Nettoyant sol citron 5 en 1 Clorox 700 ml' where id = 'pos-8115' and name_en is null;
-- pos-8273 | منظف سجاد ماكسيل 750مل
update public.products set name_en = 'Maxil carpet cleaner 750 ml', name_fr = 'Nettoyant moquette Maxil 750 ml' where id = 'pos-8273' and name_en is null;
-- pos-8986 | شامبو سجاد فايتر فلاش مركز ياسمين 1لتر
update public.products set name_en = 'Fighter Flash concentrated jasmine carpet shampoo 1 L', name_fr = 'Shampooing moquette jasmin concentré Fighter Flash 1 L' where id = 'pos-8986' and name_en is null;
-- pos-8987 | شامبو سجاد فايتر فلاش لافندر 1 لتر
update public.products set name_en = 'Fighter Flash lavender carpet shampoo 1 L', name_fr = 'Shampooing moquette lavande Fighter Flash 1 L' where id = 'pos-8987' and name_en is null;
-- pos-9761 | منظف اسطح جنيرال 730 جم فواكهة
update public.products set name_en = 'General fruit surface cleaner 730 g', name_fr = 'Nettoyant surfaces fruits General 730 g' where id = 'pos-9761' and name_en is null;
-- pos-1886 | مكرونة ريجينا 400 جم ودعه
update public.products set name_en = 'Regina elbow pasta 400 g', name_fr = 'Pâtes coudes Regina 400 g' where id = 'pos-1886' and name_en is null;
-- pos-1887 | مكرونة ريجينا 400 جم فيوزيللى
update public.products set name_en = 'Regina fusilli pasta 400 g', name_fr = 'Pâtes fusilli Regina 400 g' where id = 'pos-1887' and name_en is null;
-- pos-3526 | مكرونة ريجينا 400 جم قواقع
update public.products set name_en = 'Regina shell pasta 400 g', name_fr = 'Pâtes coquillages Regina 400 g' where id = 'pos-3526' and name_en is null;
-- pos-3635 | زبادي مزارع دينا 3+1 عرض
update public.products set name_en = 'Dina Farms yoghurt 3 plus 1, offer', name_fr = 'Yaourt Dina Farms 3 plus 1, offre' where id = 'pos-3635' and name_en is null;
-- pos-4157 | مكرونة ايطاليانو 400 جم سوسته
update public.products set name_en = 'Italiano spiral pasta 400 g', name_fr = 'Pâtes spirales Italiano 400 g' where id = 'pos-4157' and name_en is null;
-- pos-4158 | مكرونة ايطاليانو 400 جم صدفه
update public.products set name_en = 'Italiano shell pasta 400 g', name_fr = 'Pâtes coquillages Italiano 400 g' where id = 'pos-4158' and name_en is null;
-- pos-5437 | مورتة الاصدقاء 500 جم
update public.products set name_en = 'El Asdeqaa mortadella 500 g', name_fr = 'Mortadelle El Asdeqaa 500 g' where id = 'pos-5437' and name_en is null;
-- pos-5439 | مكرونة الضحى 400 جم فيوزيلى
update public.products set name_en = 'El Doha fusilli pasta 400 g', name_fr = 'Pâtes fusilli El Doha 400 g' where id = 'pos-5439' and name_en is null;
-- pos-7510 | بطارخ رنجة سوبر 500جم
update public.products set name_en = 'Super herring roe 500 g', name_fr = 'Œufs de hareng Super 500 g' where id = 'pos-7510' and name_en is null;
-- pos-8645 | مكرونة حواء 400جم فيوزيللي
update public.products set name_en = 'Hawa fusilli pasta 400 g', name_fr = 'Pâtes fusilli Hawa 400 g' where id = 'pos-8645' and name_en is null;
-- pos-8784 | مكرونة حواء 400جم قواقع
update public.products set name_en = 'Hawa shell pasta 400 g', name_fr = 'Pâtes coquillages Hawa 400 g' where id = 'pos-8784' and name_en is null;
-- pos-3836 | كبريت علم الدين وسط
update public.products set name_en = 'Alam El Din medium matches', name_fr = 'Allumettes moyennes Alam El Din' where id = 'pos-3836' and name_en is null;
-- pos-4389 | ثوم مفروم كولد اليكس 200 جم
update public.products set name_en = 'Cold Alex chopped garlic 200 g', name_fr = 'Ail haché Cold Alex 200 g' where id = 'pos-4389' and name_en is null;
-- pos-447 | شرائح اناناس AMR 850 جم
update public.products set name_en = 'AMR pineapple slices 850 g', name_fr = 'Ananas en tranches AMR 850 g' where id = 'pos-447' and name_en is null;
-- pos-496 | خوخ AMR معلب 820جم
update public.products set name_en = 'AMR canned peaches 820 g', name_fr = 'Pêches en conserve AMR 820 g' where id = 'pos-496' and name_en is null;
-- pos-6579 | ذرة حلوة الطاهية 340جم
update public.products set name_en = 'El Tahiya sweetcorn 340 g', name_fr = 'Maïs doux El Tahiya 340 g' where id = 'pos-6579' and name_en is null;
-- pos-7862 | حبوب حدائق كاليفورنيا ذرة حلوة 400جم
update public.products set name_en = 'California Gardens sweetcorn 400 g', name_fr = 'Maïs doux California Gardens 400 g' where id = 'pos-7862' and name_en is null;
-- pos-936 | ثوم مفروم دوبيلا 200جم
update public.products set name_en = 'Dubela chopped garlic 200 g', name_fr = 'Ail haché Dubela 200 g' where id = 'pos-936' and name_en is null;
-- pos-937 | برطمان دوبيلا ورق عنب 950جم
update public.products set name_en = 'Dubela vine leaves jar 950 g', name_fr = 'Feuilles de vigne Dubela en bocal 950 g' where id = 'pos-937' and name_en is null;
-- pos-941 | فانيليا سائلة دوبيلا 30مم
update public.products set name_en = 'Dubela liquid vanilla 30 ml', name_fr = 'Vanille liquide Dubela 30 ml' where id = 'pos-941' and name_en is null;
-- pos-9507 | فاصوليا امريكانا بيضاء 400 جم
update public.products set name_en = 'Americana white beans 400 g', name_fr = 'Haricots blancs Americana 400 g' where id = 'pos-9507' and name_en is null;
-- pos-9508 | بازلاء امريكانا مطبوخه 400 جم
update public.products set name_en = 'Americana cooked peas 400 g', name_fr = 'Petits pois cuits Americana 400 g' where id = 'pos-9508' and name_en is null;
-- pos-1738 | مشروب كادبوري هوت شوكيلت 300 جم
update public.products set name_en = 'Cadbury hot chocolate drink 300 g', name_fr = 'Boisson chocolat chaud Cadbury 300 g' where id = 'pos-1738' and name_en is null;
-- pos-1739 | مشروب كادبوري شيكولاته سخنة 30 جم
update public.products set name_en = 'Cadbury hot chocolate drink 30 g', name_fr = 'Boisson chocolat chaud Cadbury 30 g' where id = 'pos-1739' and name_en is null;
-- pos-2564 | كاكاو خام كورونا 75 جم
update public.products set name_en = 'Corona raw cocoa 75 g', name_fr = 'Cacao brut Corona 75 g' where id = 'pos-2564' and name_en is null;
-- pos-2568 | كاكاو كورونا شرب 77 جم
update public.products set name_en = 'Corona drinking cocoa 77 g', name_fr = 'Cacao à boire Corona 77 g' where id = 'pos-2568' and name_en is null;
-- pos-6820 | سحلب بالمكسرات حلو الشام 150جم
update public.products set name_en = 'Helw El Sham sahlab with nuts 150 g', name_fr = 'Sahlab aux fruits secs Helw El Sham 150 g' where id = 'pos-6820' and name_en is null;
-- pos-693 | شوكو دريم شيكولاته 80 جم
update public.products set name_en = 'Choco Dream chocolate 80 g', name_fr = 'Chocolat Choco Dream 80 g' where id = 'pos-693' and name_en is null;
-- pos-694 | سحلب دريم 100 جم
update public.products set name_en = 'Dream sahlab 100 g', name_fr = 'Sahlab Dream 100 g' where id = 'pos-694' and name_en is null;
-- pos-7434 | ظرف نسكويك 13.5جم
update public.products set name_en = 'Nesquik sachet 13.5 g', name_fr = 'Sachet Nesquik 13,5 g' where id = 'pos-7434' and name_en is null;
-- pos-9570 | مشروب كاكاو نسكويك 150 جم
update public.products set name_en = 'Nesquik cocoa drink 150 g', name_fr = 'Boisson cacaotée Nesquik 150 g' where id = 'pos-9570' and name_en is null;
-- pos-9686 | مشروب كاكاو نسكويك 300 جم
update public.products set name_en = 'Nesquik cocoa drink 300 g', name_fr = 'Boisson cacaotée Nesquik 300 g' where id = 'pos-9686' and name_en is null;
