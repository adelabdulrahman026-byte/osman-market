-- 20261214_split_grants.sql
-- Makes the split readable by the apps without opening delivery_settings:
-- SECURITY DEFINER + pinned search_path on the read functions, a small public
-- settings function for the pre-payment estimate, and RLS on the weight table.
-- Applied to live project jswandwvasileehciyyt on 2026-12-14; body below is byte-identical to what ran.

alter function public.plan_order_split(uuid, text) security definer;
alter function public.plan_order_split(uuid, text) set search_path = public, pg_temp;
alter function public.order_line_grams(text, text, integer, numeric) security definer;
alter function public.order_line_grams(text, text, integer, numeric) set search_path = public, pg_temp;
alter function public.apply_order_split(uuid, text) set search_path = public, pg_temp;

create or replace function public.split_settings_public() returns jsonb
language sql stable security definer set search_path = public, pg_temp as $$
  select jsonb_build_object(
    'enabled', coalesce((value->>'enabled')::boolean, false),
    'capacity_grams', coalesce(value->'capacity_grams', '{}'::jsonb),
    'default_vehicle', value->>'default_vehicle'
  )
  from public.delivery_settings
  where key = 'split';
$$;

revoke all on function public.split_settings_public() from public;
grant execute on function public.split_settings_public() to anon, authenticated;
revoke all on function public.plan_order_split(uuid, text) from public;
grant execute on function public.plan_order_split(uuid, text) to authenticated;
revoke all on function public.order_line_grams(text, text, integer, numeric) from public;
grant execute on function public.order_line_grams(text, text, integer, numeric) to authenticated;
grant execute on function public.apply_order_split(uuid, text) to authenticated;

alter table public.category_weight_grams enable row level security;
grant select on public.category_weight_grams to authenticated;
drop policy if exists category_weight_grams_read on public.category_weight_grams;
create policy category_weight_grams_read on public.category_weight_grams
  for select to authenticated using (true);
drop policy if exists category_weight_grams_write on public.category_weight_grams;
create policy category_weight_grams_write on public.category_weight_grams
  for all to authenticated
  using (exists (select 1 from public.profiles pr where pr.id = auth.uid() and pr.role = 'merchant'))
  with check (exists (select 1 from public.profiles pr where pr.id = auth.uid() and pr.role = 'merchant'));
