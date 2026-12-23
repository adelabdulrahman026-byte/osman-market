-- 20270101_catalogue_shape.sql
--
-- Four changes the owner asked for, in his words:
--   «فيه قسم اسمه مزارع ما ده مزارع دينا … ما توزعهم في الاقسام بتاعتهم ومزارع
--    دينا حطها في ماركات»
--   «واللحوم خليه لحوم مجمده والفراخ برضو»
--   «وفاكر لحوم هاني ارفعها علي الابليكيشن في لحوم بلدي»
--
-- 1. «مزارع دينا» is a brand, not a department. Its 13 products are 9 juices
--    and 4 cheeses, so they go to the departments they belong to and the
--    category goes away. The brand already exists (osm-b-07).
-- 2. The meat and chicken departments carry processed and frozen lines, so
--    their names say so.
-- 3. «لحوم بلدي» does not exist and Hany's fresh meat needs it.
--
-- Every statement is guarded, so a second run changes nothing.

-- ── 1. مزارع دينا: products to their own departments, then the brand ────────

-- Juices → عصائر
update public.products
   set category_id = 'pos-cat-a39c4557db'
 where category_id = 'pos-cat-1bcf6ec541'
   and (name like '%عصير%' or name like '%عصائر%');

-- Everything left in that category is cheese → جبن
update public.products
   set category_id = 'pos-cat-47ae940967'
 where category_id = 'pos-cat-1bcf6ec541'
   and (name like '%جبن%');

-- The brand they all belong to
update public.products
   set brand_id = 'osm-b-07'
 where (category_id in ('pos-cat-a39c4557db', 'pos-cat-47ae940967'))
   and name like '%مزارع دينا%'
   and (brand_id is null or brand_id = '');

-- The category itself goes, but only once nothing points at it any more.
delete from public.categories c
 where c.id = 'pos-cat-1bcf6ec541'
   and not exists (select 1 from public.products p where p.category_id = c.id);

-- ── 2. the frozen distinction in the department name ───────────────────────

update public.categories set name = 'لحوم مجمدة' where id = 'pos-cat-d1b03f82ec';
update public.categories set name = 'فراخ مجمدة' where id = 'pos-cat-6933d5a6a5';

-- The names changed, so the searchable copy has to change with them.
update public.categories
   set name_norm = public.arabic_norm(name)
 where id in ('pos-cat-d1b03f82ec', 'pos-cat-6933d5a6a5');

-- ── 3. a department for fresh local meat ──────────────────────────────────

insert into public.categories (id, name)
select 'pos-cat-baladi', 'لحوم بلدي'
 where not exists (
   select 1 from public.categories where name in ('لحوم بلدي', 'لحوم بلدى')
 );

-- What the run should leave behind: the three departments, and no مزارع دينا.
select id, name from public.categories
 where id in ('pos-cat-baladi', 'pos-cat-d1b03f82ec', 'pos-cat-6933d5a6a5',
              'pos-cat-1bcf6ec541')
 order by id;
