-- Dedicated purpose-bound challenges. No direct client access.
create table if not exists public.customer_auth_challenges(
 id uuid primary key default gen_random_uuid(),
 phone text not null,
 purpose text not null check(purpose in ('signup','reset')),
 code_hash text not null,
 attempts integer not null default 0,
 consumed boolean not null default false,
 created_at timestamptz not null default now(),
 expires_at timestamptz not null
);
create index if not exists customer_auth_phone_time on public.customer_auth_challenges(phone,created_at desc);
alter table public.customer_auth_challenges enable row level security;
revoke all on public.customer_auth_challenges from public,anon,authenticated;
create or replace function public.issue_customer_auth_code(p_phone text,p_purpose text,p_hash text)
returns uuid language plpgsql security definer set search_path=public as $$
declare result uuid;
begin
 if p_phone is null or p_purpose is null or p_hash is null or length(p_hash)=0 or p_phone !~ '^01[0125][0-9]{8}$' or p_purpose not in ('signup','reset') then raise exception 'invalid request'; end if;
 perform pg_advisory_xact_lock(hashtextextended(p_phone,0));
 if (select count(*) from customer_auth_challenges where phone=p_phone and created_at>now()-interval '10 minutes')>=3 then raise exception 'rate limited'; end if;
 update customer_auth_challenges set consumed=true where phone=p_phone and not consumed;
 insert into customer_auth_challenges(phone,purpose,code_hash,expires_at) values(p_phone,p_purpose,p_hash,now()+interval '3 minutes') returning id into result;
 return result;
end $$;
create or replace function public.consume_customer_auth_code(p_phone text,p_purpose text,p_hash text)
returns boolean language plpgsql security definer set search_path=public as $$
declare c customer_auth_challenges%rowtype;
begin
 if p_phone is null or p_purpose is null or p_hash is null or length(p_hash)=0 then return false; end if;
 perform pg_advisory_xact_lock(hashtextextended(p_phone,0));
 select * into c from customer_auth_challenges where phone=p_phone and purpose=p_purpose and not consumed order by created_at desc limit 1 for update;
 if not found or c.expires_at<=now() or c.attempts>=5 then return false; end if;
 update customer_auth_challenges set attempts=attempts+1 where id=c.id;
 if c.code_hash<>p_hash then return false; end if;
 update customer_auth_challenges set consumed=true where id=c.id;
 return true;
end $$;
revoke all on function public.issue_customer_auth_code(text,text,text) from public,anon,authenticated;
revoke all on function public.consume_customer_auth_code(text,text,text) from public,anon,authenticated;
grant execute on function public.issue_customer_auth_code(text,text,text) to service_role;
grant execute on function public.consume_customer_auth_code(text,text,text) to service_role;
