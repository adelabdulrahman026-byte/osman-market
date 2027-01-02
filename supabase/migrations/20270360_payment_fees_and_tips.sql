-- 20270360 — رسوم طرق الدفع والإكرامية
--
-- رسوم الدفع: لكل طريقة رسوم يحددها التاجر (نسبة أو مبلغ ثابت). الطريقة
-- اللي ملهاش صف أو الصف بتاعها متوقف = مفيش رسوم ومفيش أي حاجة بتتعرض.
--
-- الإكرامية: جزء من إجمالي الطلب، بتتحصل بنفس طريقة الدفع. الكاش بياخده
-- الطيار في إيده، والأونلاين الفرع بيحاسبه عليه. عشان كده الإكرامية بتتخزن
-- على الطلب نفسه (orders.tip_egp) وبتتقري من هناك في حسابات الطيار —
-- مفيش صف تاني يتكتب وممكن يختلف مع الوقت.
--
-- الإجمالي على السيرفر بيتحسب من الأجزاء (مش من رقم جاي من التطبيق):
--   total = subtotal - discount + vat_added + delivery_fee + tip + payment_fee
-- فمستحيل يبعت التطبيق إجمالي مش مطابق، وبيموب بيتحاسب على نفس الرقم.
--
-- آمن لو اتشغل أكتر من مرة.

-- ── ١. الأعمدة على الطلب ──────────────────────────────────────────────────
alter table public.orders
  add column if not exists tip_egp numeric(10, 2) not null default 0;
alter table public.orders
  add column if not exists payment_fee_egp numeric(10, 2) not null default 0;

do $$
begin
  if not exists (select 1 from pg_constraint where conname = 'orders_tip_range') then
    alter table public.orders
      add constraint orders_tip_range check (tip_egp >= 0 and tip_egp <= 100);
  end if;
  if not exists (select 1 from pg_constraint where conname = 'orders_payment_fee_non_negative') then
    alter table public.orders
      add constraint orders_payment_fee_non_negative check (payment_fee_egp >= 0);
  end if;
end;
$$;

comment on column public.orders.tip_egp is
  'إكرامية الطيار — جزء من إجمالي الطلب، بتتحصل بنفس طريقة الدفع';
comment on column public.orders.payment_fee_egp is
  'رسوم طريقة الدفع اللي اتضافت على الطلب';

-- ── ٢. جدول رسوم طرق الدفع ────────────────────────────────────────────────
create table if not exists public.payment_fee_settings (
  method text primary key,
  kind text not null check (kind in ('percent', 'fixed')),
  value numeric(10, 2) not null default 0 check (value >= 0),
  active boolean not null default false,
  updated_at timestamptz not null default now()
);

alter table public.payment_fee_settings enable row level security;

drop policy if exists payment_fee_settings_read_all on public.payment_fee_settings;
create policy payment_fee_settings_read_all on public.payment_fee_settings
  for select using (true);

drop policy if exists payment_fee_settings_merchant_write on public.payment_fee_settings;
create policy payment_fee_settings_merchant_write on public.payment_fee_settings
  for all to authenticated
  using (exists (
    select 1 from public.profiles p
     where p.id = auth.uid() and p.role in ('merchant', 'admin')))
  with check (exists (
    select 1 from public.profiles p
     where p.id = auth.uid() and p.role in ('merchant', 'admin')));

grant select on public.payment_fee_settings to anon, authenticated;
grant insert, update, delete on public.payment_fee_settings to authenticated;

-- صفوف البداية: كل الطرق موجودة ومتوقفة، فمفيش رسوم لحد ما التاجر يشغّلها.
insert into public.payment_fee_settings (method, kind, value, active)
values ('cash', 'fixed', 0, false),
       ('card', 'percent', 0, false),
       ('wallet', 'percent', 0, false),
       ('osmanPay', 'fixed', 0, false)
on conflict (method) do nothing;

-- ── ٣. حساب الرسوم ────────────────────────────────────────────────────────
create or replace function public.payment_fee_for(p_method text, p_base numeric)
returns numeric
language sql
stable
set search_path = public
as $$
  select coalesce((
    select case
             when f.kind = 'percent' then round(coalesce(p_base, 0) * f.value / 100.0, 2)
             when f.kind = 'fixed' then round(f.value, 2)
             else 0
           end
      from public.payment_fee_settings f
     where f.method = p_method
       and f.active
  ), 0)
$$;

-- ── ٤. الإجمالي بيتحسب على السيرفر ────────────────────────────────────────
create or replace function public.orders_compute_fee_and_total()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  new.tip_egp := greatest(0, least(coalesce(new.tip_egp, 0), 100));
  new.payment_fee_egp := public.payment_fee_for(
    new.payment_method,
    coalesce(new.subtotal, 0) - coalesce(new.discount, 0)
      + coalesce(new.vat_added, 0) + coalesce(new.delivery_fee, 0)
  );
  new.total := coalesce(new.subtotal, 0)
             - coalesce(new.discount, 0)
             + coalesce(new.vat_added, 0)
             + coalesce(new.delivery_fee, 0)
             + coalesce(new.tip_egp, 0)
             + coalesce(new.payment_fee_egp, 0);
  return new;
end;
$$;

drop trigger if exists orders_compute_fee_and_total on public.orders;
create trigger orders_compute_fee_and_total
  before insert or update on public.orders
  for each row
  execute function public.orders_compute_fee_and_total();

-- ── ٥. إكراميات الطيارين (قراءة فقط، من الطلبات نفسها) ────────────────────
create or replace view public.driver_tips as
select
  coalesce(o.driver_id, (
    select ol.driver_id from public.order_lines ol
     where ol.order_id = o.id and ol.driver_id is not null
     limit 1)) as driver_id,
  o.id as order_id,
  o.code as order_code,
  o.tip_egp as amount_egp,
  o.driver_name,
  o.payment_method,
  o.created_at,
  o.delivered_at
from public.orders o
where o.tip_egp > 0
  and o.status = 'delivered';

grant select on public.driver_tips to authenticated;

comment on view public.driver_tips is
  'إكراميات كل طيار: العدد والإجمالي والتفصيل — من الطلبات، مش صفوف مكررة';
