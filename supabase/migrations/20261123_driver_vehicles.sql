-- Vehicle identity is separate from the customer-readable profile row.
create table if not exists public.driver_vehicles(
  driver_id uuid primary key references public.profiles(id) on delete cascade,
  vehicle_type text not null check(vehicle_type in ('motorcycle','bicycle','foot')),
  model text not null default '',
  plate_number text not null default '',
  chassis_number text not null default ''
);
alter table public.driver_vehicles enable row level security;
revoke all on public.driver_vehicles from anon,authenticated;
grant select on public.driver_vehicles to authenticated;
drop policy if exists "vehicle_staff_read" on public.driver_vehicles;
create policy "vehicle_staff_read" on public.driver_vehicles for select to authenticated using(
  exists(select 1 from public.profiles p where p.id=auth.uid() and p.role='merchant')
);
alter table public.orders add column if not exists driver_vehicle_type text not null default '';
alter table public.orders add column if not exists driver_vehicle_model text not null default '';
alter table public.orders add column if not exists driver_plate_number text not null default '';
-- Chassis is deliberately never copied to orders.
