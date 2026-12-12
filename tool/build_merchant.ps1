# Separate package and explicit merchant entrypoint. Release signing is required.
$ErrorActionPreference = 'Stop'
$env:MERCHANT_BUILD = '1'
Remove-Item Env:DELIVERY_BUILD -ErrorAction SilentlyContinue
flutter build apk --release -t lib/main_merchant.dart --dart-define=MERCHANT=true @args
exit $LASTEXITCODE
