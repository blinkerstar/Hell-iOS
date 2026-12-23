"""Regression checks for the supplied iOS compatibility and Patch Studio captures."""
from pathlib import Path
import unittest

ROOT = Path(__file__).resolve().parents[1]
MENU = (ROOT / "ThreeOneOSSix/views/ROJ4PatchMenu.swift").read_text()
SETTINGS = (ROOT / "ThreeOneOSSix/views/SettingsView.swift").read_text()
POLICY = (ROOT / "ThreeOneOSSix/helpers/SupportPolicy.swift").read_text()


class InterfaceRevisionTests(unittest.TestCase):
    def test_v2_uses_patch_studio_cards(self):
        self.assertIn('Text("PATCH STUDIO")', MENU)
        self.assertIn("private func patchStudioCard", MENU)
        self.assertIn("selectedActionID = action.id", MENU)

    def test_activation_button_is_always_docked_in_v2(self):
        self.assertIn(".safeAreaInset(edge: .bottom, spacing: 0)", MENU)
        dock = MENU.split("private var activationDock:", 1)[1].split("private var hologramGrid:", 1)[0]
        self.assertIn('selectedAction?.isActive == true ? "DESACTIVAR PARCHE" : "ACTIVAR PARCHE"', dock)
        self.assertIn("Button(action: toggleSelectedPatch)", dock)

    def test_docked_button_toggles_only_the_selected_patch(self):
        toggle = MENU.split("private func toggleSelectedPatch()", 1)[1].split("private func deactivate()", 1)[0]
        self.assertIn("guard let action = selectedAction", toggle)
        self.assertIn("enabled: !action.isActive", toggle)
        self.assertIn("save(currentConfiguration.settingAim", toggle)

    def test_settings_expand_each_ios_family(self):
        self.assertIn("ForEach(IOSBuildCatalog.families)", SETTINGS)
        self.assertIn("DisclosureGroup(isExpanded:", SETTINGS)
        self.assertIn("release.builds.joined", SETTINGS)
        self.assertIn('appState.isSupported ? "settings.compatible" : "settings.not_compatible"', SETTINGS)

    def test_latest_supplied_builds_are_present(self):
        expected = {
            "17.7.2": "21H221",
            "18.7.10": "22H374",
            "26.6.2": "23G90",
            "26.7": "23H24",
            "27.2.1": "24B91034",
            "27.3": "24C5037i",
        }
        for version, build in expected.items():
            with self.subTest(version=version):
                self.assertIn(f'version: "{version}"', POLICY)
                self.assertIn(f'"{build}"', POLICY)

    def test_new_catalog_does_not_expand_real_support(self):
        self.assertIn('static let verifiedIOS18Range = "18.0–18.7.1"', POLICY)
        self.assertIn("return minor < 7 || (minor == 7 && patch <= 1)", POLICY)
        self.assertIn('static let verifiedIOS27Builds: [String] = [', POLICY)
        self.assertIn('ExploitSupportPolicy.isSupported(', POLICY)


if __name__ == "__main__":
    unittest.main()
