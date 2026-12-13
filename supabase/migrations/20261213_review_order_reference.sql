-- A review can name the order it came from.
--
-- The merchant sees reviews in the customer app and not in his own app partly
-- because a review carries no order reference: product_reviews has no order_id
-- today, so a review cannot be labelled with the order that produced it.
--
-- The customer app now sends order_id with a product review when the customer
-- has a delivered order containing that product. Until this migration is
-- applied the app notices the missing column, writes the review without the
-- reference, and still reports it as saved, so nothing is lost either way.

alter table public.product_reviews
  add column if not exists order_id uuid references public.orders (id) on delete set null;

create index if not exists product_reviews_order_idx
  on public.product_reviews (order_id);
