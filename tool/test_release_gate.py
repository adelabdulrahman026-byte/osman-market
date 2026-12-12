#!/usr/bin/env python3
"""Synthetic tests for the offline APK gate, not Android installation tests."""
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest
import zipfile

GATE = Path(__file__).with_name('verify_release_apks.py')
CERT = 'a' * 64
LABELS = {'customer': 'عثمان ماركت', 'merchant': 'عثمان ماركت للتاجر', 'delivery': 'عثمان ماركت دليفري'}

class ReleaseGateTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.root = Path(self.temp.name)
        self.addCleanup(self.temp.cleanup)
        self.manifests = {}
        self.certificates = {}
        for role, label in LABELS.items():
            folder = self.root / f'othman-{role}-demo-apk'
            folder.mkdir()
            self.write_apk(role)
            pkg = 'com.osmanmarket.osman_market' + ('' if role == 'customer' else f'.{role}')
            self.manifests[role] = f"package: name='{pkg}' versionCode='10' versionName='1.5.3'\nsdkVersion:'24'\napplication-label:'{label}'"
            self.certificates[role] = CERT
        for tool, data in [('aapt', self.manifests), ('apksigner', self.certificates)]:
            file = self.root / tool
            file.write_text('#!' + sys.executable + '\nimport json,sys,pathlib\nrole=pathlib.Path(sys.argv[-1]).parent.name.split("-")[1]\ndata=json.load(open(pathlib.Path(__file__).with_suffix(".json")))\nvalue=data[role]\nprint(("Signer #1 certificate SHA-256 digest: " if pathlib.Path(__file__).name=="apksigner" else "")+value)\n')
            file.chmod(0o700)

    def write_apk(self, role, same=False, missing=False):
        with zipfile.ZipFile(self.root / f'othman-{role}-demo-apk/app-release.apk', 'w') as z:
            for abi in ['arm64-v8a', 'armeabi-v7a', 'x86_64']:
                if not (missing and abi == 'x86_64'):
                    z.writestr(f'lib/{abi}/libapp.so', ('same' if same else role) + abi)

    def run_gate(self):
        (self.root / 'aapt.json').write_text(json.dumps(self.manifests))
        (self.root / 'apksigner.json').write_text(json.dumps(self.certificates))
        return subprocess.run([sys.executable, str(GATE), '--apks', str(self.root), '--aapt', str(self.root/'aapt'), '--apksigner', str(self.root/'apksigner'), '--certificate', CERT], capture_output=True, text=True)

    def test_accepts_distinct_signed_roles(self):
        result = self.run_gate()
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(json.loads(result.stdout)['offline_gate'], 'passed')

    def test_rejects_identical_programs(self):
        for role in LABELS:
            self.write_apk(role, same=True)
        self.assertNotEqual(self.run_gate().returncode, 0)

    def test_rejects_wrong_certificate(self):
        self.certificates['merchant'] = 'b' * 64
        self.assertNotEqual(self.run_gate().returncode, 0)

    def test_rejects_wrong_package(self):
        self.manifests['merchant'] = self.manifests['merchant'].replace('.osman_market.merchant', '.osman_market')
        self.assertNotEqual(self.run_gate().returncode, 0)

    def test_rejects_wrong_version(self):
        self.manifests['delivery'] = self.manifests['delivery'].replace("versionName='1.5.3'", "versionName='1.5.2'")
        self.assertNotEqual(self.run_gate().returncode, 0)

    def test_rejects_missing_abi(self):
        self.write_apk('delivery', missing=True)
        self.assertNotEqual(self.run_gate().returncode, 0)

if __name__ == '__main__':
    unittest.main()
