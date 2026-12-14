-- 20261214_register_device_token.sql
-- Applied to live project jswandwvasileehciyyt on 2026-12-14.
-- Every customer app launch was refused a device token: 42501, "new row violates
-- row-level security policy (USING expression)". The insert policy was fine; the
-- upsert hit a token row that already existed under a different phone (the same
-- handset signed in as another number), and the update policy correctly refused.
-- The phone is now decided by the server from the caller profile, and the token is
-- the capability, so no client sends a phone and no format can disagree.
-- Proved: the token that was refused registers through this and its row moves to
-- the caller's own number (rolled back).

create or replace function public.register_device_token(
  p_token text, p_app text, p_platform text
) returns void language plpgsql security definer set search_path = 'public' as $$
declare
  v_phone text;
  v_old text;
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

  insert into public.device_tokens (token, phone, app, platform, created_at, updated_at)
  values (p_token, v_phone, p_app, p_platform, now(), now())
  on conflict (token) do update set
    phone = v_phone,
    app = excluded.app,
    platform = excluded.platform,
    updated_at = now();
end $$;

revoke all on function public.register_device_token(text, text, text) from public, anon;
grant execute on function public.register_device_token(text, text, text) to authenticated;
