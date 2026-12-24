-- 20270331_ask_thread_on_first_reply.sql
--
-- The shop's reply box dead-ended on a customer who has only ever written on
-- an order. `merchant_ask_reply` needs a thread, a thread is only ever created
-- by the customer's own `send_ask_message`, and a customer whose whole history
-- is order chats and complaints has never written in «اسأل عثمان» — so the
-- screen had nothing to answer into and said «الرد على العميل من اسأل عثمان»
-- with no way to do it.
--
-- This is the missing step and nothing else: given a customer, hand the shop
-- that customer's conversation, opening it the first time the shop answers.
--
--   merchant_ask_thread_for(p_customer)  the customer's thread, created if it
--                                        does not exist yet
--
-- Two decisions worth naming:
--
-- 1. It returns the thread and writes no message. The answer is still written
--    by `merchant_ask_reply`, so there is one path into a conversation and its
--    checks (an active product, a file in the customer's folder, a length on a
--    voice note) apply exactly as before.
-- 2. A conversation the shop had closed is opened again, the same way
--    `merchant_open_thread` opens it: the answer belongs to the new stretch,
--    the customer can read it and write back, and nothing from before the close
--    comes back on his screen.
--
-- A customer known only by a phone number has no profile and therefore no
-- conversation to open; the screen says so instead of pretending. That case is
-- unchanged.
--
-- Safe to re-run.

create or replace function public.merchant_ask_thread_for(p_customer uuid)
returns table (thread_id uuid)
language plpgsql
security definer
set search_path = public
as $$
declare
  v_role text;
  v_thread uuid;
begin
  select p.role into v_role from public.profiles p where p.id = auth.uid();
  if v_role is null or v_role not in ('merchant', 'staff', 'admin') then
    raise exception 'only the shop can open a conversation';
  end if;
  if p_customer is null then
    raise exception 'pick a customer first';
  end if;
  if not exists (select 1 from public.profiles p where p.id = p_customer) then
    raise exception 'this customer does not exist';
  end if;

  -- One conversation per customer: the unique key is what makes this safe to
  -- call on every send, from two devices at once, without ever writing a
  -- second thread for the same person.
  insert into public.customer_threads (customer_id)
  values (p_customer)
  on conflict (customer_id) do update set customer_id = excluded.customer_id
  returning id into v_thread;

  -- The shop answering a conversation it closed is the shop opening it.
  update public.customer_threads t
     set closed_at = null,
         closed_by = null
   where t.id = v_thread
     and t.closed_at is not null;

  return query select v_thread;
end;
$$;

comment on function public.merchant_ask_thread_for(uuid) is
  'The customer''s «اسأل عثمان» conversation, created on the shop''s first reply so the reply box never dead-ends; opens a closed one.';

revoke all privileges on function public.merchant_ask_thread_for(uuid)
  from public, anon, authenticated, service_role;
grant execute on function public.merchant_ask_thread_for(uuid) to authenticated;
