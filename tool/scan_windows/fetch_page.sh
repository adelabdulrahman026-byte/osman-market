#!/bin/sh
# The price page is the shop's live page, kept here byte for byte so the .exe
# is built from exactly what the screen serves. Run this only when the page
# has been redeployed.
set -e
cd "$(dirname "$0")"
curl -fsS -o page/index.html https://osman-scan.surge.sh/
md5sum page/index.html
