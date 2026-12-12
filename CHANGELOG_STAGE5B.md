# Stage 5b — Real-toolchain build fixes (found by building the APK for real)

Date: 2026-11-23. The staged tree was built with a real Flutter toolchain
(Flutter 3.50.1 stable, Gradle 9.3.1, AGP 9.1.1, JDK 17). The real build
caught and fixed everything below. `flutter analyze`: 0 errors
(43 info-level deprecation notices only). `flutter test`: 10/10 passing.
A customer release APK was compiled and verified (aapt: correct package,
label, version 1.5.0+7, minSdk 24, targetSdk 36).

## Compile errors fixed (would have blocked ANY build)
1. `lib/models.dart`: Order's driver fields (driverName, driverPhone,
   pickupPhotoUrl, dispatchedAt, deliveredAt) were referenced in the
   constructor/copyWith/toJson/fromJson but never declared. Added the
   declarations. (Present since Stage 3.)
2. `lib/merchant/merchant_content_page.dart`: two invalid
   `for (const key in ...)` loops → `for (final key in ...)`.
3. `lib/merchant/state.dart` (Excel + CSV import) and
   `lib/merchant/merchant_products_page.dart` (manual add): three
   `Product(...)` calls missing the required `subtitle:` → `subtitle: ''`.

## Build-system fixes
4. `android/gradle/wrapper/gradle-wrapper.properties` (new): pins Gradle
   9.3.1. The tree had no wrapper; Flutter 3.50 generates 8.14 by default
   and then refuses it (minimum 9.3.1).
5. `android/settings.gradle`: AGP 8.11.1 → 9.1.1 (Flutter 3.50 minimum).
6. `android/app/src/main/AndroidManifest.xml`: removed
   `android:name="${applicationName}"` — Flutter 3.50/AGP 9 no longer
   injects that placeholder, and the manifest merger fails hard. Flutter's
   v2 embedding does not need a custom Application class.
7. `android/gradle.properties`: `android.enableJetifier=false` — jetifier
   is obsolete for an all-AndroidX project (and was the single biggest
   memory hog in the build).
8. `android/app/build.gradle`: release buildType now sets
   `minifyEnabled false` / `shrinkResources false` with a comment to
   re-enable for Play Store uploads. R8 needs 3-4GB RAM and is only a
   store-build optimization; debug-key signing already lets the release
   APK install directly.

## Docs
9. `BUILD_LOCAL.md` (new): step-by-step Arabic guide for building the APK
   on the owner's own laptop (Windows + macOS), including the three app
   variants, Supabase dart-defines, and where the APK lands.
