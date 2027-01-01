-- 20270353_device_tokens_provider.sql
-- Not applied to the live project yet.
--
-- A Huawei phone sold without Google services cannot reach Firebase at all, so
-- the apps carry a second push channel (Huawei Push Kit) beside the first one.
-- A Huawei token is meaningless to Google and a Firebase token is meaningless
-- to Huawei, so every row has to say which service it belongs to before the
-- sender can choose the right API.
--
-- Everything registered before this migration is Firebase by definition, so the
-- column defaults to 'fcm' and every app already installed keeps working: the
-- three-argument registration it calls still resolves, to the same function
-- with the default applied.

alter table public.device_tokens
  add column if not exists provider text not null default 'fcm';

do $$
begin
  if not exists (
    select 1 from pg_constraint where conname = 'device_tokens_provider_check'
  ) then
    alter table public.device_tokens
      add constraint device_tokens_provider_check
      check (provider in ('fcm', 'hms'));
  end if;
end $$;

-- The four-argument form is the only one left: a three-argument call from an
-- app built before Huawei support finds it through the default. Keeping the old
-- three-argument function alongside it would make every call ambiguous.
drop function if exists public.register_device_token(text, text, text);

create or replace function public.register_device_token(
  p_token text, p_app text, p_platform text, p_provider text default 'fcm'
) returns void language plpgsql security definer set search_path = 'public' as $$
declare
  v_phone text;
  v_old text;
  v_provider text := case when lower(coalesce(p_provider, 'fcm')) = 'hms' then 'hms' else 'fcm' end;
begin
  if auth.uid() is null then
    raise exception 'unauthorized';
  end if;
  select phone into v_phone from public.profiles where id = auth.uid();
  if v_phone is null or length(regexp_replace(v_phone, '\D', '', 'g')) < 10 then
    raise exception 'no phone on this account';
  end if;
  if p_token is null or length(p_token) < 20 then
    raise exception 'invalid token';
  end if;

  select phone into v_old from public.device_tokens where token = p_token;
  if v_old is not null and v_old <> v_phone then
    insert into public.push_diagnostics(user_id, app, stage, detail, platform)
    values (auth.uid(), p_app, 'token_moved',
            'token was held by ' || v_old || ', now ' || v_phone, p_platform);
  end if;

  insert into public.device_tokens (token, phone, app, platform, provider, created_at, updated_at)
  values (p_token, v_phone, p_app, p_platform, v_provider, now(), now())
  on conflict (token) do update set
    phone = v_phone,
    app = excluded.app,
    platform = excluded.platform,
    provider = excluded.provider,
    updated_at = now();
end $$;

revoke all on function public.register_device_token(text, text, text, text) from public, anon;
grant execute on function public.register_device_token(text, text, text, text) to authenticated;
