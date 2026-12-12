-- Customer login lockout and session revocation. Service-role only, no client access.
create table if not exists public.customer_login_attempts(
 user_id uuid primary key,
 failures integer not null default 0,
 last_failure_at timestamptz,
 locked_until timestamptz
);
alter table public.customer_login_attempts enable row level security;
revoke all on public.customer_login_attempts from public,anon,authenticated;

-- Seconds the account is still locked (0 = not locked).
create or replace function public.customer_login_lock_seconds(p_user uuid)
returns integer language sql security definer set search_path=public as $$
 select coalesce((select greatest(0,ceil(extract(epoch from (locked_until-now()))))::int
  from customer_login_attempts where user_id=p_user),0)
$$;

-- 5 wrong passwords lock for 15 minutes; 10 or more lock for 60. Failures older than 24h start over.
create or replace function public.record_customer_login_failure(p_user uuid)
returns integer language plpgsql security definer set search_path=public as $$
declare f integer;
begin
 perform pg_advisory_xact_lock(hashtextextended(p_user::text,1));
 insert into customer_login_attempts(user_id,failures,last_failure_at) values(p_user,1,now())
 on conflict(user_id) do update set
  failures=case when customer_login_attempts.last_failure_at<now()-interval '24 hours' then 1 else customer_login_attempts.failures+1 end,
  last_failure_at=now()
 returning failures into f;
 if f>=10 then update customer_login_attempts set locked_until=now()+interval '60 minutes' where user_id=p_user;
 elsif f>=5 then update customer_login_attempts set locked_until=now()+interval '15 minutes' where user_id=p_user;
 end if;
 return f;
end $$;

create or replace function public.clear_customer_login_failures(p_user uuid)
returns void language sql security definer set search_path=public as $$
 delete from customer_login_attempts where user_id=p_user
$$;

-- Ends every session of a user (refresh tokens cascade). Used after password reset.
create or replace function public.revoke_customer_sessions(p_user uuid)
returns integer language plpgsql security definer set search_path=public,auth as $$
declare n integer;
begin
 delete from auth.sessions where user_id=p_user;
 get diagnostics n=row_count;
 return n;
end $$;

revoke all on function public.customer_login_lock_seconds(uuid) from public,anon,authenticated;
revoke all on function public.record_customer_login_failure(uuid) from public,anon,authenticated;
revoke all on function public.clear_customer_login_failures(uuid) from public,anon,authenticated;
revoke all on function public.revoke_customer_sessions(uuid) from public,anon,authenticated;
grant execute on function public.customer_login_lock_seconds(uuid) to service_role;
grant execute on function public.record_customer_login_failure(uuid) to service_role;
grant execute on function public.clear_customer_login_failures(uuid) to service_role;
grant execute on function public.revoke_customer_sessions(uuid) to service_role;
