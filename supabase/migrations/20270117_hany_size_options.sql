-- 20270117_hany_size_options.sql
--
-- «فيه اوزان واحجام زي الحواوشي يختار الحجم» - the customer picks the size.
--
-- Sixteen Hany dishes were imported as two separate products, one per size.
-- This folds each pair into one product: the smaller row stays and gets a
-- second unit, «كبير», carrying the larger price; the larger row is set
-- inactive so it leaves the grid. Nothing is deleted and no price changes, so
-- the merge can be undone by reactivating the row and clearing unit2 again.
--
-- The customer app already renders this: the product page shows two cards, the
-- base unit and unit2, and the customer picks one before adding to the cart.
--
-- What this does NOT touch: the breast meal (hany-58) stays its own product,
-- it is a different cut rather than a size; the per-kilo cuts keep the weight
-- sheet; and the pairs that only look like sizes (صدر against ورك, عكاوي
-- against كوارع, ورقة against طاجن) are left alone.
--
-- Safe to re-run: every statement sets the same values.

begin;

-- حواوشي, 5 pairs.
update public.products set unit2_label = 'كبير', unit2_price = 150 where id = 'hany-76';
update public.products set is_active = false where id = 'hany-77';
update public.products set unit2_label = 'كبير', unit2_price = 170 where id = 'hany-78';
update public.products set is_active = false where id = 'hany-79';
update public.products set unit2_label = 'كبير', unit2_price = 250 where id = 'hany-80';
update public.products set is_active = false where id = 'hany-81';
update public.products set unit2_label = 'كبير', unit2_price = 190 where id = 'hany-82';
update public.products set is_active = false where id = 'hany-83';
update public.products set unit2_label = 'كبير', unit2_price = 230 where id = 'hany-84';
update public.products set is_active = false where id = 'hany-85';

-- طواجن, 10 pairs.
update public.products set unit2_label = 'كبير', unit2_price = 490 where id = 'hany-89';
update public.products set is_active = false where id = 'hany-90';
update public.products set unit2_label = 'كبير', unit2_price = 440 where id = 'hany-91';
update public.products set is_active = false where id = 'hany-92';
update public.products set unit2_label = 'كبير', unit2_price = 420 where id = 'hany-93';
update public.products set is_active = false where id = 'hany-94';
update public.products set unit2_label = 'كبير', unit2_price = 400 where id = 'hany-95';
update public.products set is_active = false where id = 'hany-96';
update public.products set unit2_label = 'كبير', unit2_price = 400 where id = 'hany-97';
update public.products set is_active = false where id = 'hany-98';
update public.products set unit2_label = 'كبير', unit2_price = 140 where id = 'hany-99';
update public.products set is_active = false where id = 'hany-100';
update public.products set unit2_label = 'كبير', unit2_price = 170 where id = 'hany-105';
update public.products set is_active = false where id = 'hany-106';
update public.products set unit2_label = 'كبير', unit2_price = 150 where id = 'hany-108';
update public.products set is_active = false where id = 'hany-109';
update public.products set unit2_label = 'كبير', unit2_price = 180 where id = 'hany-110';
update public.products set is_active = false where id = 'hany-111';
update public.products set unit2_label = 'كبير', unit2_price = 400 where id = 'hany-112';
update public.products set is_active = false where id = 'hany-113';

-- The chicken meals: a quarter and a half of the same bird, so one product
-- with two sizes. The breast meal (hany-58) stays on its own.
update public.products set unit2_label = '١/٢ فرخة', unit2_price = 180 where id = 'hany-57';
update public.products set is_active = false where id = 'hany-59';

commit;

-- What the run should leave behind: 16 fewer active rows in the department,
-- 16 rows carrying a second unit.
select
  (select count(*) from public.products where category_id = 'pos-cat-baladi' and is_active) as active_in_department,
  (select count(*) from public.products where category_id = 'pos-cat-baladi' and is_active and coalesce(unit2_label, '') <> '') as with_two_sizes;
