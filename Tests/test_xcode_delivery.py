"""Regression checks for both Xcode containers in the source delivery."""
from pathlib import Path
import re
import unittest

ROOT = Path(__file__).resolve().parents[1]

class XcodeDeliveryTests(unittest.TestCase):
    def test_both_projects_register_referenced_sound_helper(self):
        for name in ['ThreeOneOSFive', 'ThreeOneOSSix']:
            with self.subTest(project=name):
                text = (ROOT / (name + '.xcodeproj') / 'project.pbxproj').read_text()
                self.assertIn('ROJ4Sounds.swift in Sources', text)
                self.assertIn('A1B2C3D4E5F60718293A4B5C /* ROJ4Sounds.swift in Sources */,', text)
                self.assertTrue((ROOT / 'ThreeOneOSSix/helpers/ROJ4Sounds.swift').is_file())

    def test_registered_direct_resources_exist(self):
        for name in ['ThreeOneOSFive', 'ThreeOneOSSix']:
            text = (ROOT / (name + '.xcodeproj') / 'project.pbxproj').read_text()
            paths = re.findall(r'path = "?([^;"\n]+)"?;', text)
            for path in paths:
                if path.startswith(('ProtectedPackages/', 'helpers/', 'views/')) or path == 'MenuPackages':
                    with self.subTest(project=name, path=path):
                        self.assertTrue((ROOT / 'ThreeOneOSSix' / path).exists())

    def test_containers_use_identical_target_configuration(self):
        self.assertEqual(
            (ROOT / 'ThreeOneOSFive.xcodeproj/project.pbxproj').read_text(),
            (ROOT / 'ThreeOneOSSix.xcodeproj/project.pbxproj').read_text())

if __name__ == '__main__':
    unittest.main()
