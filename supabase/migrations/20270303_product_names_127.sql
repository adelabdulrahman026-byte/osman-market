-- 20270303_product_names_127.sql
--
-- Product names: the 22 unnamed rows of «أجبان ولحوم بالوزن», in id order, one batch.
--
-- Same rules as the batches before it. The deli counter, mostly sold by the kilo: Kiri salad cheese, Roumi, pastirma, fried cheese, cold cuts.
-- Every statement carries the live Arabic name it was built from, and is
-- guarded with "and name_en is null". Safe to re-run.

-- pos-11515 | جبنة سلطة يوناني
update public.products set name_en = 'Greek salad cheese, by weight', name_fr = 'Fromage salade grec, au poids' where id = 'pos-11515' and name_en is null;
-- pos-2992 | كيرى جبنة وزن
update public.products set name_en = 'Kiri cheese, by weight', name_fr = 'Fromage Kiri, au poids' where id = 'pos-2992' and name_en is null;
-- pos-3104 | كيري بسطرمة سلطة
update public.products set name_en = 'Kiri pastirma salad cheese, by weight', name_fr = 'Fromage salade Kiri pastirma, au poids' where id = 'pos-3104' and name_en is null;
-- pos-3107 | كيري سلطة ريكفورد
update public.products set name_en = 'Kiri Rockford salad cheese, by weight', name_fr = 'Fromage salade Kiri Rockford, au poids' where id = 'pos-3107' and name_en is null;
-- pos-3109 | كيري رومي سلطة
update public.products set name_en = 'Kiri Roumi salad cheese, by weight', name_fr = 'Fromage salade Kiri roumi, au poids' where id = 'pos-3109' and name_en is null;
-- pos-3110 | مقلية جبنة
update public.products set name_en = 'Fried cheese, by weight', name_fr = 'Fromage frit, au poids' where id = 'pos-3110' and name_en is null;
-- pos-3111 | فاهيتا سلطة
update public.products set name_en = 'Fajita, by weight', name_fr = 'Fajita, au poids' where id = 'pos-3111' and name_en is null;
-- pos-3186 | تركى. مش
update public.products set name_en = 'Turkish mish cheese, by weight', name_fr = 'Fromage mish turc, au poids' where id = 'pos-3186' and name_en is null;
-- pos-3292 | كيرى زيتون سلطة
update public.products set name_en = 'Kiri olive salad cheese, by weight', name_fr = 'Fromage salade Kiri olives, au poids' where id = 'pos-3292' and name_en is null;
-- pos-3390 | بقالة بلوبيف وزن
update public.products set name_en = 'Deli blue beef, by weight', name_fr = 'Bœuf bleu de charcuterie, au poids' where id = 'pos-3390' and name_en is null;
-- pos-3469 | بقالة ميكس جبن
update public.products set name_en = 'Deli cheese mix, by weight', name_fr = 'Assortiment de fromages de charcuterie, au poids' where id = 'pos-3469' and name_en is null;
-- pos-3647 | كيري جبنة طبيعي (كريمي)
update public.products set name_en = 'Kiri natural cream cheese, by weight', name_fr = 'Fromage à la crème nature Kiri, au poids' where id = 'pos-3647' and name_en is null;
-- pos-3951 | كيرى هولندى سلطة
update public.products set name_en = 'Kiri Dutch salad cheese, by weight', name_fr = 'Fromage salade Kiri hollandais, au poids' where id = 'pos-3951' and name_en is null;
-- pos-6341 | شيدر صوص وزن
update public.products set name_en = 'Cheddar sauce, by weight', name_fr = 'Sauce cheddar, au poids' where id = 'pos-6341' and name_en is null;
-- pos-7181 | مخليه رنجه
update public.products set name_en = 'Boneless herring, by weight', name_fr = 'Hareng désossé, au poids' where id = 'pos-7181' and name_en is null;
-- pos-7485 | تركي مش 250جم
update public.products set name_en = 'Turkish mish cheese 250 g', name_fr = 'Fromage mish turc 250 g' where id = 'pos-7485' and name_en is null;
-- pos-7496 | كيري سلطة هولندي 125جم
update public.products set name_en = 'Kiri Dutch salad cheese 125 g', name_fr = 'Fromage salade Kiri hollandais 125 g' where id = 'pos-7496' and name_en is null;
-- pos-7497 | كيري سلطة بسطرمة 250جم
update public.products set name_en = 'Kiri pastirma salad cheese 250 g', name_fr = 'Fromage salade Kiri pastirma 250 g' where id = 'pos-7497' and name_en is null;
-- pos-7499 | شيدر سلطة بسطرمة 250جم
update public.products set name_en = 'Cheddar pastirma salad cheese 250 g', name_fr = 'Fromage salade cheddar pastirma 250 g' where id = 'pos-7499' and name_en is null;
-- pos-7502 | روست بيف حلواني 125جم
update public.products set name_en = 'Helwany roast beef 125 g', name_fr = 'Rosbif Helwany 125 g' where id = 'pos-7502' and name_en is null;
-- pos-7533 | مقلية جبنة 250 جم
update public.products set name_en = 'Fried cheese 250 g', name_fr = 'Fromage frit 250 g' where id = 'pos-7533' and name_en is null;
-- pos-9685 | اوريو وزن شيكولاته
update public.products set name_en = 'Oreo chocolate, by weight', name_fr = 'Chocolat Oreo, au poids' where id = 'pos-9685' and name_en is null;
