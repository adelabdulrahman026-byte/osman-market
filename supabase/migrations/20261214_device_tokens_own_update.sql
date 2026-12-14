-- A customer's push token can be inserted but never refreshed.
--
-- device_tokens has an INSERT path that works (three rows exist for one
-- customer) and no UPDATE path, so every token refresh goes through
-- PostgREST's upsert as an UPDATE and is refused:
--   new row violates row-level security policy (USING expression)
--   for table "device_tokens", code 42501
-- (push_diagnostics 25 at 14:58 and 10 at 11:22 on 14 Dec 2026, app customer,
-- stage upload_failed, account c903c4bd, phone 01278290595.)
--
-- The fix is additive and narrow: an authenticated user may update a row only
-- when that row's phone is their own profile phone. The table shape is not
-- touched, anon gains nothing, and the merchant and delivery paths, which
-- already register fine, keep working.
--
-- Apply with the service role (the app and the customer key cannot run DDL):
--   supabase db push            -- or psql "$DATABASE_URL" -f this-file
drop policy if exists device_tokens_update_own on public.device_tokens;

create policy device_tokens_update_own on public.device_tokens
  for update
  to authenticated
  using (
    phone = (select p.phone from public.profiles p where p.id = auth.uid())
  )
  with check (
    phone = (select p.phone from public.profiles p where p.id = auth.uid())
  );

-- The insert path is kept explicit as well, so a fresh project cannot end up in
-- the same half-working state: insert and update must agree on who owns a row.
drop policy if exists device_tokens_insert_own on public.device_tokens;

create policy device_tokens_insert_own on public.device_tokens
  for insert
  to authenticated
  with check (
    phone = (select p.phone from public.profiles p where p.id = auth.uid())
  );
