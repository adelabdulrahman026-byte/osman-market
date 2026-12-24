-- 20270321_product_names_141.sql
--
-- Product names: the 16 Hany's grill rows that carry no English or French name,
-- in id order.
--
-- All 16 are inactive rows: they are not on the customer's menu, which is why
-- earlier runs passed them by. They are named anyway, so that turning one back
-- on can never put an Arabic name on the English page.
--
-- Same rules as the batches before it. Every statement carries the live Arabic
-- name it was built from, and is guarded with "and name_en is null". The Arabic
-- name itself is never touched. Safe to re-run.
--
-- Two house words are transliterated rather than translated, because the shop
-- has no English for them: «سكنتين» in hany-85, and the akawi/kawareh pair in
-- hany-92 and hany-94. «سدق» in hany-79 is the till's spelling of «سجق», so it
-- reads as sausage.

-- hany-59 | وجبة ١/٢ فرخة
update public.products set name_en = 'Half chicken meal', name_fr = 'Repas demi-poulet' where id = 'hany-59' and name_en is null;
-- hany-77 | حواوشي لحمة كبير
update public.products set name_en = 'Meat hawawshi, large', name_fr = 'Hawawshi à la viande, grand' where id = 'hany-77' and name_en is null;
-- hany-79 | حواوشي سدق كبير
update public.products set name_en = 'Sausage hawawshi, large', name_fr = 'Hawawshi aux saucisses, grand' where id = 'hany-79' and name_en is null;
-- hany-81 | حواوشي بسطرمة كبير
update public.products set name_en = 'Pastrami hawawshi, large', name_fr = 'Hawawshi au pastrami, grand' where id = 'hany-81' and name_en is null;
-- hany-83 | حواوشي ميكس كبير
update public.products set name_en = 'Mixed hawawshi, large', name_fr = 'Hawawshi mixte, grand' where id = 'hany-83' and name_en is null;
-- hany-85 | حواوشي سكنتين كبير
update public.products set name_en = 'Sakantin hawawshi, large', name_fr = 'Hawawshi sakantin, grand' where id = 'hany-85' and name_en is null;
-- hany-90 | طاجن عكاوي لسان عصفور كبير
update public.products set name_en = 'Akawi tagine with orzo, large', name_fr = 'Tajine akawi à l''orzo, grand' where id = 'hany-90' and name_en is null;
-- hany-92 | طاجن عكاوي كبير
update public.products set name_en = 'Akawi tagine, large', name_fr = 'Tajine akawi, grand' where id = 'hany-92' and name_en is null;
-- hany-94 | طاجن كوارع كبير
update public.products set name_en = 'Kawareh tagine, large', name_fr = 'Tajine kawareh, grand' where id = 'hany-94' and name_en is null;
-- hany-96 | طاجن لحمة شمبري كبير
update public.products set name_en = 'Shimbri meat tagine, large', name_fr = 'Tajine de viande shimbri, grand' where id = 'hany-96' and name_en is null;
-- hany-98 | ورقة لحمة شمبري كبير
update public.products set name_en = 'Shimbri meat leaf, large', name_fr = 'Feuille de viande shimbri, grand' where id = 'hany-98' and name_en is null;
-- hany-100 | طاجن بامية سادة كبير
update public.products set name_en = 'Plain okra tagine, large', name_fr = 'Tajine gombo nature, grand' where id = 'hany-100' and name_en is null;
-- hany-106 | مكرونة بشاميل كبير
update public.products set name_en = 'Bechamel pasta, large', name_fr = 'Pâtes béchamel, grand' where id = 'hany-106' and name_en is null;
-- hany-109 | محاشي مشكل كبير
update public.products set name_en = 'Mixed mahshi, large', name_fr = 'Mahshi mixte, grand' where id = 'hany-109' and name_en is null;
-- hany-111 | محاشي ورق عنب كبير
update public.products set name_en = 'Vine leaf mahshi, large', name_fr = 'Mahshi feuilles de vigne, grand' where id = 'hany-111' and name_en is null;
-- hany-113 | برام أرز باللحمة كبير
update public.products set name_en = 'Meat rice bram, large', name_fr = 'Bram riz à la viande, grand' where id = 'hany-113' and name_en is null;
