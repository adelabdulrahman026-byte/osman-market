#!/usr/bin/env bash
# Build the archive that goes to the build machine, from the tree this script
# sits in. The exclusion list is the whole point: it must keep the generated
# directories out and the source directories in. android/ is source and stays;
# android/.gradle, android/local.properties and .dart_tool are this machine's
# state and must never leave it - a stale local.properties points the build at
# an SDK path that does not exist there.
set -euo pipefail
TREE="$(cd "$(dirname "$0")/.." && pwd)"
NAME="${1:?usage: export_archive.sh <name, e.g. osman-market-customer-b115>}"
OUT="/downloads/${NAME}.tar.gz"
tar -czf "$OUT" \
  --exclude='osman_market/build' \
  --exclude='osman_market/.dart_tool' \
  --exclude='*/.gradle' \
  --exclude='osman_market/.gradle' \
  --exclude='osman_market/.idea' \
  --exclude='*/local.properties' \
  --exclude='osman_market/local.properties' \
  --exclude='osman_market/.flutter-plugins*' \
  -C "$(dirname "$TREE")" "$(basename "$TREE")"
echo "$OUT"
ls -l "$OUT"
sha256sum "$OUT"
echo "entries: $(tar -tzf "$OUT" | wc -l)"
echo "android entries: $(tar -tzf "$OUT" | grep -c '^osman_market/android/' || true)"
echo "stray local.properties: $(tar -tzf "$OUT" | grep -c 'local.properties' || true)"
