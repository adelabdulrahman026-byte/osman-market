-- 20261222_product_units.sql
-- Second (and third) purchase unit for a product, as the till stores it, plus
-- the chosen-unit count on an order line. Additive and idempotent: nothing
-- that exists today is altered, and running it twice is safe.

alter table public.products
  add column if not exists unit2_label text,
  add column if not exists unit2_barcode text,
  add column if not exists unit2_price numeric(10,2),
  add column if not exists unit2_factor numeric(10,3),
  add column if not exists unit3_label text,
  add column if not exists unit3_barcode text,
  add column if not exists unit3_price numeric(10,2);

comment on column public.products.unit2_label is
  'second purchase unit from the till (كرتونة / علبة); empty when there is one unit only';
comment on column public.products.unit2_price is
  'till unit2price1: the shelf price of one unit2_label';
comment on column public.products.unit2_factor is
  'till unit2c / unit2cby: how many unit-1 pieces one unit2_label holds';

-- how many of the chosen unit the customer asked for; quantity keeps the
-- base-piece count the stock guard and the till work with
alter table public.order_lines
  add column if not exists unit_qty numeric(10,3);
