-- Current delivery only. Bounded recent-position trail, deleted on completion. No permanent history. Never writable directly by clients.
create table if not exists public.order_driver_locations (
  order_id uuid primary key references public.orders(id) on delete cascade,
  driver_id uuid not null references public.profiles(id),
  lat double precision not null check (lat between -90 and 90),
  lng double precision not null check (lng between -180 and 180),
  accuracy_m double precision not null check (accuracy_m between 0 and 5000),
  updated_at timestamptz not null default now()
);
alter table public.order_driver_locations add column if not exists trail jsonb not null default '[]'::jsonb;
alter table public.order_driver_locations enable row level security;
drop policy if exists "active_order_tracking_read" on public.order_driver_locations;
create policy "active_order_tracking_read" on public.order_driver_locations for select to authenticated using (
  exists(select 1 from public.orders o where o.id=order_id
    and o.status='onTheWay' and o.dispatched_at is not null
    and o.driver_id=order_driver_locations.driver_id
    and (o.user_id=auth.uid() or o.driver_id=auth.uid()
      or exists(select 1 from public.profiles p where p.id=auth.uid() and p.role='merchant')))
);
revoke all on public.order_driver_locations from anon, authenticated;
grant select on public.order_driver_locations to authenticated;

create or replace function public.share_order_location(
  p_order_id uuid, p_lat double precision, p_lng double precision,
  p_accuracy_m double precision, p_stop boolean default false
) returns void language plpgsql security definer set search_path=public as $$
declare v_driver uuid; v_status text; v_dispatched timestamptz;
begin
  if auth.uid() is null then raise exception 'unauthorized'; end if;
  select driver_id,status,dispatched_at into v_driver,v_status,v_dispatched
    from public.orders where id=p_order_id for update;
  if v_driver is distinct from auth.uid() then raise exception 'not assigned driver'; end if;
  if p_stop then
    delete from public.order_driver_locations where order_id=p_order_id;
    return;
  end if;
  if v_status <> 'onTheWay' or v_dispatched is null then raise exception 'order not in transit'; end if;
  if not exists(select 1 from public.profiles where id=auth.uid() and role='driver') then raise exception 'not driver'; end if;
  if p_lat is null or p_lng is null or p_accuracy_m is null
    or not (p_lat between -90 and 90) or not (p_lng between -180 and 180)
    or not (p_accuracy_m between 0 and 5000) then raise exception 'invalid coordinates'; end if;
  insert into public.order_driver_locations(order_id,driver_id,lat,lng,accuracy_m,updated_at,trail)
    values(p_order_id,auth.uid(),p_lat,p_lng,p_accuracy_m,clock_timestamp(),jsonb_build_array(jsonb_build_object('lat',p_lat,'lng',p_lng)))
    on conflict(order_id) do update set driver_id=excluded.driver_id,lat=excluded.lat,
      lng=excluded.lng,accuracy_m=excluded.accuracy_m,updated_at=excluded.updated_at,
      trail=(select coalesce(jsonb_agg(x.point order by x.n),'[]'::jsonb) from (
        select point,n from jsonb_array_elements(order_driver_locations.trail || excluded.trail) with ordinality as e(point,n)
        order by n desc limit 60
      ) x);
end $$;
revoke all on function public.share_order_location(uuid,double precision,double precision,double precision,boolean) from public, anon;
grant execute on function public.share_order_location(uuid,double precision,double precision,double precision,boolean) to authenticated;

-- Remove the last coordinate as soon as the order finishes or changes driver.
create or replace function public.clear_finished_order_location() returns trigger
language plpgsql security definer set search_path=public as $$
begin
  if new.status <> 'onTheWay' or new.driver_id is distinct from old.driver_id then
    delete from public.order_driver_locations where order_id=new.id;
  end if;
  return new;
end $$;
drop trigger if exists clear_finished_order_location on public.orders;
create trigger clear_finished_order_location after update of status,driver_id on public.orders
  for each row execute function public.clear_finished_order_location();

do $$ begin
  if not exists(select 1 from pg_publication_tables where pubname='supabase_realtime'
    and schemaname='public' and tablename='order_driver_locations') then
    alter publication supabase_realtime add table public.order_driver_locations;
  end if;
end $$;
