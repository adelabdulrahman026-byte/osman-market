# Stage 4 — Market control center (offers/banners/zones) + looping sound alerts

Version: `1.4.0+6` (pubspec bumped).

## Market-controlled popup offers (what the owner explicitly asked for)
- New `offers` table: title, body, emoji, promo_code, cta, gradient colors,
  active, sort. Read policy = active rows only; write policies = merchants
  only.
- Customer app: the newest active offer the customer hasn't dismissed pops
  once over the storefront (AppShell), styled by the merchant's
  emoji/title/body/colors, with an optional promo code chip. The CTA applies
  the promo code to the cart and closes; the X dismisses. Dismissed offer
  ids persist locally (`osman.dismissed_offers`) so a popup never nags.
- Merchant app: new "المحتوى" tab → "العروض" — add/edit/toggle/delete
  offers. Changes appear in the customer app on the next catalog refresh.

## Banners + zones management (completes market-as-control-center)
- Same "المحتوى" tab: "البانرات" (title/subtitle/emoji/cta/slot/sort/
  gradient colors, active toggle) and "الزونات" (name/lat/lng/radius_km/
  eta_minutes, active toggle).
- Merchant write RLS policies on `banners` and `zones` (read policies
  already existed). The customer app was already server-driven for both —
  products/photos/prices (Stage 1), banners, zones and now offers are all
  merchant-controlled.

## Looping sound notifications (customer + merchant + delivery)
- Generated `android/app/src/main/res/raw/alert_loop.wav` (12s two-tone
  chime loop) — committed to the repo, no asset pipeline needed (raw res).
- `NotificationService.showAlert()`: dedicated high-importance channel
  "تنبيهات عثمان ماركت المهمة" with the chime as channel sound and
  FLAG_INSISTENT (`additionalFlags: [4]`) — Android keeps ringing until the
  user interacts with the notification. iOS falls back to the default sound
  (custom notification sounds need the file in the native bundle; Stage 5
  iOS work can add it).
- Customer app: order/payment/substitution notifications are loud
  (substitution offers, ready/cost, capture), the rest stay quiet.
- Merchant app: rings once per newly-arrived awaiting order (tracked by id
  across refreshes).
- Delivery app: rings once per newly-available order ready for pickup.

## Server (supabase/schema.sql)
- New `offers` table + `offers_read` policy + `offers_write_merchant`.
- `banners_write_merchant`, `zones_write_merchant` policies.
- **Existing databases**: re-run the offers/policies section of schema.sql
  (all create-if-not-exists / drop-if-exists — safe on a live DB).

## App files
- `state/app_state.dart` — offers loaded in loadServerCatalog;
  pendingPopupOffer/dismissOffer/applyOfferPromo; pushNotification routes
  order/payment/substitution to the loud channel.
- `pages/app_shell.dart` — now stateful; shows the offer popup once per id.
- `merchant/state.dart` — offers/banners/managedZones lists +
  saveContentRow/deleteContentRow (RLS-gated direct writes); new-order
  looping alert; notifications init.
- `merchant/merchant_content_page.dart` — NEW: the three management tabs
  with add/edit sheet, active switch, delete confirm.
- `merchant/merchant_dashboard_page.dart` — 4th tab "المحتوى".
- `delivery/state.dart` — available-order looping alert; notifications init.
- `services/notification_service.dart` — showAlert().

## Notes / limits
- The merchant content editor writes through RLS directly (no edge
  function); policies restrict writes to role=merchant.
- Numeric fields in the editor are parsed defensively (invalid input is
  dropped, not sent).
- Zone lat/lng are typed manually for now; a map picker is a natural Stage 5
  polish item.
- Same verification limits as before: read-through + balance-checked only
  (7 files checked), needs a real build.
