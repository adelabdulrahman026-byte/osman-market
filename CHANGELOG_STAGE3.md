# Stage 3 — Delivery app, pre-dispatch scanning, pickup photo, order chat

Version: `1.3.0+5` (pubspec bumped).

## The delivery app (new `lib/delivery/`)
- Separate entry point, same pattern as the merchant app:
  `flutter build --dart-define=DELIVERY=true`, or `DELIVERY_BUILD=1` for the
  Gradle build (own applicationId `com.osmanmarket.osman_market.delivery`,
  own launcher icon `ic_launcher_delivery*` (teal, generated from the logo),
  own label "عثمان ماركت دليفري").
- **Sign-in**: phone + WhatsApp OTP (same AuthService), then
  `delivery/set-me` promotes the profile to role `driver` — gated by the
  `DELIVERY_INVITE_CODE` secret when set, same as the merchant invite flow.
- **Dashboard**: two tabs — "متاحة" (orders ready for pickup: status
  onTheWay with no driver yet) and "توصيلاتي" (claimed + delivered).
  Pull-to-refresh everywhere.

## Driver flow on an order
1. **استلم الطلب** — claims it (server-side atomic: only while unassigned
   and onTheWay). The customer is notified and now sees the driver's name.
2. **Barcode scan before dispatch** — every line with a barcode must be
   scanned (same ScanPage camera flow as the merchant's Stage 1 scanner).
   Lines without a barcode count as verified. Mismatches are rejected loudly
   with the expected code.
3. **Order photo before pickup** — camera capture → uploaded to the new
   `order-photos` Storage bucket → required before dispatch. The customer
   sees the photo on their order page.
4. **خرجت من المتجر** — `delivery/dispatch-order` records the photo +
   `dispatched_at` and notifies the customer.
5. **سلّمت الطلب** — `delivery/complete-order` marks delivered and awards
   the loyalty points (total/10) **server-side**.

## In-app chat + calls
- New `order_messages` table with participant-only RLS (the customer, the
  assigned driver, any merchant account) + realtime publication.
- New shared `lib/chat/chat_page.dart` (OrderChatPage) used by all three
  apps: customer ↔ driver ↔ merchant on one thread per order, live over
  Supabase realtime, role-colored bubbles.
- Customer order page: driver card (chat + call) once a driver claims the
  order; delivery order page: chat + call with the customer; merchant order
  page: chat button.
- **Calls are tel: deep links** to the other party's phone number for now.
  True in-app VoIP (Agora/Twilio/etc.) needs an SDK + account decision —
  flagged since Stage 0.

## Server (supabase/)
- `schema.sql`:
  - profiles.role check now includes `'driver'`.
  - orders: `driver_id`, `driver_name`, `driver_phone`, `pickup_photo_url`,
    `dispatched_at`, `delivered_at`.
  - NEW `order_messages` table + index + RLS + realtime publication.
  - NEW `orders_select_driver` policy: drivers read their assigned orders
    and unassigned onTheWay ones.
  - NEW `order-photos` public Storage bucket; only driver/merchant roles
    can write.
  - **Existing databases need these as ALTERs** (create-if-not-exists won't
    touch live tables):
    ```sql
    alter table public.profiles drop constraint if exists profiles_role_check;
    alter table public.profiles add constraint profiles_role_check
      check (role in ('customer','merchant','driver'));
    alter table public.orders
      add column if not exists driver_id uuid references public.profiles(id),
      add column if not exists driver_name text,
      add column if not exists driver_phone text,
      add column if not exists pickup_photo_url text,
      add column if not exists dispatched_at timestamptz,
      add column if not exists delivered_at timestamptz;
    -- then re-run the order_messages / policies / bucket section of schema.sql
    ```
- NEW edge functions (deploy with
  `supabase functions deploy delivery/set-me delivery/my-orders delivery/claim-order delivery/dispatch-order delivery/complete-order`):
  - `delivery/set-me` — promote own profile to driver (invite-code gated).
  - `delivery/my-orders` — available + mine, with lines (incl. product
    barcodes), customer name/phone, address.
  - `delivery/claim-order` — atomic claim; stores driver name/phone on the
    order; customer notification.
  - `delivery/dispatch-order` — requires photo_url; stamps dispatched_at;
    customer notification.
  - `delivery/complete-order` — delivered + server-side loyalty points +
    customer notification.
- `_shared/utils.ts` — new `requireDriver` guard.

## App (lib/)
- `models.dart` — Order carries driverName/driverPhone/pickupPhotoUrl/
  dispatchedAt/deliveredAt (toJson/fromJson/copyWith); the fallback product
  built for an order line now carries the server-supplied barcode so the
  driver app can scan-verify without a local catalog.
- `services/supabase_service.dart` — `listenToOrderMessages(orderId, cb)`
  realtime helper.
- `main.dart` — `DELIVERY=true` dart-define entry.
- `android/app/build.gradle` — DELIVERY_BUILD=1 applicationId/icon/label.
- `android/app/src/main/res/` — `ic_launcher_delivery*` in all densities +
  adaptive set (teal background).

## Known limits (flagged, not blockers)
- Scan verification before dispatch is client-side (the driver app gates the
  button); the server trusts the dispatch call. Server-side scan tracking
  would need per-line scanned flags — easy Stage 4+ addition if he wants it.
- Calls are phone calls, not in-app VoIP.
- `order-photos` is a public bucket (same model as product images) — URLs
  are unguessable but not signed. Private signed URLs are an option if he
  prefers.
- Same as before: no Flutter SDK here — read-through + brace/paren balance
  checked only; needs `flutter pub get` + a real build.
