#!/usr/bin/env python3
"""Offline release gate. This does not replace visual Android startup checks."""
import argparse
import hashlib
import json
import pathlib
import re
import subprocess
import zipfile

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('--apks', type=pathlib.Path, required=True)
parser.add_argument('--aapt', required=True)
parser.add_argument('--apksigner', required=True)
parser.add_argument('--certificate', required=True)
parser.add_argument('--version-name', default='1.5.3')
parser.add_argument('--version-code', default='10')
args = parser.parse_args()
expected_labels = {'customer': 'عثمان ماركت', 'merchant': 'عثمان ماركت للتاجر', 'delivery': 'عثمان ماركت دليفري'}
report = []
for role, label in expected_labels.items():
    apk = args.apks / f'othman-{role}-demo-apk' / 'app-release.apk'
    signed = subprocess.check_output([args.apksigner, 'verify', '--print-certs', str(apk)], text=True)
    cert = re.search(r'certificate SHA-256 digest: ([0-9a-f]+)', signed)
    if cert is None or cert.group(1) != args.certificate:
        raise SystemExit(f'{role}: wrong signing certificate')
    manifest = subprocess.check_output([args.aapt, 'dump', 'badging', str(apk)], text=True)
    package = 'com.osmanmarket.osman_market' + ('' if role == 'customer' else f'.{role}')
    for required in [f"name='{package}'", f"versionName='{args.version_name}'", f"versionCode='{args.version_code}'", f"application-label:'{label}'", "sdkVersion:'24'"]:
        if required not in manifest:
            raise SystemExit(f'{role}: missing manifest value {required}')
    with zipfile.ZipFile(apk) as z:
        programs = {abi: hashlib.sha256(z.read(f'lib/{abi}/libapp.so')).hexdigest() for abi in ['arm64-v8a', 'armeabi-v7a', 'x86_64']}
    with apk.open('rb') as stream:
        digest = hashlib.sha256()
        for chunk in iter(lambda: stream.read(1024 * 1024), b''):
            digest.update(chunk)
        apk_hash = digest.hexdigest()
    report.append(dict(role=role, package=package, label=label, version_name=args.version_name, version_code=args.version_code, certificate=cert.group(1), apk_sha256=apk_hash, programs=programs))
for abi in ['arm64-v8a', 'armeabi-v7a', 'x86_64']:
    if len({r['programs'][abi] for r in report}) != 3:
        raise SystemExit(f'{abi}: compiled role programs are identical')
print(json.dumps({'offline_gate': 'passed', 'android_startup': 'not_checked_by_this_tool', 'apps': report}, indent=2, ensure_ascii=False))
