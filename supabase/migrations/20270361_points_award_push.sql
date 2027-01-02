-- 20270361_points_award_push.sql
--
-- The counter credits points and the customer hears it on his phone: one push
-- to that one customer, written in the same transaction as the ledger row, so
-- a credit that fails writes no notification and a notification never arrives
-- for points that were not given.
--
-- What is not new: pg_net, the vault secret 'send_push_service_key',
-- public.notifications, public.device_tokens and the send-push function are
-- all already in use by the order and message pushes. This mirrors them: the
-- notification row is written here and send-push delivers it from the id.
--
-- The tap opens the wallet: the row carries destination_kind 'wallet', which
-- the customer app's openNotificationDestination knows, so the notification
-- lands on Osman Pay and not on the home screen.
--
-- SOUND: the payload names osman_customer_points_v1, the customer app's
-- channel for this notification, which plays res/raw/points_award (the sound
-- the owner picked: a soft rising sparkle). Android keeps the sound a channel
-- id was created with, so a new sound means a new id, never an edit.
--
-- kind is 'account' because the live check constraint on public.notifications
-- allows order, offer, account, zone, payment, promo, system and
-- substitution. A points credit is a balance change on the customer's
-- account, which is what 'account' means; no constraint has to move.
--
-- Only the credit fires it. A reversal, a conversion to the wallet and an
-- order payment are other kinds and stay silent.
--
-- Reversible:
--   drop trigger if exists push_points_award on public.wallet_ledger;
--   drop function if exists public.push_points_award();

-- The card the customer sees carries the two numbers, so they are stored on
-- the row instead of being parsed out of its sentence: the app draws «+١٠٠» and
-- «الرصيد ٢٠٠» from columns, in whatever words it likes.
alter table public.notifications add column if not exists points_awarded integer;
alter table public.notifications add column if not exists points_total integer;

create or replace function public.push_points_award()
returns trigger
language plpgsql
security definer
set search_path = public, extensions, net, vault
as $$
declare
  v_key text;
  v_url text := 'https://jswandwvasileehciyyt.supabase.co/functions/v1/send-push';
  v_total integer;
  v_title text;
  v_body text;
  v_row record;
begin
  -- A push must never cost the customer his points: the ledger row is already
  -- written by the time this runs, and anything that goes wrong here is a
  -- warning, not an error.
  begin
    if new.kind is distinct from 'qr_credit' or coalesce(new.points, 0) <= 0 then
      return new;
    end if;

    -- credit_points_by_qr moves the profile's points before it writes the
    -- ledger row, so this reads the balance the customer now has.
    select p.points into v_total
      from public.profiles p
     where p.id = new.customer_id;
    v_total := coalesce(v_total, new.points);

    v_title := 'اتضافتلك ' || new.points || ' نقطة';
    v_body := 'رصيدك بقى ' || v_total || ' نقطة في محفظة عثمان باي.';

    select decrypted_secret into v_key
      from vault.decrypted_secrets
     where name = 'send_push_service_key'
     limit 1;

    insert into public.notifications
      (user_id, title, body, kind, destination_kind, points_awarded, points_total)
    values (new.customer_id, v_title, v_body, 'account', 'wallet',
            new.points, v_total)
    returning id, user_id into v_row;

    if v_key is not null then
      perform net.http_post(
        url := v_url,
        headers := jsonb_build_object(
          'Content-Type', 'application/json',
          'Authorization', 'Bearer ' || v_key
        ),
        body := jsonb_build_object(
          'app', 'customer',
          'user_ids', jsonb_build_array(v_row.user_id),
          'title', v_title,
          'body', v_body,
          'notification_id', v_row.id,
          'channel_id', 'osman_customer_points_v1',
          'data', jsonb_build_object(
            'type', 'points_award',
            'destination_kind', 'wallet',
            'points', new.points,
            'total', v_total
          )
        ),
        timeout_milliseconds := 5000
      );
    end if;
  exception when others then
    raise warning 'push_points_award skipped for ledger %: %', new.id, sqlerrm;
  end;

  return new;
end;
$$;

drop trigger if exists push_points_award on public.wallet_ledger;
create trigger push_points_award
  after insert on public.wallet_ledger
  for each row execute function public.push_points_award();

comment on function public.push_points_award() is
  'Counter points: the customer gets one notification with the points he was given and his new balance, and the tap opens the wallet.';
