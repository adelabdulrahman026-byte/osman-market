# Separate package and explicit captain entrypoint. Release signing is required.
$ErrorActionPreference = 'Stop'
$env:DELIVERY_BUILD = '1'
Remove-Item Env:MERCHANT_BUILD -ErrorAction SilentlyContinue
flutter build apk --release -t lib/main_delivery.dart --dart-define=DELIVERY=true @args
exit $LASTEXITCODE
