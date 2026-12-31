-- id: app_release_policy
-- الاسم: أقل نسخة مسموحة لكل تطبيق (عميل / تاجر / كابتن)

-- One row per app. The app reads its own row on start and compares its version
-- with min_version: below it, the force-update sheet takes the screen and the
-- app cannot be used until the new version is installed. The value is per app,
-- so raising the merchant's number never blocks the customer.
--
-- store_url is the store listing once the app is published. apk_url is the
-- fallback used before that, and the app keeps its own fallback link for a row
-- with neither. Both are plain public links: the table holds no secret.
--
-- The seed is 1.0.0 on purpose: creating the table must not block a single
-- installed app. Raise a value here to switch the gate on for that app.

create table if not exists public.app_release_policy (
  app         text primary key check (app in ('customer', 'merchant', 'delivery')),
  min_version text not null default '1.0.0',
  store_url   text,
  apk_url     text,
  updated_at  timestamptz not null default now()
);

alter table public.app_release_policy enable row level security;

drop policy if exists app_release_policy_read on public.app_release_policy;
create policy app_release_policy_read on public.app_release_policy
  for select to anon, authenticated using (true);

grant select on public.app_release_policy to anon, authenticated;

insert into public.app_release_policy (app, min_version)
values ('customer', '1.0.0'), ('merchant', '1.0.0'), ('delivery', '1.0.0')
on conflict (app) do nothing;
