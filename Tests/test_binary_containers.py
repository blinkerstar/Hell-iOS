"""Exercise the actual packing tools and authenticated binary format consumed by CryptoKit."""
from pathlib import Path
import hashlib
import json
import sys
import tempfile
import unittest
from cryptography.exceptions import InvalidTag
ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'scripts'))
from prepare_menu_packages import package_bytes, read_package

class BinaryContainerTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.entries = json.loads((ROOT / 'ThreeOneOSSix/MenuPackages/catalog.json').read_text())
        cls.sources = {e['code']: e for e in json.loads((ROOT / 'SourcePackages/provenance.json').read_text())}

    def test_every_container_opens_to_exact_original_bytes(self):
        for entry in self.entries:
            with self.subTest(code=entry['code']):
                path = ROOT / 'ThreeOneOSSix/MenuPackages' / entry['filename']
                original = ROOT / 'SourcePackages' / self.sources[entry['code']]['originalFilename']
                clear = package_bytes(path)
                self.assertEqual(clear, original.read_bytes())
                self.assertEqual(hashlib.sha256(clear).hexdigest(), entry['sha256'])
                self.assertNotEqual(path.read_bytes(), clear)
                self.assertEqual(read_package(path)[1]['project']['id'], entry['id'])

    def test_corrupted_ciphertext_is_rejected(self):
        entry = self.entries[0]
        data = bytearray((ROOT / 'ThreeOneOSSix/MenuPackages' / entry['filename']).read_bytes())
        data[-1] ^= 1
        with tempfile.TemporaryDirectory() as folder:
            path = Path(folder) / entry['filename']
            path.write_bytes(data)
            with self.assertRaises(InvalidTag): package_bytes(path)

    def test_container_is_bound_to_its_original_package_identity(self):
        entry = self.entries[0]
        with tempfile.TemporaryDirectory() as folder:
            path = Path(folder) / '00000000-0000-0000-0000-000000000000.bin'
            path.write_bytes((ROOT / 'ThreeOneOSSix/MenuPackages' / entry['filename']).read_bytes())
            with self.assertRaises(InvalidTag): package_bytes(path)

    def test_raw_packages_and_download_links_are_outside_installed_resources(self):
        folder = ROOT / 'ThreeOneOSSix/MenuPackages'
        self.assertEqual(list(folder.glob('*.3106')), [])
        self.assertTrue(all('sourceURL' not in e for e in self.entries))
        for project in ('ThreeOneOSFive', 'ThreeOneOSSix'):
            self.assertNotIn('SourcePackages', (ROOT / f'{project}.xcodeproj/project.pbxproj').read_text())


class IncludedMaxPackageTests(unittest.TestCase):
    ID = '3D3DC51F-8DA2-4E19-80BE-D91EFC70E8E9'
    SHA = '95ba40c80a056ebc66ab4e394a33bd8a8d4641c198bc70542df691061ed9a5a8'

    def test_flourite_is_max_only_and_matches_swift_constants(self):
        path = ROOT / 'ThreeOneOSSix/MenuPackages' / f'{self.ID}.bin'
        clear = package_bytes(path)
        self.assertEqual(hashlib.sha256(clear).hexdigest(), self.SHA)
        self.assertEqual(clear, (ROOT / 'SourcePackages/ROJAS FLOURITE.3106').read_bytes())
        project = read_package(path)[1]['project']
        self.assertEqual(project['id'], self.ID)
        self.assertEqual(project['bundleIdentifiers'], ['com.dts.freefiremax'])
        swift = (ROOT / 'ThreeOneOSSix/helpers/ROJ4MenuCatalog.swift').read_text()
        self.assertIn(self.ID, swift)
        self.assertIn(self.SHA, swift)
        self.assertIn('flouriteKey = "@khatri_ashok04"', swift)

    def test_flourite_stays_out_of_the_normal_edition_catalog(self):
        catalog = json.loads((ROOT / 'ThreeOneOSSix/MenuPackages/catalog.json').read_text())
        self.assertNotIn(self.ID, [e['id'] for e in catalog])

if __name__ == '__main__': unittest.main()
