-- products.online_price / products.online_discount - the till's online price.
--
-- pos_sync_apply writes them from the till's onlineprice / onlinediscount, the
-- discount kept as the percentage the till sends. Both nullable: the sync only
-- writes a value when the till sends one above zero, so a row the till does not
-- price online keeps null.
--
-- Applied to the live project on 2026-12-23.

alter table public.products
  add column if not exists online_price numeric,
  add column if not exists online_discount numeric;
