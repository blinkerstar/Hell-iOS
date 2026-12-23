"""Cryptographic checks for the exact six .3106 packages supplied by the owner."""
import hashlib
import json
from pathlib import Path
import plistlib
import sys
import tempfile
import unittest
ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'scripts'))
from prepare_menu_packages import read_package, safe_path, package_bytes

EXPECTED = {
    'DRAG': ('z00pkmm8tdrwbvw', '54ea67ec2679b95b427cb8dd80f55d7f8e37f46c0f053fe4a3b9a385cd7611f3'),
    'BALAS_MAGICAS': ('yr85f2pkhg05yjz', '063d6d58d1fe72e7015a987b4396048e870ecad7b2140f6e745049f9c161a85d'),
    'HEAD': ('fxicv58rv53tlp6', '793b445c14f8e709728ca33025c58b5fc6615159a3f68b4f567eb096b1168389'),
    'NECK': ('rida0m56acm7l1a', '9b91a60d3330d8b2cad6a1944181688d19eec043ca62559031cc196c47c9bd20'),
    'CHEST': ('ubmh8220jacx14v', '60a1f29e140d773c18d782986974bac1aa320a90fc12e28c851ee11ac1722e54'),
    'HOLO_ARMA_AZUL': ('g18m9yt4cghdrc4', '5e63f8735938b003f5ea29061978dc0fa7bf59a5060823f4fb043ace0a9de849'),
}

class MenuPackagesTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.folder = ROOT / 'ThreeOneOSSix/MenuPackages'
        cls.entries = json.loads((cls.folder / 'catalog.json').read_text())

    def test_exact_five_patches(self):
        self.assertEqual({e['code'] for e in self.entries if e['group'] == 'aimbot'}, {'HEAD', 'NECK', 'CHEST', 'DRAG', 'BALAS_MAGICAS'})

    def test_only_blue_weapon_hologram(self):
        self.assertEqual([e['code'] for e in self.entries if e['group'] == 'hologram'], ['HOLO_ARMA_AZUL'])

    def test_original_downloads_are_byte_for_byte_unchanged(self):
        self.assertEqual({e['code'] for e in self.entries}, set(EXPECTED))
        for entry in self.entries:
            with self.subTest(code=entry['code']):
                file_id, digest = EXPECTED[entry['code']]
                provenance = json.loads((ROOT / 'SourcePackages/provenance.json').read_text())
                source = next(p for p in provenance if p['code'] == entry['code'])
                self.assertEqual(source['sourceURL'], f"https://www.mediafire.com/file/{file_id}/" + ("BALAS+MEGICA" if entry["code"] == "BALAS_MAGICAS" else entry["code"]) + ".3106/file")
                self.assertEqual(hashlib.sha256(package_bytes(self.folder / entry['filename'])).hexdigest(), digest)
                self.assertEqual(entry['sourceSHA256'], digest)
                self.assertEqual(entry['sha256'], digest)

    def test_packages_authenticate_and_match_catalog_identity(self):
        for entry in self.entries:
            with self.subTest(code=entry['code']):
                envelope, payload = read_package(self.folder / entry['filename'])
                self.assertEqual(envelope['schemaVersion'], 3)
                self.assertFalse(envelope['isPasswordProtected'])
                self.assertEqual(envelope['packageID'], entry['id'])
                self.assertEqual(payload['project']['id'], entry['id'])

    def test_packages_target_only_free_fire_normal(self):
        for entry in self.entries:
            _, payload = read_package(self.folder / entry['filename'])
            self.assertEqual(entry['bundleID'], 'com.dts.freefireth')
            self.assertEqual(payload['project']['bundleIdentifiers'], ['com.dts.freefireth'])
            self.assertTrue(payload['project']['rules'])
            for rule in payload['project']['rules']:
                self.assertEqual(rule['bundleID'], 'com.dts.freefireth')
                safe_path(rule['relativePath'])

    def test_patch_alternatives_target_the_same_file(self):
        paths = []
        for entry in self.entries:
            if entry['group'] == 'aimbot':
                _, payload = read_package(self.folder / entry['filename'])
                paths.append(tuple(r['relativePath'] for r in payload['project']['rules']))
        self.assertEqual(len(paths), 5)
        self.assertEqual(len(set(paths)), 1)

    def test_identity_and_slots_are_unique(self):
        for field in ('id', 'slot', 'code'):
            self.assertEqual(len({e[field] for e in self.entries}), 6)
        self.assertEqual({e['slot'] for e in self.entries if e['group'] == 'aimbot'}, {'head', 'neck', 'chest', 'drag', 'magic'})

    def test_tampered_package_is_rejected(self):
        raw = (ROOT / 'SourcePackages/HEAD.3106').read_bytes()
        envelope = plistlib.loads(raw[10:])
        data = bytearray(envelope['encryptedPayload'])
        data[-1] ^= 1
        envelope['encryptedPayload'] = bytes(data)
        with tempfile.TemporaryDirectory() as folder:
            path = Path(folder) / 'broken.3106'
            path.write_bytes(raw[:10] + plistlib.dumps(envelope, fmt=plistlib.FMT_BINARY))
            with self.assertRaises(Exception):
                read_package(path)

    def test_unsafe_targets_are_rejected(self):
        for value in ('../outside', '/absolute', 'dir/../outside', 'dir//file', 'dir\\file', './file', ''):
            with self.subTest(path=value), self.assertRaises(ValueError):
                safe_path(value)

if __name__ == '__main__':
    unittest.main()
