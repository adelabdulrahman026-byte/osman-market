-- 20270348_zone_requests_read_own.sql
--
-- The customer app now keeps its vote and request state on the server instead
-- of in local storage. zone_votes already had a read-own policy; zone_requests
-- had none, so a customer could not read back the areas he asked for. Without
-- this the app can record a request and then lose sight of it on the next
-- launch — the same class of bug as the ghost vote, one table over.
--
-- Read own only: a customer sees his own requests, never another customer's.
-- No update or delete policy is added; a request is the shop's to act on.
--
-- Reversible: drop policy "zone_requests_read_own" on public.zone_requests;

drop policy if exists "zone_requests_read_own" on public.zone_requests;

create policy "zone_requests_read_own" on public.zone_requests
  for select
  using (auth.uid() = user_id);
