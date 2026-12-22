-- A line can never ask for more than the shelf holds.
--
-- The app refuses to add more than the stock it last saw, but that is a check
-- in the client: anything that reaches the database directly (an old build, a
-- retried sync, a hand-written insert) could still put three pieces of a
-- product that has two into an order. This trigger is the wall behind that
-- check, so the market never receives an order it cannot fill.
--
-- The message is the one the customer reads, and the app passes the server
-- text through to the line it refused: «متوفر ٢ بس».

create or replace function public.order_lines_check_stock()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  avail numeric;
  shown text;
begin
  if new.product_id is null then
    return new;
  end if;
  select stock into avail from public.products where id = new.product_id;
  if avail is null then
    return new;
  end if;
  if new.quantity > avail then
    shown := trim(trailing '.' from trim(trailing '0' from avail::text));
    raise exception 'متوفر % بس', shown
      using errcode = 'P0001';
  end if;
  return new;
end;
$$;

drop trigger if exists order_lines_check_stock on public.order_lines;
create trigger order_lines_check_stock
  before insert or update of quantity, product_id on public.order_lines
  for each row execute function public.order_lines_check_stock();
