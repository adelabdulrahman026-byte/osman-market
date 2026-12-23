-- 20270267_product_names_91.sql
--
-- Product names, batch 91: the first 80 unnamed rows of «حفاضات», in id order.
-- The department is read as coalesce(category_override, category_id).
--
-- Same rules as batches 1 to 90. حفاضات are nappies, بانتس the pull-up pants,
-- and مقاس is the size. عنايه مميزه is Pampers Premium Care. The brand, size and
-- count are the name, because that is how a parent buys them.
-- Every statement carries the live Arabic name it was built from.
--
-- Safe to re-run.

-- pos-10650 | حفاضات أطفال مولفيكس ميجا مقاس 4 عادي 80 قطعة
update public.products set name_en = 'Molfix Mega baby nappies size 4 regular, 80 pieces', name_fr = 'Couches bébé Molfix Mega taille 4 classiques, 80 pièces' where id = 'pos-10650' and name_en is null;
-- pos-10660 | حفاضات أطفال بي بم بانتس مقاس 5 58 حفاضه
update public.products set name_en = 'BeBem pants nappies size 5, 58 nappies', name_fr = 'Couches-culottes BeBem taille 5, 58 couches' where id = 'pos-10660' and name_en is null;
-- pos-10794 | دبل لوك ماكس فاين بيبى 76 حفاضه مقاس 5
update public.products set name_en = 'Fine Baby Double Lock Max size 5, 76 nappies', name_fr = 'Fine Baby Double Lock Max taille 5, 76 couches' where id = 'pos-10794' and name_en is null;
-- pos-10891 | حفاضات أطفال بي بم مقاس 5 58 ق
update public.products set name_en = 'BeBem baby nappies size 5, 58 nappies', name_fr = 'Couches bébé BeBem taille 5, 58 couches' where id = 'pos-10891' and name_en is null;
-- pos-10892 | حفاضات أطفال بي بم مقاس 4 58 ق
update public.products set name_en = 'BeBem baby nappies size 4, 58 nappies', name_fr = 'Couches bébé BeBem taille 4, 58 couches' where id = 'pos-10892' and name_en is null;
-- pos-10894 | حفاضات أطفال بي بم مقاس6 48 ق
update public.products set name_en = 'BeBem baby nappies size 6, 48 nappies', name_fr = 'Couches bébé BeBem taille 6, 48 couches' where id = 'pos-10894' and name_en is null;
-- pos-11002 | بانتس بامبرز مقاس 3 58 حقاضه
update public.products set name_en = 'Pampers pants size 3, 58 nappies', name_fr = 'Pampers couches-culottes taille 3, 58 couches' where id = 'pos-11002' and name_en is null;
-- pos-11349 | حفاضات أطفال بي بم مقاس 2 58 ق
update public.products set name_en = 'BeBem baby nappies size 2, 58 nappies', name_fr = 'Couches bébé BeBem taille 2, 58 couches' where id = 'pos-11349' and name_en is null;
-- pos-11351 | حفاضات أطفال بي بم بانتس مقاس 3 (58حفاضه)
update public.products set name_en = 'BeBem pants nappies size 3, 58 nappies', name_fr = 'Couches-culottes BeBem taille 3, 58 couches' where id = 'pos-11351' and name_en is null;
-- pos-11550 | بانتس بامبرز مقاس 6 عنايه مميزه 36 حفاضه
update public.products set name_en = 'Pampers Premium Care pants size 6, 36 nappies', name_fr = 'Pampers Premium Care culottes taille 6, 36 couches' where id = 'pos-11550' and name_en is null;
-- pos-11551 | بانتس بامبرز مقاس 5 عنايه مميزه 40 حفاضه
update public.products set name_en = 'Pampers Premium Care pants size 5, 40 nappies', name_fr = 'Pampers Premium Care culottes taille 5, 40 couches' where id = 'pos-11551' and name_en is null;
-- pos-11615 | حفاضات أطفال بي بم مقاس 3 عادي 58 ق
update public.products set name_en = 'BeBem baby nappies size 3 regular, 58 nappies', name_fr = 'Couches bébé BeBem taille 3 classiques, 58 couches' where id = 'pos-11615' and name_en is null;
-- pos-11687 | بانتس بامبرز عنايه مميزه رقم 4 -44 حفاضه
update public.products set name_en = 'Pampers Premium Care pants size 4, 44 nappies', name_fr = 'Pampers Premium Care culottes taille 4, 44 couches' where id = 'pos-11687' and name_en is null;
-- pos-11903 | حفاضات مقاس 4 فاين 80 حفاضه
update public.products set name_en = 'Fine nappies size 4, 80 nappies', name_fr = 'Couches Fine taille 4, 80 couches' where id = 'pos-11903' and name_en is null;
-- pos-11968 | حفاضات أطفال مولفيكس ميجا مقاس 5 66ق
update public.products set name_en = 'Molfix Mega baby nappies size 5, 66 nappies', name_fr = 'Couches bébé Molfix Mega taille 5, 66 couches' where id = 'pos-11968' and name_en is null;
-- pos-12124 | حفاضات موني وسط مقاس 3 (40 قطعه)
update public.products set name_en = 'Mouny baby nappies medium size 3, 40 pieces', name_fr = 'Couches bébé Mouny moyen taille 3, 40 pièces' where id = 'pos-12124' and name_en is null;
-- pos-12266 | 58 حفاضه فاين بيبى مقاس 3 وسط
update public.products set name_en = 'Fine Baby nappies size 3 medium, 58 nappies', name_fr = 'Couches Fine Baby taille 3 moyen, 58 couches' where id = 'pos-12266' and name_en is null;
-- pos-12391 | عنايه مميزة بامبرز مقاس 6 38 حفاضة
update public.products set name_en = 'Pampers Premium Care size 6, 38 nappies', name_fr = 'Pampers Premium Care taille 6, 38 couches' where id = 'pos-12391' and name_en is null;
-- pos-13350 | حفاضات أطفال بي بم بانتس مقاس 6 48 ق
update public.products set name_en = 'BeBem pants nappies size 6, 48 nappies', name_fr = 'Couches-culottes BeBem taille 6, 48 couches' where id = 'pos-13350' and name_en is null;
-- pos-14115 | حفاضات فاين حديث الولاده م 1
update public.products set name_en = 'Fine Baby newborn nappies size 1', name_fr = 'Couches Fine Baby nouveau-né taille 1' where id = 'pos-14115' and name_en is null;
-- pos-14413 | عنايه مميزة بامبرز مقاس 6 48 حفاضه
update public.products set name_en = 'Pampers Premium Care size 6, 48 nappies', name_fr = 'Pampers Premium Care taille 6, 48 couches' where id = 'pos-14413' and name_en is null;
-- pos-15342 | بريميوم مولفيكس مقاس 3 *56 حفاضة
update public.products set name_en = 'Molfix Premium nappies size 3, 56 nappies', name_fr = 'Couches Molfix Premium taille 3, 56 couches' where id = 'pos-15342' and name_en is null;
-- pos-15344 | بريميوم مولفيكس مقاس 5 *56 حفاضة
update public.products set name_en = 'Molfix Premium nappies size 5, 56 nappies', name_fr = 'Couches Molfix Premium taille 5, 56 couches' where id = 'pos-15344' and name_en is null;
-- pos-15345 | بريميوم مولفيكس مقاس 4 *56 حفاضة
update public.products set name_en = 'Molfix Premium nappies size 4, 56 nappies', name_fr = 'Couches Molfix Premium taille 4, 56 couches' where id = 'pos-15345' and name_en is null;
-- pos-15346 | بريميوم مولفيكس مقاس 2*56 حفاضة
update public.products set name_en = 'Molfix Premium nappies size 2, 56 nappies', name_fr = 'Couches Molfix Premium taille 2, 56 couches' where id = 'pos-15346' and name_en is null;
-- pos-15347 | بريميوم مولفيكس مقاس 1*58 حفاضة
update public.products set name_en = 'Molfix Premium nappies size 1, 58 nappies', name_fr = 'Couches Molfix Premium taille 1, 58 couches' where id = 'pos-15347' and name_en is null;
-- pos-15766 | بريميوم مولفيكس مقاس 6 * 46 حفاضة
update public.products set name_en = 'Molfix Premium nappies size 6, 46 nappies', name_fr = 'Couches Molfix Premium taille 6, 46 couches' where id = 'pos-15766' and name_en is null;
-- pos-15844 | بانتس بيبي جوي مقاس 3 58 حفاضة)
update public.products set name_en = 'BabyJoy pants size 3, 58 nappies', name_fr = 'BabyJoy couches-culottes taille 3, 58 couches' where id = 'pos-15844' and name_en is null;
-- pos-16051 | حفاضات أطفال مولفيكس بانتس ميجا م 5 *66 حفاضة
update public.products set name_en = 'Molfix Mega pants baby nappies size 5, 66 nappies', name_fr = 'Couches-culottes Molfix Mega bébé taille 5, 66 couches' where id = 'pos-16051' and name_en is null;
-- pos-16052 | حفاضات أطفال مولفيكس بانتس ميجا مقاس 6 *60 ق
update public.products set name_en = 'Molfix Mega pants baby nappies size 6, 60 nappies', name_fr = 'Couches-culottes Molfix Mega bébé taille 6, 60 couches' where id = 'pos-16052' and name_en is null;
-- pos-16053 | حفاضات أطفال مولفيكس بانتس ميجا م 4*76 ق
update public.products set name_en = 'Molfix Mega pants baby nappies size 4, 76 nappies', name_fr = 'Couches-culottes Molfix Mega bébé taille 4, 76 couches' where id = 'pos-16053' and name_en is null;
-- pos-16280 | حفاضات موني مقاس 2 40 حفاضة
update public.products set name_en = 'Mouny baby nappies size 2, 40 nappies', name_fr = 'Couches bébé Mouny taille 2, 40 couches' where id = 'pos-16280' and name_en is null;
-- pos-16472 | حفاضات أطفال بي بم مقاس 4 بانتس 56 ق
update public.products set name_en = 'BeBem pants nappies size 4, 56 nappies', name_fr = 'Couches-culottes BeBem taille 4, 56 couches' where id = 'pos-16472' and name_en is null;
-- pos-16482 | حفاضات أطفال بي بم بانتس مقاس 6 46 ق
update public.products set name_en = 'BeBem pants nappies size 6, 46 nappies', name_fr = 'Couches-culottes BeBem taille 6, 46 couches' where id = 'pos-16482' and name_en is null;
-- pos-16724 | حفاضات أطفال مولفيكس بانتس مقاس 7 34 ق
update public.products set name_en = 'Molfix pants nappies size 7, 34 nappies', name_fr = 'Couches-culottes Molfix taille 7, 34 couches' where id = 'pos-16724' and name_en is null;
-- pos-16745 | بريميوم مولفيكس بانتس مقاس 4 54 حفاضة
update public.products set name_en = 'Molfix Premium pants size 4, 54 nappies', name_fr = 'Molfix Premium culottes taille 4, 54 couches' where id = 'pos-16745' and name_en is null;
-- pos-16746 | بريميوم مولفيكس بانتس مقاس 6 44 حفاضة
update public.products set name_en = 'Molfix Premium pants size 6, 44 nappies', name_fr = 'Molfix Premium culottes taille 6, 44 couches' where id = 'pos-16746' and name_en is null;
-- pos-16747 | بريميوم مولفيكس بانتس مقاس 5 54 حفاضة
update public.products set name_en = 'Molfix Premium pants size 5, 54 nappies', name_fr = 'Molfix Premium culottes taille 5, 54 couches' where id = 'pos-16747' and name_en is null;
-- pos-16835 | حفاضات أطفال بي بم مقاس 4 35ق
update public.products set name_en = 'BeBem baby nappies size 4, 35 nappies', name_fr = 'Couches bébé BeBem taille 4, 35 couches' where id = 'pos-16835' and name_en is null;
-- pos-16836 | حفاضات أطفال بي بم مقاس 5 35 ق
update public.products set name_en = 'BeBem baby nappies size 5, 35 nappies', name_fr = 'Couches bébé BeBem taille 5, 35 couches' where id = 'pos-16836' and name_en is null;
-- pos-16978 | حفاضات أطفال بي بم مقاس 1 58 حفاضة
update public.products set name_en = 'BeBem baby nappies size 1, 58 nappies', name_fr = 'Couches bébé BeBem taille 1, 58 couches' where id = 'pos-16978' and name_en is null;
-- pos-17136 | حفاضات أطفال بي بم مقاس 1 حديث 35 ق
update public.products set name_en = 'BeBem newborn baby nappies size 1, 35 nappies', name_fr = 'Couches bébé BeBem nouveau-né taille 1, 35 couches' where id = 'pos-17136' and name_en is null;
-- pos-17137 | حفاضات أطفال بي بم مقاس 2 35 ق
update public.products set name_en = 'BeBem baby nappies size 2, 35 nappies', name_fr = 'Couches bébé BeBem taille 2, 35 couches' where id = 'pos-17137' and name_en is null;
-- pos-17138 | حفاضات أطفال بي بم مقاس 3 35 ق
update public.products set name_en = 'BeBem baby nappies size 3, 35 nappies', name_fr = 'Couches bébé BeBem taille 3, 35 couches' where id = 'pos-17138' and name_en is null;
-- pos-17287 | حفاضات اطفال مقاس 4 بيبي جوي 80 حفاضة عادي
update public.products set name_en = 'BabyJoy baby nappies size 4, 80 nappies regular', name_fr = 'Couches bébé BabyJoy taille 4, 80 couches classiques' where id = 'pos-17287' and name_en is null;
-- pos-17288 | حفاضات اطفال مقاس 5 بيبي جوي 76 حفاضة
update public.products set name_en = 'BabyJoy baby nappies size 5, 76 nappies', name_fr = 'Couches bébé BabyJoy taille 5, 76 couches' where id = 'pos-17288' and name_en is null;
-- pos-17388 | كريم لحفاضات الاطفال هابينيس 125 جم
update public.products set name_en = 'Happiness baby nappy cream 125 g', name_fr = 'Crème pour couches bébé Happiness 125 g' where id = 'pos-17388' and name_en is null;
-- pos-18251 | بانتس مقاس 3 بي بم 56 حفاضة
update public.products set name_en = 'BeBem pants size 3, 56 nappies', name_fr = 'BeBem culottes taille 3, 56 couches' where id = 'pos-18251' and name_en is null;
-- pos-18252 | بانتس مقاس 5 بي بم 56 حفاضة
update public.products set name_en = 'BeBem pants size 5, 56 nappies', name_fr = 'BeBem culottes taille 5, 56 couches' where id = 'pos-18252' and name_en is null;
-- pos-18253 | بانتس مقاس 4 مولفيكس 58 حفاضة
update public.products set name_en = 'Molfix pants size 4, 58 nappies', name_fr = 'Molfix culottes taille 4, 58 couches' where id = 'pos-18253' and name_en is null;
-- pos-18254 | حفاضات مقاس 5 مولفيكس 58 حفاضة
update public.products set name_en = 'Molfix nappies size 5, 58 nappies', name_fr = 'Couches Molfix taille 5, 58 couches' where id = 'pos-18254' and name_en is null;
-- pos-18257 | بانتس مقاس 6 مولفيكس 48 حفاضة
update public.products set name_en = 'Molfix pants size 6, 48 nappies', name_fr = 'Molfix culottes taille 6, 48 couches' where id = 'pos-18257' and name_en is null;
-- pos-18258 | حفاضات مقاس 4 موني 40 حفاضة
update public.products set name_en = 'Mouny nappies size 4, 40 nappies', name_fr = 'Couches Mouny taille 4, 40 couches' where id = 'pos-18258' and name_en is null;
-- pos-18259 | حفاضات مقاس 5 موني 40 حفاضة
update public.products set name_en = 'Mouny nappies size 5, 40 nappies', name_fr = 'Couches Mouny taille 5, 40 couches' where id = 'pos-18259' and name_en is null;
-- pos-18640 | بانتس عنايه مميزه مقاس 3 بامبرز 56 حفاضه
update public.products set name_en = 'Pampers Premium Care pants size 3, 56 nappies', name_fr = 'Pampers Premium Care culottes taille 3, 56 couches' where id = 'pos-18640' and name_en is null;
-- pos-18693 | حفاضات أطفال مولفيكس مقاس 7 30 قطعه
update public.products set name_en = 'Molfix baby nappies size 7, 30 pieces', name_fr = 'Couches bébé Molfix taille 7, 30 pièces' where id = 'pos-18693' and name_en is null;
-- pos-20135 | مقاس 3 بوكيت بيبي جوي 80 حفاضه
update public.products set name_en = 'BabyJoy Pocket size 3, 80 nappies', name_fr = 'BabyJoy Pocket taille 3, 80 couches' where id = 'pos-20135' and name_en is null;
-- pos-2341 | حفاضات اطفال بامبرز جامبو مقاس 6 *48ق
update public.products set name_en = 'Pampers Jumbo baby nappies size 6, 48 nappies', name_fr = 'Couches bébé Pampers Jumbo taille 6, 48 couches' where id = 'pos-2341' and name_en is null;
-- pos-2346 | حفاضات اطفال بامبرز بانتس مقاس 6 * 48ق
update public.products set name_en = 'Pampers pants baby nappies size 6, 48 nappies', name_fr = 'Couches-culottes Pampers bébé taille 6, 48 couches' where id = 'pos-2346' and name_en is null;
-- pos-2348 | حفاضات اطفال بامبرز مقاس 1 جامبو 60ق
update public.products set name_en = 'Pampers Jumbo baby nappies size 1, 60 nappies', name_fr = 'Couches bébé Pampers Jumbo taille 1, 60 couches' where id = 'pos-2348' and name_en is null;
-- pos-2351 | حفاضات اطفال بامبرز جامبو مقاس 2 * 60ق
update public.products set name_en = 'Pampers Jumbo baby nappies size 2, 60 nappies', name_fr = 'Couches bébé Pampers Jumbo taille 2, 60 couches' where id = 'pos-2351' and name_en is null;
-- pos-2352 | حفاضات اطفال بامبرز جامبو مقاس 5 * 58ق
update public.products set name_en = 'Pampers Jumbo baby nappies size 5, 58 nappies', name_fr = 'Couches bébé Pampers Jumbo taille 5, 58 couches' where id = 'pos-2352' and name_en is null;
-- pos-2353 | حفاضات اطفال بامبرز جامبو مقاس 3 * 58ق
update public.products set name_en = 'Pampers Jumbo baby nappies size 3, 58 nappies', name_fr = 'Couches bébé Pampers Jumbo taille 3, 58 couches' where id = 'pos-2353' and name_en is null;
-- pos-2355 | حفاضات اطفال بامبرز جامبو مقاس 4 * 58ق
update public.products set name_en = 'Pampers Jumbo baby nappies size 4, 58 nappies', name_fr = 'Couches bébé Pampers Jumbo taille 4, 58 couches' where id = 'pos-2355' and name_en is null;
-- pos-2361 | حفاضات اطفال بامبرز بانتس مقاس 5 * 58ق
update public.products set name_en = 'Pampers pants baby nappies size 5, 58 nappies', name_fr = 'Couches-culottes Pampers bébé taille 5, 58 couches' where id = 'pos-2361' and name_en is null;
-- pos-3710 | حفاضات اطفال بيبي جوي بانتس مقاس 6 - 46ق
update public.products set name_en = 'BabyJoy pants baby nappies size 6, 46 nappies', name_fr = 'Couches-culottes BabyJoy bébé taille 6, 46 couches' where id = 'pos-3710' and name_en is null;
-- pos-3711 | حفاضات اطفال بيبي جوي بانتس مقاس 5 - 52ق
update public.products set name_en = 'BabyJoy pants baby nappies size 5, 52 nappies', name_fr = 'Couches-culottes BabyJoy bébé taille 5, 52 couches' where id = 'pos-3711' and name_en is null;
-- pos-4011 | حفاضات اطفال بيبي جوي مقاس 3 - 58ق
update public.products set name_en = 'BabyJoy baby nappies size 3, 58 nappies', name_fr = 'Couches bébé BabyJoy taille 3, 58 couches' where id = 'pos-4011' and name_en is null;
-- pos-4214 | حفاضات أطفال مولفيكس مقاس 5 58 ق
update public.products set name_en = 'Molfix baby nappies size 5, 58 nappies', name_fr = 'Couches bébé Molfix taille 5, 58 couches' where id = 'pos-4214' and name_en is null;
-- pos-4215 | حفاضات أطفال مولفيكس مقاس 4 58 ق
update public.products set name_en = 'Molfix baby nappies size 4, 58 nappies', name_fr = 'Couches bébé Molfix taille 4, 58 couches' where id = 'pos-4215' and name_en is null;
-- pos-5427 | حفاضات أطفال مولفيكس مقاس 3 58 ق
update public.products set name_en = 'Molfix baby nappies size 3, 58 nappies', name_fr = 'Couches bébé Molfix taille 3, 58 couches' where id = 'pos-5427' and name_en is null;
-- pos-5428 | حفاضات أطفال مولفيكس بانتس مقاس 4 56 ق
update public.products set name_en = 'Molfix pants baby nappies size 4, 56 nappies', name_fr = 'Couches-culottes Molfix bébé taille 4, 56 couches' where id = 'pos-5428' and name_en is null;
-- pos-5429 | حفاضات أطفال مولفيكس بانتس مقاس 5 56 ق
update public.products set name_en = 'Molfix pants baby nappies size 5, 56 nappies', name_fr = 'Couches-culottes Molfix bébé taille 5, 56 couches' where id = 'pos-5429' and name_en is null;
-- pos-6195 | حفاضات أطفال مولفيكس مقاس 2 صغير 60 ق
update public.products set name_en = 'Molfix baby nappies size 2 small, 60 nappies', name_fr = 'Couches bébé Molfix taille 2 petit, 60 couches' where id = 'pos-6195' and name_en is null;
-- pos-6196 | حفاضات أطفال مولفيكس بانتس مقاس 6 46 ق
update public.products set name_en = 'Molfix pants baby nappies size 6, 46 nappies', name_fr = 'Couches-culottes Molfix bébé taille 6, 46 couches' where id = 'pos-6196' and name_en is null;
-- pos-6197 | حفاضات أطفال مولفيكس مقاس 6 48 ق
update public.products set name_en = 'Molfix baby nappies size 6, 48 nappies', name_fr = 'Couches bébé Molfix taille 6, 48 couches' where id = 'pos-6197' and name_en is null;
-- pos-6512 | حفاضات موني مقاس 4 كبير 40ق
update public.products set name_en = 'Mouny nappies size 4 large, 40 nappies', name_fr = 'Couches Mouny taille 4 grand, 40 couches' where id = 'pos-6512' and name_en is null;
-- pos-6513 | حفاضات موني مقاس 5 كبير جدا 40ق
update public.products set name_en = 'Mouny nappies size 5 extra large, 40 nappies', name_fr = 'Couches Mouny taille 5 très grand, 40 couches' where id = 'pos-6513' and name_en is null;
-- pos-6946 | حفاضات اطفال بامبرز بريميوم مقاس 1 * 60ق
update public.products set name_en = 'Pampers Premium baby nappies size 1, 60 nappies', name_fr = 'Couches bébé Pampers Premium taille 1, 60 couches' where id = 'pos-6946' and name_en is null;
-- pos-7440 | حفاضات أطفال مولفيكس بانتس مقاس 3 56ق
update public.products set name_en = 'Molfix pants baby nappies size 3, 56 nappies', name_fr = 'Couches-culottes Molfix bébé taille 3, 56 couches' where id = 'pos-7440' and name_en is null;
-- pos-8571 | حفاضات أطفال مولفيكس مولفيكس مقاس1 60ق
update public.products set name_en = 'Molfix baby nappies size 1, 60 nappies', name_fr = 'Couches bébé Molfix taille 1, 60 couches' where id = 'pos-8571' and name_en is null;
