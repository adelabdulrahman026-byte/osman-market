#!/bin/sh
# Separate package, label, launcher icon and explicit merchant entrypoint.
set -eu
export MERCHANT_BUILD=1
unset DELIVERY_BUILD
exec flutter build apk --release -t lib/main_merchant.dart --dart-define=MERCHANT=true "$@"
