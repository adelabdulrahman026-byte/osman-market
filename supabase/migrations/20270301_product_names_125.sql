-- 20270301_product_names_125.sql
--
-- Product names: the 23 unnamed rows of «حبوب إفطار», in id order, one batch.
--
-- Same rules as the batches before it. Breakfast cereals: Temmys, Sante oats and muesli, rice cakes, plus one oat spaghetti.
-- Every statement carries the live Arabic name it was built from, and is
-- guarded with "and name_en is null". Safe to re-run.

-- pos-1059 | سويت فليكس تيميز 225جم
update public.products set name_en = 'Temmys Sweet Flakes 225 g', name_fr = 'Céréales Sweet Flakes Temmys 225 g' where id = 'pos-1059' and name_en is null;
-- pos-1060 | شوكو رايس تيميز 225جم
update public.products set name_en = 'Temmys Choco Rice 225 g', name_fr = 'Céréales Choco Rice Temmys 225 g' where id = 'pos-1060' and name_en is null;
-- pos-1069 | شوكو بيلو تيميز 250جم
update public.products set name_en = 'Temmys Choco Pillow 250 g', name_fr = 'Céréales Choco Pillow Temmys 250 g' where id = 'pos-1069' and name_en is null;
-- pos-1074 | كورن فليكس تيميز 25جم
update public.products set name_en = 'Temmys corn flakes 25 g', name_fr = 'Corn flakes Temmys 25 g' where id = 'pos-1074' and name_en is null;
-- pos-1077 | فروت رينجز تيميز 250جم
update public.products set name_en = 'Temmys Fruit Rings 250 g', name_fr = 'Céréales Fruit Rings Temmys 250 g' where id = 'pos-1077' and name_en is null;
-- pos-1079 | كورن فليكس تيميز 250جم
update public.products set name_en = 'Temmys corn flakes 250 g', name_fr = 'Corn flakes Temmys 250 g' where id = 'pos-1079' and name_en is null;
-- pos-2150 | شوفان سانتي جرنولا جولد عسل ومكسرات
update public.products set name_en = 'Sante Granola Gold oats, honey and nuts', name_fr = 'Flocons d''avoine Granola Gold Sante, miel et fruits secs' where id = 'pos-2150' and name_en is null;
-- pos-2152 | شوفان سانتي جرنولا جولد شيكولاته وبرتقال 300 جم
update public.products set name_en = 'Sante Granola Gold oats, chocolate and orange 300 g', name_fr = 'Flocons d''avoine Granola Gold Sante, chocolat et orange 300 g' where id = 'pos-2152' and name_en is null;
-- pos-2156 | شوفان سانتي فول سوداني 350 جم
update public.products set name_en = 'Sante oats, peanut butter 350 g', name_fr = 'Flocons d''avoine Sante, beurre de cacahuète 350 g' where id = 'pos-2156' and name_en is null;
-- pos-2157 | شوفان سانتي شيكولاته 350 جم
update public.products set name_en = 'Sante oats, chocolate 350 g', name_fr = 'Flocons d''avoine Sante, chocolat 350 g' where id = 'pos-2157' and name_en is null;
-- pos-2158 | شوفان سانتي كرانشي طبيعي 350 جم
update public.products set name_en = 'Sante Crunchy oats, plain 350 g', name_fr = 'Flocons d''avoine Crunchy Sante, nature 350 g' where id = 'pos-2158' and name_en is null;
-- pos-2159 | شوفان سانتي كرانشي موز 350 جم
update public.products set name_en = 'Sante Crunchy oats, banana 350 g', name_fr = 'Flocons d''avoine Crunchy Sante, banane 350 g' where id = 'pos-2159' and name_en is null;
-- pos-2161 | شوفان سانتي كرانشي فواكه 350 جم
update public.products set name_en = 'Sante Crunchy oats, fruit 350 g', name_fr = 'Flocons d''avoine Crunchy Sante, fruits 350 g' where id = 'pos-2161' and name_en is null;
-- pos-2164 | شوفان سانتي موسلي طبيعي
update public.products set name_en = 'Sante muesli, plain', name_fr = 'Muesli Sante, nature' where id = 'pos-2164' and name_en is null;
-- pos-2197 | شوفان كلاس ايه كيس 500 جم
update public.products set name_en = 'Class A oats bag 500 g', name_fr = 'Flocons d''avoine Class A sachet 500 g' where id = 'pos-2197' and name_en is null;
-- pos-4559 | شوفان فيت اوت بالتفاح 300جم
update public.products set name_en = 'Fit Out oats with apple 300 g', name_fr = 'Flocons d''avoine Fit Out à la pomme 300 g' where id = 'pos-4559' and name_en is null;
-- pos-5761 | كعك ارز سانتي مع ملح الهملايا 110جم
update public.products set name_en = 'Sante rice cakes with Himalayan salt 110 g', name_fr = 'Galettes de riz Sante au sel de l''Himalaya 110 g' where id = 'pos-5761' and name_en is null;
-- pos-5762 | كعك سانتي الذرة 120جم
update public.products set name_en = 'Sante corn cakes 120 g', name_fr = 'Galettes de maïs Sante 120 g' where id = 'pos-5762' and name_en is null;
-- pos-6249 | شوفان سانتي فواكه استوائية 350جم
update public.products set name_en = 'Sante oats, tropical fruit 350 g', name_fr = 'Flocons d''avoine Sante, fruits tropicaux 350 g' where id = 'pos-6249' and name_en is null;
-- pos-6250 | كعك ارز سانتي طبيعي 110جم
update public.products set name_en = 'Sante plain rice cakes 110 g', name_fr = 'Galettes de riz nature Sante 110 g' where id = 'pos-6250' and name_en is null;
-- pos-871 | شوفان دوبيلا حبة كامله 600جم
update public.products set name_en = 'Dubela whole grain oats 600 g', name_fr = 'Flocons d''avoine complets Dubela 600 g' where id = 'pos-871' and name_en is null;
-- pos-905 | مكرونة دوبيلا 400جم سباجيتى شوفان
update public.products set name_en = 'Dubela oat spaghetti 400 g', name_fr = 'Spaghetti d''avoine Dubela 400 g' where id = 'pos-905' and name_en is null;
-- pos-9256 | شوفان سانتي براوني وكريز 300جم
update public.products set name_en = 'Sante oats, brownie and cherry 300 g', name_fr = 'Flocons d''avoine Sante, brownie et cerise 300 g' where id = 'pos-9256' and name_en is null;
