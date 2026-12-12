-- Several substitutes on one order line.
--
-- The merchant now offers a list of replacements for a sold-out line and the
-- customer picks one of them (or declines them all). The list lives on the
-- line itself so both apps read the same record:
--
--   substitute_options = [
--     {"product_id": "...", "name": "...", "price": 12.5, "image_url": "..."},
--     ...
--   ]
--
-- The single substitute_* columns stay as the accepted choice: respond-substitution
-- copies the picked option onto substitute_product_id / substitute_name /
-- substitute_price / substitute_image_url, and propose-substitute mirrors the
-- first option there while the offer is pending, so anything still reading the
-- single fields keeps working.
alter table public.order_lines
  add column if not exists substitute_options jsonb not null default '[]'::jsonb;

comment on column public.order_lines.substitute_options is
  'Substitutes offered for this line, in the order the merchant listed them. Each item: {"product_id","name","price","image_url"}. Empty when no list was offered.';
