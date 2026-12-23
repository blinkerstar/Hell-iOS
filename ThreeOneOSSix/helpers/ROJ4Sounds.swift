import AVFoundation

/// Short feedback sounds bundled in MenuPackages. Mixes with other audio and never blocks.
@MainActor
enum ROJ4Sounds {
    enum Cue: String { case welcome = "sound_welcome", patchOn = "sound_patch_on", patchOff = "sound_patch_off" }
    private static var player: AVAudioPlayer?

    static func play(_ cue: Cue) {
        guard let url = Bundle.main.url(forResource: cue.rawValue, withExtension: "m4a", subdirectory: "MenuPackages") else { return }
        try? AVAudioSession.sharedInstance().setCategory(.ambient, options: [.mixWithOthers])
        try? AVAudioSession.sharedInstance().setActive(true)
        player = try? AVAudioPlayer(contentsOf: url)
        player?.play()
    }
}
