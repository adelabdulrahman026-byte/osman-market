-- public.merchant_staff — the live definition.
--
-- Dumped from project jswandwvasileehciyyt on 2026-12-23 (catalog queries, not
-- pg_dump: the server is 17.12 and the client available here is 14). Nothing in
-- the repo defines this table. It holds 0 rows today.
--
-- What is here: columns with types and defaults, every constraint, the RLS
-- state, both policies. What is not: the standard Supabase table grants (anon,
-- authenticated and service_role hold the usual INSERT/SELECT/UPDATE/DELETE on
-- every public table; RLS is what actually restricts them) and ownership. There
-- are NO triggers on this table, and the two indexes are the ones the primary
-- key and the unique constraint create by themselves — nothing extra.

create table if not exists public.merchant_staff (
  id          uuid        primary key default gen_random_uuid(),
  user_id     uuid        not null
                          references auth.users (id) on delete cascade,
  staff_role  text        not null default 'cashier'
                          check (staff_role in ('cashier', 'order_manager', 'catalog_manager')),
  permissions jsonb       not null default '{}'::jsonb,
  active      boolean     not null default true,
  added_by    uuid        references auth.users (id),
  created_at  timestamptz not null default now(),
  constraint merchant_staff_user_id_key unique (user_id)
);

alter table public.merchant_staff enable row level security;

-- A staff member may read their own row (the app uses it to know its role and
-- permissions).
create policy merchant_staff_select_own on public.merchant_staff
  for select
  to public
  using (user_id = auth.uid());

-- The owner may do anything — and the second half of the condition is what
-- stops a staff member who is themselves in this table from acting as the
-- owner, even though their profile role is 'merchant'.
create policy merchant_staff_owner_all on public.merchant_staff
  for all
  to public
  using (
    exists (
      select 1 from public.profiles p
       where p.id = auth.uid() and p.role = 'merchant'
    )
    and not exists (
      select 1 from public.merchant_staff s
       where s.user_id = auth.uid()
    )
  )
  with check (
    exists (
      select 1 from public.profiles p
       where p.id = auth.uid() and p.role = 'merchant'
    )
    and not exists (
      select 1 from public.merchant_staff s
       where s.user_id = auth.uid()
    )
  );
