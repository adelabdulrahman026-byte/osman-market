-- 20270287_product_names_111.sql
--
-- Product names: the 41 unnamed rows of «معطرات», in id order, one batch.
--
-- Same rules as the batches before it. معطر جو air freshener, معطر ارضيات floor freshener, معطر ملابس fabric freshener, معطر للجسم body mist. Frida and فريده Farida are different names in the data and kept apart.
-- Every statement carries the live Arabic name it was built from, and is
-- guarded with "and name_en is null". Safe to re-run.

-- pos-10724 | معطر جو Frida كنزي 460مل
update public.products set name_en = 'Frida air freshener, Kenzy 460 ml', name_fr = 'Désodorisant Frida, Kenzy 460 ml' where id = 'pos-10724' and name_en is null;
-- pos-10725 | معطر جو Frida بهجه 460مل
update public.products set name_en = 'Frida air freshener, Bahga 460 ml', name_fr = 'Désodorisant Frida, Bahga 460 ml' where id = 'pos-10725' and name_en is null;
-- pos-11420 | معطر جو Frida ليالي
update public.products set name_en = 'Frida air freshener, Layali', name_fr = 'Désodorisant Frida, Layali' where id = 'pos-11420' and name_en is null;
-- pos-11421 | معطر جو Frida سبورت
update public.products set name_en = 'Frida air freshener, Sport', name_fr = 'Désodorisant Frida, Sport' where id = 'pos-11421' and name_en is null;
-- pos-12846 | معطر جو Frida شيكادي 460 جم
update public.products set name_en = 'Frida air freshener, Chicadi 460 g', name_fr = 'Désodorisant Frida, Chicadi 460 g' where id = 'pos-12846' and name_en is null;
-- pos-12847 | معطر ارضيات فريده عود 480 جم
update public.products set name_en = 'Farida oud floor freshener 480 g', name_fr = 'Désodorisant sol oud Farida 480 g' where id = 'pos-12847' and name_en is null;
-- pos-13124 | معطر جو Frida فانيليا وقرفة 460 مللى
update public.products set name_en = 'Frida air freshener, vanilla and cinnamon 460 ml', name_fr = 'Désodorisant Frida, vanille et cannelle 460 ml' where id = 'pos-13124' and name_en is null;
-- pos-13684 | معطر ملابس مركز كومفرت 2 لتر خصم 25 ج
update public.products set name_en = 'Comfort concentrated fabric freshener 2 L, 25 EGP off', name_fr = 'Désodorisant textile concentré Comfort 2 L, 25 EGP de remise' where id = 'pos-13684' and name_en is null;
-- pos-13703 | معطر ملابس كومفرت ندى الربيع 1 لتر خصم
update public.products set name_en = 'Comfort fabric freshener, spring dew 1 L, discount', name_fr = 'Désodorisant textile Comfort, rosée de printemps 1 L, remise' where id = 'pos-13703' and name_en is null;
-- pos-13710 | معطر جو 425 ملل تو بي روائح مختلفة
update public.products set name_en = 'To Be air freshener 425 ml, assorted scents', name_fr = 'Désodorisant To Be 425 ml, parfums assortis' where id = 'pos-13710' and name_en is null;
-- pos-13732 | اسبراي معطر كال 125 ملل
update public.products set name_en = 'Cal freshener spray 125 ml', name_fr = 'Spray désodorisant Cal 125 ml' where id = 'pos-13732' and name_en is null;
-- pos-13964 | معطر جو بلووم 250 ملل
update public.products set name_en = 'Bloom air freshener 250 ml', name_fr = 'Désodorisant Bloom 250 ml' where id = 'pos-13964' and name_en is null;
-- pos-14270 | ناعمه شبه معطرة
update public.products set name_en = 'Soft lightly scented, by weight', name_fr = 'Doux légèrement parfumé, au poids' where id = 'pos-14270' and name_en is null;
-- pos-14504 | معطر ملابس مركز كومفرت 1 لتر عناية فائقة
update public.products set name_en = 'Comfort concentrated fabric freshener 1 L, extra care', name_fr = 'Désodorisant textile concentré Comfort 1 L, soin intense' where id = 'pos-14504' and name_en is null;
-- pos-14505 | معطر ملابس مركز كومفرت 1 لتر عناية فائقة لافندر
update public.products set name_en = 'Comfort concentrated fabric freshener 1 L, extra care lavender', name_fr = 'Désodorisant textile concentré Comfort 1 L, soin intense lavande' where id = 'pos-14505' and name_en is null;
-- pos-14506 | معطر ملابس كومفرت 2 لتر ندي الربيع
update public.products set name_en = 'Comfort fabric freshener 2 L, spring dew', name_fr = 'Désodorisant textile Comfort 2 L, rosée de printemps' where id = 'pos-14506' and name_en is null;
-- pos-14604 | فوط صحية فريشدايز طويلة معطرة 72 ق
update public.products set name_en = 'Freshdays long scented sanitary pads, 72 pads', name_fr = 'Serviettes hygiéniques longues parfumées Freshdays, 72 pièces' where id = 'pos-14604' and name_en is null;
-- pos-15161 | معطر جو موود 460 ملل
update public.products set name_en = 'Mood air freshener 460 ml', name_fr = 'Désodorisant Mood 460 ml' where id = 'pos-15161' and name_en is null;
-- pos-15734 | معطر جو Frida روز جولد 460 ملل
update public.products set name_en = 'Frida air freshener, rose gold 460 ml', name_fr = 'Désodorisant Frida, rose gold 460 ml' where id = 'pos-15734' and name_en is null;
-- pos-16229 | معطر اروما فاميلى ملابس
update public.products set name_en = 'Aroma Family fabric freshener', name_fr = 'Désodorisant textile Aroma Family' where id = 'pos-16229' and name_en is null;
-- pos-16984 | معطر جو مانجو Frida بابايا 460 مل
update public.products set name_en = 'Frida mango papaya air freshener 460 ml', name_fr = 'Désodorisant Frida mangue papaye 460 ml' where id = 'pos-16984' and name_en is null;
-- pos-16985 | معطر جو 460 ملل فريده شرق
update public.products set name_en = 'Frida air freshener 460 ml, oriental', name_fr = 'Désodorisant Frida 460 ml, oriental' where id = 'pos-16985' and name_en is null;
-- pos-17102 | معطر للجسم 250 ملل بوبانا ازرق out of the blue
update public.products set name_en = 'Popana body mist 250 ml, blue, Out of the Blue', name_fr = 'Brume corps Popana 250 ml, bleu, Out of the Blue' where id = 'pos-17102' and name_en is null;
-- pos-17404 | معطر جليد مركز 480 مل
update public.products set name_en = 'Gelid concentrated freshener 480 ml', name_fr = 'Désodorisant concentré Gelid 480 ml' where id = 'pos-17404' and name_en is null;
-- pos-17406 | معطر جليد 460 ملل
update public.products set name_en = 'Gelid freshener 460 ml', name_fr = 'Désodorisant Gelid 460 ml' where id = 'pos-17406' and name_en is null;
-- pos-17884 | نسيم الربيع معطر ملابس فريده 4 لتر
update public.products set name_en = 'Farida spring breeze fabric freshener 4 L', name_fr = 'Désodorisant textile brise de printemps Farida 4 L' where id = 'pos-17884' and name_en is null;
-- pos-18123 | معطر للجسم 250 ملل بوبانا بربل اروما
update public.products set name_en = 'Popana body mist 250 ml, purple aroma', name_fr = 'Brume corps Popana 250 ml, arôme violet' where id = 'pos-18123' and name_en is null;
-- pos-18581 | بودرة معطرة 100 ملل انشانتر تشارمينج
update public.products set name_en = 'Enchanteur Charming scented powder 100 ml', name_fr = 'Poudre parfumée Enchanteur Charming 100 ml' where id = 'pos-18581' and name_en is null;
-- pos-18733 | رول برباط لو كوين 70*90 معطر 12 كيس
update public.products set name_en = 'Lo Queen scented bin bags with ties 70 x 90, 12 bags', name_fr = 'Sacs poubelle parfumés Lo Queen à liens 70 x 90, 12 sacs' where id = 'pos-18733' and name_en is null;
-- pos-19055 | معطر جو جليد سحر العود 460 مللى
update public.products set name_en = 'Gelid air freshener, oud magic 460 ml', name_fr = 'Désodorisant Gelid, magie de l''oud 460 ml' where id = 'pos-19055' and name_en is null;
-- pos-19056 | معطر جو جليد زهور ربيع 460 مللى
update public.products set name_en = 'Gelid air freshener, spring flowers 460 ml', name_fr = 'Désodorisant Gelid, fleurs de printemps 460 ml' where id = 'pos-19056' and name_en is null;
-- pos-19792 | معطر ارضيات فريده لافندر 480 جم
update public.products set name_en = 'Farida lavender floor freshener 480 g', name_fr = 'Désodorisant sol lavande Farida 480 g' where id = 'pos-19792' and name_en is null;
-- pos-19793 | معطر ارضيات فريده خوخ 480 جم
update public.products set name_en = 'Farida peach floor freshener 480 g', name_fr = 'Désodorisant sol pêche Farida 480 g' where id = 'pos-19793' and name_en is null;
-- pos-19794 | معطر ارضيات فريده النظافه 480 جم
update public.products set name_en = 'Farida El Nadafa floor freshener 480 g', name_fr = 'Désodorisant sol El Nadafa Farida 480 g' where id = 'pos-19794' and name_en is null;
-- pos-19795 | معطر ارضيات فريده الزيزفون 480 جم
update public.products set name_en = 'Farida linden floor freshener 480 g', name_fr = 'Désodorisant sol tilleul Farida 480 g' where id = 'pos-19795' and name_en is null;
-- pos-7064 | معطر فلفيتا المنسوجات 750مل
update public.products set name_en = 'Velveta textile freshener 750 ml', name_fr = 'Désodorisant textile Velveta 750 ml' where id = 'pos-7064' and name_en is null;
-- pos-9185 | معطر جو Frida مروج 460مل
update public.products set name_en = 'Frida air freshener, meadows 460 ml', name_fr = 'Désodorisant Frida, prairies 460 ml' where id = 'pos-9185' and name_en is null;
-- pos-9186 | معطر جو Frida عود 460مل
update public.products set name_en = 'Frida air freshener, oud 460 ml', name_fr = 'Désodorisant Frida, oud 460 ml' where id = 'pos-9186' and name_en is null;
-- pos-9187 | معطر جو Frida خوخ 460مل
update public.products set name_en = 'Frida air freshener, peach 460 ml', name_fr = 'Désodorisant Frida, pêche 460 ml' where id = 'pos-9187' and name_en is null;
-- pos-9188 | معطر جو Frida توت 460مل
update public.products set name_en = 'Frida air freshener, berry 460 ml', name_fr = 'Désodorisant Frida, fruits rouges 460 ml' where id = 'pos-9188' and name_en is null;
-- pos-9902 | معطر جو Frida ارابيسك
update public.products set name_en = 'Frida air freshener, Arabesque', name_fr = 'Désodorisant Frida, Arabesque' where id = 'pos-9902' and name_en is null;
