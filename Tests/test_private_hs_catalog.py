import hashlib
import json
import plistlib
import unittest
from pathlib import Path
from cryptography.hazmat.primitives.ciphers.aead import AESGCM

ROOT = Path(__file__).resolve().parents[1]
MENU = ROOT / "ThreeOneOSSix" / "MenuPackages"
MAGIC = b"3105PATCH\0"
WRAP_MAGIC = b"SENSIBIN1"
KEY = bytes([174,174,213,55,183,238,231,116,240,155,172,18,5,38,139,233,8,97,203,80,2,219,133,76,7,166,200,10,162,75,45,33])
EXPECTED = {
    "HS_PRIVATE_SALAS": ("Hs private (Salas)", "Hs + Antena", "HS_PRIVATE_SALAS.3105"),
    "HS_ALTO_20": ("Hs alto 2.0", "Hs", "HS_ALTO_20.3105"),
    "HS_BAJO_20": ("Hs bajo 2.0", "Hs", "HS_BAJO_20.3105"),
    "HS_MAGIC_20": ("Hs magic 2.0", "Hs", "HS_MAGIC_20.3105"),
}

def unpack(entry):
    wrapped = (MENU / entry["filename"]).read_bytes()
    assert wrapped.startswith(WRAP_MAGIC)
    nonce = wrapped[len(WRAP_MAGIC):len(WRAP_MAGIC)+12]
    package = AESGCM(KEY).decrypt(nonce, wrapped[len(WRAP_MAGIC)+12:], entry["id"].encode())
    assert hashlib.sha256(package).hexdigest() == entry["sha256"]
    env = plistlib.loads(package[len(MAGIC):])
    aad = f"3105PATCH/v{env['schemaVersion']}/payload/{env['packageID']}".encode()
    payload_data = AESGCM(env["publicContentKey"]).decrypt(
        env["encryptedPayload"][:12], env["encryptedPayload"][12:], aad
    )
    return env, plistlib.loads(payload_data)

class PrivateHsCatalogTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.catalog = json.loads((MENU / "catalog.json").read_text())
        cls.entries = {e["code"]: e for e in cls.catalog}

    def test_four_requested_entries_have_exact_names_and_sections(self):
        for code, (title, section, original) in EXPECTED.items():
            entry = self.entries[code]
            self.assertEqual(entry["title"], title)
            self.assertEqual(entry["group"], "aimbot")
            self.assertEqual(entry["section"], section)
            self.assertTrue((MENU / "Originals" / original).is_file())

    def test_all_catalog_ids_and_slots_are_unique(self):
        self.assertEqual(len(self.catalog), len({e["id"] for e in self.catalog}))
        self.assertEqual(len(self.catalog), len({e["slot"] for e in self.catalog}))

    def test_originals_are_byte_identical_to_uploaded_sources(self):
        manifest = json.loads((MENU / "Private_Hs_Integration_Manifest.json").read_text())
        for item in manifest:
            original = (MENU / "Originals" / item["preserved_original"]).read_bytes()
            self.assertEqual(hashlib.sha256(original).hexdigest(), item["source_sha256"])

    def test_authenticated_payloads_preserve_rule_and_replacement_data(self):
        destinations = set()
        for code in EXPECTED:
            entry = self.entries[code]
            env, payload = unpack(entry)
            self.assertEqual(env["schemaVersion"], 2)
            self.assertEqual(env["packageID"], entry["id"])
            project = payload["project"]
            self.assertEqual(project["id"], entry["id"])
            self.assertEqual(project["bundleIdentifiers"], ["com.dts.freefireth"])
            self.assertEqual(len(project["rules"]), 1)
            rule = project["rules"][0]
            self.assertEqual(payload["replacementDigests"][rule["id"]],
                             hashlib.sha256(rule["replacementData"]).digest())
            original_name = EXPECTED[code][2]
            original = (MENU / "Originals" / original_name).read_bytes()
            original_env = plistlib.loads(original[len(MAGIC):])
            original_aad = f"3105PATCH/v{original_env['schemaVersion']}/payload/{original_env['packageID']}".encode()
            original_payload = plistlib.loads(AESGCM(original_env["publicContentKey"]).decrypt(
                original_env["encryptedPayload"][:12], original_env["encryptedPayload"][12:], original_aad
            ))
            self.assertEqual(original_payload["project"]["rules"][0]["replacementData"],
                             rule["replacementData"])
            self.assertEqual(original_payload["project"]["rules"][0]["relativePath"],
                             rule["relativePath"])
            destinations.add((rule["bundleID"], rule["relativePath"]))
        self.assertEqual(len(destinations), 1)

    def test_all_ten_hs_options_are_mutually_exclusive_same_target(self):
        destinations = set()
        hs = [e for e in self.catalog if e["group"] == "aimbot"]
        self.assertEqual(len(hs), 10)
        for entry in hs:
            _, payload = unpack(entry)
            for rule in payload["project"]["rules"]:
                destinations.add((rule["bundleID"], rule["relativePath"]))
        self.assertEqual(len(destinations), 1)

    def test_workspace_uses_receipt_backed_real_toggle_and_no_theme_switch(self):
        view = (ROOT / "ThreeOneOSSix" / "views" / "MusicWorkspaceView.swift").read_text()
        catalog = (ROOT / "ThreeOneOSSix" / "helpers" / "ROJ4MenuCatalog.swift").read_text()
        self.assertIn("patchStore.toggle(entry)", view)
        self.assertIn("patchStore.activeIDs.contains(entry.id)", view)
        self.assertIn("DevicePatchService.apply(project: project)", catalog)
        self.assertIn("DevicePatchService.restore(receipt: receipt)", catalog)
        self.assertNotIn("Cambiar apariencia", view)
        self.assertNotIn("isDarkAppearance", view)

if __name__ == "__main__":
    unittest.main()
