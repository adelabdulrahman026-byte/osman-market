-- The two columns the cancel paths already write.
--
-- respond-substitution (the customer accepting/declining a substitute, and the
-- WhatsApp tap path) updates orders with status = 'cancelled', cancelled_at and
-- cancel_reason when every line ends up rejected. The orders table never had
-- either column, so that update failed with 42703 and the order stayed live
-- with its lines removed.
--
-- Adding them, rather than removing the write, keeps the history the shop
-- needs (when and why an order was cancelled) and leaves the deployed function
-- untouched. Both are nullable and additive, so nothing that reads orders
-- today is affected.
alter table public.orders add column if not exists cancelled_at timestamptz;
alter table public.orders add column if not exists cancel_reason text;
