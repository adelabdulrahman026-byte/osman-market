-- The shop's "alert me again" nudge for a pending substitution offer.
--
-- One row per nudge that was actually sent. It is a record, not a queue: the
-- only thing that reads it is the nudge function, and the only question it
-- answers is "has this offer already been nudged?".
--
-- The key is the offer, not the line: a new alternative on the same line is a
-- new offer and earns one fresh nudge, while tapping again on the same offer
-- gets nothing. offer_key is the substitute's identity as the line carries it,
-- so re-sending the identical offer does not ring the customer twice.
create table if not exists substitution_nudges (
  order_id uuid not null references orders(id) on delete cascade,
  line_id uuid not null references order_lines(id) on delete cascade,
  offer_key text not null,
  sent_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  primary key (order_id, line_id, offer_key)
);

-- The per-order rate floor is a lookup by order and time.
create index if not exists substitution_nudges_order_time_idx
  on substitution_nudges (order_id, created_at desc);

-- Service role only: the nudge function is the single writer and no client
-- reads it. RLS on with no policies is exactly that.
alter table substitution_nudges enable row level security;
