-- 20270312_product_names_136.sql
--
-- Product names: the 56 unnamed rows of «جهينة», in id order, one batch.
--
-- Same rules as the batches before it. A Juhayna brand department: Mix milk drinks, Classic and Pure juices, Zabado and Greek yoghurt.
-- Every statement carries the live Arabic name it was built from, and is
-- guarded with "and name_en is null". Safe to re-run.

-- pos-1878 | حليب مكس جهينه شيكولاته 200 مل
update public.products set name_en = 'Juhayna Mix chocolate milk 200 ml', name_fr = 'Lait Mix chocolat Juhayna 200 ml' where id = 'pos-1878' and name_en is null;
-- pos-1881 | حليب مكس جهينه فراولة 200 مل
update public.products set name_en = 'Juhayna Mix strawberry milk 200 ml', name_fr = 'Lait Mix fraise Juhayna 200 ml' where id = 'pos-1881' and name_en is null;
-- pos-1883 | حليب مكس جهينه موز باللبن 200 مل
update public.products set name_en = 'Juhayna Mix banana milk 200 ml', name_fr = 'Lait Mix banane Juhayna 200 ml' where id = 'pos-1883' and name_en is null;
-- pos-1900 | حليب مكس جهينه كراميل 200 مل
update public.products set name_en = 'Juhayna Mix caramel milk 200 ml', name_fr = 'Lait Mix caramel Juhayna 200 ml' where id = 'pos-1900' and name_en is null;
-- pos-1905 | حليب مكس جهينه فانيليا 200 مل
update public.products set name_en = 'Juhayna Mix vanilla milk 200 ml', name_fr = 'Lait Mix vanille Juhayna 200 ml' where id = 'pos-1905' and name_en is null;
-- pos-1910 | كلاسيك جهينه تفاح كمثري 235 مل
update public.products set name_en = 'Juhayna Classic apple and pear juice 235 ml', name_fr = 'Jus pomme et poire Classic Juhayna 235 ml' where id = 'pos-1910' and name_en is null;
-- pos-1911 | كلاسيك جهينه اناناس 235 مل
update public.products set name_en = 'Juhayna Classic pineapple juice 235 ml', name_fr = 'Jus d''ananas Classic Juhayna 235 ml' where id = 'pos-1911' and name_en is null;
-- pos-1912 | كلاسيك جهينه تفاح 235 مل
update public.products set name_en = 'Juhayna Classic apple juice 235 ml', name_fr = 'Jus de pomme Classic Juhayna 235 ml' where id = 'pos-1912' and name_en is null;
-- pos-1913 | كلاسيك جهينه كوكتيل 235 مل
update public.products set name_en = 'Juhayna Classic cocktail juice 235 ml', name_fr = 'Jus cocktail Classic Juhayna 235 ml' where id = 'pos-1913' and name_en is null;
-- pos-1914 | كلاسيك جهينه مانجو 235 مل
update public.products set name_en = 'Juhayna Classic mango juice 235 ml', name_fr = 'Jus de mangue Classic Juhayna 235 ml' where id = 'pos-1914' and name_en is null;
-- pos-1915 | كلاسيك جهينه برتقال 235 مل
update public.products set name_en = 'Juhayna Classic orange juice 235 ml', name_fr = 'Jus d''orange Classic Juhayna 235 ml' where id = 'pos-1915' and name_en is null;
-- pos-1916 | كلاسيك جهينه جوافه 235 مل
update public.products set name_en = 'Juhayna Classic guava juice 235 ml', name_fr = 'Jus de goyave Classic Juhayna 235 ml' where id = 'pos-1916' and name_en is null;
-- pos-1917 | كلاسيك جهينه عنب احمر 235 مل
update public.products set name_en = 'Juhayna Classic red grape juice 235 ml', name_fr = 'Jus de raisin rouge Classic Juhayna 235 ml' where id = 'pos-1917' and name_en is null;
-- pos-1919 | كلاسيك جهينه توت مشكل 235 مل
update public.products set name_en = 'Juhayna Classic mixed berry juice 235 ml', name_fr = 'Jus fruits rouges Classic Juhayna 235 ml' where id = 'pos-1919' and name_en is null;
-- pos-1920 | بيور جهينه تفاح 1 لتر
update public.products set name_en = 'Juhayna Pure apple juice 1 L', name_fr = 'Jus de pomme Pure Juhayna 1 L' where id = 'pos-1920' and name_en is null;
-- pos-1921 | بيور جهينه كوكتيل 1 لتر
update public.products set name_en = 'Juhayna Pure cocktail juice 1 L', name_fr = 'Jus cocktail Pure Juhayna 1 L' where id = 'pos-1921' and name_en is null;
-- pos-1922 | بيور جهينه برتقال 1 لتر
update public.products set name_en = 'Juhayna Pure orange juice 1 L', name_fr = 'Jus d''orange Pure Juhayna 1 L' where id = 'pos-1922' and name_en is null;
-- pos-1924 | بيور جهينه اناناس 1 لتر
update public.products set name_en = 'Juhayna Pure pineapple juice 1 L', name_fr = 'Jus d''ananas Pure Juhayna 1 L' where id = 'pos-1924' and name_en is null;
-- pos-1925 | بيور جهينه مانجو خوخ 1 لتر
update public.products set name_en = 'Juhayna Pure mango peach juice 1 L', name_fr = 'Jus mangue pêche Pure Juhayna 1 L' where id = 'pos-1925' and name_en is null;
-- pos-1927 | بيور جهينه تفاح 235 مل
update public.products set name_en = 'Juhayna Pure apple juice 235 ml', name_fr = 'Jus de pomme Pure Juhayna 235 ml' where id = 'pos-1927' and name_en is null;
-- pos-1928 | بيور جهينه مانجو خوخ 235 مل
update public.products set name_en = 'Juhayna Pure mango peach juice 235 ml', name_fr = 'Jus mangue pêche Pure Juhayna 235 ml' where id = 'pos-1928' and name_en is null;
-- pos-1929 | بيور جهينه برتقال 235 مل
update public.products set name_en = 'Juhayna Pure orange juice 235 ml', name_fr = 'Jus d''orange Pure Juhayna 235 ml' where id = 'pos-1929' and name_en is null;
-- pos-1930 | بيور جهينه كوكتيل 235 مل
update public.products set name_en = 'Juhayna Pure cocktail juice 235 ml', name_fr = 'Jus cocktail Pure Juhayna 235 ml' where id = 'pos-1930' and name_en is null;
-- pos-1937 | كلاسيك جهينه اناناس 1 لتر
update public.products set name_en = 'Juhayna Classic pineapple juice 1 L', name_fr = 'Jus d''ananas Classic Juhayna 1 L' where id = 'pos-1937' and name_en is null;
-- pos-1938 | كلاسيك جهينه تفاح 1 لتر
update public.products set name_en = 'Juhayna Classic apple juice 1 L', name_fr = 'Jus de pomme Classic Juhayna 1 L' where id = 'pos-1938' and name_en is null;
-- pos-1939 | كلاسيك جهينه كوكتيل 1 لتر
update public.products set name_en = 'Juhayna Classic cocktail juice 1 L', name_fr = 'Jus cocktail Classic Juhayna 1 L' where id = 'pos-1939' and name_en is null;
-- pos-1940 | كلاسيك جهينه مانجو 1 لتر
update public.products set name_en = 'Juhayna Classic mango juice 1 L', name_fr = 'Jus de mangue Classic Juhayna 1 L' where id = 'pos-1940' and name_en is null;
-- pos-1941 | كلاسيك جهينه برتقال 1 لتر
update public.products set name_en = 'Juhayna Classic orange juice 1 L', name_fr = 'Jus d''orange Classic Juhayna 1 L' where id = 'pos-1941' and name_en is null;
-- pos-1942 | كلاسيك جهينه جوافه 1 لتر
update public.products set name_en = 'Juhayna Classic guava juice 1 L', name_fr = 'Jus de goyave Classic Juhayna 1 L' where id = 'pos-1942' and name_en is null;
-- pos-1943 | كلاسيك جهينه عنب احمر 1 لتر
update public.products set name_en = 'Juhayna Classic red grape juice 1 L', name_fr = 'Jus de raisin rouge Classic Juhayna 1 L' where id = 'pos-1943' and name_en is null;
-- pos-1945 | كلاسيك جهينه توت مشكل 1 لتر
update public.products set name_en = 'Juhayna Classic mixed berry juice 1 L', name_fr = 'Jus fruits rouges Classic Juhayna 1 L' where id = 'pos-1945' and name_en is null;
-- pos-2533 | زبادي جهينه لايت 180 جم
update public.products set name_en = 'Juhayna light yoghurt 180 g', name_fr = 'Yaourt light Juhayna 180 g' where id = 'pos-2533' and name_en is null;
-- pos-2534 | زبادي 75 جرام ساده جهينه عرض
update public.products set name_en = 'Juhayna plain yoghurt 75 g, offer', name_fr = 'Yaourt nature Juhayna 75 g, offre' where id = 'pos-2534' and name_en is null;
-- pos-2535 | زبادي جهينه عرض 3+1 مكس فراولة 105جم
update public.products set name_en = 'Juhayna mixed strawberry yoghurt 3 plus 1, 105 g', name_fr = 'Yaourt mix fraise Juhayna 3 plus 1, 105 g' where id = 'pos-2535' and name_en is null;
-- pos-2537 | زبادي جهينه عرض 5+1 لايت 105جم
update public.products set name_en = 'Juhayna light yoghurt 5 plus 1, 105 g', name_fr = 'Yaourt light Juhayna 5 plus 1, 105 g' where id = 'pos-2537' and name_en is null;
-- pos-2540 | زبادو جهينه فراولة 440جم
update public.products set name_en = 'Juhayna Zabado strawberry 440 g', name_fr = 'Zabado fraise Juhayna 440 g' where id = 'pos-2540' and name_en is null;
-- pos-2541 | زبادو جهينه خوخ 440جم
update public.products set name_en = 'Juhayna Zabado peach 440 g', name_fr = 'Zabado pêche Juhayna 440 g' where id = 'pos-2541' and name_en is null;
-- pos-2542 | زبادو جهينه مانجو 440جم
update public.products set name_en = 'Juhayna Zabado mango 440 g', name_fr = 'Zabado mangue Juhayna 440 g' where id = 'pos-2542' and name_en is null;
-- pos-2543 | زبادو جهينه فراولة 220 جم
update public.products set name_en = 'Juhayna Zabado strawberry 220 g', name_fr = 'Zabado fraise Juhayna 220 g' where id = 'pos-2543' and name_en is null;
-- pos-2544 | زبادو جهينه خوخ 220جم
update public.products set name_en = 'Juhayna Zabado peach 220 g', name_fr = 'Zabado pêche Juhayna 220 g' where id = 'pos-2544' and name_en is null;
-- pos-2545 | زبادو جهينه مانجو 220جم
update public.products set name_en = 'Juhayna Zabado mango 220 g', name_fr = 'Zabado mangue Juhayna 220 g' where id = 'pos-2545' and name_en is null;
-- pos-2546 | زبادي جهينه طبيعي 180جم
update public.products set name_en = 'Juhayna natural yoghurt 180 g', name_fr = 'Yaourt nature Juhayna 180 g' where id = 'pos-2546' and name_en is null;
-- pos-3338 | زبادو جهينه توت 440 مل
update public.products set name_en = 'Juhayna Zabado berry 440 ml', name_fr = 'Zabado fruits rouges Juhayna 440 ml' where id = 'pos-3338' and name_en is null;
-- pos-3618 | زبادي جهينه 475 جم
update public.products set name_en = 'Juhayna yoghurt 475 g', name_fr = 'Yaourt Juhayna 475 g' where id = 'pos-3618' and name_en is null;
-- pos-3628 | زبادو جهينه توت 220 مل
update public.products set name_en = 'Juhayna Zabado berry 220 ml', name_fr = 'Zabado fruits rouges Juhayna 220 ml' where id = 'pos-3628' and name_en is null;
-- pos-3834 | كلاسيك جهينه تفاح كمثري 1لتر
update public.products set name_en = 'Juhayna Classic apple and pear juice 1 L', name_fr = 'Jus pomme et poire Classic Juhayna 1 L' where id = 'pos-3834' and name_en is null;
-- pos-4421 | بيور جهينه اناناس 235 جم
update public.products set name_en = 'Juhayna Pure pineapple juice 235 ml', name_fr = 'Jus d''ananas Pure Juhayna 235 ml' where id = 'pos-4421' and name_en is null;
-- pos-4510 | زبادى جهينه يونانى 180 جم 02.% دسم
update public.products set name_en = 'Juhayna Greek yoghurt 180 g, 0.2% fat', name_fr = 'Yaourt grec Juhayna 180 g, 0,2% de matière grasse' where id = 'pos-4510' and name_en is null;
-- pos-4511 | زبادى جهينه يونانى 180 جم فراوله
update public.products set name_en = 'Juhayna Greek strawberry yoghurt 180 g', name_fr = 'Yaourt grec fraise Juhayna 180 g' where id = 'pos-4511' and name_en is null;
-- pos-4512 | زبادى جهينه يونانى 180 جم خوخ
update public.products set name_en = 'Juhayna Greek peach yoghurt 180 g', name_fr = 'Yaourt grec pêche Juhayna 180 g' where id = 'pos-4512' and name_en is null;
-- pos-4785 | زبادى جهينه يونانى 5% دسم
update public.products set name_en = 'Juhayna Greek yoghurt 5% fat', name_fr = 'Yaourt grec Juhayna 5% de matière grasse' where id = 'pos-4785' and name_en is null;
-- pos-4786 | زبادى جهينه يونانى 2 % دسم
update public.products set name_en = 'Juhayna Greek yoghurt 2% fat', name_fr = 'Yaourt grec Juhayna 2% de matière grasse' where id = 'pos-4786' and name_en is null;
-- pos-4787 | زبادى جهينه يونانى 7% دسم
update public.products set name_en = 'Juhayna Greek yoghurt 7% fat', name_fr = 'Yaourt grec Juhayna 7% de matière grasse' where id = 'pos-4787' and name_en is null;
-- pos-4925 | زبادى جهينه يونانى مكس توت 180 جم
update public.products set name_en = 'Juhayna Greek mixed berry yoghurt 180 g', name_fr = 'Yaourt grec fruits rouges Juhayna 180 g' where id = 'pos-4925' and name_en is null;
-- pos-5199 | زبادى 75 جرام فراولة جهينه عرض 4 قطع
update public.products set name_en = 'Juhayna strawberry yoghurt 75 g, 4-piece offer', name_fr = 'Yaourt fraise Juhayna 75 g, offre de 4 pièces' where id = 'pos-5199' and name_en is null;
-- pos-5200 | زبادى جهينه مكس فراولة 105جم
update public.products set name_en = 'Juhayna mixed strawberry yoghurt 105 g', name_fr = 'Yaourt mix fraise Juhayna 105 g' where id = 'pos-5200' and name_en is null;
