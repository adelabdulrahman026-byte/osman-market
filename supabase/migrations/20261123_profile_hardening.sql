-- A user may edit their display name, never self-assign staff authority,
-- verified phone status, loyalty balances or other protected account fields.
revoke insert,update,delete on public.profiles from anon,authenticated;
grant select on public.profiles to authenticated;
grant update(name) on public.profiles to authenticated;
-- Keep own-row policies. Privileged account changes use guarded server functions.
