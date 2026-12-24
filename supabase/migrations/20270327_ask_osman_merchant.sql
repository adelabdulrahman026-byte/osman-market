-- 20270327_ask_osman_merchant.sql
--
-- The shop's side of «اسأل عثمان»: read the conversation, answer it, and close
-- it. 20270326 built the customer's side and the shop's list; without these two
-- functions the shop could see a thread's last line and nothing else, and had
-- no way to answer — which would leave the customer's waiting clock running
-- forever.
--
-- Both are merchant-guarded the same way the rest of the inbox is: the role on
-- the caller's own profile decides, and a customer calling either one gets an
-- error rather than an empty list.
--
-- Safe to re-run.

-- The messages of one conversation, newest rule first: only what the shop can
-- still see, which is what was written after it last closed the thread.
drop function if exists public.merchant_ask_messages(uuid);
drop function if exists public.merchant_ask_messages(uuid, boolean);

create or replace function public.merchant_ask_messages(
  p_thread uuid,
  p_full boolean default false
)
returns table (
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
  v_role text;
  v_thread public.customer_threads;
begin
  select p.role into v_role from public.profiles p where p.id = auth.uid();
  if v_role is null or v_role not in ('merchant', 'staff', 'admin') then
    raise exception 'only the shop can read a conversation';
  end if;

  select * into v_thread from public.customer_threads t where t.id = p_thread;
  if not found then
    return;
  end if;

  return query
  select m.id, m.sender_role, m.kind, m.body, m.media_path, m.duration_ms,
         m.product_id, m.created_at
    from public.customer_thread_messages m
   where m.thread_id = v_thread.id
     -- The message must belong to the customer this thread is about, so a row
     -- that ever pointed elsewhere is not shown as this customer's words.
     and m.customer_id = v_thread.customer_id
     -- p_full is the closed conversation: the shop keeps the whole record,
     -- including everything written before it was closed. The customer's read
     -- never takes this path and stays cleared after the close.
     and (p_full
          or m.created_at > coalesce(v_thread.visible_from, '-infinity'::timestamptz))
   order by m.created_at asc
   limit 300;
end;
$$;

revoke all privileges on function public.merchant_ask_messages(uuid, boolean)
  from public, anon, authenticated, service_role;
grant execute on function public.merchant_ask_messages(uuid, boolean) to authenticated;

-- The shop's answer: text, a photo or a voice note, the same three the
-- customer can send. The media lives in the customer's own folder in the
-- private bucket, so the customer can read it back through a signed URL.
create or replace function public.merchant_ask_reply(
  p_thread uuid,
  p_kind text default 'text',
  p_body text default '',
  p_media_path text default null,
  p_duration_ms integer default null,
  p_product_id text default null
)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  v_role text;
  v_customer uuid;
  v_id uuid;
begin
  select p.role into v_role from public.profiles p where p.id = auth.uid();
  if v_role is null or v_role not in ('merchant', 'staff', 'admin') then
    raise exception 'only the shop can answer here';
  end if;
  if p_kind not in ('text', 'voice', 'photo', 'product') then
    raise exception 'a message is text, a voice note, a photo or a product';
  end if;
  if p_kind = 'text' and coalesce(btrim(p_body), '') = '' then
    raise exception 'write something first';
  end if;
  if p_kind in ('voice', 'photo') and coalesce(btrim(p_media_path), '') = '' then
    raise exception 'the file did not arrive';
  end if;
  -- A card the customer can tap has to lead somewhere: an inactive or
  -- deleted product would open a page that is gone.
  if p_kind = 'product' and not exists (
       select 1 from public.products p
        where p.id = p_product_id
          and coalesce(p.is_active, true)
     ) then
    raise exception 'pick an active product from the catalogue';
  end if;

  -- A voice note carries its length; text, a photo and a product carry none.
  if p_kind = 'voice' and coalesce(p_duration_ms, 0) <= 0 then
    raise exception 'a voice note carries its length';
  end if;
  if p_kind <> 'voice' and p_duration_ms is not null then
    raise exception 'only a voice note carries a length';
  end if;

  -- A text or a product carries no file at all, so an unchecked path can
  -- never reach the row.
  if p_kind in ('text', 'product')
     and nullif(btrim(p_media_path), '') is not null then
    raise exception 'a text message carries no file';
  end if;

  select t.customer_id into v_customer
    from public.customer_threads t where t.id = p_thread;
  if v_customer is null then
    raise exception 'this conversation does not exist';
  end if;

  -- A closed conversation is a deliberate act by the shop. Answering it would
  -- put a message past the cutoff the customer can no longer see, so the shop
  -- opens it first and the answer belongs to the new stretch.
  if exists (select 1 from public.customer_threads t
              where t.id = p_thread and t.closed_at is not null) then
    raise exception 'this conversation is closed — open it first';
  end if;

  -- The file has to be in the customer's own folder, which is what makes it
  -- readable by him and by nobody else.
  if p_kind in ('voice', 'photo')
     and left(btrim(p_media_path), length(v_customer::text) + 1) <> v_customer::text || '/' then
    raise exception 'the file is not in this customer''s folder';
  end if;

  insert into public.customer_thread_messages
    (thread_id, customer_id, sender_id, sender_role, kind, body, media_path,
     duration_ms, product_id)
  values
    (p_thread, v_customer, auth.uid(), v_role, p_kind,
     coalesce(btrim(p_body), ''), nullif(btrim(p_media_path), ''), p_duration_ms,
     case when p_kind = 'product' then p_product_id end)
  returning id into v_id;

  return v_id;
end;
$$;

-- The two-argument shape from the first draft is gone: one function, one
-- signature, so nothing can reach the text-only path by habit.
drop function if exists public.merchant_ask_reply(uuid, text);
drop function if exists public.merchant_ask_reply(uuid, text, text, text, integer);

revoke all privileges on function public.merchant_ask_reply(uuid, text, text, text, integer, text)
  from public, anon, authenticated, service_role;
grant execute on function public.merchant_ask_reply(uuid, text, text, text, integer, text) to authenticated;

-- ── the shop may write into the customer's folder ──────────────────────────
--
-- 20270326 lets every signed-in user write only in their own folder. A merchant
-- answering with a photo has to write into the customer's folder, which is what
-- makes the file readable by that customer afterwards.

drop policy if exists "chat_media_merchant_write" on storage.objects;
create policy "chat_media_merchant_write" on storage.objects
  for insert to authenticated
  with check (
    bucket_id = 'chat-media'
    and exists (select 1 from public.profiles p
                 where p.id = auth.uid() and p.role in ('merchant', 'staff', 'admin'))
  );

-- Opening. The shop's answer to a closed conversation: the customer can write
-- again and the shop can answer, but nothing from before the close comes back
-- on the customer's screen — that stretch is over.
create or replace function public.merchant_open_thread(p_thread uuid)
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
    raise exception 'only the shop can open a conversation';
  end if;

  update public.customer_threads t
     set closed_at = null,
         closed_by = null
   where t.id = p_thread
     and t.closed_at is not null;
  return found;
end;
$$;

revoke all privileges on function public.merchant_open_thread(uuid)
  from public, anon, authenticated, service_role;
grant execute on function public.merchant_open_thread(uuid) to authenticated;
