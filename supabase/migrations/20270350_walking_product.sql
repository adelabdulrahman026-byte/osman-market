-- 20270350_walking_product.sql
--
-- «زي فل اعملي بقي في ابلكيشن تاجر اني اعرف اغيره واظبطه»: one product walks
-- across the home screen when it opens, and the shop controls it from the
-- merchant app.
--
-- The setting is one row: on or off, which product, and the word on the pill.
-- The customer app reads it with the anon key, so the read is a plain select on
-- a public-read table; the write goes through one SECURITY DEFINER function
-- that checks the caller is the shop. Nothing else writes it.
--
-- A deleted product cannot break the customer app: the reference clears itself
-- (on delete set null) and the app falls back to off, which is the same rule the
-- merchant screen follows when it cannot find the product.
--
-- Reversible: drop table public.walking_product; drop function
-- merchant_set_walking_product.

create table if not exists public.walking_product (
  id integer primary key default 1 check (id = 1),
  enabled boolean not null default false,
  product_id text references public.products (id) on delete set null,
  pill text not null default 'عرض',
  updated_at timestamptz not null default now(),
  updated_by uuid references public.profiles (id) on delete set null
);

insert into public.walking_product (id) values (1) on conflict (id) do nothing;

alter table public.walking_product enable row level security;

revoke all privileges on table public.walking_product
  from public, anon, authenticated, service_role;
-- Read for everyone, signed in or not: the home screen is browsable as a guest
-- and the walking product is part of that screen.
grant select on table public.walking_product to anon, authenticated;

drop policy if exists "walking_product_read_all" on public.walking_product;
create policy "walking_product_read_all" on public.walking_product
  for select using (true);

drop function if exists public.merchant_set_walking_product(boolean, text, text);

create or replace function public.merchant_set_walking_product(
  p_enabled boolean,
  p_product_id text default null,
  p_pill text default 'عرض'
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_role text;
  v_id text := nullif(btrim(coalesce(p_product_id, '')), '');
  v_pill text := btrim(coalesce(p_pill, ''));
begin
  select p.role into v_role from public.profiles p where p.id = auth.uid();
  if v_role is null or v_role not in ('merchant', 'staff', 'admin') then
    return jsonb_build_object('ok', false, 'error', 'not_the_shop');
  end if;

  -- On with nothing to walk is off, not a switch that looks on and does nothing.
  if coalesce(p_enabled, false) then
    if v_id is null or not exists (select 1 from public.products pr where pr.id = v_id) then
      return jsonb_build_object('ok', false, 'error', 'no_product');
    end if;
  end if;

  if v_pill = '' then
    v_pill := 'عرض';
  end if;
  -- A pill longer than this covers the product and the strip's own text.
  if length(v_pill) > 12 then
    v_pill := left(v_pill, 12);
  end if;

  insert into public.walking_product (id, enabled, product_id, pill, updated_at, updated_by)
  values (1, coalesce(p_enabled, false), v_id, v_pill, now(), auth.uid())
  on conflict (id) do update
    set enabled = excluded.enabled,
        product_id = excluded.product_id,
        pill = excluded.pill,
        updated_at = now(),
        updated_by = auth.uid();

  return jsonb_build_object(
    'ok', true,
    'enabled', coalesce(p_enabled, false),
    'product_id', v_id,
    'pill', v_pill
  );
end;
$$;

comment on function public.merchant_set_walking_product(boolean, text, text) is
  'The shop turns the walking product on or off, picks its product and sets the word on its pill.';

revoke all privileges on function public.merchant_set_walking_product(boolean, text, text)
  from public, anon, authenticated, service_role;
grant execute on function public.merchant_set_walking_product(boolean, text, text)
  to authenticated;
