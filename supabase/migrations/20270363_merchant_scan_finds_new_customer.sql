-- 20270363_merchant_scan_finds_new_customer.sql
--
-- The counter could not find a customer who had never earned a point. The
-- scanner read the code correctly, the phone matched a real profile, and the
-- screen still said «مفيش عميل مسجل بالرقم» — because
-- merchant_customer_points() built its answer out of wallet_ledger rows alone,
-- and a customer with no history has none. To the merchant that reads as "this
-- person has no account", so he stops scanning a customer who is standing
-- right there.
--
-- The answer now always carries one row for a customer that exists: their name
-- and their points, with a null entry_id when there is no history yet. The app
-- keeps the name and the balance and drops the placeholder from the list.
-- No row still means no customer with that phone.
--
-- Safe to re-run.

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

  -- First row: who the customer is, with no entry. It comes first so a
  -- customer with no history still answers, and the app reads the name and
  -- the balance from it and leaves it out of the history list.
  return query
  select v_name, coalesce(v_total, 0), null::text, null::text,
         null::integer, null::timestamptz, false;

  -- Then their last few ledger rows, if any.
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
