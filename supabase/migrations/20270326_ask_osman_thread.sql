-- 20270326_ask_osman_thread.sql
--
-- «اسأل عثمان» becomes one conversation between the customer and the shop:
-- complaints, support and the old assistant are the same screen now, and
-- nothing answers the customer automatically. A message goes straight to the
-- shop, on the same inbox the per-order chat already feeds.
--
-- Three rules from the shop owner, and how the schema keeps them:
--
--   1. The conversation is one per customer, not one per order. A customer
--      with four orders still has one conversation with the shop.
--   2. It stays visible on both sides until the merchant closes it. Closing
--      does not delete anything: it stamps `visible_from`, and every read
--      shows only the messages written after that stamp. Both sides see an
--      empty conversation at the same moment, the history stays on the server
--      for the shop to look back at, and a new message opens a new stretch.
--   3. A message can be text, a voice note or a photo. The media itself lives
--      in the private `chat-media` bucket, one folder per customer, and the
--      message row carries the path and the length of a voice note.
--
-- The per-order chat (public.order_messages) is untouched: this is a second
-- conversation, not a replacement, and the merchant inbox folds both into the
-- same customer thread.
--
-- Safe to re-run.

-- ── the conversation ───────────────────────────────────────────────────────

create table if not exists public.customer_threads (
  id uuid primary key default gen_random_uuid(),
  customer_id uuid not null references public.profiles (id) on delete cascade,
  opened_at timestamptz not null default now(),
  -- The last time the shop closed the conversation. Everything written at or
  -- before this stamp is history and shows to nobody.
  visible_from timestamptz,
  closed_at timestamptz,
  closed_by uuid references public.profiles (id) on delete set null,
  unique (customer_id)
);

create table if not exists public.customer_thread_messages (
  id uuid primary key default gen_random_uuid(),
  thread_id uuid not null references public.customer_threads (id) on delete cascade,
  customer_id uuid not null references public.profiles (id) on delete cascade,
  sender_id uuid not null,
  sender_role text not null check (sender_role in ('customer', 'merchant', 'staff', 'admin')),
  kind text not null default 'text' check (kind in ('text', 'voice', 'photo', 'product')),
  body text not null default '',
  media_path text,
  duration_ms integer,
  -- A product the shop sent into the conversation: the customer taps the card
  -- and lands on that product's own page.
  product_id text references public.products (id) on delete set null,
  created_at timestamptz not null default now()
);

create index if not exists customer_thread_messages_thread_idx
  on public.customer_thread_messages (thread_id, created_at);
create index if not exists customer_thread_messages_customer_idx
  on public.customer_thread_messages (customer_id, created_at desc);

-- Privileges by hand, as everywhere else in this repo: the schema's default
-- ACL would hand anon and service_role broad rights on a fresh deploy.
revoke all privileges on table public.customer_threads
  from public, anon, authenticated, service_role;
revoke all privileges on table public.customer_thread_messages
  from public, anon, authenticated, service_role;
-- Read only, on purpose. A message is written by send_ask_message() and an
-- answer by merchant_ask_reply(); both are SECURITY DEFINER and both set the
-- thread and the customer themselves. Handing the client INSERT on these
-- tables would let a row name any thread it liked, and a policy that only
-- checks sender_id = auth.uid() cannot tell whose thread that is.
grant select on table public.customer_threads to authenticated;
grant select on table public.customer_thread_messages to authenticated;

alter table public.customer_threads enable row level security;
alter table public.customer_thread_messages enable row level security;

-- A customer reads and opens only his own conversation; the shop reads all.
drop policy if exists "customer_threads_own" on public.customer_threads;
create policy "customer_threads_own" on public.customer_threads
  for select using (
    customer_id = auth.uid()
    or exists (select 1 from public.profiles p
                where p.id = auth.uid() and p.role in ('merchant', 'staff', 'admin'))
  );

-- No INSERT policy on either table for the client, by design: writes happen
-- only inside the two functions below, which are the only place that knows
-- which thread belongs to which customer.

-- ── the customer's side ────────────────────────────────────────────────────

-- The conversation the app draws: the thread, whether it is open, and every
-- message written after the shop last closed it.
drop function if exists public.my_ask_thread();

create or replace function public.my_ask_thread()
returns table (
  thread_id uuid,
  is_open boolean,
  message_id uuid,
  sender_role text,
  kind text,
  body text,
  media_path text,
  duration_ms integer,
  product_id text,
  created_at timestamptz
)
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  v_me uuid := auth.uid();
  v_thread public.customer_threads;
begin
  if v_me is null then
    return;
  end if;
  select * into v_thread from public.customer_threads t where t.customer_id = v_me;
  if not found then
    return;
  end if;

  return query
  select v_thread.id,
         v_thread.closed_at is null,
         m.id,
         m.sender_role,
         m.kind,
         m.body,
         m.media_path,
         m.duration_ms,
         m.product_id,
         m.created_at
    from public.customer_thread_messages m
   where m.thread_id = v_thread.id
     -- Both, not one: the thread is the caller's and the message must say so
     -- as well, so a row that points at somebody else's thread never reaches
     -- a customer screen even if one ever gets written.
     and m.customer_id = v_me
     and m.created_at > coalesce(v_thread.visible_from, '-infinity'::timestamptz)
   order by m.created_at asc
   limit 300;
end;
$$;

revoke all privileges on function public.my_ask_thread()
  from public, anon, authenticated, service_role;
grant execute on function public.my_ask_thread() to authenticated;

-- Sending. One call for all three kinds, so the app never has to decide which
-- table to write: it says what the message is and the server opens the
-- conversation if this is the first one.
create or replace function public.send_ask_message(
  p_kind text,
  p_body text default '',
  p_media_path text default null,
  p_duration_ms integer default null
)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  v_me uuid := auth.uid();
  v_role text;
  v_thread_id uuid;
  v_id uuid;
begin
  if v_me is null then
    raise exception 'sign in first';
  end if;
  -- A product card is the shop's to send, so it is not on this list.
  if p_kind not in ('text', 'voice', 'photo') then
    raise exception 'a message is text, a voice note or a photo';
  end if;
  if p_kind = 'text' and coalesce(btrim(p_body), '') = '' then
    raise exception 'write something first';
  end if;
  if p_kind in ('voice', 'photo') and coalesce(btrim(p_media_path), '') = '' then
    raise exception 'the file did not arrive';
  end if;

  -- This conversation is the customer's. A driver account is not a customer
  -- and must not open one.
  select p.role into v_role from public.profiles p where p.id = v_me;
  if v_role is distinct from 'customer' then
    raise exception 'only a customer writes here';
  end if;

  -- The file has to be the customer's own: the path is the folder the upload
  -- went to, and nothing else is accepted. A path outside it would let one
  -- account point at another account's photo or voice note.
  if p_kind in ('voice', 'photo')
     and left(btrim(p_media_path), length(v_me::text) + 1) <> v_me::text || '/' then
    raise exception 'the file is not in this customer''s folder';
  end if;

  -- A voice note carries how long it is; text and a photo carry nothing.
  if p_kind = 'voice' and coalesce(p_duration_ms, 0) <= 0 then
    raise exception 'a voice note carries its length';
  end if;
  if p_kind <> 'voice' and p_duration_ms is not null then
    raise exception 'only a voice note carries a length';
  end if;

  -- A text carries no file at all. Without this a text call could still write
  -- a path that never went through the folder check above.
  if p_kind = 'text' and nullif(btrim(p_media_path), '') is not null then
    raise exception 'a text message carries no file';
  end if;

  insert into public.customer_threads (customer_id)
  values (v_me)
  on conflict (customer_id) do update set customer_id = excluded.customer_id
  returning id into v_thread_id;

  -- A customer writing again after the shop closed it opens a new stretch:
  -- the closed stamp is cleared, the old messages stay hidden behind
  -- `visible_from`, and the shop sees an open conversation waiting for it.
  update public.customer_threads t
     set closed_at = null,
         closed_by = null
   where t.id = v_thread_id;

  insert into public.customer_thread_messages
    (thread_id, customer_id, sender_id, sender_role, kind, body, media_path, duration_ms)
  values
    (v_thread_id, v_me, v_me, 'customer',
     p_kind,
     coalesce(btrim(p_body), ''),
     case when p_kind in ('voice', 'photo') then nullif(btrim(p_media_path), '') end,
     case when p_kind = 'voice' then p_duration_ms end)
  returning id into v_id;

  return v_id;
end;
$$;

revoke all privileges on function public.send_ask_message(text, text, text, integer)
  from public, anon, authenticated, service_role;
grant execute on function public.send_ask_message(text, text, text, integer) to authenticated;

-- ── the shop's side ────────────────────────────────────────────────────────

drop function if exists public.merchant_ask_threads();

create or replace function public.merchant_ask_threads(
  p_status text default 'open'
)
returns table (
  thread_id uuid,
  customer_id uuid,
  customer_name text,
  customer_phone text,
  is_open boolean,
  closed_at timestamptz,
  last_at timestamptz,
  last_body text,
  last_kind text,
  last_role text,
  unread_count integer
)
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  v_role text;
begin
  select p.role into v_role from public.profiles p where p.id = auth.uid();
  if v_role is null or v_role not in ('merchant', 'staff', 'admin') then
    raise exception 'only the shop can read the inbox';
  end if;
  if p_status not in ('open', 'closed', 'all') then
    raise exception 'a conversation is open, closed or both';
  end if;

  return query
  select t.id,
         t.customer_id,
         p.name,
         p.phone,
         t.closed_at is null,
         t.closed_at,
         last_msg.at,
         last_msg.body,
         last_msg.kind,
         last_msg.role,
         coalesce(unread.n, 0)
    from public.customer_threads t
    join public.profiles p on p.id = t.customer_id
    left join lateral (
      select m.created_at as at, m.body, m.kind, m.sender_role as role
        from public.customer_thread_messages m
       where m.thread_id = t.id
       -- The shop always sees a preview. A visible message wins; when there is
       -- none — a closed conversation, or one the shop reopened and has not
       -- answered yet — the newest line of the record stands in for it, since
       -- the shop can read that record in full anyway. The customer's own read
       -- is not this query and still shows nothing before the cutoff.
       order by (m.created_at > coalesce(t.visible_from, '-infinity'::timestamptz)) desc,
                m.created_at desc
       limit 1
    ) last_msg on true
    left join lateral (
      select count(*)::int as n
        from public.customer_thread_messages m
       where m.thread_id = t.id
         and m.sender_role = 'customer'
         and m.created_at > coalesce(t.visible_from, '-infinity'::timestamptz)
         and m.created_at > coalesce((
               select r.read_at from public.merchant_thread_reads r
                where r.thread_key = 'c:' || t.customer_id::text
             ), '-infinity'::timestamptz)
    ) unread on true
   where last_msg.at is not null
     and (p_status = 'all'
          or (p_status = 'closed' and t.closed_at is not null)
          or (p_status = 'open' and t.closed_at is null))
   order by last_msg.at desc
   limit 200;
end;
$$;

revoke all privileges on function public.merchant_ask_threads(text)
  from public, anon, authenticated, service_role;
grant execute on function public.merchant_ask_threads(text) to authenticated;

-- Closing. The shop does it from its side; both sides stop seeing the
-- conversation at once, because every read compares against `visible_from`.
create or replace function public.close_ask_thread(p_thread uuid)
returns boolean
language plpgsql
security definer
set search_path = public
as $$
declare
  v_role text;
begin
  select p.role into v_role from public.profiles p where p.id = auth.uid();
  if v_role is null or v_role not in ('merchant', 'staff', 'admin') then
    raise exception 'only the shop can close a conversation';
  end if;

  update public.customer_threads t
     set closed_at = now(),
         closed_by = auth.uid(),
         visible_from = now()
   where t.id = p_thread
     and t.closed_at is null;
  return found;
end;
$$;

revoke all privileges on function public.close_ask_thread(uuid)
  from public, anon, authenticated, service_role;
grant execute on function public.close_ask_thread(uuid) to authenticated;

-- A message from the customer is what the shop has to hear about, on the same
-- notification the per-order chat already uses.
create or replace function public.notify_ask_message()
returns trigger
language plpgsql
security definer
set search_path = public, extensions, net, vault
as $$
declare
  v_key text;
  v_url text := 'https://jswandwvasileehciyyt.supabase.co/functions/v1/send-push';
  v_name text;
  v_body text;
  v_row record;
begin
  -- A push must never cost the customer his message, so the whole thing is
  -- wrapped the way push_customer_message already does it.
  begin
    if new.sender_role is distinct from 'customer' then
      return new;
    end if;

    select nullif(btrim(p.name), '') into v_name
      from public.profiles p where p.id = new.customer_id;

    v_body := case new.kind
                when 'voice' then 'فويس نوت'
                when 'photo' then 'صورة'
                else coalesce(nullif(btrim(new.body), ''), 'رسالة جديدة')
              end;
    if char_length(v_body) > 120 then
      v_body := left(v_body, 117) || '...';
    end if;

    select decrypted_secret into v_key
      from vault.decrypted_secrets
      where name = 'send_push_service_key'
      limit 1;

    for v_row in
      insert into public.notifications (user_id, title, body, kind)
      select p.id,
             case when v_name is not null then 'رسالة من ' || v_name else 'رسالة من عميل' end,
             v_body,
             'order'
        from public.profiles p
       where p.role = 'merchant' and p.phone is not null
      returning id, user_id
    loop
      if v_key is not null then
        perform net.http_post(
          url := v_url,
          headers := jsonb_build_object(
            'Content-Type', 'application/json',
            'Authorization', 'Bearer ' || v_key
          ),
          body := jsonb_build_object(
            'app', 'merchant',
            'user_ids', jsonb_build_array(v_row.user_id),
            'title', case when v_name is not null then 'رسالة من ' || v_name else 'رسالة من عميل' end,
            'body', v_body,
            'channel_id', 'osman_merchant_messages_v1',
            'notification_id', v_row.id,
            'data', jsonb_build_object(
              'type', 'customer_message',
              'thread_key', 'c:' || new.customer_id::text
            )
          ),
          timeout_milliseconds := 5000
        );
      end if;
    end loop;
  exception when others then
    raise warning 'notify_ask_message skipped for message %: %', new.id, sqlerrm;
  end;
  return new;
end;
$$;

revoke all privileges on function public.notify_ask_message()
  from public, anon, authenticated, service_role;

drop trigger if exists notify_ask_message on public.customer_thread_messages;
create trigger notify_ask_message
after insert on public.customer_thread_messages
for each row
execute function public.notify_ask_message();

-- ── where the files live ───────────────────────────────────────────────────
--
-- Private bucket: a photo of a receipt or a voice note is not public content.
-- The app uploads to `chat-media/<customer uuid>/<file>` and reads it back
-- through a signed URL, the way delivery documents already do.

insert into storage.buckets (id, name, public)
values ('chat-media', 'chat-media', false)
on conflict (id) do nothing;

drop policy if exists "chat_media_own_write" on storage.objects;
create policy "chat_media_own_write" on storage.objects
  for insert to authenticated
  with check (
    bucket_id = 'chat-media'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

drop policy if exists "chat_media_read" on storage.objects;
create policy "chat_media_read" on storage.objects
  for select to authenticated
  using (
    bucket_id = 'chat-media'
    and (
      (storage.foldername(name))[1] = auth.uid()::text
      or exists (select 1 from public.profiles p
                  where p.id = auth.uid() and p.role in ('merchant', 'staff', 'admin'))
    )
  );
