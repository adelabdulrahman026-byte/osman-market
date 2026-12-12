-- One award per delivered order. No backfill and no client writes.
create table if not exists public.order_loyalty_awards(
  order_id uuid primary key references public.orders(id) on delete cascade,
  customer_id uuid not null references public.profiles(id),
  points integer not null check(points>0),
  created_at timestamptz not null default now()
);
alter table public.order_loyalty_awards enable row level security;
revoke all on public.order_loyalty_awards from anon,authenticated;
grant select on public.order_loyalty_awards to authenticated;
drop policy if exists "loyalty_awards_own" on public.order_loyalty_awards;
create policy "loyalty_awards_own" on public.order_loyalty_awards for select to authenticated using(
 customer_id=auth.uid() or exists(select 1 from public.profiles p where p.id=auth.uid() and p.role='merchant')
);
create or replace function public.award_delivered_order_points() returns trigger
language plpgsql security definer set search_path=public as $$
declare earned integer; inserted_order uuid;
begin
 if new.status<>'delivered' or old.status='delivered' then return new; end if;
 earned=round(coalesce(new.total,0)/10)::integer;
 if earned<=0 then return new; end if;
 insert into public.order_loyalty_awards(order_id,customer_id,points)
 values(new.id,new.user_id,earned) on conflict(order_id) do nothing returning order_id into inserted_order;
 if inserted_order is not null then
   update public.profiles set points=points+earned where id=new.user_id;
   if not found then raise exception 'loyalty customer missing'; end if;
 end if;
 return new;
end $$;
revoke all on function public.award_delivered_order_points() from public,anon,authenticated;
drop trigger if exists award_delivered_order_points on public.orders;
create trigger award_delivered_order_points after update of status on public.orders
for each row execute function public.award_delivered_order_points();
