#!/usr/bin/env bash
# setup_ios.sh — create the iOS target and apply عثمان ماركت customizations.
#
# Run on a Mac with Flutter installed, from the repo root:
#   bash tool/setup_ios.sh [customer|merchant|delivery]   (default: customer)
#
# Why a script and not a committed ios/ folder: `flutter create` generates
# the Xcode project with SDK-version-specific files (project.pbxproj,
# xcconfigs, Podfile support). A hand-written copy goes stale and breaks;
# the generated one is always right. This script generates it and then
# applies everything that is ours: Info.plist permission copy and the
# launcher icons generated from the brand logo.
set -euo pipefail

APP="${1:-customer}"

case "$APP" in
  customer)  BUNDLE_ID="com.osmanmarket.osmanmarket";          DEFINE="CUSTOMER" ;;
  merchant)  BUNDLE_ID="com.osmanmarket.osmanmarket.merchant"; DEFINE="MERCHANT" ;;
  delivery)  BUNDLE_ID="com.osmanmarket.osmanmarket.delivery"; DEFINE="DELIVERY" ;;
  *) echo "usage: bash tool/setup_ios.sh [customer|merchant|delivery]"; exit 1 ;;
esac

echo "▶ flutter create --platforms=ios (keeps existing files)"
flutter create --platforms=ios --org com.osmanmarket --project-name osman_market .

echo "▶ Applying Info.plist (permission descriptions, Arabic display name)"
cp tool/ios_template/Runner/Info.plist ios/Runner/Info.plist

echo "▶ Installing the $APP AppIcon set"
rm -rf ios/Runner/Assets.xcassets/AppIcon.appiconset
cp -R "tool/icons/ios/$APP/AppIcon.appiconset" ios/Runner/Assets.xcassets/AppIcon.appiconset

echo "▶ Bundle id note"
cat <<NOTE
Set the bundle identifier in Xcode (Runner → Signing & Capabilities) to:
  $BUNDLE_ID
or build with:
  flutter build ios --dart-define=${DEFINE}=true
NOTE

cat <<DONE

✅ iOS target ready for the $APP app.
Next:
  1. open ios/Runner.xcworkspace   (the workspace, not the project)
  2. select your Apple Development team + set the bundle id above
  3. flutter build ipa --dart-define=${DEFINE}=true --release
     (requires Xcode archiving; see BUILD.md)
DONE
