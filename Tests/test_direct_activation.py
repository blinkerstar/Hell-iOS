"""Saving in the patch menu applies the selection inside the app, not through Shortcuts."""
from pathlib import Path
import unittest

root = Path(__file__).resolve().parents[1]
menu = (root / 'ThreeOneOSSix/views/ROJ4PatchMenu.swift').read_text()
workspace = (root / 'ThreeOneOSSix/views/MusicWorkspaceView.swift').read_text()
catalog = (root / 'ThreeOneOSSix/helpers/ROJ4MenuCatalog.swift').read_text()
session = (root / 'ThreeOneOSSix/helpers/MusicSession.swift').read_text()


class DirectActivationTests(unittest.TestCase):
    def test_menu_never_hands_activation_to_shortcuts(self):
        for token in ('run-shortcut', 'ShortcutsLink', 'Atajos', '"shortcuts"'):
            self.assertNotIn(token, menu)

    def test_save_applies_through_the_licensed_controller(self):
        save = menu.split('private func save(_ configuration:', 1)[1].split('private func deactivate()', 1)[0]
        self.assertIn('try saveConfiguration(configuration)', save)
        self.assertIn('activateConfiguration()', save)
        self.assertIn('AppleTVProductController.shared.activate()', workspace)
        activate = catalog.split('func activate() async throws', 1)[1].split('func deactivate()', 1)[0]
        self.assertIn('guard session.role != nil else { throw AppleTVProductError.licenseRequired }', activate)
        self.assertLess(activate.index('licenseRequired'), activate.index('ROJ4MenuCatalog.toggle'))

    def test_patches_can_be_turned_off_in_app(self):
        self.assertIn('AppleTVProductController.shared.deactivate()', workspace)
        self.assertIn('Desactivar', menu)

    def test_contact_buttons_are_monochrome_and_keep_destinations(self):
        cards = session.split('HStack(spacing: 10) {\n                            contactCard(', 1)[1].split('Text("SENSI ROJAS")', 1)[0]
        self.assertEqual(cards.count('color: .white'), 2)
        self.assertNotIn('.red', cards)
        self.assertNotIn('.green', cards)
        self.assertIn('https://t.me/yolvisrojas', cards)
        self.assertIn('https://wa.me/525629162998', cards)


if __name__ == '__main__':
    unittest.main()
