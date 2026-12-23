-- 20270108_tuna_department.sql
--
-- «تونه انت حططتها في لحوم لا تونه كلها في قسم لوحده»
--
-- There is already a tuna department - «تونة وأسماك معلبة» (pos-cat-1e0d4f3120)
-- with 30 rows in it. The 21 active tuna tins he saw were in «لحوم - أسماك»
-- (pos-cat-3d07c60ef0). So this moves those 21 into the department that
-- exists; it does not create a second one.
--
-- The move goes on category_override, never category_id: the till rewrites
-- category_id on every item sync and would put them straight back.
--
-- Two guards: a row keeps a department someone chose by hand (override already
-- set), and a row that has since left «لحوم - أسماك» is left alone.
--
-- This file needs products.category_override to exist. If it is run before
-- that column lands it stops with a clear message instead of moving anything.

do $$
begin
  if not exists (
    select 1 from information_schema.columns
     where table_schema = 'public'
       and table_name = 'products'
       and column_name = 'category_override'
  ) then
    raise exception
      'products.category_override does not exist yet - apply the override column before 20270108';
  end if;
end $$;

update public.products set category_override = 'pos-cat-1e0d4f3120' where id = 'pos-4775' and category_id = 'pos-cat-3d07c60ef0' and (category_override is null or btrim(category_override) = '');
update public.products set category_override = 'pos-cat-1e0d4f3120' where id = 'pos-4769' and category_id = 'pos-cat-3d07c60ef0' and (category_override is null or btrim(category_override) = '');
update public.products set category_override = 'pos-cat-1e0d4f3120' where id = 'pos-4771' and category_id = 'pos-cat-3d07c60ef0' and (category_override is null or btrim(category_override) = '');
update public.products set category_override = 'pos-cat-1e0d4f3120' where id = 'pos-6394' and category_id = 'pos-cat-3d07c60ef0' and (category_override is null or btrim(category_override) = '');
update public.products set category_override = 'pos-cat-1e0d4f3120' where id = 'pos-1050' and category_id = 'pos-cat-3d07c60ef0' and (category_override is null or btrim(category_override) = '');
update public.products set category_override = 'pos-cat-1e0d4f3120' where id = 'pos-5289' and category_id = 'pos-cat-3d07c60ef0' and (category_override is null or btrim(category_override) = '');
update public.products set category_override = 'pos-cat-1e0d4f3120' where id = 'pos-5305' and category_id = 'pos-cat-3d07c60ef0' and (category_override is null or btrim(category_override) = '');
update public.products set category_override = 'pos-cat-1e0d4f3120' where id = 'pos-1051' and category_id = 'pos-cat-3d07c60ef0' and (category_override is null or btrim(category_override) = '');
update public.products set category_override = 'pos-cat-1e0d4f3120' where id = 'pos-1056' and category_id = 'pos-cat-3d07c60ef0' and (category_override is null or btrim(category_override) = '');
update public.products set category_override = 'pos-cat-1e0d4f3120' where id = 'pos-5854' and category_id = 'pos-cat-3d07c60ef0' and (category_override is null or btrim(category_override) = '');
update public.products set category_override = 'pos-cat-1e0d4f3120' where id = 'pos-5855' and category_id = 'pos-cat-3d07c60ef0' and (category_override is null or btrim(category_override) = '');
update public.products set category_override = 'pos-cat-1e0d4f3120' where id = 'pos-1052' and category_id = 'pos-cat-3d07c60ef0' and (category_override is null or btrim(category_override) = '');
update public.products set category_override = 'pos-cat-1e0d4f3120' where id = 'pos-1055' and category_id = 'pos-cat-3d07c60ef0' and (category_override is null or btrim(category_override) = '');
update public.products set category_override = 'pos-cat-1e0d4f3120' where id = 'pos-1048' and category_id = 'pos-cat-3d07c60ef0' and (category_override is null or btrim(category_override) = '');
update public.products set category_override = 'pos-cat-1e0d4f3120' where id = 'pos-1054' and category_id = 'pos-cat-3d07c60ef0' and (category_override is null or btrim(category_override) = '');
update public.products set category_override = 'pos-cat-1e0d4f3120' where id = 'pos-5853' and category_id = 'pos-cat-3d07c60ef0' and (category_override is null or btrim(category_override) = '');
update public.products set category_override = 'pos-cat-1e0d4f3120' where id = 'pos-1053' and category_id = 'pos-cat-3d07c60ef0' and (category_override is null or btrim(category_override) = '');
update public.products set category_override = 'pos-cat-1e0d4f3120' where id = 'pos-4939' and category_id = 'pos-cat-3d07c60ef0' and (category_override is null or btrim(category_override) = '');
update public.products set category_override = 'pos-cat-1e0d4f3120' where id = 'pos-4774' and category_id = 'pos-cat-3d07c60ef0' and (category_override is null or btrim(category_override) = '');
update public.products set category_override = 'pos-cat-1e0d4f3120' where id = 'pos-4772' and category_id = 'pos-cat-3d07c60ef0' and (category_override is null or btrim(category_override) = '');
update public.products set category_override = 'pos-cat-1e0d4f3120' where id = 'pos-4773' and category_id = 'pos-cat-3d07c60ef0' and (category_override is null or btrim(category_override) = '');

-- What a run should leave behind: nothing tuna left in «لحوم - أسماك», and the
-- tuna department holding them all.
select category_id, count(*) as tuna_rows
  from public.products
 where name ~ 'تونة|تونه|تونا'
   and name not like '%زيتون%'
 group by 1
 order by 1;
