"""Run the actual workflow discovery code against isolated repository layouts."""
from pathlib import Path
import os
import subprocess
import tempfile
import textwrap
import unittest
import zipfile

ROOT = Path(__file__).resolve().parents[1]
WORKFLOW = ROOT / '.github/workflows/build-unsigned-ipa.yml'
CODE = textwrap.dedent(WORKFLOW.read_text().split("python3 - <<'PYCODE'\n", 1)[1].split('          PYCODE', 1)[0])


def project_files(prefix=''):
    return {
        prefix + 'ThreeOneOSFive.xcodeproj/project.pbxproj': '// fixture',
        prefix + 'ThreeOneOSSix/Info.plist': '<plist/>',
    }


class ProjectDiscoveryTests(unittest.TestCase):
    def run_discovery(self, base):
        env_file = base / 'github-env.txt'
        result = subprocess.run(['python3', '-c', CODE], cwd=base,
                                env={**os.environ, 'GITHUB_ENV': str(env_file)},
                                capture_output=True, text=True)
        values = dict(line.split('=', 1) for line in env_file.read_text().splitlines()) if env_file.exists() else {}
        return result, values

    def write_files(self, base, files):
        for name, content in files.items():
            target = base / name
            target.parent.mkdir(parents=True, exist_ok=True)
            target.write_text(content)

    def assert_project_found(self, base, expected):
        result, values = self.run_discovery(base)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(values['XCODEPROJ'], str(expected.resolve()))
        self.assertEqual(values['ROOT'], str(expected.parent.resolve()))
        self.assertTrue((Path(values['XCODEPROJ']) / 'project.pbxproj').is_file())

    def test_root_project(self):
        with tempfile.TemporaryDirectory() as folder:
            base = Path(folder)
            self.write_files(base, project_files())
            self.assert_project_found(base, base / 'ThreeOneOSFive.xcodeproj')

    def test_nested_project_with_spaces(self):
        with tempfile.TemporaryDirectory() as folder:
            base = Path(folder)
            self.write_files(base, project_files('proyecto/SENSI ROJAS/'))
            self.assert_project_found(base, base / 'proyecto/SENSI ROJAS/ThreeOneOSFive.xcodeproj')

    def test_prefers_current_container(self):
        with tempfile.TemporaryDirectory() as folder:
            base = Path(folder)
            self.write_files(base, {**project_files(), 'ThreeOneOSSix.xcodeproj/project.pbxproj': '// fixture'})
            self.assert_project_found(base, base / 'ThreeOneOSSix.xcodeproj')

    def test_skips_orphan_project(self):
        with tempfile.TemporaryDirectory() as folder:
            base = Path(folder)
            self.write_files(base, {**project_files('valid/'), 'ThreeOneOSSix.xcodeproj/project.pbxproj': '// orphan'})
            self.assert_project_found(base, base / 'valid/ThreeOneOSFive.xcodeproj')

    def test_deeply_nested_zip(self):
        with tempfile.TemporaryDirectory() as folder:
            base = Path(folder)
            archive = base / 'uploads/ios/entrega/codigo.zip'
            archive.parent.mkdir(parents=True)
            with zipfile.ZipFile(archive, 'w') as bundle:
                for name, content in project_files('SENSI ROJAS/').items():
                    bundle.writestr(name, content)
            self.assert_project_found(base, base / 'proyecto/0/SENSI ROJAS/ThreeOneOSFive.xcodeproj')

    def test_missing_project_stops_before_xcode(self):
        with tempfile.TemporaryDirectory() as folder:
            result, values = self.run_discovery(Path(folder))
            self.assertNotEqual(result.returncode, 0)
            self.assertEqual(values, {})
            self.assertIn('falta project.pbxproj', result.stderr)

    def test_unsafe_zip_path_rejected(self):
        with tempfile.TemporaryDirectory() as folder:
            base = Path(folder)
            with zipfile.ZipFile(base / 'bad.zip', 'w') as bundle:
                bundle.writestr('../escaped.txt', 'unsafe')
            result, values = self.run_discovery(base)
            self.assertNotEqual(result.returncode, 0)
            self.assertEqual(values, {})
            self.assertIn('ruta no segura', result.stderr)
            self.assertFalse((base / 'proyecto/escaped.txt').exists())


if __name__ == '__main__':
    unittest.main()
