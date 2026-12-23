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
  v_role text;
begin
  -- One phone, however it was written. Strip everything that is not a digit,
  -- drop a leading 00, then land every form on the international one: a local
  -- «01093139047» becomes «201093139047», and a stored «+201093139047» or
  -- «201093139047» stays as it is.
  v_digits := regexp_replace(coalesce(p_phone, ''), '[^0-9]', '', 'g');
  if v_digits like '00%' then
    v_digits := substr(v_digits, 3);
  end if;
  if v_digits not like '20%' and v_digits like '0%' then
    v_digits := '20' || substr(v_digits, 2);
  end if;
  if length(v_digits) < 10 then
    raise exception 'the scanned code did not carry a phone number';
  end if;

  -- The same canonical form on the stored side, so the two compare.
  select p.id, p.name, p.role into v_customer, v_name, v_role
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
    raise exception 'no customer with this code';
  end if;
  -- Points are for customers. A shop or staff account is not a customer, and
  -- crediting one would let the counter top up its own phone.
  if v_role is distinct from 'customer' then
    raise exception 'this code belongs to a shop account, not a customer';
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
