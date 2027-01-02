-- 20270359 — مواعيد المحل، الحد الأدنى للطلب، والطلبات المجدولة
--
-- المحل كان له مفتاح واحد (store_settings.is_open) ومفيش مواعيد ولا حد أدنى،
-- وتطبيق العميل مكانش بيقرا المفتاح ده أصلاً. الشغل هنا:
--
--   * الحد الأدنى للطلب: رقم في إعدادات المحل، بيتقرا في الشيك أوت.
--   * مواعيد الفتح والقفل: لكل يوم، بالتوقيت بتاع القاهرة، ومفتاح يدوي فوقها.
--   * الطلب والمحل مقفول: مسموح، بس بالدفع المسبق (بطاقة/محفظة). الكاش
--     مرفوض من السيرفر نفسه مش من الشاشة بس.
--   * الطلب بيتسجل مجدول (orders.scheduled_for) لوقت الفتح الجاي، ويتحرر
--     تلقائياً: بالكرون كل دقيقة، وأول ما تطبيق يفتح، وفوراً لو التاجر فتح
--     المحل بإيده قبل المواعيد.
--
-- آمن لو اتشغل أكتر من مرة.

-- ── ١. إعدادات المحل ──────────────────────────────────────────────────────
alter table public.store_settings
  add column if not exists min_order_egp numeric(10, 2) not null default 0;
alter table public.store_settings
  add column if not exists hours_enabled boolean not null default false;
alter table public.store_settings add column if not exists open_time time;
alter table public.store_settings add column if not exists close_time time;

comment on column public.store_settings.min_order_egp is
  'الحد الأدنى لإجمالي السلة — صفر يعني مفيش حد أدنى';
comment on column public.store_settings.hours_enabled is
  'لما يتشغّل، مواعيد store_hours هي اللي تحكم فتح المحل (مع المفتاح اليدوي is_open)';

-- ── ٢. مواعيد كل يوم ──────────────────────────────────────────────────────
create table if not exists public.store_hours (
  day smallint primary key check (day between 0 and 6),
  closed boolean not null default false,
  open_time time,
  close_time time
);

alter table public.store_hours enable row level security;

drop policy if exists store_hours_read_all on public.store_hours;
create policy store_hours_read_all on public.store_hours
  for select using (true);

drop policy if exists store_hours_merchant_write on public.store_hours;
create policy store_hours_merchant_write on public.store_hours
  for all to authenticated
  using (exists (
    select 1 from public.profiles p
     where p.id = auth.uid() and p.role in ('merchant', 'admin')))
  with check (exists (
    select 1 from public.profiles p
     where p.id = auth.uid() and p.role in ('merchant', 'admin')));

grant select on public.store_hours to anon, authenticated;
grant insert, update, delete on public.store_hours to authenticated;

-- ── ٣. الطلب المجدول ──────────────────────────────────────────────────────
alter table public.orders add column if not exists scheduled_for timestamptz;

comment on column public.orders.scheduled_for is
  'وقت تنفيذ الطلب لو اتعمل والمحل مقفول — فاضي يعني طلب عادي';

create index if not exists orders_scheduled_for_idx
  on public.orders (scheduled_for)
  where scheduled_for is not null;

-- ── ٤. المواعيد: هل المحل فاتح دلوقتي؟ وامتى يفتح؟ ───────────────────────
create or replace function public.store_hours_for_day(p_day smallint)
returns table (closed boolean, opens time, closes time)
language sql
stable
set search_path = public
as $$
  select coalesce(h.closed, false),
         coalesce(h.open_time, s.open_time, '09:00'::time),
         coalesce(h.close_time, s.close_time, '23:00'::time)
    from public.store_settings s
    left join public.store_hours h on h.day = p_day
   where s.id = 1
$$;

create or replace function public.store_open_now()
returns boolean
language plpgsql
stable
set search_path = public
as $$
declare
  v_settings public.store_settings;
  v_local timestamp;
  v_today smallint;
  v_yesterday smallint;
  v_now_time time;
  v_row record;
  v_yrow record;
begin
  select * into v_settings from public.store_settings where id = 1;
  if v_settings.id is null then
    return true;
  end if;
  -- المفتاح اليدوي بيقفل المحل مهما كانت المواعيد.
  if not coalesce(v_settings.is_open, true) then
    return false;
  end if;
  if not coalesce(v_settings.hours_enabled, false) then
    return true;
  end if;

  v_local := now() at time zone 'Africa/Cairo';
  v_now_time := v_local::time;
  v_today := extract(dow from v_local)::smallint;
  v_yesterday := ((v_today + 6) % 7)::smallint;

  select * into v_row from public.store_hours_for_day(v_today);
  if v_row.closed then
    return false;
  end if;
  -- يوم عادي: من الفتح للقفل.
  if v_row.closes > v_row.opens then
    return v_now_time >= v_row.opens and v_now_time < v_row.closes;
  end if;
  -- مواعيد بتعدي نص الليل: النهاردة بعد الفتح، أو لسه في نافذة امبارح.
  if v_now_time >= v_row.opens then
    return true;
  end if;
  select * into v_yrow from public.store_hours_for_day(v_yesterday);
  if not v_yrow.closed and v_yrow.closes <= v_yrow.opens then
    return v_now_time < v_yrow.closes;
  end if;
  return false;
end;
$$;

create or replace function public.store_next_open()
returns timestamptz
language plpgsql
stable
set search_path = public
as $$
declare
  v_settings public.store_settings;
  v_day smallint;
  v_date date;
  v_row record;
  v_try timestamptz;
  i integer;
begin
  select * into v_settings from public.store_settings where id = 1;
  if v_settings.id is null or not coalesce(v_settings.hours_enabled, false) then
    return now();
  end if;

  v_date := (now() at time zone 'Africa/Cairo')::date;
  for i in 0..7 loop
    v_day := extract(dow from (v_date + i))::smallint;
    select * into v_row from public.store_hours_for_day(v_day);
    if not v_row.closed then
      v_try := ((v_date + i)::timestamp + v_row.opens) at time zone 'Africa/Cairo';
      if v_try > now() then
        return v_try;
      end if;
    end if;
  end loop;
  -- مواعيد ملهاش فتح في الأسبوع الجاي: نرجع الوقت الحالي بدل ما نعلّق الطلب.
  return now();
end;
$$;

-- ── ٥. تحرير الطلبات المجدولة ─────────────────────────────────────────────
create or replace function public.release_scheduled_orders(p_all boolean default false)
returns integer
language plpgsql
security definer
set search_path = public
as $$
declare
  v_count integer := 0;
begin
  update public.orders
     set scheduled_for = null
   where scheduled_for is not null
     and status not in ('cancelled', 'delivered')
     and (p_all or scheduled_for <= now());
  get diagnostics v_count = row_count;
  return v_count;
end;
$$;

grant execute on function public.release_scheduled_orders(boolean)
  to authenticated;

-- ── ٦. عند إنشاء الطلب: جدولة لو المحل مقفول، ورفض الكاش ─────────────────
create or replace function public.orders_schedule_when_closed()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if new.scheduled_for is not null then
    return new;
  end if;
  if new.status = 'cancelled' then
    return new;
  end if;
  if public.store_open_now() then
    return new;
  end if;
  if new.payment_method = 'cash' then
    raise exception 'المحل مقفول دلوقتي — الدفع عند الاستلام مش متاح. اختار بطاقة أو محفظة.'
      using errcode = 'check_violation';
  end if;
  new.scheduled_for := public.store_next_open();
  return new;
end;
$$;

drop trigger if exists orders_schedule_when_closed on public.orders;
create trigger orders_schedule_when_closed
  before insert on public.orders
  for each row
  execute function public.orders_schedule_when_closed();

-- ── ٧. الفتح اليدوي قبل المواعيد يحرر المجدول فوراً ───────────────────────
create or replace function public.store_settings_release_on_open()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if new.is_open = true and coalesce(old.is_open, false) = false then
    perform public.release_scheduled_orders(true);
  end if;
  return new;
end;
$$;

drop trigger if exists store_settings_release_on_open on public.store_settings;
create trigger store_settings_release_on_open
  after update on public.store_settings
  for each row
  execute function public.store_settings_release_on_open();

-- ── ٨. الكرون: حزام، والتطبيقات هي الحمّالة ───────────────────────────────
do $$
begin
  if exists (select 1 from pg_available_extensions where name = 'pg_cron') then
    begin
      create extension if not exists pg_cron;
    exception when others then
      raise notice 'pg_cron not available: %', sqlerrm;
    end;
    if exists (select 1 from pg_extension where extname = 'pg_cron') then
      if exists (select 1 from cron.job where jobname = 'release-scheduled-orders') then
        perform cron.unschedule('release-scheduled-orders');
      end if;
      perform cron.schedule(
        'release-scheduled-orders',
        '* * * * *',
        'select public.release_scheduled_orders(false)'
      );
    end if;
  end if;
end;
$$;
