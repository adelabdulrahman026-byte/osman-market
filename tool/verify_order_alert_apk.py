"""Check the order-alert sound and channel in a compiled merchant APK."""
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
        if len(sounds) != 1:
            sys.exit(f'Expected one packaged copy of {source.name}, found {len(sounds)}')
        print(f'MERCHANT_SOUND: {source.name} as {sounds[0].filename} {len(expected)} bytes SHA256 {hashlib.sha256(expected).hexdigest()}')
    binaries = [entry for entry in archive.namelist()
                if entry.startswith('lib/') and entry.endswith('/libapp.so')]
    if not binaries:
        sys.exit('Missing compiled Flutter application')
    markers = {
        'order-alert channel osman_alerts_v4': 'osman_alerts_v4',
        'safety channel osman_safety_v1': 'osman_safety_v1',
        'phone split-screen control': 'شاشة مقسومة',
        'merchant stop-sound action': 'إيقاف الصوت',
        'prep clock settings': 'وقت تجهيز الطلب',
        'prep clock overdue label': 'متأخر ',
    }
    for binary in binaries:
        data = archive.read(binary)
        for label, text in markers.items():
            if not any(text.encode(enc) in data for enc in ('utf-8', 'utf-16-le')):
                sys.exit(f'Missing {label} in {binary}')
    print('MERCHANT_APK_MARKERS: ' + ', '.join(markers) + ' in ' + ', '.join(binaries))
