# Stage 5 — iOS target, web build, release packaging & docs

Date: 2026-11-23. Builds on Stage 4 (v1.4.0+6 → v1.5.0+7). No schema
changes and no app-logic changes this stage: it is packaging + docs.

## iOS target (all three apps)
- No `ios/` folder is committed, deliberately. Xcode project files are
  generated per Mac with `flutter create` — a hand-written pbxproj goes
  stale with every Flutter upgrade.
- `tool/setup_ios.sh <customer|market|delivery>`: runs
  `flutter create --platforms=ios --org com.osmanmarket .`, then copies in
  our Info.plist and the app icon set for that app. Written for macOS's
  default bash 3.2 (no bash-4 syntax).
- `tool/ios_template/Runner/Info.plist`: Arabic usage descriptions for
  camera (barcode scan, product photos, order photo), photo library
  (product photos), location (delivery addresses), FaceID, microphone —
  plus the عثمان ماركت display name and portrait orientation.
- Bundle ids: com.osmanmarket.osmanmarket (customer), .merchant (market),
  .delivery (delivery).
- iOS icon sets for all three apps staged under
  `tool/icons/ios/<app>/AppIcon.appiconset/` (generated from the logo by
  tool/generate_icons.py; market gets the dark-navy strip, delivery teal).
- App Store distribution needs an Apple Developer account ($99/yr) and a
  Mac; TestFlight is the quickest route to his own iPhone. Exact steps in
  BUILD.md §5.

## Web storefront
- `flutter build web` works from this tree (merchant app:
  `--dart-define=MERCHANT=true`; the customer storefront builds without a
  define).
- Branded: favicon + 192/512/maskable PWA icons regenerated from the logo
  on brand navy; manifest.json (name عثمان ماركت, theme colors, Arabic
  description); index.html title/theme-color/apple meta tags.
- Deploy = upload build/web to any static host (Firebase Hosting, Netlify,
  nginx) with SPA fallback to /index.html. Details in BUILD.md §4.

## Docs
- `BUILD.md`: exact commands per app — debug/release APK, Play AAB, web,
  iOS via setup_ios.sh + Xcode/`flutter build ipa`; how the MERCHANT /
  DELIVERY dart-defines and MERCHANT_BUILD/DELIVERY_BUILD Gradle env vars
  switch package id, icon and label; versioning rule.
- `DEPLOYMENT.md`: Supabase project setup; the full ordered list of manual
  ALTERs for the existing live DB (Stages 0→4, exact SQL); the complete
  edge-function deploy list (20 functions incl. merchant/* and delivery/*);
  every secret (WhatsApp pilot, MERCHANT_INVITE_CODE / DELIVERY_INVITE_CODE,
  Paymob PAYMOB_API_KEY / CARD_INTEGRATION_ID / IFRAME_ID / HMAC /
  FAWRY_INTEGRATION_ID, legacy custom-gateway vars); the Paymob webhook
  URL format; and a first-run checklist (merchant/driver onboarding →
  Excel/photos → zones/banners/offer → end-to-end test order).

## Versioning
- pubspec version → 1.5.0+7. Rule recorded in BUILD.md §6: bump +N on
  every store upload.
