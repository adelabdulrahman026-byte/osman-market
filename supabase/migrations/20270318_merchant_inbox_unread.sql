-- 20270318_merchant_inbox_unread.sql
--
-- The number the orders header shows beside «الرسائل»: how many customer
-- messages and complaints the store has not opened yet.
--
-- It is the same rule merchant_inbox() uses for its per-thread count, so the
-- door and the list can never disagree: a customer message or a complaint
-- newer than that thread's read mark counts, and the store's own replies do
-- not.
--
-- Safe to re-run: create or replace.

create or replace function public.merchant_inbox_unread()
returns integer
language plpgsql
security definer set search_path = public
as $$
declare
  v_total integer := 0;
begin
  if not exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.role = 'merchant'
  ) then
    raise exception 'merchant_inbox_unread is for merchant accounts only';
  end if;

  select coalesce(sum(n), 0)::integer into v_total
  from (
    -- Order chat: a customer's messages after the mark on that customer.
    select count(*) as n
    from public.order_messages om
    join public.orders o on o.id = om.order_id
    left join public.merchant_thread_reads rd
      on rd.thread_key = 'c:' || o.user_id::text
    where om.sender_role = 'customer'
      and om.created_at > coalesce(rd.read_at, '-infinity'::timestamptz)

    union all

    -- Complaints: tied to the customer by order code when it matches,
    -- otherwise standing on their own by phone, exactly as the list does.
    select count(*) as n
    from public.complaints c
    left join public.orders o
      on nullif(btrim(c.order_code), '') is not null
     and o.code = btrim(c.order_code)
    left join public.merchant_thread_reads rd
      on rd.thread_key = coalesce(
           'c:' || o.user_id::text,
           case when nullif(btrim(c.phone), '') is not null
                then 'p:' || btrim(c.phone) end
         )
    where c.created_at > coalesce(rd.read_at, '-infinity'::timestamptz)
  ) s;

  return v_total;
end;
$$;

-- Same hardening as the inbox migration: no default-ACL rights for anon or
-- service_role, and only a signed-in caller may execute.
revoke all privileges on function public.merchant_inbox_unread() from public, anon, authenticated, service_role;
grant execute on function public.merchant_inbox_unread() to authenticated;
