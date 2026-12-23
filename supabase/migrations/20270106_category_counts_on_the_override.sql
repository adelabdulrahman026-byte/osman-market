-- 20270106_category_counts_on_the_override.sql
--
-- A product's department is coalesce(category_override, category_id), and the
-- counts behind the category row have to agree with that. The join the app
-- used before (products!inner(count) on category_id) counts a moved product
-- under the till's group, so «عصائر» stayed 9 short while «مزارع دينا» kept
-- counting 13.
--
-- One function, so the app has one place to ask and no view to keep in step.
-- Hidden departments are left out: they are not offered to the customer.
--
-- Safe to re-run.

create or replace function public.category_active_counts()
returns table (category_id text, total integer)
language sql
stable
security definer
set search_path = public
as $$
  select coalesce(nullif(btrim(p.category_override), ''), p.category_id) as category_id,
         count(*)::int as total
    from public.products p
   where p.is_active is not false
   group by 1
  having coalesce(nullif(btrim(p.category_override), ''), p.category_id) is not null;
$$;

revoke all on function public.category_active_counts() from public, anon;
grant execute on function public.category_active_counts() to anon, authenticated;

comment on function public.category_active_counts() is
  'Active products per department, counted on the department the app shows (category_override when set). The category row reads this.';

-- The server search needs no change: it returns ids and names and never a
-- category, so the app resolves each hit's department through
-- coalesce(category_override, category_id) the same way the grid does.

-- What a run should leave behind: the counts for the departments that matter
-- to the Dina Farms move, and the function names.
select category_id, total from public.category_active_counts()
 where category_id in ('pos-cat-1bcf6ec541', 'pos-cat-a39c4557db', 'pos-cat-47ae940967')
 order by category_id;
