-- 20261223_paymob_settings.sql
--
-- The switch between the real PayMob gateway and the simulated card path.
--
-- provider:
--   'auto'      — PayMob when its secrets are set on the project, simulated
--                 when they are not. This is the default.
--   'paymob'    — always the real gateway. If the secrets are missing the
--                 checkout refuses instead of pretending to pay.
--   'simulated' — always the simulated path, even with real keys installed.
--                 Flipping this row is how the store goes back to the old
--                 behaviour in one statement, with no new build.
--
-- Readable by every signed-in user so the apps can show the right thing;
-- writable only by the service role (the edge functions), never by a client.

create table if not exists public.payment_settings (
  id int primary key default 1,
  provider text not null default 'auto'
    check (provider in ('auto', 'paymob', 'simulated')),
  updated_at timestamptz not null default now(),
  note text
);

insert into public.payment_settings (id, provider)
values (1, 'auto')
on conflict (id) do nothing;

alter table public.payment_settings enable row level security;

drop policy if exists payment_settings_read on public.payment_settings;
create policy payment_settings_read on public.payment_settings
  for select to authenticated using (true);

revoke all on public.payment_settings from anon, authenticated;
grant select on public.payment_settings to authenticated;

-- A real gateway payment is never a test payment. The column stays for the
-- simulated path, which the trigger in 20261216_test_card_payments.sql reads.
comment on column public.orders.is_test_payment is
  'true only when the card payment was simulated (no money moved). Real PayMob payments leave it false.';
