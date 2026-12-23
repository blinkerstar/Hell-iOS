"""Checks the delivered resources and preserved second-base sources, not an iOS runtime test."""
from pathlib import Path
import hashlib, json, plistlib, re, sys, unittest
from cryptography.hazmat.primitives.ciphers.aead import AESGCM
ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'scripts'))
from prepare_menu_packages import read_package, package_bytes

class MergeIntegrityTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.manifest = json.loads((ROOT / 'docs/MUSIC_INTEGRATION_MANIFEST.json').read_text())

    def test_every_music_resource_is_identical_to_the_uploaded_donor(self):
        for path, digest in self.manifest['donorResources'].items():
            with self.subTest(path=path):
                changes = json.loads((ROOT / 'docs/SENSI_ROJAS_CHANGES.json').read_text())
                change = changes.get(path)
                if change and change.get('removed'):
                    self.assertEqual(change['originalSHA256'], digest)
                    self.assertFalse((ROOT / path).exists())
                else:
                    expected = change['updatedSHA256'] if change else digest
                    self.assertEqual(hashlib.sha256((ROOT / path).read_bytes()).hexdigest(), expected)

    def test_newer_base_sources_were_not_replaced_by_older_music_sources(self):
        for path, digest in self.manifest['preservedBaseSources'].items():
            with self.subTest(path=path):
                changes = json.loads((ROOT / 'docs/SENSI_ROJAS_CHANGES.json').read_text())
                change = changes.get(path)
                if change:
                    self.assertEqual(change['originalSHA256'], digest)
                expected = change['updatedSHA256'] if change else digest
                self.assertEqual(hashlib.sha256((ROOT / path).read_bytes()).hexdigest(), expected)

    def test_catalog_packages_are_authenticated_and_keep_their_ids(self):
        folder = ROOT / 'ThreeOneOSSix/MenuPackages'
        entries = json.loads((folder / 'catalog.json').read_text())
        self.assertEqual(len(entries), 6)
        for entry in entries:
            with self.subTest(code=entry['code']):
                path = folder / entry['filename']
                self.assertEqual(hashlib.sha256(package_bytes(path)).hexdigest(), entry['sha256'])
                envelope, payload = read_package(path)
                self.assertEqual(envelope['packageID'], entry['id'])
                self.assertEqual(payload['project']['id'], entry['id'])
                self.assertEqual(payload['project']['bundleIdentifiers'], ['com.dts.freefireth'])
                self.assertEqual(envelope['schemaVersion'], 3)

    @unittest.skipUnless((ROOT / 'ThreeOneOSSix/ProtectedPackages/package_0.bin').exists(), 'Paquetes MAX protegidos no incluidos en esta entrega')
    def test_all_four_encrypted_avatar_variants_are_readable_without_downgrading_codec(self):
        source = (ROOT / 'ThreeOneOSSix/helpers/PantherBundledPackages.swift').read_text()
        key = bytes(map(int, re.search(r'encryptionKey = Data\(\[([^]]+)', source)[1].split(',')))
        expected_names = ['Head Avatar', 'Cuello Avatar', 'Pecho Avatar', 'Sintura Avatar']
        for i, name in enumerate(expected_names):
            with self.subTest(name=name):
                data = (ROOT / f'ThreeOneOSSix/ProtectedPackages/package_{i}.bin').read_bytes()
                clear = AESGCM(key).decrypt(data[:12], data[12:], None)
                self.assertTrue(clear.startswith(b'3105PATCH\0'))
                envelope = plistlib.loads(clear[10:])
                self.assertEqual(envelope['schemaVersion'], 2)
                sealed = envelope['encryptedPayload']
                aad = f"3105PATCH/v2/payload/{envelope['packageID']}".encode()
                payload = plistlib.loads(AESGCM(envelope['publicContentKey']).decrypt(sealed[:12], sealed[12:], aad))
                project = payload['project']
                self.assertEqual(project['name'], name)
                self.assertEqual(project['bundleIdentifiers'], ['com.dts.freefiremax'])
                for rule in project['rules']:
                    self.assertEqual(hashlib.sha256(rule['replacementData']).digest(), payload['replacementDigests'][rule['id']])

    @unittest.skipUnless((ROOT / 'ThreeOneOSSix/ProtectedPackages/Holograma Vip Jere Store.3105').exists(), 'Paquete MAX no incluido en esta entrega')
    def test_compatible_max_copy_preserves_original_payload_exactly(self):
        _, original = read_package(ROOT / 'ThreeOneOSSix/ProtectedPackages/Holograma Vip Jere Store.3105')
        envelope, compatible = read_package(ROOT / 'ThreeOneOSSix/MenuPackages/MAX_HOLOGRAM.3105')
        self.assertEqual(compatible, original)
        self.assertEqual(envelope['schemaVersion'], 2)
        self.assertEqual(compatible['project']['bundleIdentifiers'], ['com.dts.freefiremax'])

    def test_original_second_base_identity_and_import_formats_are_preserved(self):
        p = plistlib.loads((ROOT / 'ThreeOneOSSix/Info.plist').read_bytes())
        self.assertEqual(p['CFBundleIdentifier'], 'com.qingtang.3106')
        self.assertEqual(p['CFBundleShortVersionString'], '3.2.8')
        self.assertEqual(p['MinimumOSVersion'], '16.0')
        extensions = {v for t in p['UTExportedTypeDeclarations'] for v in t['UTTypeTagSpecification']['public.filename-extension']}
        self.assertEqual(extensions, {'3105', '3106', '3106cfg'})

if __name__ == '__main__':
    unittest.main()
