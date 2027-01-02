-- 20270370_invoices_shifts_dispatch.sql
--
-- الفواتير والشيفتات ونظام التوزيع.
--
-- ١) بيانات المحل اللي بتطبع على الفاتورة، والرسالة اللي تحتها («رمضان كريم»).
-- ٢) جدول الشيفتات: الكاشير بيفتح شيفت بنقدية أولية بيده، وبيتقفل بفاتورة
--    تقفيل شيفت فيها النقدية المعدودة والمورّدة للخزنة.
-- ٣) كل طلب بيتسجل على الشيفت وعلى الكاشير اللي أكده، عشان الفاتورة وسجل
--    الفواتير وحركات الموظفين يعرفوا الشيفت والكاشير.
-- ٤) نظام التوزيع: ١ = المحل يبعت الطلب للكابتن، ٢ = الطلب يظهر لكل الكباتن
--    وأول واحد يقبله ياخده.
--
-- كله إضافي: أعمدة جديدة nullable وجدول جديد. مفيش عمود بيتشال ولا بيتغيّر
-- اسمه، ومفيش سلوك قديم بيتغيّر لما الإعداد مش موجود (الكود بيفترض ١).

-- ١) بيانات الفاتورة — نص حر، والفاضي معناه إن الكود بيستخدم الافتراضي.
alter table public.store_settings
  add column if not exists invoice_phone text,
  add column if not exists invoice_address text,
  add column if not exists invoice_footer text,
  add column if not exists invoice_note text;

comment on column public.store_settings.invoice_phone is
  'رقم خدمة العملاء المطبوع على الفاتورة';
comment on column public.store_settings.invoice_address is
  'عنوان المحل المطبوع على الفاتورة';
comment on column public.store_settings.invoice_footer is
  'سطر آخر الفاتورة';
comment on column public.store_settings.invoice_note is
  'رسالة تحت الفاتورة يكتبها المحل بنفسه، زي «رمضان كريم»';

-- ٢) الشيفتات.
create table if not exists public.store_shifts (
  id uuid primary key default gen_random_uuid(),
  cashier_id uuid references public.profiles(id) on delete set null,
  opened_at timestamptz not null default now(),
  closed_at timestamptz,
  opening_cash numeric(12,2) not null default 0,
  counted_cash numeric(12,2),
  handed_cash numeric(12,2),
  note text,
  created_at timestamptz not null default now()
);

comment on table public.store_shifts is
  'شيفت الكاشير: من الفتح بنقدية أولية لحد التقفيل بفاتورة تقفيل شيفت';

create index if not exists store_shifts_opened_idx
  on public.store_shifts (opened_at desc);
create index if not exists store_shifts_cashier_idx
  on public.store_shifts (cashier_id, opened_at desc);

alter table public.store_shifts enable row level security;

-- القراءة: المالك (merchant/admin) أو موظف نشط — نفس شرط باقي جداول التاجر.
drop policy if exists store_shifts_shop_read on public.store_shifts;
create policy store_shifts_shop_read on public.store_shifts
  for select to authenticated
  using (
    exists (select 1 from public.profiles p
             where p.id = auth.uid() and p.role in ('merchant', 'admin'))
    or exists (select 1 from public.merchant_staff s
                where s.user_id = auth.uid() and coalesce(s.active, true))
  );

-- الفتح: الحساب بيفتح باسم نفسه بس.
drop policy if exists store_shifts_shop_insert on public.store_shifts;
create policy store_shifts_shop_insert on public.store_shifts
  for insert to authenticated
  with check (
    (cashier_id is null or cashier_id = auth.uid())
    and (
      exists (select 1 from public.profiles p
               where p.id = auth.uid() and p.role in ('merchant', 'admin'))
      or exists (select 1 from public.merchant_staff s
                  where s.user_id = auth.uid() and coalesce(s.active, true))
    )
  );

-- التقفيل: تحديث الشيفت المفتوح بالنقدية المعدودة.
drop policy if exists store_shifts_shop_update on public.store_shifts;
create policy store_shifts_shop_update on public.store_shifts
  for update to authenticated
  using (
    exists (select 1 from public.profiles p
             where p.id = auth.uid() and p.role in ('merchant', 'admin'))
    or exists (select 1 from public.merchant_staff s
                where s.user_id = auth.uid() and coalesce(s.active, true))
  )
  with check (
    exists (select 1 from public.profiles p
             where p.id = auth.uid() and p.role in ('merchant', 'admin'))
    or exists (select 1 from public.merchant_staff s
                where s.user_id = auth.uid() and coalesce(s.active, true))
  );

grant select, insert, update on public.store_shifts to authenticated;

-- ٣) الطلب على الشيفت والكاشير.
alter table public.orders
  add column if not exists shift_id uuid
    references public.store_shifts(id) on delete set null,
  add column if not exists confirmed_by uuid
    references public.profiles(id) on delete set null;

create index if not exists orders_shift_idx on public.orders (shift_id);

comment on column public.orders.shift_id is
  'الشيفت اللي الطلب اتسجل عليه — منه سجل الفواتير وحركات الموظفين';
comment on column public.orders.confirmed_by is
  'الكاشير اللي أكد الطلب';

-- ٤) نظام التوزيع — افتراضي ١ (المحل يبعت للكابتن)، والكتابة مش بتلمس
-- إعداد موجود بالفعل.
insert into public.delivery_settings (key, value)
select 'dispatch_mode', '1'::jsonb
where not exists (
  select 1 from public.delivery_settings where key = 'dispatch_mode'
);

-- ٥) اسم الكاشير على الطلب — بيتكتب وقت التأكيد، عشان سجل الفواتير وحركات
-- الموظفين يورّوا الاسم من غير ما يعملوا join على profiles كل مرة.
alter table public.orders
  add column if not exists confirmed_by_name text;

comment on column public.orders.confirmed_by_name is
  'اسم الكاشير اللي أكد الطلب وقت التأكيد';

-- ٦) إرسال فاتورة الطلب للعميل: إشعار واحد لصاحب الطلب بس، بيفتح الفاتورة
-- نفسها في تطبيق العميل. المحل أو موظف شغّال بس اللي يقدر يبعته.
create or replace function public.merchant_send_invoice(p_order_id uuid)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_order public.orders%rowtype;
begin
  if not (
    exists (select 1 from public.profiles p
             where p.id = auth.uid() and p.role in ('merchant', 'admin'))
    or exists (select 1 from public.merchant_staff s
                where s.user_id = auth.uid() and coalesce(s.active, true))
  ) then
    return jsonb_build_object('ok', false, 'error', 'not_allowed');
  end if;

  select * into v_order from public.orders where id = p_order_id;
  if not found then
    return jsonb_build_object('ok', false, 'error', 'order_not_found');
  end if;
  if v_order.user_id is null then
    return jsonb_build_object('ok', false, 'error', 'no_customer');
  end if;

  insert into public.notifications (
    user_id, title, body, kind, order_id,
    destination_kind, destination_id
  ) values (
    v_order.user_id,
    'فاتورتك جاهزة 🧾',
    'فاتورة طلب ' || v_order.code || ' جاهزة — اضغط تشوفها وتنزّلها PDF.',
    -- النوع 'order' مسموح في notifications_kind_check، والوجهة 'invoice' هي
    -- اللي بتخلي التطبيق يفتح الفاتورة (destination_kind).
    'order',
    v_order.id,
    'invoice',
    v_order.id
  );

  return jsonb_build_object('ok', true, 'order', v_order.code);
end;
$$;

grant execute on function public.merchant_send_invoice(uuid) to authenticated;
