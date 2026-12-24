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
create or replace function public.merchant_ask_messages(p_thread uuid)
returns table (
  message_id uuid,
  sender_role text,
  kind text,
  body text,
  media_path text,
  duration_ms integer,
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
  select m.id, m.sender_role, m.kind, m.body, m.media_path, m.duration_ms, m.created_at
    from public.customer_thread_messages m
   where m.thread_id = v_thread.id
     and m.created_at > coalesce(v_thread.visible_from, '-infinity'::timestamptz)
   order by m.created_at asc
   limit 300;
end;
$$;

revoke all privileges on function public.merchant_ask_messages(uuid)
  from public, anon, authenticated, service_role;
grant execute on function public.merchant_ask_messages(uuid) to authenticated;

-- The shop's answer. It belongs to the customer's thread, and the customer's
-- waiting clock stops on it because a non-customer message is now in the
-- stretch.
create or replace function public.merchant_ask_reply(
  p_thread uuid,
  p_body text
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
  if coalesce(btrim(p_body), '') = '' then
    raise exception 'write something first';
  end if;

  select t.customer_id into v_customer
    from public.customer_threads t where t.id = p_thread;
  if v_customer is null then
    raise exception 'this conversation does not exist';
  end if;

  insert into public.customer_thread_messages
    (thread_id, customer_id, sender_id, sender_role, kind, body)
  values
    (p_thread, v_customer, auth.uid(), v_role, 'text', btrim(p_body))
  returning id into v_id;

  return v_id;
end;
$$;

revoke all privileges on function public.merchant_ask_reply(uuid, text)
  from public, anon, authenticated, service_role;
grant execute on function public.merchant_ask_reply(uuid, text) to authenticated;
