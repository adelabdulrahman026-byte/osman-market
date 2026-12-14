-- 20261214_driver_earnings_cash_state.sql
--
-- The delivery app shows earnings in three cash states, approved on the board
-- at 23:08: in hand with the captain, waiting for the branch, and confirmed by
-- the branch. The screen needs somewhere for that to live, so driver_earnings
-- gets one column with exactly those three values.
--
-- Applied to production at 23:09 EET on 2026-12-14. The three existing rows
-- were given the default, in_hand, because every one of them is cash the
-- captain collected and nobody has marked otherwise yet.
--
-- Nothing writes waiting_branch or confirmed yet: that is the branch's action
-- in the merchant app, and until it exists the earnings screen can only show
-- the first state honestly.

alter table public.driver_earnings
  add column if not exists cash_state text not null default 'in_hand';

alter table public.driver_earnings
  drop constraint if exists driver_earnings_cash_state_check;

alter table public.driver_earnings
  add constraint driver_earnings_cash_state_check
  check (cash_state in ('in_hand', 'waiting_branch', 'confirmed'));
