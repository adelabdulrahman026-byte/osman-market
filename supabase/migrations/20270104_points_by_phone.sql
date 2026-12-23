-- 20270104_points_by_phone.sql
--
-- The merchant scans the customer's membership QR at the counter and gives him
-- points. The QR carries the phone number (the customer app writes
-- 'OTHMAN-MEMBER:<phone>'), and the customer's uuid is what the ledger needs.
--
-- Resolving the phone here, on the server, keeps the merchant off the customer
-- profile table entirely: the staff phone never looks a person up, it just
-- names the code it scanned. The role check and the idempotent request id are
-- the same ones credit_points_by_qr already enforces, because this function
-- hands the work straight to it.
--
-- Safe to re-run.

create or replace function public.credit_points_by_phone(
  p_phone text,
  p_points integer,
  p_request_id text
)
returns table (points_total integer, customer_name text)
language plpgsql
security definer
set search_path = public
as $$
declare
  v_customer uuid;
  v_name text;
  v_total integer;
  v_digits text;
begin
  -- Same phone, however it was written: with or without +20, spaces, dashes.
  v_digits := regexp_replace(coalesce(p_phone, ''), '[^0-9]', '', 'g');
  if length(v_digits) < 8 then
    raise exception 'the scanned code did not carry a phone number';
  end if;

  select p.id, p.name into v_customer, v_name
    from public.profiles p
   where regexp_replace(coalesce(p.phone, ''), '[^0-9]', '', 'g') = v_digits
   limit 1;

  if v_customer is null then
    raise exception 'no customer with this code';
  end if;

  select t.points_total into v_total
    from public.credit_points_by_qr(v_customer, p_points, p_request_id) t;

  return query select coalesce(v_total, 0), v_name;
end;
$$;

revoke all on function public.credit_points_by_phone(text, integer, text)
  from public, anon;
grant execute on function public.credit_points_by_phone(text, integer, text)
  to authenticated;

comment on function public.credit_points_by_phone(text, integer, text) is
  'Counter points: the merchant scans the membership QR (a phone), the server finds the customer and credits the points. Staff, merchant and admin only.';

-- What a run should leave behind.
select proname from pg_proc
 where proname in ('credit_points_by_qr', 'credit_points_by_phone')
 order by proname;
