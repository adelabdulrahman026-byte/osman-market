-- Signing up with Google or Facebook.
--
-- A social account arrives from Supabase with an email address and no phone
-- number. Two things were missing for that: the profile had nowhere to keep the
-- email, and the sign-up trigger wrote an empty phone into a column that is
-- unique, so the second social account would have failed to be created.
--
-- The mobile number is still the shop's way of reaching a customer, so a social
-- account gets a placeholder phone (a random id, as the column default already
-- does) and asks the customer for the real number once, through
-- customer_set_phone below.

alter table public.profiles
  add column if not exists email text;

-- One account per email address, case-insensitively. Phone accounts keep a
-- null email and are untouched by this index.
create unique index if not exists profiles_email_key
  on public.profiles (lower(email))
  where email is not null;

-- ── New accounts ────────────────────────────────────────────────────────────
-- Phone accounts keep the number they were verified with. Social accounts get
-- a random placeholder, the name the provider gave us, and their email.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer set search_path = public
as $$
declare
  v_phone text;
  v_name text;
begin
  v_phone := coalesce(
    nullif(new.phone, ''),
    nullif(new.raw_user_meta_data ->> 'phone', '')
  );
  v_name := coalesce(
    nullif(btrim(new.raw_user_meta_data ->> 'name'), ''),
    nullif(btrim(new.raw_user_meta_data ->> 'full_name'), ''),
    ''
  );

  insert into public.profiles (id, phone, name, email, whatsapp_verified)
  values (
    new.id,
    coalesce(v_phone, gen_random_uuid()::text),
    v_name,
    nullif(lower(btrim(new.email)), ''),
    v_phone is not null
  )
  on conflict (id) do nothing;

  return new;
end;
$$;

-- ── The mobile number a social account is missing ───────────────────────────
-- Writes the caller's own number, and only while the account still carries the
-- placeholder: a verified number is never replaced through this door.
create or replace function public.customer_set_phone(p_phone text)
returns void
language plpgsql
security definer set search_path = public
as $$
declare
  v_digits text;
  v_uid uuid := auth.uid();
  v_current text;
begin
  if v_uid is null then
    raise exception 'لازم تكون داخل بحسابك';
  end if;

  v_digits := regexp_replace(coalesce(p_phone, ''), '[^0-9]', '', 'g');
  if left(v_digits, 4) = '0020' then
    v_digits := '0' || substring(v_digits from 5);
  elsif left(v_digits, 2) = '20' and length(v_digits) = 12 then
    v_digits := '0' || substring(v_digits from 3);
  end if;

  if v_digits !~ '^01[0125][0-9]{8}$' then
    raise exception 'اكتب رقم موبايل مصري صحيح';
  end if;

  select phone into v_current
    from public.profiles
   where id = v_uid and role = 'customer';

  if v_current is null then
    raise exception 'الحساب مش موجود';
  end if;

  if v_current ~ '^01[0125][0-9]{8}$' then
    return;
  end if;

  if exists (
    select 1 from public.profiles
     where phone = v_digits and id <> v_uid
  ) then
    raise exception 'الرقم ده متسجل على حساب تاني';
  end if;

  update public.profiles set phone = v_digits where id = v_uid;
end;
$$;

revoke all on function public.customer_set_phone(text) from public;
revoke all on function public.customer_set_phone(text) from anon;
grant execute on function public.customer_set_phone(text) to authenticated;
