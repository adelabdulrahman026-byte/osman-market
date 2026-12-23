-- 20270306_product_names_130.sql
--
-- Product names: the 17 unnamed rows of «سكر دايت», in id order, one batch.
--
-- Same rules as the batches before it. Sweeteners: Swetal and Steviola sachets, tablets and jars, plus two Corona stevia chocolate bars.
-- Every statement carries the live Arabic name it was built from, and is
-- guarded with "and name_en is null". Safe to re-run.

-- pos-11921 | سكر ستيفيا سويتال برطمان 250 جم
update public.products set name_en = 'Swetal stevia sugar jar 250 g', name_fr = 'Sucre stévia Swetal en bocal 250 g' where id = 'pos-11921' and name_en is null;
-- pos-11922 | سكر ستيفيا سويتال 50 كيس
update public.products set name_en = 'Swetal stevia sugar 50 sachets', name_fr = 'Sucre stévia Swetal 50 sachets' where id = 'pos-11922' and name_en is null;
-- pos-14881 | شيكولاتة كورونا بندق ستيفيا ميلك لارج
update public.products set name_en = 'Corona hazelnut stevia milk chocolate, large', name_fr = 'Chocolat au lait stévia noisette Corona, grand' where id = 'pos-14881' and name_en is null;
-- pos-15254 | شيكولاتة كورونا ستيفيا لوز دارك لارج
update public.products set name_en = 'Corona almond stevia dark chocolate, large', name_fr = 'Chocolat noir stévia amande Corona, grand' where id = 'pos-15254' and name_en is null;
-- pos-16725 | سكر ستيفيا سويتال 100 ظرف
update public.products set name_en = 'Swetal stevia sugar 100 sachets', name_fr = 'Sucre stévia Swetal 100 sachets' where id = 'pos-16725' and name_en is null;
-- pos-16726 | سكر ستيفيا سويتال 25 ظرف
update public.products set name_en = 'Swetal stevia sugar 25 sachets', name_fr = 'Sucre stévia Swetal 25 sachets' where id = 'pos-16726' and name_en is null;
-- pos-19340 | سكر دايت سويتال 100 قرص
update public.products set name_en = 'Swetal diet sugar 100 tablets', name_fr = 'Sucre régime Swetal 100 comprimés' where id = 'pos-19340' and name_en is null;
-- pos-19341 | سكر دايت سويتال 300 قرص
update public.products set name_en = 'Swetal diet sugar 300 tablets', name_fr = 'Sucre régime Swetal 300 comprimés' where id = 'pos-19341' and name_en is null;
-- pos-19431 | سكر دايت ستيفولا 50 كيس
update public.products set name_en = 'Steviola diet sugar 50 sachets', name_fr = 'Sucre régime Steviola 50 sachets' where id = 'pos-19431' and name_en is null;
-- pos-19432 | سكر دايت ستيفولا 100 كيس
update public.products set name_en = 'Steviola diet sugar 100 sachets', name_fr = 'Sucre régime Steviola 100 sachets' where id = 'pos-19432' and name_en is null;
-- pos-19433 | سكر دايت ستيفولا بودر 250 جم
update public.products set name_en = 'Steviola diet sugar powder 250 g', name_fr = 'Sucre régime en poudre Steviola 250 g' where id = 'pos-19433' and name_en is null;
-- pos-19947 | سكر دايت ستيفولا 150 قرص
update public.products set name_en = 'Steviola diet sugar 150 tablets', name_fr = 'Sucre régime Steviola 150 comprimés' where id = 'pos-19947' and name_en is null;
-- pos-3381 | سكر سويتال سويتال 50 كيس (كيس 2جم)
update public.products set name_en = 'Swetal sugar 50 sachets, 2 g each', name_fr = 'Sucre Swetal 50 sachets de 2 g' where id = 'pos-3381' and name_en is null;
-- pos-3382 | سكر سويتال أكياس 75 (كيس 1جم)
update public.products set name_en = 'Swetal sugar 75 sachets, 1 g each', name_fr = 'Sucre Swetal 75 sachets de 1 g' where id = 'pos-3382' and name_en is null;
-- pos-3383 | سكر سويتال ستيك 25 كيس * 1جم
update public.products set name_en = 'Swetal stick sugar 25 sachets of 1 g', name_fr = 'Sucre en bâtonnets Swetal 25 sachets de 1 g' where id = 'pos-3383' and name_en is null;
-- pos-3384 | سكر سويتال ستيك 100 كيس *1 جم
update public.products set name_en = 'Swetal stick sugar 100 sachets of 1 g', name_fr = 'Sucre en bâtonnets Swetal 100 sachets de 1 g' where id = 'pos-3384' and name_en is null;
-- pos-3385 | سكر سويتال برطمان 250 جم
update public.products set name_en = 'Swetal sugar jar 250 g', name_fr = 'Sucre Swetal en bocal 250 g' where id = 'pos-3385' and name_en is null;
