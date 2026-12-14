-- 20261213_push_new_order_driver.sql
--
-- A new order that a captain can claim pings every driver who has a device
-- token, on the delivery app's own channel: osman_delivery_orders_v2, the one
-- that carries the new-order sound (delivery_alert_8_soft_triple_beep). Mirrors
-- 20261213_push_new_order_v2 (the merchant one): the notification row is
-- inserted here, and send-push writes the delivery row from the same id.
--
-- "Claimable" is the app's own rule, from claim-order: CLAIMABLE =
-- confirmed, preparing, onTheWay, with no driver yet. The order is usually
-- inserted as pending and becomes claimable when the merchant confirms it, so
-- the trigger listens to the status change as well as to the insert.
--
-- Broadcast, not zones: the schema has no availability, shift or online signal
-- to narrow by, and at two drivers a zone filter would be noise. Zones are a
-- later option.
--
-- Reversible: drop trigger push_new_order_driver on public.orders; drop
-- function public.push_new_order_driver();

create or replace function public.push_new_order_driver()
returns trigger
language plpgsql
security definer
set search_path = public, extensions, net, vault
as $$
declare
  v_key text;
  v_url text := 'https://jswandwvasileehciyyt.supabase.co/functions/v1/send-push';
  v_body text;
  v_title text := 'طلب جديد للتوصيل 🛵';
  v_row record;
begin
  begin
    if new.status not in ('confirmed', 'preparing', 'onTheWay') then
      return new;
    end if;
    if new.driver_id is not null then
      return new;
    end if;
    if tg_op = 'UPDATE' and old.status = new.status then
      return new;
    end if;

    v_body := 'طلب ' || coalesce(new.code, '') || ' مستني كابتن يستلمه';

    select decrypted_secret into v_key
    from vault.decrypted_secrets
    where name = 'send_push_service_key'
    limit 1;

    for v_row in
      insert into public.notifications (user_id, title, body, kind, order_id)
      select p.id, v_title, v_body, 'order', new.id
      from public.profiles p
      join public.device_tokens d
        on d.phone = p.phone and d.app = 'delivery'
      where p.role = 'driver' and p.phone is not null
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
            'app', 'delivery',
            'user_ids', jsonb_build_array(v_row.user_id),
            'title', v_title,
            'body', v_body,
            'channel_id', 'osman_delivery_orders_v2',
            'notification_id', v_row.id,
            'data', jsonb_build_object(
              'type', 'new_order',
              'order_id', new.id
            )
          ),
          timeout_milliseconds := 5000
        );
      end if;
    end loop;
  exception when others then
    raise warning 'push_new_order_driver skipped for order %: %', new.id, sqlerrm;
  end;

  return new;
end $$;

drop trigger if exists push_new_order_driver on public.orders;
create trigger push_new_order_driver
after insert or update of status on public.orders
for each row
execute function public.push_new_order_driver();
