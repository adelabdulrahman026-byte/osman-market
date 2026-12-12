# Stage 0 — Make live (Supabase) mode actually work

Date: 2026-11-22. Scope: no new features; every change makes the existing
backend path work, secure, and loud about failures.

## Schema (supabase/schema.sql)
- `products`: added `subtitle text not null default ''` (the code/barcode
  column the merchant functions and app already read/write).
- `order_lines`: `product_id` is now a real FK to `products(id)`; added
  `created_at` (merchant feed orders lines by it); added unique index on
  `(order_id, product_id)`.
- `notifications.kind` check widened to every kind the app sends:
  order/offer/account/zone/payment/promo/system (was: order/promo/zone/system
  → every payment/offer/account notification insert failed).

## Edge functions
- `_shared/utils.ts`: added `getUser(req)` and `requireMerchant(req)` (JWT +
  profiles.role='merchant' check → 401/403).
- ALL merchant functions now require a signed-in merchant:
  set-me, my-orders, my-products, upsert-products, confirm-order,
  reject-order, update-status. Previously any anonymous caller could confirm
  or cancel ANY order and read/overwrite the whole catalog. (Critical fix.)
- `merchant/set-me`: promotes only the caller's own profile (was: any phone
  passed in the body). Optional `MERCHANT_INVITE_CODE` secret: when set,
  requests must carry a matching `invite_code`.
- `merchant/my-orders`: fixed broken query (ordered order_lines by a
  non-existent created_at; embedded join needed the new FK). Now returns
  payment_method/payment_state too.
- `merchant/my-products`: fixed select list (subtitle now exists).
- `merchant/upsert-products`: auto-creates missing `shops` rows (the
  products.shop_id FK rejected every new market name before); accepts
  subtitle/emoji/category_id/is_popular; empty FK ids become null.
- `merchant/confirm-order`: now captures the held money server-side in the
  same call (before: the app captured first, which the payment-capture guard
  refused because merchant_confirmed was still false, and the app ignored
  the failure → orders got confirmed without ever capturing). Capture
  failure now blocks confirmation and returns an error.
- `merchant/reject-order`: no longer sets merchant_confirmed on cancelled
  orders; releases the payment hold server-side (gateway void + payments →
  voided + orders.payment_state → refunded) and notifies the customer.
  Before, merchant rejection left customer money held forever.
- `merchant/update-status`: merchant guard; won't touch cancelled orders.

## App (lib/)
- `core/format.dart`: added `newUuid()` (v4) + `isUuid()`. Orders now get
  UUID ids at placement so `orders.id` (uuid PK) accepts them. Legacy
  non-UUID local orders are skipped server-side with a log.
- `services/supabase_service.dart`: added `lastError` on every failed call;
  insert/upsert now return bool; added `deleteRows()`. Failures are no
  longer swallowed without a trace.
- `services/auth_service.dart`: requestOtp/verifyOtp now throw a clear
  "server problem" error when Supabase is configured but the function call
  fails (before: silently fell back to demo OTP / reported "wrong code").
  Name validation moved to an opt-out flag (`requireName`) — merchant login
  passes no name and was therefore ALWAYS rejected before (merchant login
  was broken end to end).
- `data/server_catalog.dart` (new): row→model mappers for products,
  categories, shops, banners, zones.
- `state/app_state.dart`:
  - `loadServerCatalog()` on boot (Supabase mode): products/categories/
    shops/banners/zones load from the server; each section falls back to the
    bundled demo data until the server has rows. Merchant-uploaded products
    now actually reach the customer app.
  - `_syncProfile` fixed to real columns (name/phone/points/
    whatsapp_verified; was full_name/zone_id/updated_at → every profile
    sync failed).
  - `_syncOrder` rewritten: correct table `order_lines` (was order_items),
    correct columns (product_name/unit/price; zone_name on orders), client
    UUID ids, delete-then-insert lines so re-syncs are idempotent.
  - Failures are LOUD: `syncError` field + system notification +
    `syncOrdersToServer()` retry on boot for active orders.
- `pages/orders_page.dart`: amber banner with retry when syncError is set.
- `merchant/state.dart`: `loadError` field; refresh/confirm/reject/
  update-status surface server errors instead of silently showing demo
  data; confirm-order no longer pre-captures client-side (server does it).
- `merchant/merchant_auth_page.dart`: uses the new setMe({name, inviteCode})
  and shows its error; merchant OTP request no longer requires a name.
- `merchant/merchant_orders_page.dart`: loadError banner with retry.

## Known limits (Stage 1+)
- If the server catalog is empty, the customer app still shops from bundled
  demo products and their order lines will fail the FK check — loudly, via
  syncError. The market must upload its real products (merchant app) first.
- CSV bulk upload still parses CSV text only (xlsx support is Stage 1).
- payment-capture edge function unchanged: customer-side void on cancel
  still works with the customer's own JWT; merchant-side capture now lives
  in confirm-order.
- Demo mode (no Supabase keys) is untouched and still works fully offline.
