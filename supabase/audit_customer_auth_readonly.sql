-- READ ONLY. Run by the backend operator before planning the customer auth migration.
-- Output contains private account identifiers and phone numbers. Keep it private.
-- Never export auth passwords, password hashes, tokens or provider secrets.
-- These queries do not migrate, merge, promote, delete or reset any account.

-- Normalize only known Egyptian mobile formats. Unknown values stay NULL.
with normalized as (
  select id, role, phone,
    case
      when regexp_replace(phone,'[^0-9]','','g') ~ '^01[0125][0-9]{8}$'
        then '+2' || regexp_replace(phone,'[^0-9]','','g')
      when regexp_replace(phone,'[^0-9]','','g') ~ '^201[0125][0-9]{8}$'
        then '+' || regexp_replace(phone,'[^0-9]','','g')
      else null
    end as egypt_e164
  from public.profiles
)
select role, count(*) as profiles,
       count(*) filter(where egypt_e164 is null) as unknown_phone_format
from normalized group by role order by role;

-- Any shared normalized phone blocks an automatic migration.
-- A staff/customer collision must never be handled by converting staff.
with normalized as (
  select id, role,
    case
      when regexp_replace(phone,'[^0-9]','','g') ~ '^01[0125][0-9]{8}$'
        then '+2' || regexp_replace(phone,'[^0-9]','','g')
      when regexp_replace(phone,'[^0-9]','','g') ~ '^201[0125][0-9]{8}$'
        then '+' || regexp_replace(phone,'[^0-9]','','g')
    end as egypt_e164
  from public.profiles
)
select egypt_e164, count(*) as account_count,
       array_agg(id) as profile_ids, array_agg(role) as roles
from normalized where egypt_e164 is not null
group by egypt_e164 having count(*) > 1 order by account_count desc;

-- Join by immutable user ID, not a guessed email or phone match.
select p.id, p.role, p.phone as profile_phone, u.phone as auth_phone,
       u.email is not null as has_auth_email,
       u.phone_confirmed_at is not null as auth_phone_confirmed,
       p.whatsapp_verified
from public.profiles p left join auth.users u on u.id=p.id
where p.role='customer'
order by p.id;

-- Find profiles lacking an auth identity and identities lacking a profile.
select p.id, p.role from public.profiles p
left join auth.users u on u.id=p.id where u.id is null;
select u.id from auth.users u
left join public.profiles p on p.id=u.id where p.id is null;
