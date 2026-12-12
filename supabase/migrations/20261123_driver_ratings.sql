create table if not exists public.driver_ratings (
  order_id uuid primary key references public.orders(id) on delete cascade,
  customer_id uuid not null references public.profiles(id),
  driver_id uuid not null references public.profiles(id),
  stars integer not null check(stars between 1 and 5),
  comment text not null default '' check(length(comment)<=500),
  created_at timestamptz not null default now()
);
alter table public.driver_ratings enable row level security;
drop policy if exists "driver_ratings_read" on public.driver_ratings;
create policy "driver_ratings_read" on public.driver_ratings for select to authenticated
  using (customer_id=auth.uid() or driver_id=auth.uid() or exists(
    select 1 from public.profiles p where p.id=auth.uid() and p.role='merchant'));
revoke all on public.driver_ratings from anon,authenticated;
grant select on public.driver_ratings to authenticated;
create or replace function public.rate_delivered_driver(p_order_id uuid,p_stars integer,p_comment text default '')
returns void language plpgsql security definer set search_path=public as $$
declare v_order public.orders%rowtype;
begin
  if auth.uid() is null then raise exception 'unauthorized'; end if;
  select * into v_order from public.orders where id=p_order_id for update;
  if v_order.user_id is distinct from auth.uid() or v_order.status<>'delivered' or v_order.driver_id is null then
    raise exception 'only your completed delivery can be rated';
  end if;
  if p_stars is null or p_stars not between 1 and 5 or length(coalesce(p_comment,''))>500 then raise exception 'invalid rating'; end if;
  insert into public.driver_ratings(order_id,customer_id,driver_id,stars,comment)
    values(p_order_id,auth.uid(),v_order.driver_id,p_stars,trim(coalesce(p_comment,'')))
    on conflict(order_id) do nothing;
end $$;
revoke all on function public.rate_delivered_driver(uuid,integer,text) from public,anon;
grant execute on function public.rate_delivered_driver(uuid,integer,text) to authenticated;
