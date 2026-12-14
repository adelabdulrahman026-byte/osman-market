#!/usr/bin/env python3
"""List the map images that made it into an APK and compare their bytes.

A missing asset does not fail the Flutter build: the map code catches the
load error and falls back to a circle, so a green build can ship a map with no
scooter marker. This lists everything under assets/flutter_assets/assets/map/
inside the APK and checks each expected image is present and byte-identical to
the file in the repo.

Usage: verify_map_assets.py APK [ASSET_PATH ...]
Exits 1 if an expected image is missing or differs from the repo copy.
"""
import hashlib
import sys
import zipfile

PREFIX = "assets/flutter_assets/"


def sha256(data):
    return hashlib.sha256(data).hexdigest()


def main(argv):
    if len(argv) < 2:
        print("usage: verify_map_assets.py APK [ASSET_PATH ...]")
        return 2
    apk = argv[1]
    expected = argv[2:]

    with zipfile.ZipFile(apk) as z:
        names = z.namelist()
        listing = sorted(n for n in names if n.startswith(PREFIX + "assets/map/"))
        print("bundle entries under %sassets/map/ in %s: %d" % (PREFIX, apk, len(listing)))
        for n in listing:
            print("  %s  %d bytes" % (n, z.getinfo(n).file_size))

        failed = []
        for asset in expected:
            entry = PREFIX + asset
            if entry not in names:
                print("MISSING: %s is not in the APK" % entry)
                failed.append(asset)
                continue
            in_apk = sha256(z.read(entry))
            try:
                with open(asset, "rb") as f:
                    on_disk = sha256(f.read())
            except OSError as exc:
                print("cannot read %s to compare: %s" % (asset, exc))
                failed.append(asset)
                continue
            if in_apk == on_disk:
                print("OK: %s matches the repo copy (%s)" % (entry, in_apk))
            else:
                print("MISMATCH: %s apk=%s repo=%s" % (entry, in_apk, on_disk))
                failed.append(asset)

        if failed:
            print("map asset check failed: %s" % " ".join(failed))
            return 1
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
