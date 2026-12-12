# Stage 2 — Substitutions, pay-when-ready, Paymob surface, launcher icons

Version: `1.2.0+4` (pubspec bumped).

## What the customer gets
- **Substitution flow.** When the market swaps an item, the customer gets a
  notification, and the order page shows the offered substitute with
  **وافق / ارفض** buttons. Accepting swaps the item and updates the total;
  rejecting removes the line (with a confirmation dialog). If every line is
  rejected the order is cancelled and any held money is released.
- **Pay-when-ready.** The hold is no longer captured when the merchant
  confirms. The customer is notified of the final cost when the order is
  ready (onTheWay), and only then is the money captured.
- **Paymob hosted payment page.** When the Paymob secrets are configured the
  authorize call returns a hosted page URL; the customer sees
  **أكمل الدفع أونلاين** on the checkout success sheet and on the order's
  payment card (opens in the browser via `url_launcher`).

## What the merchant gets
- Per-line **اقتراح بديل** button on new orders: pick any catalog product,
  the offer goes to the customer. The line shows live status chips
  (بانتظار رد العميل / العميل وافق / العميل رفض).
- Confirmation is refused (server-side) while a substitution answer is
  pending. Removed lines no longer block barcode verification.
- Capture moved to **ready (onTheWay)** with automatic cost + deduction
  notifications to the customer.

## Server (supabase/)
- `schema.sql` — order_lines: `status` (ok/substitute_offered/substituted/
  removed), `substitute_product_id`, `substitute_name`, `substitute_price`,
  `substitute_image_url`. notifications.kind now allows `substitution`.
  **Existing databases need these as ALTERs** (create-if-not-exists won't
  touch live tables):
  ```sql
  alter table public.order_lines
    add column if not exists status text not null default 'ok',
    add column if not exists substitute_product_id uuid references public.products(id),
    add column if not exists substitute_name text,
    add column if not exists substitute_price numeric,
    add column if not exists substitute_image_url text;
  alter table public.order_lines drop constraint if exists order_lines_status_check;
  alter table public.order_lines add constraint order_lines_status_check
    check (status in ('ok','substitute_offered','substituted','removed'));
  alter table public.notifications drop constraint if exists notifications_kind_check;
  alter table public.notifications add constraint notifications_kind_check
    check (kind in ('order','offer','account','zone','payment','promo','system','substitution'));
  ```
- NEW `functions/_shared/paymob.ts` — Paymob Accept adapter: auth token,
  order registration + payment key (authorize → hosted page URL), capture,
  void, and HMAC-SHA512 webhook verification.
- NEW `functions/merchant/propose-substitute` — validates order/line state,
  **refuses a pricier substitute while a hold is open** (the hold only covers
  the original total), marks the line, notifies the customer.
- NEW `functions/respond-substitution` — customer accept/reject; recomputes
  subtotal/total server-side; cancels + voids the hold when nothing remains.
- `merchant/confirm-order` — capture REMOVED (moved to ready); refuses while
  any line is `substitute_offered`; sends a confirmation notification.
- `merchant/update-status` — on `onTheWay` with an authorized hold: notify
  final cost → capture (Paymob transaction id or custom gateway) → only then
  advance. A failed capture blocks the status change and keeps the hold open.
- `merchant/my-orders` — line output now includes id/status/substitute_*.
- `payment-authorize` — routes by `PAYMENT_PROVIDER` (defaults to paymob when
  `PAYMOB_API_KEY` is set, else the custom PAYMENT_BASE_URL contract, else
  demo). Paymob path returns `payment_page_url`.
- `payment-capture` — Paymob capture/void via the recorded transaction id.
- `payment-webhook` — Paymob transaction callback handling (HMAC verified):
  records the transaction id, marks captured/voided, notifies on failure.
  The previous custom contract still works as a fallback.

### New secrets (server-side only, when his Paymob account exists)
```
supabase secrets set PAYMOB_API_KEY=... PAYMOB_CARD_INTEGRATION_ID=... \
  PAYMOB_IFRAME_ID=... PAYMOB_HMAC=... [PAYMOB_FAWRY_INTEGRATION_ID=...]
```
### New functions to deploy
```
supabase functions deploy merchant/propose-substitute respond-substitution
```

## App (lib/)
- `models.dart` — CartLine carries line id/status/substitute fields;
  Order.paymentPageUrl; Order.fromJson rebuilds products for lines whose
  product left the catalog; NotificationKind.substitution; copyWith extended.
- `services/payment_service.dart` — PaymentAuthorization.paymentPageUrl.
- `state/app_state.dart` —
  - `_subscribeServerNotifications()`: wires the previously dead
    `listenToNotifications` realtime channel into boot() and finishAuth();
    server notification rows become local + system notifications, and
    order-linked rows trigger a server refresh. Channel cleaned up in
    dispose().
  - `refreshOrderFromServer(orderId)` — pulls the order + lines from the
    server (substitution state included) and replaces the local copy.
  - `respondSubstitution(order, line, accept)` — calls the edge function,
    applies the result locally, then refreshes from the server.
  - placeOrder stores the payment page URL.
  - **`_syncOrder` hardened**: once an order exists on the server, the app no
    longer pushes status/totals and no longer deletes+reinserts its lines —
    that would have wiped substitution offers and recomputed totals. Only
    customer-owned fields (and a customer-initiated cancellation) sync up.
- `pages/order_detail_page.dart` — now stateful, refreshes from server on
  open; substitution offer cards with approve/reject; substituted/removed
  line chips; pay-online button on the payment card.
- `pages/checkout_page.dart` — pay-online button on the success sheet;
  hold-copy updated to "الخصم لما الطلب يجهز".
- `merchant/state.dart` — `proposeSubstitute(...)`; confirmOrder comment
  updated (capture moved).
- `merchant/merchant_order_detail_page.dart` — propose-substitute picker
  sheet (catalog products), line status chips, removed lines excluded from
  barcode verification.
- `pubspec.yaml` — added `url_launcher: ^6.3.0`; version 1.2.0+4.

## Launcher icons (logo arrived from the owner)
- `tool/generate_icons.py` + `tool/logo_source.jpg` — regenerable pipeline:
  trims the logo, keys out the exterior white (interior white text survives),
  samples the brand navy, composes full-bleed icons.
- **Customer app wired in**: all Android densities (mipmap-*), round variants,
  and adaptive icons (`mipmap-anydpi-v26` + background colors).
- **Market app wired in**: `ic_launcher_merchant*` (darker navy); the
  `MERCHANT_BUILD=1` build now also swaps the launcher icon and the label
  (عثمان ماركت للتاجر) via manifest placeholders.
- **Delivery app staged**: full Android set in `tool/icons/android-delivery/`.
- **iOS staged**: complete AppIcon.appiconset for all three apps under
  `tool/icons/ios/` (the ios/ target doesn't exist yet — Stage 5 will run
  `flutter create --platforms=ios .` and copy the set in).
- Previews: `tool/icons/preview_{customer,merchant,delivery}.png`.

## Build fixes found while wiring icons
- Deleted `android/app/build.gradle.kts` — a leftover `flutter create`
  template that coexisted with the customized Groovy `build.gradle`; Gradle
  refuses to build with both present.

## Not verified (no Flutter SDK in this environment)
- All Dart changes are read-through + brace/paren balance checked only;
  `flutter pub get` (for url_launcher) and a real build are still needed.
- Paymob paths are written against the documented Accept API but untested
  until real credentials exist; without `PAYMOB_API_KEY` everything falls
  back to the previous custom-gateway/demo behavior.

## Open questions for the owner (later stages)
- True "no hold until ready" ordering (pay only when ready, without the
  checkout hold) is a bigger flow change; Stage 2 keeps the hold and moves
  the actual charge to ready, which matches "العميل يدفع لما الطلب يجهز".
  If he wants zero hold at checkout, that's a Stage 3+ decision.
