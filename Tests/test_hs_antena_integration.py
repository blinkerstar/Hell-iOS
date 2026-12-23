"""Regression checks for the original schema-9 Hs + Antena package."""
import hashlib
import json
import plistlib
import unittest
from pathlib import Path
from cryptography.hazmat.primitives.ciphers.aead import AESGCM

ROOT = Path(__file__).resolve().parents[1]
PACKAGE_ID = "2D9403F5-D380-479D-A6FA-8F509EA53D08"
SOURCE_NAME = "Hells Stars Hs cuello + Antena.3105"
CONTAINER_KEY = bytes([174,174,213,55,183,238,231,116,240,155,172,18,5,38,139,233,8,97,203,80,2,219,133,76,7,166,200,10,162,75,45,33])

class HsAntennaIntegrationTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.folder = ROOT / "ThreeOneOSSix/MenuPackages"
        cls.entry = next(e for e in json.loads((cls.folder / "catalog.json").read_text())
                         if e["id"] == PACKAGE_ID)
        cls.raw = (cls.folder / "Originals" / SOURCE_NAME).read_bytes()

    def test_original_patch_is_byte_identical_and_identity_is_preserved(self):
        self.assertEqual(hashlib.sha256(self.raw).hexdigest(), self.entry["sha256"])
        envelope = plistlib.loads(self.raw[10:])
        self.assertEqual(envelope["packageID"], PACKAGE_ID)
        self.assertEqual(envelope["schemaVersion"], 9)
        self.assertFalse(envelope["isPasswordProtected"])

    def test_bundled_resource_authenticates_to_original_patch(self):
        wrapped = (self.folder / self.entry["filename"]).read_bytes()
        self.assertTrue(wrapped.startswith(b"SENSIBIN1"))
        clear = AESGCM(CONTAINER_KEY).decrypt(
            wrapped[9:21], wrapped[21:], PACKAGE_ID.encode()
        )
        self.assertEqual(clear, self.raw)

    def test_schema9_payload_is_authenticated_and_uses_supported_replace_semantics(self):
        envelope = plistlib.loads(self.raw[10:])
        sealed = envelope["encryptedPayload"]
        aad = f"3105PATCH/v9/payload/{PACKAGE_ID}".encode()
        clear = AESGCM(envelope["publicContentKey"]).decrypt(
            sealed[:12], sealed[12:], aad
        )
        payload = plistlib.loads(clear)
        project = payload["project"]
        self.assertEqual(project["id"], PACKAGE_ID)
        self.assertEqual(project["bundleIdentifiers"], ["com.dts.freefireth"])
        self.assertEqual(len(project["rules"]), 1)
        rule = project["rules"][0]
        self.assertEqual(rule["operation"], "replace")
        self.assertEqual(rule["containerKind"], "application")
        self.assertEqual(rule["bundleID"], "com.dts.freefireth")
        self.assertEqual(
            rule["relativePath"],
            "Documents/contentcache/Compulsory/ios/gameassetbundles/avatar/assetindexer.dPZCmLmuumo4oaLW5H6oNbHz1EI~3D"
        )
        self.assertEqual(
            hashlib.sha256(rule["replacementData"]).digest(),
            payload["replacementDigests"][rule["id"]]
        )

    def test_catalog_section_and_real_toggle_path_are_registered(self):
        self.assertEqual(self.entry["title"], "Hs bajo")
        self.assertEqual(self.entry["group"], "aimbot")
        self.assertEqual(self.entry["section"], "Hs + Antena")
        self.assertEqual(self.entry["slot"], "hs_low_antena")
        catalog = (ROOT / "ThreeOneOSSix/helpers/ROJ4MenuCatalog.swift").read_text()
        view = (ROOT / "ThreeOneOSSix/views/FeatureHubView.swift").read_text()
        codec = (ROOT / "ThreeOneOSSix/helpers/PatchPackageCodec.swift").read_text()
        self.assertIn("version == 9", codec)
        self.assertIn("DevicePatchService.apply(project: project)", catalog)
        self.assertIn("DevicePatchService.restore(receipt: receipt)", catalog)
        self.assertIn('Text("Hs + Antena")', view)
        self.assertIn('store.entries.filter { $0.group == "aimbot" && $0.section == "Hs + Antena" }', view)

if __name__ == "__main__":
    unittest.main()
