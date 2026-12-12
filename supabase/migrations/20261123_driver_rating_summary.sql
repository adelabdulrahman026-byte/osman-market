-- Caller receives aggregate only for the driver assigned to their own order.
create or replace function public.order_driver_rating(p_order_id uuid)
returns jsonb language plpgsql security definer set search_path=public as $$
declare v_driver uuid;v_owner uuid;v_average numeric;v_count bigint;
begin
  if auth.uid() is null then raise exception 'unauthorized';end if;
  select driver_id,user_id into v_driver,v_owner from public.orders where id=p_order_id;
  if v_owner is distinct from auth.uid() and not exists(select 1 from public.profiles where id=auth.uid() and role='merchant') then raise exception 'not order participant';end if;
  if v_driver is null then return jsonb_build_object('count',0,'average',null);end if;
  select avg(stars),count(*) into v_average,v_count from public.driver_ratings where driver_id=v_driver;
  return jsonb_build_object('count',v_count,'average',round(v_average,1));
end $$;
revoke all on function public.order_driver_rating(uuid) from public,anon;
grant execute on function public.order_driver_rating(uuid) to authenticated;
