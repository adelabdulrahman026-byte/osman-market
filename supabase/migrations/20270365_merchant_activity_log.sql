-- 20270365 — سجل الحركة في تطبيق التاجر
--
-- كل حركة في التطبيق بتتكتب هنا باسم الحساب اللي عملها: تأكيد طلب، تعديل
-- منتج أو سعر، تغيير صلاحية، تغيير سعر النقاط أو رسوم طريقة دفع، كوبون،
-- خصم. الشاشة بتقرا من هنا مجمّعة بالأيام، وتفاصيل الطلب بتقرا آخر حركة
-- عليه عشان تعرف مين كان شايله.
--
-- الجدول بيكتب فيه التاجر المالك والموظف المسجّل، والقراءة ليهم بس.
-- آمن لو اتشغل أكتر من مرة.

create table if not exists public.merchant_activity (
  id uuid primary key default gen_random_uuid(),
  actor_id uuid,
  actor_name text not null default '',
  actor_role text not null default '',
  action text not null,
  entity text not null,
  entity_id text,
  entity_label text not null default '',
  details text not null default '',
  amount_before numeric,
  amount_after numeric,
  created_at timestamptz not null default now()
);

comment on table public.merchant_activity is
  'سجل حركة تطبيق التاجر: مين عمل إيه، على أنهي حاجة، وامتى';
comment on column public.merchant_activity.action is
  'نوع الحركة: order.confirm, order.status, product.edit, product.price, staff.permission, settings.points, settings.fee, coupon.save, discount.save …';
comment on column public.merchant_activity.entity_label is
  'اسم الحاجة وقت الحركة: «كرتونة لبن جهينة ١ لتر» أو «OSM-1042»';
comment on column public.merchant_activity.details is
  'تفصيل بالعربي للحركة: «من ٤٥ لـ ٤٠ ج.م»';

create index if not exists merchant_activity_created_idx
  on public.merchant_activity (created_at desc);
create index if not exists merchant_activity_entity_idx
  on public.merchant_activity (entity, entity_id);

alter table public.merchant_activity enable row level security;

-- مين يقدر يستخدم السجل: المالك (بروفايله merchant أو admin) أو موظف
-- مسجّل ونشط. الشرط بيتقرا من الجداول بنفس الطريقة اللي باقي سياسات
-- التاجر بتستخدمها، فمفيش لفّة.
drop policy if exists merchant_activity_shop_read on public.merchant_activity;
create policy merchant_activity_shop_read on public.merchant_activity
  for select to authenticated
  using (
    exists (select 1 from public.profiles p
             where p.id = auth.uid() and p.role in ('merchant', 'admin'))
    or exists (select 1 from public.merchant_staff s
                where s.user_id = auth.uid() and coalesce(s.active, true))
  );

-- الكتابة: الحساب بيكتب باسم نفسه بس — مفيش حساب يزوّر حركة على حساب حد.
drop policy if exists merchant_activity_shop_insert on public.merchant_activity;
create policy merchant_activity_shop_insert on public.merchant_activity
  for insert to authenticated
  with check (
    actor_id = auth.uid()
    and (
      exists (select 1 from public.profiles p
               where p.id = auth.uid() and p.role in ('merchant', 'admin'))
      or exists (select 1 from public.merchant_staff s
                  where s.user_id = auth.uid() and coalesce(s.active, true))
    )
  );

-- مفيش تعديل ولا مسح: السجل بيتكتب مرة ويفضل.
grant select, insert on public.merchant_activity to authenticated;
revoke update, delete on public.merchant_activity from authenticated, anon;
