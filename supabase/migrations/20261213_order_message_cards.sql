-- The order chat carries more than text. A substitute offer is a card with
-- options, and the customer's answer is its own message that closes the card.
--
-- kind     'text' for an ordinary message, 'substitute_offer' for the card,
--          'substitute_answer' for the customer's reply to it.
-- payload  the card's data: the sold-out line and the options the market
--          offers in its place.
-- line_id  the order_lines row the card and its answer belong to, so an
--          answer can close exactly one card.
--
-- Idempotent on purpose: the live project already has these three columns, so
-- this file only brings a fresh database up to the same shape.
alter table public.order_messages
  add column if not exists kind text not null default 'text';
alter table public.order_messages
  add column if not exists payload jsonb;
alter table public.order_messages
  add column if not exists line_id uuid references public.order_lines (id) on delete cascade;
create index if not exists order_messages_line_idx
  on public.order_messages (order_id, line_id);
