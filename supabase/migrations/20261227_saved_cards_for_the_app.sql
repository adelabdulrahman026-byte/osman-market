-- The saved cards, as the customer app shows them.
--
-- public.saved_cards was created in 20261226 with no client access at all,
-- because a card token is a secret that must never reach a phone. The app still
-- has to show the cards the customer saved, so this opens exactly the safe
-- columns and nothing else:
--
--   * the customer may read the masked number, the network, the expiry and
--     which card is primary — never the token;
--   * deleting a card and choosing the primary one are functions, so the
--     invariants (one primary, at most three, never an empty primary while
--     cards exist) live on the server rather than in the app.

alter table public.saved_cards
  add column if not exists is_primary boolean not null default false;
alter table public.saved_cards
  add column if not exists expiry_month text;
alter table public.saved_cards
  add column if not exists expiry_year text;

-- ── the customer reads their own cards, without the token ───────────────────
drop policy if exists saved_cards_select_own on public.saved_cards;
create policy saved_cards_select_own on public.saved_cards
  for select to authenticated
  using (auth.uid() = user_id);

revoke all on table public.saved_cards from anon, authenticated;
grant select (id, masked_pan, brand, is_primary, expiry_month, expiry_year, created_at)
  on public.saved_cards to authenticated;

-- ── one primary card ───────────────────────────────────────────────────────
create or replace function public.set_primary_saved_card(p_id uuid)
returns boolean
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user uuid := auth.uid();
begin
  if v_user is null then return false; end if;
  if not exists (
    select 1 from public.saved_cards where id = p_id and user_id = v_user
  ) then
    return false;
  end if;
  update public.saved_cards set is_primary = false where user_id = v_user;
  update public.saved_cards set is_primary = true where id = p_id;
  return true;
end;
$$;

revoke all on function public.set_primary_saved_card(uuid) from public;
grant execute on function public.set_primary_saved_card(uuid) to authenticated;

-- ── deleting a card, and keeping a primary behind it ───────────────────────
create or replace function public.delete_saved_card(p_id uuid)
returns boolean
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user uuid := auth.uid();
  v_was_primary boolean := false;
begin
  if v_user is null then return false; end if;

  delete from public.saved_cards
   where id = p_id and user_id = v_user
   returning is_primary into v_was_primary;

  if not found then return false; end if;

  if coalesce(v_was_primary, false) then
    update public.saved_cards set is_primary = true
     where id = (
       select id from public.saved_cards
        where user_id = v_user
        order by created_at desc
        limit 1
     );
  end if;
  return true;
end;
$$;

revoke all on function public.delete_saved_card(uuid) from public;
grant execute on function public.delete_saved_card(uuid) to authenticated;
