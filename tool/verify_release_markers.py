"""Check that a release APK carries the strings of the release it claims.

Usage: verify_release_markers.py <apk> <customer|merchant>

The compiled Flutter application lives in lib/<abi>/libapp.so inside the APK.
Dart stores a string constant as UTF-8 when it is ASCII-only and as UTF-16LE
otherwise, so Arabic markers are looked for in both encodings. Anything found
in one architecture is reported per architecture, because a marker missing
from one ABI is a broken build even when the other ABI has it.
"""
from pathlib import Path
import sys
import zipfile

MARKERS = {
    'customer': {
        'offline screen message': 'بالإنترنت وحاول مرة أخرى.',
        'awaited order write': 'ماسجلش على السيرفر',
        'awaited review write': 'ماطلعش للسيرفر',
        'checkout ceiling': 'اتأخر عن الرد',
    },
    'merchant': {
        'aggregate new-order alert': 'طلبات جديدة',
    },
}

# Strings that must be in the packaged Android code rather than the Flutter
# payload, because the plugin is registered from Java.
DEX_MARKERS = {
    'customer': {
        'connection-drop plugin registered':
            'dev/fluttercommunity/plus/connectivity/ConnectivityPlugin',
    },
}


def contains(data, text):
    return any(text.encode(enc) in data
               for enc in ('utf-8', 'utf-16-le', 'utf-16-be'))


def main():
    if len(sys.argv) != 3 or sys.argv[2] not in MARKERS:
        sys.exit('usage: verify_release_markers.py <apk> <customer|merchant>')
    apk = Path(sys.argv[1])
    app = sys.argv[2]
    markers = MARKERS[app]
    dex_markers = DEX_MARKERS.get(app, {})

    failures = []
    with zipfile.ZipFile(apk) as archive:
        names = archive.namelist()
        binaries = [n for n in names if n.startswith('lib/') and n.endswith('/libapp.so')]
        if not binaries:
            sys.exit(f'{apk}: missing compiled Flutter application')
        dexes = [n for n in names if n.endswith('.dex')]

        payloads = {n: archive.read(n) for n in binaries}
        code = {n: archive.read(n) for n in dexes}

        for abi, data in sorted(payloads.items()):
            present = [label for label, text in markers.items() if contains(data, text)]
            missing = [label for label in markers if label not in present]
            print(f'MARKERS {app} {abi}: found {len(present)}/{len(markers)}'
                  + (f' — missing {", ".join(missing)}' if missing else ''))
            if missing:
                failures.append(f'{abi} missing {", ".join(missing)}')

        if dex_markers and not dexes:
            failures.append('no classes.dex in APK')
        # An APK splits its Android code over several dex files, so a class
        # only has to be in one of them.
        for label, text in dex_markers.items():
            hit = [n for n, data in sorted(code.items()) if contains(data, text)]
            if hit:
                print(f'MARKERS {app} {hit[0]}: packaged Android code carries {label}')
            else:
                failures.append(f'no packaged dex carries {label}')

    if failures:
        sys.exit('MARKER CHECK FAILED: ' + '; '.join(failures))
    print(f'MARKERS {app}: all {len(markers) + len(dex_markers)} markers present')


if __name__ == '__main__':
    main()
