-- 20270320_merchant_message_push.sql
--
-- A customer writes in the order chat and the merchant hears it: one push to
-- every merchant device, on the messages channel, osman_merchant_messages_v1,
-- which is the channel that carries the double ding
-- (merchant_message_5_double_ding). Not the order marimba and not the safety
-- siren: a message is not an order arriving.
--
-- The channel is named in the payload and send-push puts it on the FCM
-- message, so Android plays that channel's sound. The channel already exists
-- in the merchant app, and its sound was fixed at creation, which is why the
-- name must not change here: a different name is a different channel with no
-- sound of its own.
--
-- What is not new: pg_net, the vault secret 'send_push_service_key',
-- public.notifications, public.device_tokens and the send-push function are
-- all already in use by the merchant «طلب جديد» push. This mirrors that
-- function: the notification row is written here, in the same transaction as
-- the message, and send-push writes the delivery row from the id.
--
-- The notification is written with kind 'order' on purpose. The live check
-- constraint on public.notifications allows order, offer, account, zone,
-- payment, promo, system and substitution, and nothing for messages; altering
-- a live constraint for a label is not worth doing in this migration. When
-- that constraint is next touched, add 'message' to it and switch this row to
-- the new kind.
--
-- Only the customer's own messages fire it. The store's replies are
-- sender_role 'merchant' and never come back to the store as a push.
--
-- Reversible:
--   drop trigger if exists push_customer_message on public.order_messages;
--   drop function if exists public.push_customer_message();

create or replace function public.push_customer_message()
returns trigger
language plpgsql
security definer
set search_path = public, extensions, net, vault
as $$
declare
  v_key text;
  v_url text := 'https://jswandwvasileehciyyt.supabase.co/functions/v1/send-push';
  v_customer uuid;
  v_name text;
  v_title text;
  v_body text;
  v_row record;
begin
  begin
    if new.sender_role is distinct from 'customer' then
      return new;
    end if;

    -- The thread is the customer, so a message on an order with no account
    -- has nobody to name and no thread to open. merchant_inbox() drops those
    -- the same way; there is no point pushing a door that does not exist.
    select o.user_id into v_customer
    from public.orders o
    where o.id = new.order_id;
    if v_customer is null then
      return new;
    end if;

    select nullif(btrim(p.name), '') into v_name
    from public.profiles p
    where p.id = v_customer;

    v_title := case
      when v_name is not null then 'رسالة من ' || v_name
      else 'رسالة من عميل'
    end;

    -- One line, not a paragraph: a long message is opened in the thread, not
    -- read off the lock screen.
    v_body := coalesce(nullif(btrim(new.body), ''), 'رسالة جديدة');
    if char_length(v_body) > 120 then
      v_body := left(v_body, 117) || '...';
    end if;

    select decrypted_secret into v_key
    from vault.decrypted_secrets
    where name = 'send_push_service_key'
    limit 1;

    for v_row in
      insert into public.notifications (user_id, title, body, kind, order_id)
      select p.id, v_title, v_body, 'order', new.order_id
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
            'title', v_title,
            'body', v_body,
            'channel_id', 'osman_merchant_messages_v1',
            'notification_id', v_row.id,
            'data', jsonb_build_object(
              'type', 'customer_message',
              'order_id', new.order_id,
              'thread_key', 'c:' || v_customer::text
            )
          ),
          timeout_milliseconds := 5000
        );
      end if;
    end loop;
  exception when others then
    -- A push must never cost the customer his message.
    raise warning 'push_customer_message skipped for message %: %', new.id, sqlerrm;
  end;

  return new;
end $$;

-- EXECUTE goes to PUBLIC by default and the API roles inherit it: without this, anyone with the anon key can call it.
revoke execute on function public.push_customer_message() from public, anon, authenticated, service_role;

drop trigger if exists push_customer_message on public.order_messages;
create trigger push_customer_message
after insert on public.order_messages
for each row
execute function public.push_customer_message();
