-- What was actually delivered for a safety record, as opposed to what was
-- recorded. The app is only allowed to tell the driver the market was told when
-- notified_at is set, so the column has to exist on the row itself.
--
-- Additive: two nullable columns on a table that was created an hour ago and
-- has no rows.
alter table public.order_safety_events
  add column if not exists notified_at timestamptz;
alter table public.order_safety_events
  add column if not exists pushed_at timestamptz;
