-- public.push_new_order() — the merchant «طلب جديد» push on a new order.
--
-- This function only ever existed in the live database (project
-- jswandwvasileehciyyt). The repo had no definition of it, so the unpaid-order
-- migration, which recreates the trigger that calls it, could not be replayed on
-- a fresh project. It is added here, before that migration, so a from-scratch
-- deploy works.
--
-- What it needs to exist first:
--   * extensions pg_net (net.http_post) and supabase_vault (vault.decrypted_secrets)
--   * a vault secret named 'send_push_service_key'
--   * public.notifications and public.profiles
--   * the send-push edge function at the URL in v_url
-- The project URL is written into the body; a copy on another project needs that
-- line changed.

create extension if not exists pg_net;

CREATE OR REPLACE FUNCTION public.push_new_order()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions', 'net', 'vault'
AS $function$
declare
  v_key text;
  v_url text := 'https://jswandwvasileehciyyt.supabase.co/functions/v1/send-push';
  v_body text;
  v_title text := 'طلب جديد 🛒';
  v_row record;
begin
  begin
    v_body := 'طلب ' || coalesce(new.code, '') || ' بقيمة ' ||
      coalesce(to_char(new.total, 'FM999999990.00'), '') || ' ج.م';

    select decrypted_secret into v_key
    from vault.decrypted_secrets
    where name = 'send_push_service_key'
    limit 1;

    for v_row in
      insert into public.notifications (user_id, title, body, kind, order_id)
      select p.id, v_title, v_body, 'order', new.id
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
            'channel_id', 'osman_alerts_v4',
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
    raise warning 'push_new_order skipped for order %: %', new.id, sqlerrm;
  end;

  return new;
end $function$;

-- No trigger is created here on purpose. The trigger this function was written
-- for is owned by 20261224_unpaid_card_orders.sql, which makes it conditional on
-- the order being paid. Creating it here as well would put the unconditional
-- version back on a database that already has the fix.
