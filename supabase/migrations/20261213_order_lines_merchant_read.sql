-- Merchants need to read the lines of the orders they can already see.
-- orders has orders_select_merchant (any profile with role 'merchant'), but
-- order_lines only had order_lines_select_own, so the merchant app could read
-- an order and not its items through the REST API. Needed by the orders ->
-- Excel export, which reads orders and order_lines directly.
create policy order_lines_select_merchant on public.order_lines
  for select to public
  using (
    exists (
      select 1 from profiles p
      where p.id = auth.uid() and p.role = 'merchant'
    )
  );
