"""Check that a release APK carries the strings and Firebase client it claims.

Usage: verify_release_markers.py <apk> <customer|merchant|delivery>

Two kinds of check:

* Strings in the compiled Flutter application (lib/<abi>/libapp.so). Dart
  stores a string constant as UTF-8 when it is ASCII-only and as UTF-16LE
  otherwise, so Arabic markers are looked for in both encodings, in every ABI
  the APK ships.
* The Firebase client. android/app/google-services.json holds one client per
  Android app, and the google-services Gradle plugin turns the matching client
  into the google_app_id resource. Finding the resource proves the plugin ran
  for this variant; finding this variant's own app id proves it got its own
  client and not another app's.
"""
import json
from pathlib import Path
import sys
import zipfile

PACKAGES = {
    'customer': 'com.osmanmarket.osman_market',
    'merchant': 'com.osmanmarket.osman_market.merchant',
    'delivery': 'com.osmanmarket.osman_market.delivery',
}

MARKERS = {
    'customer': {
        'offline screen message': 'بالإنترنت وحاول مرة أخرى.',
        'awaited order write': 'ماسجلش على السيرفر',
        'awaited review write': 'ماطلعش للسيرفر',
        'checkout ceiling': 'اتأخر عن الرد',
    },
    'merchant': {
        'drivers hub tab': 'الكباتن',
        'split settings tab': 'التقسيم',
        'drivers hub scores tab': 'الدرجات',
        'aggregate new-order alert': 'طلبات جديدة',
        'orders export action': 'تصدير الطلبات لإكسيل',
        'orders export empty period': 'مفيش طلبات في المدة دي',
        'push diagnostics session stage': 'no_session',
        'push diagnostics init failure': 'firebase_init_failed',
    },
    'delivery': {
        'new-order channel id': 'osman_delivery_orders_v2',
        'nudge channel id': 'osman_nudge_v2',
        'nudge speeding title': 'سرعتك كانت عالية',
        'nudge braking title': 'فرملت فجأة',
        'driver score entry': 'درجتي وحسابي',
        'offer card waiting line': 'مستني ردك',
        'offer card accept action': 'قبول الطلب',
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


def firebase_app_id(app):
    config = json.loads(Path('android/app/google-services.json').read_text())
    package = PACKAGES[app]
    for client in config['client']:
        info = client['client_info']
        if info['android_client_info']['package_name'] == package:
            return info['mobilesdk_app_id']
    raise SystemExit(f'{package} has no client in android/app/google-services.json')


def main():
    if len(sys.argv) != 3 or sys.argv[2] not in MARKERS:
        sys.exit('usage: verify_release_markers.py <apk> <customer|merchant|delivery>')
    apk = Path(sys.argv[1])
    app = sys.argv[2]
    markers = MARKERS[app]
    dex_markers = DEX_MARKERS.get(app, {})
    app_id = firebase_app_id(app)

    failures = []
    with zipfile.ZipFile(apk) as archive:
        names = archive.namelist()
        binaries = [n for n in names if n.startswith('lib/') and n.endswith('/libapp.so')]
        if not binaries:
            sys.exit(f'{apk}: missing compiled Flutter application')

        for abi in sorted(binaries):
            data = archive.read(abi)
            present = [label for label, text in markers.items() if contains(data, text)]
            missing = [label for label in markers if label not in present]
            print(f'MARKERS {app} {abi}: found {len(present)}/{len(markers)}'
                  + (f' — missing {", ".join(missing)}' if missing else ''))
            if missing:
                failures.append(f'{abi} missing {", ".join(missing)}')

        dexes = [n for n in names if n.endswith('.dex')]
        if dex_markers and not dexes:
            failures.append('no classes.dex in APK')
        # An APK splits its Android code over several dex files, so a class
        # only has to be in one of them.
        for label, text in dex_markers.items():
            hit = [n for n in sorted(dexes) if contains(archive.read(n), text)]
            if hit:
                print(f'MARKERS {app} {hit[0]}: packaged Android code carries {label}')
            else:
                failures.append(f'no packaged dex carries {label}')

        if 'resources.arsc' not in names:
            failures.append('no resources.arsc in APK')
        else:
            resources = archive.read('resources.arsc')
            if contains(resources, 'google_app_id'):
                print(f'FIREBASE {app}: resources carry google_app_id')
            else:
                failures.append('resources carry no google_app_id')
            if contains(resources, app_id):
                print(f'FIREBASE {app}: resources carry the {PACKAGES[app]} client {app_id}')
            else:
                failures.append(f'resources do not carry the {PACKAGES[app]} client {app_id}')

    if failures:
        sys.exit('MARKER CHECK FAILED: ' + '; '.join(failures))
    print(f'MARKERS {app}: all {len(markers) + len(dex_markers) + 2} checks present')


if __name__ == '__main__':
    main()
