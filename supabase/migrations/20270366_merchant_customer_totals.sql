-- 20270366 — إجمالي معاملات كل عميل في فترة
--
-- شاشة العملاء في تطبيق التاجر: التاجر يختار من تاريخ لتاريخ، ويشوف كل عميل
-- وعدد طلباته وإجمالي اللي صرفه في الفترة دي، وبعدها يفتح العميل يشوف
-- معاملاته هو بس. الحساب على السيرفر مش على الموبايل، عشان الأرقام تفضل
-- صح مهما كان عدد الطلبات ومهما كان الجهاز.
--
-- الأوردرات الملغية مش محسوبة. الدالة للمالك والموظف النشط بس.
-- آمن لو اتشغلت أكتر من مرة.

create or replace function public.merchant_customer_totals(
  p_from timestamptz,
  p_to timestamptz
)
returns table (
  customer_id uuid,
  customer_name text,
  customer_phone text,
  orders_count bigint,
  total_spent numeric,
  last_order_at timestamptz
)
language sql
stable
security definer
set search_path = public
as $$
  select o.user_id,
         coalesce(p.name, ''),
         coalesce(p.phone, ''),
         count(*)::bigint,
         coalesce(sum(o.total), 0),
         max(o.created_at)
    from public.orders o
    left join public.profiles p on p.id = o.user_id
   where o.created_at >= p_from
     and o.created_at < p_to
     and coalesce(o.status, '') <> 'cancelled'
     and (
       exists (select 1 from public.profiles me
                where me.id = auth.uid() and me.role in ('merchant', 'admin'))
       or exists (select 1 from public.merchant_staff s
                   where s.user_id = auth.uid() and coalesce(s.active, true))
     )
   group by o.user_id, p.name, p.phone
   order by 5 desc;
$$;

comment on function public.merchant_customer_totals(timestamptz, timestamptz) is
  'إجمالي معاملات كل عميل في فترة للتاجر: عدد الطلبات والمبلغ وآخر طلب';

grant execute on function public.merchant_customer_totals(timestamptz, timestamptz)
  to authenticated;
