"""Regression rules: the delivered app has no bundled audio or playback path."""
from pathlib import Path
import re
import unittest
ROOT = Path(__file__).resolve().parents[1]
class NoAudioTests(unittest.TestCase):
    def test_no_audio_files(self):
        extensions = {'.mp3', '.m4a', '.wav', '.aac', '.caf', '.aiff', '.ogg', '.flac'}
        self.assertEqual([str(p.relative_to(ROOT)) for p in (ROOT / 'ThreeOneOSSix').rglob('*') if p.suffix.lower() in extensions], [])

    def test_no_playback_entry_points(self):
        forbidden = r'AVAudioPlayer|AVAudioSession|AVPlayer\s*\(|AudioServicesPlaySystemSound|AVSpeechSynthesizer|ROJ4MusicDock|ROJ4MusicLibrary|PantherFeedbackAudio|SoundEffects\.play'
        hits = [str(p.relative_to(ROOT)) for p in (ROOT / 'ThreeOneOSSix').rglob('*.swift') if re.search(forbidden, p.read_text())]
        self.assertEqual(hits, [])

    def test_deleted_player_and_audio_are_not_in_xcode_target(self):
        project = (ROOT / 'ThreeOneOSSix.xcodeproj/project.pbxproj').read_text()
        for name in ['ROJ4MusicPlayer.swift', 'roj4_track_1.m4a', 'welcome_baby.m4a', 'opcion_activada.m4a', 'opcion_desactivada.m4a']:
            with self.subTest(name=name): self.assertNotIn(name, project)

    def test_every_registered_swift_source_still_exists(self):
        project = (ROOT / 'ThreeOneOSSix.xcodeproj/project.pbxproj').read_text()
        for name in re.findall(r'path = "?([^;"\n]+\.swift)"?;', project):
            with self.subTest(name=name):
                self.assertTrue(any(p.as_posix().endswith('/' + name) for p in (ROOT/'ThreeOneOSSix').rglob('*.swift')))
if __name__ == '__main__': unittest.main()
