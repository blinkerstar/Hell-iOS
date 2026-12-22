import SwiftUI
import UIKit
import AVFoundation

struct CartierDashboardView: View {
    @Binding var showSettings: Bool
    @State private var selectedEssential = 0
    @Binding var selectedCategory: Int
    @StateObject private var music = CartierMusicPlayer()

    private let accentSilver = Color(red: 0.78, green: 0.80, blue: 0.84)
    private let categories: [(String, String)] = [
        ("AIMBOT", "scope"),
        ("AIMBOT CON ANTENA", "dot.scope"),
        ("HOLO ARM", "sparkles"),
        ("HOLO PJ", "person.fill"),
        ("TEXTURA", "paintpalette.fill"),
        ("WALLHACK", "figure.walk")
    ]

    var body: some View {
        ZStack {
            GeometryReader { proxy in
                Group {
                    if let image = UIImage(named: "CartierWallpaper") {
                        Image(uiImage: image).resizable().scaledToFill()
                    } else {
                        Color(red: 0.015, green: 0.015, blue: 0.02)
                    }
                }
                .frame(width: proxy.size.width, height: proxy.size.height)
                .clipped()
                .overlay(Color.black.opacity(0.72))
            }
            .ignoresSafeArea()

            VStack(spacing: 0) {
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 15) {
                        header
                        editionCard
                        statusRow
                        essentialPicker
                        categorySection
                        patchContent
                    }
                    .padding(.horizontal, 14)
                    .padding(.top, 6)
                    .padding(.bottom, 18)
                }
                musicBar
            }
        }
        .background(Color.black)
    }

    private var header: some View {
        HStack(spacing: 11) {
            AppLogo(size: 42)
            VStack(alignment: .leading, spacing: 2) {
                Text("CARTIER")
                    .font(.system(size: 22, weight: .black, design: .serif))
                    .tracking(3)
                    .foregroundStyle(.white)
                Text("PANEL DE CONTROL · gg/c4rtier")
                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                    .tracking(1.3)
                    .foregroundStyle(.white.opacity(0.62))
            }
            Spacer()
            Button { showSettings = true } label: {
                Image(systemName: "gearshape.fill")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 43, height: 43)
                    .background(.ultraThinMaterial, in: Circle())
                    .overlay(Circle().stroke(accentSilver.opacity(0.55), lineWidth: 1))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Configuración")
        }
        .padding(.vertical, 5)
    }

    private var editionCard: some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 7) {
                Text("FREE FIRE TH")
                    .font(.system(size: 10, weight: .heavy, design: .monospaced))
                    .tracking(2)
                    .foregroundStyle(accentSilver)
                Text(selectedEssential == 0 ? "FREE FIRE" : "FREE FIRE MAX")
                    .font(.system(size: 25, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                Text("Configuración del panel")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(.white.opacity(0.65))
            }
            Spacer()
            Image(systemName: "scope")
                .font(.system(size: 31, weight: .light))
                .foregroundStyle(accentSilver)
                .frame(width: 70, height: 70)
                .background(accentSilver.opacity(0.12), in: Circle())
                .overlay(Circle().stroke(accentSilver.opacity(0.45), lineWidth: 1))
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.black.opacity(0.58), in: RoundedRectangle(cornerRadius: 24))
        .overlay(RoundedRectangle(cornerRadius: 24).stroke(accentSilver.opacity(0.55), lineWidth: 1))
    }

    private var statusRow: some View {
        HStack {
            Circle().fill(Color.green).frame(width: 8, height: 8)
            Text("Sistema CARTIER")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(.white.opacity(0.78))
            Spacer()
            Text("SESIÓN ACTIVA")
                .font(.system(size: 10, weight: .heavy, design: .monospaced))
                .tracking(1)
                .foregroundStyle(accentSilver)
        }
        .padding(.horizontal, 13)
        .padding(.vertical, 12)
        .background(Color.black.opacity(0.48), in: Capsule())
        .overlay(Capsule().stroke(.white.opacity(0.12), lineWidth: 1))
    }

    private var essentialPicker: some View {
        HStack(spacing: 7) {
            essentialButton("FREE FIRE TH", index: 0)
            essentialButton("FREE FIRE MAX", index: 1)
        }
        .padding(5)
        .background(Color.black.opacity(0.58), in: Capsule())
        .overlay(Capsule().stroke(accentSilver.opacity(0.35), lineWidth: 1))
    }

    private func essentialButton(_ title: String, index: Int) -> some View {
        Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                selectedEssential = index
                selectedCategory = 0
            }
        } label: {
            Text(title)
                .font(.system(size: 11, weight: .heavy, design: .monospaced))
                .tracking(0.7)
                .foregroundStyle(selectedEssential == index ? .black : .white.opacity(0.72))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background {
                    if selectedEssential == index {
                        Capsule().fill(accentSilver)
                    }
                }
        }
        .buttonStyle(.plain)
    }

    private var categorySection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("CATEGORÍAS")
                    .font(.system(size: 11, weight: .heavy, design: .monospaced))
                    .tracking(2.3)
                    .foregroundStyle(.white.opacity(0.68))
                Spacer()
                Text("6 OPCIONES")
                    .font(.system(size: 10, weight: .heavy, design: .monospaced))
                    .foregroundStyle(accentSilver)
            }
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3), spacing: 8) {
                ForEach(categories.indices, id: \.self) { index in
                    Button {
                        withAnimation(.spring(response: 0.28, dampingFraction: 0.82)) {
                            selectedCategory = index
                        }
                    } label: {
                        VStack(spacing: 8) {
                            Image(systemName: categories[index].1)
                                .font(.system(size: 17, weight: .semibold))
                            Text(categories[index].0)
                                .font(.system(size: 9, weight: .heavy, design: .rounded))
                                .tracking(0.35)
                                .lineLimit(2)
                                .minimumScaleFactor(0.72)
                                .multilineTextAlignment(.center)
                                .frame(height: 23)
                        }
                        .foregroundStyle(selectedCategory == index ? .black : accentSilver)
                        .frame(maxWidth: .infinity)
                        .frame(height: 68)
                        .background(
                            selectedCategory == index ? accentSilver : Color.black.opacity(0.63),
                            in: RoundedRectangle(cornerRadius: 17)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 17)
                                .stroke(accentSilver.opacity(selectedCategory == index ? 0.95 : 0.42), lineWidth: 1)
                        )
                        .shadow(color: selectedCategory == index ? accentSilver.opacity(0.24) : .clear, radius: 9)
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(selectedCategory == index ? .isSelected : [])
                }
            }
        }
    }

    @ViewBuilder
    private var patchContent: some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack {
                Text(categories[selectedCategory].0)
                    .font(.system(size: 13, weight: .heavy, design: .monospaced))
                    .tracking(1.5)
                    .foregroundStyle(.white)
                Spacer()
                Text(selectedEssential == 0 ? "FREE FIRE TH" : "FREE FIRE MAX")
                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                    .foregroundStyle(accentSilver)
            }
            if selectedEssential == 0 && selectedCategory < 2 {
                PatchProjectsView(categoryFilter: selectedCategory).frame(minHeight: 250, maxHeight: 390)
            } else if selectedEssential == 1 && selectedCategory == 2 {
                BundledHologramRow(filename: "Venom V1.3105", title: "Rojo oscuro", detail: "", notify: { _ in })
            } else if selectedEssential == 1 && selectedCategory == 3 {
                BundledHologramRow(filename: "Holograma Venom.3105", title: "Rojo + bordes negros", detail: "", notify: { _ in })
            } else {
                Text("Categoría preparada. No hay patches asignados.")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.white.opacity(0.58))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(17)
                    .background(Color.black.opacity(0.55), in: RoundedRectangle(cornerRadius: 16))
                    .overlay(RoundedRectangle(cornerRadius: 16).stroke(accentSilver.opacity(0.24), lineWidth: 1))
            }
        }
    }

    private var musicBar: some View {
        HStack(spacing: 11) {
            AppLogo(size: 48)
            VStack(alignment: .leading, spacing: 3) {
                Text("CARTIER MUSIC")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(.white)
                Text(music.playbackError == nil ? "CARTIER" : "AUDIO NO DISPONIBLE")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(music.playbackError == nil ? .white.opacity(0.58) : .red.opacity(0.9))
            }
            Spacer(minLength: 4)
            Button { music.previous() } label: {
                Image(systemName: "backward.end.fill")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.white)
            }
            .buttonStyle(.plain)
            Button { music.toggle() } label: {
                Image(systemName: music.isPlaying ? "pause.fill" : "play.fill")
                    .font(.system(size: 19, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 38, height: 38)
            }
            .buttonStyle(.plain)
            Button { music.next() } label: {
                Image(systemName: "forward.end.fill")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(accentSilver)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(accentSilver.opacity(0.38), lineWidth: 1))
        .padding(.horizontal, 15)
        .padding(.bottom, 7)
    }
}

@MainActor
private final class CartierMusicPlayer: NSObject, ObservableObject, @preconcurrency AVAudioPlayerDelegate {
    @Published private(set) var isPlaying = false
    @Published private(set) var playbackError: String?
    private var player: AVAudioPlayer?

    override init() {
        super.init()
        configurePlayer()
    }

    private func configurePlayer() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default, options: [.allowAirPlay, .allowBluetoothA2DP])
            try session.setActive(true)

            guard let url = Bundle.main.url(forResource: "CartierAudio", withExtension: "mp3") else {
                throw NSError(domain: "CARTIERMusic", code: 1, userInfo: [NSLocalizedDescriptionKey: "CartierAudio.mp3 no está incluido en el bundle de la aplicación."])
            }

            let audio = try AVAudioPlayer(contentsOf: url)
            audio.delegate = self
            audio.numberOfLoops = -1
            guard audio.prepareToPlay() else {
                throw NSError(domain: "CARTIERMusic", code: 2, userInfo: [NSLocalizedDescriptionKey: "No se pudo preparar el archivo de audio."])
            }
            player = audio
            playbackError = nil
            log("music: CartierAudio.mp3 loaded; duration=\(audio.duration)s")
        } catch {
            player = nil
            isPlaying = false
            playbackError = error.localizedDescription
            log("music: initialization failed — \(error.localizedDescription)")
        }
    }

    func toggle() {
        guard let player else {
            configurePlayer()
            guard let player else { return }
            isPlaying = player.play()
            if !isPlaying { playbackError = "No se pudo iniciar la reproducción." }
            return
        }

        if player.isPlaying {
            player.pause()
            isPlaying = false
        } else {
            if player.currentTime >= player.duration { player.currentTime = 0 }
            isPlaying = player.play()
            if !isPlaying { playbackError = "No se pudo iniciar la reproducción." }
            else { playbackError = nil }
        }
    }

    func previous() { restart() }
    func next() { restart() }

    private func restart() {
        guard let player else { configurePlayer(); return }
        player.stop()
        player.currentTime = 0
        isPlaying = player.play()
        if !isPlaying { playbackError = "No se pudo reiniciar la reproducción." }
    }

    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        isPlaying = player.isPlaying
        if !flag { playbackError = "La reproducción terminó con un error." }
    }
}
