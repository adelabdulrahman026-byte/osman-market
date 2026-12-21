-- Low-stock shortage list for the merchant app.
--
-- One place that answers "what is at or below its alert threshold", paged,
-- plus a count the bell badge can use. A product the merchant deliberately
-- keeps at zero can be snoozed: the snooze is remembered together with the
-- stock/threshold pair it was set on, so the product comes back by itself
-- once either number changes.

create table if not exists public.merchant_stock_snooze (
  product_id text primary key references public.products(id) on delete cascade,
  snoozed_stock int not null,
  snoozed_threshold int not null,
  created_at timestamptz not null default now(),
  created_by uuid default auth.uid()
);

alter table public.merchant_stock_snooze enable row level security;

-- Only the definer functions below read or write this table.
revoke all on public.merchant_stock_snooze from public, anon, authenticated;

-- A snooze only counts while the product's numbers are the ones it was set on.
create or replace function public.merchant_low_stock_live(
  p_id text, p_stock int, p_threshold int) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from public.merchant_stock_snooze s
     where s.product_id = p_id
       and s.snoozed_stock = p_stock
       and s.snoozed_threshold = p_threshold);
$$;

revoke all on function public.merchant_low_stock_live(text, int, int) from public, anon, authenticated;

-- The shortage page: one page of rows, worst first (no stock before nearly
-- out), with the totals for the whole catalogue and for the search.
create or replace function public.merchant_low_stock(
  p_limit int default 60, p_offset int default 0, p_q text default '')
returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare
  lim int := greatest(1, least(coalesce(p_limit, 60), 200));
  off int := greatest(0, coalesce(p_offset, 0));
  raw text := btrim(coalesce(p_q, ''));
  nq text := public.osman_norm(btrim(coalesce(p_q, '')));
  v_total int;
  v_out int;
  v_matched int;
  v_rows jsonb;
begin
  if not public.osman_is_merchant() then
    raise exception 'not a merchant account' using errcode = '42501';
  end if;

  select count(*), count(*) filter (where p.stock <= 0)
    into v_total, v_out
    from public.products p
   where p.stock <= p.low_stock_threshold
     and not public.merchant_low_stock_live(p.id, p.stock, p.low_stock_threshold);

  select count(*)
    into v_matched
    from public.products p
   where p.stock <= p.low_stock_threshold
     and not public.merchant_low_stock_live(p.id, p.stock, p.low_stock_threshold)
     and (raw = ''
          or p.id = raw
          or (coalesce(p.barcode, '') <> '' and p.barcode = raw)
          or (nq <> '' and public.osman_norm(p.name) like '%' || nq || '%'));

  select coalesce(jsonb_agg(to_jsonb(h) order by h.stock asc, h.gap asc, h.name asc), '[]'::jsonb)
    into v_rows
    from (
      select p.id, p.name, p.stock, p.low_stock_threshold, p.unit,
             p.image_url, p.emoji, p.barcode, p.category_id,
             (p.low_stock_threshold - p.stock) as gap
        from public.products p
       where p.stock <= p.low_stock_threshold
         and not public.merchant_low_stock_live(p.id, p.stock, p.low_stock_threshold)
         and (raw = ''
              or p.id = raw
              or (coalesce(p.barcode, '') <> '' and p.barcode = raw)
              or (nq <> '' and public.osman_norm(p.name) like '%' || nq || '%'))
       order by p.stock asc, (p.low_stock_threshold - p.stock) asc, p.name asc
       limit lim offset off
    ) h;

  return jsonb_build_object(
    'ok', true,
    'total', v_total,
    'out_of_stock', v_out,
    'matched', v_matched,
    'rows', v_rows);
end;
$$;

-- Cheap count for the bell badge.
create or replace function public.merchant_low_stock_count()
returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare
  v_total int;
  v_out int;
begin
  if not public.osman_is_merchant() then
    raise exception 'not a merchant account' using errcode = '42501';
  end if;
  select count(*), count(*) filter (where p.stock <= 0)
    into v_total, v_out
    from public.products p
   where p.stock <= p.low_stock_threshold
     and not public.merchant_low_stock_live(p.id, p.stock, p.low_stock_threshold);
  return jsonb_build_object('ok', true, 'total', v_total, 'out_of_stock', v_out);
end;
$$;

-- Hide one product from the shortage list until its numbers change.
create or replace function public.merchant_snooze_stock(p_id text)
returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  cur public.products;
begin
  if not public.osman_is_merchant() then
    raise exception 'not a merchant account' using errcode = '42501';
  end if;
  select * into cur from public.products where id = p_id;
  if not found then
    return jsonb_build_object('ok', false, 'error', 'المنتج مش موجود');
  end if;
  insert into public.merchant_stock_snooze as s
    (product_id, snoozed_stock, snoozed_threshold, created_by)
  values (p_id, cur.stock, cur.low_stock_threshold, auth.uid())
  on conflict (product_id) do update
    set snoozed_stock = excluded.snoozed_stock,
        snoozed_threshold = excluded.snoozed_threshold,
        created_at = now(),
        created_by = excluded.created_by;
  return jsonb_build_object('ok', true);
end;
$$;

create or replace function public.merchant_unsnooze_stock(p_id text)
returns jsonb
language plpgsql security definer set search_path = public as $$
begin
  if not public.osman_is_merchant() then
    raise exception 'not a merchant account' using errcode = '42501';
  end if;
  delete from public.merchant_stock_snooze where product_id = p_id;
  return jsonb_build_object('ok', true);
end;
$$;

revoke all on function public.merchant_low_stock(int, int, text) from public, anon;
revoke all on function public.merchant_low_stock_count() from public, anon;
revoke all on function public.merchant_snooze_stock(text) from public, anon;
revoke all on function public.merchant_unsnooze_stock(text) from public, anon;

grant execute on function public.merchant_low_stock(int, int, text) to authenticated;
grant execute on function public.merchant_low_stock_count() to authenticated;
grant execute on function public.merchant_snooze_stock(text) to authenticated;
grant execute on function public.merchant_unsnooze_stock(text) to authenticated;
