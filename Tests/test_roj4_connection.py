"""Static checks for the ROJ4 web API connection; no iOS SDK required."""
from pathlib import Path
import plistlib
import unittest

ROOT = Path(__file__).resolve().parents[1]


class ROJ4ConnectionTests(unittest.TestCase):
    def test_published_server_is_configured(self):
        info = plistlib.loads((ROOT / "ThreeOneOSSix/Info.plist").read_bytes())
        self.assertEqual(info["PantherAPIBaseURL"], "https://sensi-key-garden.lovable.app")

    def test_every_request_uses_the_public_authenticated_api(self):
        source = (ROOT / "ThreeOneOSSix/helpers/MusicSession.swift").read_text()
        self.assertIn('post("/api/public/activate", key: enteredKey)', source)
        self.assertIn('post("/api/public/activate", key: activeKey)', source)
        self.assertIn('post("/api/public/patches", key: activeKey)', source)
        self.assertIn('post("/api/public/patches/\\(identifier)/download", key: activeKey)', source)
        self.assertNotIn('post("/api/patches/', source)


if __name__ == "__main__":
    unittest.main()
