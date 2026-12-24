-- 20270323_points_reversal.sql
--
-- Taking points back. The counter tool could only add them: a staff phone that
-- typed 500 instead of 50 left the customer's balance wrong with no way to fix
-- it, which is an argument at the till with the customer standing there.
--
-- The shape is the ledger's own: a reversal is a new row that points at the
-- award it undoes, never a delete and never an edit of the original. The award
-- keeps its id, its points and its rate forever, and the pair reads as what
-- happened.
--
-- Three guards, because this moves a number a customer can see:
--   * only an award can be reversed: a conversion or an order payment is money
--     that already left, and it is not this function's business;
--   * an award can be reversed once. A unique index on reversal_of makes that
--     true in the table, not only in the function;
--   * the customer must still hold the points. If he already turned them into
--     wallet money, the reversal is refused with a message that says so,
--     rather than pushing the balance below zero.
--
-- Safe to re-run.

alter table public.wallet_ledger
  add column if not exists reversal_of text references public.wallet_ledger (id);

comment on column public.wallet_ledger.reversal_of is
  'Set on a reversal row: the award this row undoes. Null on every other row.';

-- One reversal per award, enforced by the table rather than by the caller.
create unique index if not exists wallet_ledger_one_reversal
  on public.wallet_ledger (reversal_of)
  where reversal_of is not null;

-- ── what the counter can see about one customer ────────────────────────────

-- The staff phone scans a code, and this answers with the customer's name,
-- their points, and their last few ledger rows so a mistake is visible and can
-- be undone from the same screen. No row means no customer with that phone.
create or replace function public.merchant_customer_points(p_phone text)
returns table (
  customer_name text,
  points_total integer,
  entry_id text,
  kind text,
  entry_points integer,
  entry_at timestamptz,
  reversible boolean
)
language plpgsql
security definer
set search_path = public
as $$
declare
  v_role text;
  v_customer uuid;
  v_name text;
  v_total integer;
  v_digits text;
begin
  select p.role into v_role from public.profiles p where p.id = auth.uid();
  if v_role is null or v_role not in ('merchant', 'staff', 'admin') then
    raise exception 'only the shop can read counter points';
  end if;

  -- The same canonical phone the credit function uses.
  v_digits := regexp_replace(coalesce(p_phone, ''), '[^0-9]', '', 'g');
  if v_digits like '00%' then
    v_digits := substr(v_digits, 3);
  end if;
  if v_digits not like '20%' and v_digits like '0%' then
    v_digits := '20' || substr(v_digits, 2);
  end if;
  if length(v_digits) < 10 then
    return;
  end if;

  select p.id, p.name, p.points into v_customer, v_name, v_total
    from public.profiles p
   where case
           when regexp_replace(coalesce(p.phone, ''), '[^0-9]', '', 'g') like '00%'
             then substr(regexp_replace(coalesce(p.phone, ''), '[^0-9]', '', 'g'), 3)
           when regexp_replace(coalesce(p.phone, ''), '[^0-9]', '', 'g') like '0%'
             then '20' || substr(regexp_replace(coalesce(p.phone, ''), '[^0-9]', '', 'g'), 2)
           else regexp_replace(coalesce(p.phone, ''), '[^0-9]', '', 'g')
         end = v_digits
   limit 1;

  if v_customer is null then
    return;
  end if;

  return query
  select v_name,
         coalesce(v_total, 0),
         w.id,
         w.kind,
         w.points,
         w.created_at,
         (w.kind = 'qr_credit'
          and w.points > 0
          and not exists (select 1 from public.wallet_ledger r where r.reversal_of = w.id)
          and coalesce(v_total, 0) >= w.points)
    from public.wallet_ledger w
   where w.customer_id = v_customer
   order by w.created_at desc
   limit 10;
end;
$$;

revoke all privileges on function public.merchant_customer_points(text)
  from public, anon, authenticated, service_role;
grant execute on function public.merchant_customer_points(text) to authenticated;

-- ── undoing one award ──────────────────────────────────────────────────────

create or replace function public.merchant_reverse_points(p_entry text)
returns table (points_total integer, customer_name text)
language plpgsql
security definer
set search_path = public
as $$
declare
  v_role text;
  v_entry public.wallet_ledger;
  v_customer uuid;
  v_name text;
  v_points integer;
  v_balance numeric(12,2);
begin
  select p.role into v_role from public.profiles p where p.id = auth.uid();
  if v_role is null or v_role not in ('merchant', 'staff', 'admin') then
    raise exception 'only the shop can reverse points';
  end if;

  if p_entry is null or btrim(p_entry) = '' then
    raise exception 'no award was named';
  end if;

  -- Locked, so two phones cannot reverse the same award at the same moment.
  select * into v_entry
    from public.wallet_ledger w
   where w.id = btrim(p_entry)
   for update;
  if not found then
    raise exception 'this award does not exist';
  end if;
  if v_entry.kind <> 'qr_credit' or v_entry.points <= 0 then
    raise exception 'only points awarded at the counter can be reversed';
  end if;
  if exists (
    select 1 from public.wallet_ledger r where r.reversal_of = v_entry.id
  ) then
    raise exception 'this award was already reversed';
  end if;

  v_customer := v_entry.customer_id;

  select p.name, p.points, coalesce(p.wallet_balance_egp, 0)
    into v_name, v_points, v_balance
    from public.profiles p
   where p.id = v_customer
   for update;
  if v_name is null then
    raise exception 'the customer no longer exists';
  end if;
  if coalesce(v_points, 0) < v_entry.points then
    raise exception 'the customer already spent these points, so they cannot be taken back';
  end if;

  update public.profiles p
     set points = p.points - v_entry.points
   where p.id = v_customer
   returning p.points into v_points;

  insert into public.wallet_ledger
    (id, customer_id, kind, points, amount_egp, rate_points_per_pound,
     balance_after, reversal_of)
  values
    ('rev-' || v_entry.id, v_customer, 'adjust', -v_entry.points, 0,
     v_entry.rate_points_per_pound, v_balance, v_entry.id);

  return query select coalesce(v_points, 0), v_name;
end;
$$;

revoke all privileges on function public.merchant_reverse_points(text)
  from public, anon, authenticated, service_role;
grant execute on function public.merchant_reverse_points(text) to authenticated;

comment on function public.merchant_reverse_points(text) is
  'Undo one counter award: a reversal row in the same ledger, once per award, refused if the customer already spent the points.';
