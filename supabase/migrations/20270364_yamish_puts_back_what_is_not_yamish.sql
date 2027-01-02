-- 20270364_yamish_puts_back_what_is_not_yamish.sql
--
-- «ياميش» held 74 rows, and 30 of them were never ياميش: coffee, chocolate,
-- protein bars, hand wash, sausage, cake, oils. Nothing here was deleted and
-- no price was touched — each row keeps its own category_id and gets a
-- category_override that names the department it belongs to, which is the same
-- rule the app reads everywhere (coalesce(category_override, category_id)).
--
-- Where they came from: the cashier's own categories. The POS import aliases
-- two of its groups onto «ياميش» (pos_cat_alias: pos-cat-9886f6518f and
-- pos-cat-abbfb03861), so anything the shop filed under either group arrived
-- here. The app has no rule that files a product by its name — the name
-- batches only wrote name_en / name_fr — so this is not a matching bug on our
-- side, and it will not re-appear by itself; the alias is the thing to look at
-- with the shop.
--
-- Every statement carries the live Arabic name it was built from.
--
-- Safe to re-run.

-- ── العناية والتنظيف ──────────────────────────────────────────────────────
-- pos-18211 | هاند ووش لوكس نقاء نعناع و زيت اللوز 500 مللى
update public.products set category_override = 'pos-cat-bfd76cca3e' where id = 'pos-18211';
-- pos-17789 | هاند ووش 500 ملل خصم 10% لوكس نقاء النعناع وزيت اللوز
update public.products set category_override = 'pos-cat-bfd76cca3e' where id = 'pos-17789';
-- pos-19156 | هاند ووش 500 ملل لوكس برائحة الورد وزيت اللوز
update public.products set category_override = 'pos-cat-bfd76cca3e' where id = 'pos-19156';
-- pos-16298 | زيت جينسينج لوزالين 30 ملل
update public.products set category_override = 'pos-cat-0477eacd14' where id = 'pos-16298';

-- ── الزيوت ────────────────────────────────────────────────────────────────
-- pos-8471 | لوز حلو زيت طبيعي
update public.products set category_override = 'pos-cat-oils2' where id = 'pos-8471';
-- pos-12329 | لوز مر زيت
update public.products set category_override = 'pos-cat-oils2' where id = 'pos-12329';
-- pos-13993 | نخاع زيت بالوزن
update public.products set category_override = 'pos-cat-oils2' where id = 'pos-13993';

-- ── الشوكولاتة ────────────────────────────────────────────────────────────
-- pos-20280 | سى دى ام بندق كادبوري 36 جم
update public.products set category_override = 'pos-cat-d7dd44f768' where id = 'pos-20280';
-- pos-20177 | شوكلاته ميلكا بندق 100 جم
update public.products set category_override = 'pos-cat-d7dd44f768' where id = 'pos-20177';
-- pos-18465 | بندق جالاكسى 30 جم
update public.products set category_override = 'pos-cat-d7dd44f768' where id = 'pos-18465';
-- pos-19939 | شوكلاته بندق دانيت 50 جم
update public.products set category_override = 'pos-cat-d7dd44f768' where id = 'pos-19939';

-- ── البسكويت ──────────────────────────────────────────────────────────────
-- pos-17856 | بومب تودو بندق
update public.products set category_override = 'pos-cat-cf40817c4d' where id = 'pos-17856';
-- pos-19776 | تويست مولتو شوكلاته وبندق ب 25 ج
update public.products set category_override = 'pos-cat-cf40817c4d' where id = 'pos-19776';
-- pos-16175 | مينيز ديجيستف شوفان وزبيب
update public.products set category_override = 'pos-cat-cf40817c4d' where id = 'pos-16175';

-- ── الحلويات والمخبوزات ───────────────────────────────────────────────────
-- pos-18522 | طبق احمد حسنين كنافه سيجار بندق
update public.products set category_override = 'pos-cat-56f857e052' where id = 'pos-18522';
-- pos-17215 | طبق احمد حسنين بسبوسه لوز
update public.products set category_override = 'pos-cat-56f857e052' where id = 'pos-17215';
-- pos-10820 | كب كيك لوزين شيكولاته
update public.products set category_override = 'pos-cat-6222a356b3' where id = 'pos-10820';
-- pos-10870 | كب كيك لوزين فانيلا
update public.products set category_override = 'pos-cat-6222a356b3' where id = 'pos-10870';

-- ── السناكس ───────────────────────────────────────────────────────────────
-- pos-17482 | بروتين بار ابو عوف لوز
update public.products set category_override = 'pos-cat-266cfc4e46' where id = 'pos-17482';
-- pos-19300 | بروتين بار ابو عوف موز وكاجو .
update public.products set category_override = 'pos-cat-266cfc4e46' where id = 'pos-19300';
-- pos-20061 | بروتين بار زيرو بندق 70 جم
update public.products set category_override = 'pos-cat-266cfc4e46' where id = 'pos-20061';

-- ── المشروبات ─────────────────────────────────────────────────────────────
-- pos-9871 | ايس كوفى مستر براون 240 جم بندق
update public.products set category_override = 'pos-cat-546585552c' where id = 'pos-9871';
-- pos-9709 | كابيتشينو بونجورنو بندق 14 جم
update public.products set category_override = 'pos-cat-2bed6df443' where id = 'pos-9709';
-- pos-7832 | لوزة كركديه
update public.products set category_override = 'pos-cat-711c913544' where id = 'pos-7832';
-- osm-7832 | كركديه لوزة
update public.products set category_override = 'pos-cat-711c913544' where id = 'osm-7832';
-- osm-7897 | خروب مجروش
update public.products set category_override = 'pos-cat-711c913544' where id = 'osm-7897';
-- osm-7917 | سوبيا عثمان
update public.products set category_override = 'pos-cat-711c913544' where id = 'osm-7917';

-- ── العطارة واللحوم والسبريد ──────────────────────────────────────────────
-- pos-13615 | سيليوم قشور
update public.products set category_override = 'pos-cat-9f853a4a9a' where id = 'pos-13615';
-- pos-20115 | بالوزن سوسيس
update public.products set category_override = 'pos-cat-baladi' where id = 'pos-20115';
-- pos-16757 | بندق سبريد بلبن 180 جم
update public.products set category_override = 'pos-cat-595004107b' where id = 'pos-16757';
