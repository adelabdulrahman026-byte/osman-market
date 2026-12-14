"""Check the delivery app's two notification sounds in a compiled APK.

A raw resource that is missing from the APK does not fail the build: Android
falls back to the system default sound, so the nudge or the new-order alert
arrives silently. This compares the packaged bytes with the source files and
checks that the compiled app carries the channel ids and sound names that use
them.
"""
import hashlib
from pathlib import Path
import sys
import zipfile

apk, *sources = (Path(p) for p in sys.argv[1:])
with zipfile.ZipFile(apk) as archive:
    for source in sources:
        expected = source.read_bytes()
        sounds = [entry for entry in archive.infolist()
                  if entry.filename.startswith('res/') and entry.file_size == len(expected)
                  and archive.read(entry) == expected]
        if not sounds:
            sys.exit(f'No packaged copy of {source.name} in the APK')
        names = ', '.join(entry.filename for entry in sounds)
        print(f'DELIVERY_SOUND: {source.name} as {names} {len(expected)} bytes '
              f'SHA256 {hashlib.sha256(expected).hexdigest()}')
    binaries = [entry for entry in archive.namelist()
                if entry.startswith('lib/') and entry.endswith('/libapp.so')]
    if not binaries:
        sys.exit('Missing compiled Flutter application')
    markers = {
        'order channel osman_delivery_orders_v2': 'osman_delivery_orders_v2',
        'nudge channel osman_nudge_v2': 'osman_nudge_v2',
        'order sound delivery_alert_8_soft_triple_beep': 'delivery_alert_8_soft_triple_beep',
        'nudge sound delivery_nudge_12_triple_tick': 'delivery_nudge_12_triple_tick',
    }
    for binary in binaries:
        data = archive.read(binary)
        for label, text in markers.items():
            if not any(text.encode(enc) in data for enc in ('utf-8', 'utf-16-le')):
                sys.exit(f'Missing {label} in {binary}')
    print('DELIVERY_APK_MARKERS: ' + ', '.join(markers) + ' in ' + ', '.join(binaries))
