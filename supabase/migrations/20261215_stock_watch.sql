-- «بلّغني»: a customer asks to be told when a product is back in stock.
--
-- The button on the product page promises a notification on his phone when the
-- shop has the item again. The check cannot live in the app: the stock changes
-- through the POS sync, which runs server side every five minutes, and the
-- customer's phone is usually closed. So the promise is kept here.
--
-- 1. One row per customer per product when he taps the button.
-- 2. A trigger on public.products, on stock only: when a row goes from zero to
--    above zero, every watch on that product becomes one notifications row for
--    that customer, and the watch row is deleted in the same statement, so the
--    next sync cannot fire it again.
-- 3. The notifications row is the same shape the app already writes and the
--    app already listens to, so the existing push path carries it: the row is
--    inserted by a SECURITY DEFINER function, and the notifications insert is
--    what the Firebase trigger sends.
--
-- Apply with the service role (the app and the customer key cannot run DDL):
--   supabase db push            -- or psql "$DATABASE_URL" -f this-file

create table if not exists public.stock_watch (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  product_id text not null references public.products (id) on delete cascade,
  created_at timestamptz not null default now(),
  unique (user_id, product_id)
);

create index if not exists stock_watch_product_idx
  on public.stock_watch (product_id);

alter table public.stock_watch enable row level security;

drop policy if exists stock_watch_insert_own on public.stock_watch;
create policy stock_watch_insert_own on public.stock_watch
  for insert to authenticated
  with check (user_id = auth.uid());

drop policy if exists stock_watch_select_own on public.stock_watch;
create policy stock_watch_select_own on public.stock_watch
  for select to authenticated
  using (user_id = auth.uid());

drop policy if exists stock_watch_delete_own on public.stock_watch;
create policy stock_watch_delete_own on public.stock_watch
  for delete to authenticated
  using (user_id = auth.uid());

-- One notification per watch, then the watch is gone.
create or replace function public.notify_stock_watch()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  w record;
begin
  if coalesce(old.stock, 0) > 0 or coalesce(new.stock, 0) <= 0 then
    return new;
  end if;
  for w in select id, user_id from public.stock_watch where product_id = new.id
  loop
    insert into public.notifications (user_id, title, body, kind, read)
    values (
      w.user_id,
      'رجع تاني',
      new.name || ' بقى متوفر في عثمان ماركت. اطلبه دلوقتي.',
      'offer',
      false
    );
    delete from public.stock_watch where id = w.id;
  end loop;
  return new;
end;
$$;

drop trigger if exists products_stock_watch on public.products;
create trigger products_stock_watch
  after update of stock on public.products
  for each row execute function public.notify_stock_watch();
