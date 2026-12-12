# BUILD.md — بناء التطبيقات الثلاثة + الويب

One Flutter codebase → three apps, selected by a dart-define at build time
and a Gradle env var for the Android package/icon/label:

| App      | dart-define        | Gradle env var     | Package id                            |
|----------|--------------------|--------------------|---------------------------------------|
| Customer | *(none)*           | *(none)*           | `com.osmanmarket.osmanmarket`         |
| Market   | `MERCHANT=true`    | `MERCHANT_BUILD=1` | `...osmanmarket.merchant`             |
| Delivery | `DELIVERY=true`    | `DELIVERY_BUILD=1` | `...osmanmarket.delivery`             |

## 0. Prerequisites

```bash
flutter --version        # stable, 3.24+
flutter pub get          # after every pull (url_launcher added in Stage 2)
```

Every build needs the Supabase config as dart-defines:

```bash
SUPABASE="--dart-define=SUPABASE_URL=https://<project>.supabase.co \
          --dart-define=SUPABASE_ANON_KEY=<anon-key>"
```

## 1. Customer app (Android)

```bash
# Debug APK on a device/emulator
flutter build apk --debug $SUPABASE

# Release APK (sideload / internal testing)
flutter build apk --release $SUPABASE

# Play Store bundle
flutter build appbundle --release $SUPABASE
# output: build/app/outputs/bundle/release/app-release.aab
```

## 2. Market (merchant) app (Android)

```bash
MERCHANT_BUILD=1 flutter build apk --release -t lib/main_merchant.dart $SUPABASE \
  --dart-define=MERCHANT=true
MERCHANT_BUILD=1 flutter build appbundle --release -t lib/main_merchant.dart $SUPABASE \
  --dart-define=MERCHANT=true
```

The merchant build gets its own launcher icon (dark navy) and the label
"عثمان ماركت للتاجر" automatically.

## 3. Delivery app (Android)

```bash
DELIVERY_BUILD=1 flutter build apk --release -t lib/main_delivery.dart $SUPABASE \
  --dart-define=DELIVERY=true
DELIVERY_BUILD=1 flutter build appbundle --release -t lib/main_delivery.dart $SUPABASE \
  --dart-define=DELIVERY=true
```

Teal icon, label "عثمان ماركت دليفري".

## 4. Merchant web storefront

The merchant app runs on the web (same codebase, same dart-define):

```bash
flutter build web --release -t lib/main_merchant.dart $SUPABASE --dart-define=MERCHANT=true
# output: build/web/ — deploy the folder as-is
```

Deploy options:
- **Firebase Hosting**: `firebase deploy --only hosting` (public dir = build/web)
- **Netlify/Vercel**: drag `build/web` in; no build command needed
- **Any static host / nginx**: copy the folder; enable SPA fallback
  (rewrite all paths to /index.html)

The customer storefront can be built the same way without the dart-define.

## 5. iOS (needs a Mac + Apple Developer account)

One-time setup per app variant:

```bash
bash tool/setup_ios.sh customer    # or: merchant / delivery
```

The script runs `flutter create --platforms=ios .`, applies our Info.plist
(camera/photo/location/FaceID/mic permission copy in Arabic) and installs
the app icon set generated from the logo.

Then in Xcode (`open ios/Runner.xcworkspace`):
1. Runner → Signing & Capabilities → pick your team.
2. Set the bundle id (see the table above).
3. Archive: Product → Archive → Distribute App (App Store Connect).

CLI equivalent:

```bash
flutter build ipa --release $SUPABASE \
  --dart-define=MERCHANT=true   # or DELIVERY=true, or none for customer
# output: build/ios/archive/Runner.xcarchive + build/ios/ipa/*.ipa
```

Apple Developer account ($99/yr) is required for App Store distribution;
TestFlight is the fastest way to get it on his own iPhone.

## 6. Versioning

`pubspec.yaml` → `version: 1.5.0+7` (semver + build number). The build
number (+N) must increase for every Play Store / App Store upload.

## 7. Launcher icons

Regenerate from the logo any time it changes:

```bash
python3 tool/generate_icons.py tool/logo_source.jpg
```

Customer + market icons land in `android/app/src/main/res/` directly;
delivery + all iOS sets are staged under `tool/icons/` (see
`tool/icons/README.md`).
