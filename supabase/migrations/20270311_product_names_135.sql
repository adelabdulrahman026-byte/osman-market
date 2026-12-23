-- 20270311_product_names_135.sql
--
-- Product names: the 56 unnamed rows of «خضروات وفاكهه», in id order, one batch.
--
-- Same rules as the batches before it. Frozen vegetables from Geefrex and Basma, then the fresh produce sold by weight under the الكرمه El Karma name.
-- Every statement carries the live Arabic name it was built from, and is
-- guarded with "and name_en is null". Safe to re-run.

-- pos-11997 | ثوم مفروم بسمة 250 جم
update public.products set name_en = 'Basma chopped garlic 250 g', name_fr = 'Ail haché Basma 250 g' where id = 'pos-11997' and name_en is null;
-- pos-2793 | بامية جيفركس زيرو
update public.products set name_en = 'Geefrex zero okra', name_fr = 'Gombos zéro Geefrex' where id = 'pos-2793' and name_en is null;
-- pos-2794 | بامية جيفركس وسط
update public.products set name_en = 'Geefrex medium okra', name_fr = 'Gombos moyens Geefrex' where id = 'pos-2794' and name_en is null;
-- pos-2795 | ملوخية جيفركس مخروطة
update public.products set name_en = 'Geefrex minced molokhia', name_fr = 'Mloukhia hachée Geefrex' where id = 'pos-2795' and name_en is null;
-- pos-2796 | بسلة جيفركس سادة
update public.products set name_en = 'Geefrex plain peas', name_fr = 'Petits pois nature Geefrex' where id = 'pos-2796' and name_en is null;
-- pos-2799 | فاصوليا جيفركس
update public.products set name_en = 'Geefrex green beans', name_fr = 'Haricots verts Geefrex' where id = 'pos-2799' and name_en is null;
-- pos-3320 | مشروم فلوريدا فريش
update public.products set name_en = 'Florida Fresh mushrooms', name_fr = 'Champignons Florida Fresh' where id = 'pos-3320' and name_en is null;
-- pos-3419 | بسلة جيفركس وجزر
update public.products set name_en = 'Geefrex peas and carrots', name_fr = 'Petits pois et carottes Geefrex' where id = 'pos-3419' and name_en is null;
-- pos-3420 | بسلة بسمة سادة 400 جم
update public.products set name_en = 'Basma plain peas 400 g', name_fr = 'Petits pois nature Basma 400 g' where id = 'pos-3420' and name_en is null;
-- pos-3453 | قلقاس بسمة 400جم
update public.products set name_en = 'Basma taro 400 g', name_fr = 'Taro Basma 400 g' where id = 'pos-3453' and name_en is null;
-- pos-3454 | ملوخية بسمة 400 جم
update public.products set name_en = 'Basma molokhia 400 g', name_fr = 'Mloukhia Basma 400 g' where id = 'pos-3454' and name_en is null;
-- pos-3715 | بامية بسمة وسط 400جم
update public.products set name_en = 'Basma medium okra 400 g', name_fr = 'Gombos moyens Basma 400 g' where id = 'pos-3715' and name_en is null;
-- pos-3716 | بامية بسمة زيرو 400جم
update public.products set name_en = 'Basma zero okra 400 g', name_fr = 'Gombos zéro Basma 400 g' where id = 'pos-3716' and name_en is null;
-- pos-3735 | خضار مشكل بسمة 400 جم
update public.products set name_en = 'Basma mixed vegetables 400 g', name_fr = 'Légumes mélangés Basma 400 g' where id = 'pos-3735' and name_en is null;
-- pos-3736 | خرشوف بسمة 400 جم
update public.products set name_en = 'Basma artichoke 400 g', name_fr = 'Artichauts Basma 400 g' where id = 'pos-3736' and name_en is null;
-- pos-3763 | فاصوليا خضراء بسمة 400 جم
update public.products set name_en = 'Basma green beans 400 g', name_fr = 'Haricots verts Basma 400 g' where id = 'pos-3763' and name_en is null;
-- pos-3789 | فريش جنزبيل
update public.products set name_en = 'Fresh ginger', name_fr = 'Gingembre frais' where id = 'pos-3789' and name_en is null;
-- pos-3815 | ورق عنب بسمة 250 جم
update public.products set name_en = 'Basma vine leaves 250 g', name_fr = 'Feuilles de vigne Basma 250 g' where id = 'pos-3815' and name_en is null;
-- pos-3839 | بسلة بسمة وجزر 400جم
update public.products set name_en = 'Basma peas and carrots 400 g', name_fr = 'Petits pois et carottes Basma 400 g' where id = 'pos-3839' and name_en is null;
-- pos-4200 | شوربه خضار بسمة 400 جم
update public.products set name_en = 'Basma vegetable soup 400 g', name_fr = 'Soupe de légumes Basma 400 g' where id = 'pos-4200' and name_en is null;
-- pos-4597 | سبانخ بسمة مقطعه 400 جم
update public.products set name_en = 'Basma chopped spinach 400 g', name_fr = 'Épinards hachés Basma 400 g' where id = 'pos-4597' and name_en is null;
-- pos-4882 | فلفل الكرمه الوان
update public.products set name_en = 'El Karma mixed peppers', name_fr = 'Poivrons mélangés El Karma' where id = 'pos-4882' and name_en is null;
-- pos-4884 | جزر الكرمه
update public.products set name_en = 'El Karma carrots', name_fr = 'Carottes El Karma' where id = 'pos-4884' and name_en is null;
-- pos-4885 | بصل الكرمه احمر
update public.products set name_en = 'El Karma red onion', name_fr = 'Oignon rouge El Karma' where id = 'pos-4885' and name_en is null;
-- pos-4894 | طماطم الكرمه
update public.products set name_en = 'El Karma tomatoes', name_fr = 'Tomates El Karma' where id = 'pos-4894' and name_en is null;
-- pos-4902 | بطاطس الكرمه
update public.products set name_en = 'El Karma potatoes', name_fr = 'Pommes de terre El Karma' where id = 'pos-4902' and name_en is null;
-- pos-4921 | عنب الكرمه احمر
update public.products set name_en = 'El Karma red grapes', name_fr = 'Raisin rouge El Karma' where id = 'pos-4921' and name_en is null;
-- pos-4942 | فلفل الكرمه رومى اخضر
update public.products set name_en = 'El Karma green bell pepper', name_fr = 'Poivron vert El Karma' where id = 'pos-4942' and name_en is null;
-- pos-4960 | ليمون الكرمه
update public.products set name_en = 'El Karma lemons', name_fr = 'Citrons El Karma' where id = 'pos-4960' and name_en is null;
-- pos-4961 | خيار الكرمه
update public.products set name_en = 'El Karma cucumbers', name_fr = 'Concombres El Karma' where id = 'pos-4961' and name_en is null;
-- pos-4963 | موز الكرمه مستورد
update public.products set name_en = 'El Karma imported bananas', name_fr = 'Bananes importées El Karma' where id = 'pos-4963' and name_en is null;
-- pos-4964 | باذنجان الكرمه رومى (كوبي)
update public.products set name_en = 'El Karma Roma aubergine', name_fr = 'Aubergine roma El Karma' where id = 'pos-4964' and name_en is null;
-- pos-4977 | ثوم صينى الكرمه شبكة
update public.products set name_en = 'El Karma Chinese garlic, net', name_fr = 'Ail chinois El Karma, filet' where id = 'pos-4977' and name_en is null;
-- pos-5019 | تفاح الكرمه احمر مستورد
update public.products set name_en = 'El Karma imported red apples', name_fr = 'Pommes rouges importées El Karma' where id = 'pos-5019' and name_en is null;
-- pos-5020 | تفاح الكرمه مصرى فاخر
update public.products set name_en = 'El Karma premium Egyptian apples', name_fr = 'Pommes égyptiennes supérieures El Karma' where id = 'pos-5020' and name_en is null;
-- pos-5021 | تفاح الكرمه اصفر مستورد
update public.products set name_en = 'El Karma imported yellow apples', name_fr = 'Pommes jaunes importées El Karma' where id = 'pos-5021' and name_en is null;
-- pos-5047 | خس الكرمه كابوتش
update public.products set name_en = 'El Karma iceberg lettuce', name_fr = 'Laitue iceberg El Karma' where id = 'pos-5047' and name_en is null;
-- pos-5056 | كوسة الكرمه
update public.products set name_en = 'El Karma courgette', name_fr = 'Courgette El Karma' where id = 'pos-5056' and name_en is null;
-- pos-5058 | شهد الكرمه مخطط
update public.products set name_en = 'El Karma striped shahd melon', name_fr = 'Melon shahd rayé El Karma' where id = 'pos-5058' and name_en is null;
-- pos-5059 | عنب الكرمه اسود
update public.products set name_en = 'El Karma black grapes', name_fr = 'Raisin noir El Karma' where id = 'pos-5059' and name_en is null;
-- pos-5060 | تفاح الكرمه سكرى
update public.products set name_en = 'El Karma Sakkary apples', name_fr = 'Pommes Sakkary El Karma' where id = 'pos-5060' and name_en is null;
-- pos-5061 | فلفل الكرمه حار
update public.products set name_en = 'El Karma hot pepper', name_fr = 'Piment fort El Karma' where id = 'pos-5061' and name_en is null;
-- pos-5133 | بطاطا الكرمه
update public.products set name_en = 'El Karma sweet potato', name_fr = 'Patate douce El Karma' where id = 'pos-5133' and name_en is null;
-- pos-5137 | خوخ الكرمه بلدى
update public.products set name_en = 'El Karma local peaches', name_fr = 'Pêches locales El Karma' where id = 'pos-5137' and name_en is null;
-- pos-5286 | مانجو الكرمه صديقة
update public.products set name_en = 'El Karma Sadiqa mango', name_fr = 'Mangue Sadiqa El Karma' where id = 'pos-5286' and name_en is null;
-- pos-5749 | جوافه الكرمه
update public.products set name_en = 'El Karma guava', name_fr = 'Goyave El Karma' where id = 'pos-5749' and name_en is null;
-- pos-5940 | كنتالوب الكرمه
update public.products set name_en = 'El Karma cantaloupe', name_fr = 'Melon cantaloup El Karma' where id = 'pos-5940' and name_en is null;
-- pos-6045 | رمان الكرمه
update public.products set name_en = 'El Karma pomegranate', name_fr = 'Grenade El Karma' where id = 'pos-6045' and name_en is null;
-- pos-6105 | كيوي الكرمه
update public.products set name_en = 'El Karma kiwi', name_fr = 'Kiwi El Karma' where id = 'pos-6105' and name_en is null;
-- pos-6119 | برتقال الكرمه بسرة
update public.products set name_en = 'El Karma Bessara oranges', name_fr = 'Oranges Bessara El Karma' where id = 'pos-6119' and name_en is null;
-- pos-6392 | يوسفي الكرمه
update public.products set name_en = 'El Karma mandarins', name_fr = 'Mandarines El Karma' where id = 'pos-6392' and name_en is null;
-- pos-8467 | برقوق الكرمه هوليود
update public.products set name_en = 'El Karma Hollywood plums', name_fr = 'Prunes Hollywood El Karma' where id = 'pos-8467' and name_en is null;
-- pos-8751 | عروس الكرمه محشي ابيض
update public.products set name_en = 'El Karma white Arous, for stuffing', name_fr = 'Arous blanc à farcir El Karma' where id = 'pos-8751' and name_en is null;
-- pos-8754 | ثوم مقشر الكرمه
update public.products set name_en = 'El Karma peeled garlic', name_fr = 'Ail épluché El Karma' where id = 'pos-8754' and name_en is null;
-- pos-9833 | ملوخية بسمة 400 جم بالتقلية
update public.products set name_en = 'Basma molokhia with taqlia 400 g', name_fr = 'Mloukhia avec taqlia Basma 400 g' where id = 'pos-9833' and name_en is null;
-- pos-9834 | بامية بسمة اكسترا 400 جم
update public.products set name_en = 'Basma extra okra 400 g', name_fr = 'Gombos extra Basma 400 g' where id = 'pos-9834' and name_en is null;
