#!/bin/sh
# Separate package, label, launcher icon and explicit captain entrypoint.
set -eu
export DELIVERY_BUILD=1
unset MERCHANT_BUILD
exec flutter build apk --release -t lib/main_delivery.dart --dart-define=DELIVERY=true "$@"
