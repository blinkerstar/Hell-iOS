import SwiftUI
import UIKit
import PhotosUI
import ImageIO

struct ContentView: View {
    @EnvironmentObject private var patchDraftCoordinator: PatchDraftCoordinator
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var licenseManager: HellsLicenseManager
    @State private var selectedCategory = 0
    @Namespace private var categoryBubbleAnimation
    @State private var categoriesVisible = true
    @AppStorage("WADE.ui.accent") private var accentIndex = 0
    @State private var showPalette = false
    @State private var showBannerPicker = false
    @AppStorage("PRIVATE.banner.selected") private var selectedBanner = "Money - banner"
    private var accent: Color { WadePalette.colors[WadePalette.colors.indices.contains(accentIndex) ? accentIndex : 0].color }
    private var selectedBannerGIFName: String {
        switch selectedBanner {
        case "Private - banner": return "Evergarden2Banner"
        case "Naruto - black": return "DopeBlackBanner"
        case "Why - white": return "DopeWhiteBanner"
        case "Brigs - banner": return "EyesBanner"
        default: return "Evergarden1Banner"
        }
    }
    @State private var filesSession = FilesTabSession()
    @AppStorage(FeatureVisibility.cleanerStorageKey) private var cleanerEnabled = true
    @AppStorage(FeatureVisibility.wallpapersStorageKey) private var wallpapersEnabled = true
    @AppStorage("CARTIER.appearance.dark") private var isDarkAppearance = true
    @AppStorage("CARTIER.profile.name") private var profileName = "Usuario"
    @AppStorage("CARTIER.profile.photo") private var profilePhotoBase64 = ""
    @State private var selectedProfilePhoto: PhotosPickerItem?
    @State private var profileImage: UIImage?
    @State private var showLicenseKey = false
    @State private var selectedGame = "Free Fire"
    @State private var hologramToast: String?

    var body: some View {
        VStack(spacing: 0) {
            if selectedCategory == 0 { brandHeader }
            Group {
                switch selectedCategory {
                case 0: functionsView
                case 1: partidasView
                case 2: bypassView
                default: configuracionView
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            bottomNavigation
        }
        .background {
            ZStack {
                Color(uiColor: .systemGroupedBackground)
                accent.opacity(isDarkAppearance ? 0.075 : 0.045)
            }.ignoresSafeArea()
        }
        .overlay {
            accent.opacity(isDarkAppearance ? 0.035 : 0.022)
                .blendMode(.softLight)
                .ignoresSafeArea()
                .allowsHitTesting(false)
        }
        .preferredColorScheme(isDarkAppearance ? .dark : .light)
        .tint(accent)
        .sheet(isPresented: $showPalette) { paletteSheet }
        .sheet(isPresented: $showBannerPicker) { bannerPickerSheet }
        .onChange(of: patchDraftCoordinator.request?.id) { id in
            if id != nil { selectedCategory = 0 }
        }
        .onChange(of: patchDraftCoordinator.importRequest?.id) { id in
            if id != nil { selectedCategory = 0 }
        }
    }

    private var functionsView: some View {
        PatchProjectsView()
        .overlay(alignment: .top) {
            if let hologramToast {
                Text(hologramToast)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                    .padding(12)
                    .frame(maxWidth: .infinity)
                    .background(.black.opacity(0.9), in: Capsule())
                    .padding(.horizontal, 20)
                    .allowsHitTesting(false)
            }
        }
    }

    private var paletteSheet: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 18) {
                    ForEach(WadePalette.colors.indices, id: \.self) { index in
                        Button {
                            accentIndex = index
                        } label: {
                            VStack(spacing: 6) {
                                Circle().fill(WadePalette.colors[index].color)
                                    .frame(width: 44, height: 44)
                                    .overlay {
                                        if accentIndex == index {
                                            Image(systemName: "checkmark")
                                                .foregroundStyle(.white)
                                        }
                                    }
                                Text(WadePalette.colors[index].name)
                                    .font(.caption)
                                    .foregroundStyle(.primary)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(20)
            }
            .navigationTitle("Color de interfaz")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Listo") { showPalette = false }
                }
            }
        }
    }

    private var bannerPickerSheet: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 12) {
                Text("Escolha o GIF que aparece na tela principal.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                ForEach(["Money - banner", "Private - banner", "Naruto - black", "Why - white", "Brigs - banner"], id: \.self) { name in
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            selectedBanner = name
                        }
                        showBannerPicker = false
                    } label: {
                        HStack(spacing: 12) {
                            AnimatedGIFBanner(name: bannerGIFName(for: name))
                                .frame(width: 96, height: 54)
                                .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                            Text(name)
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(.primary)
                            Spacer(minLength: 4)
                            if selectedBanner == name {
                                Image(systemName: "checkmark.circle.fill").foregroundStyle(accent)
                            }
                        }
                        .padding(10)
                        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 13))
                    }
                    .buttonStyle(.plain)
                }
                Spacer(minLength: 0)
            }
            .padding(18)
            .navigationTitle("Banner da tela principal")
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Fechar") { showBannerPicker = false } } }
        }
        .presentationDetents([.medium, .large])
    }

    private func bannerGIFName(for selection: String) -> String {
        switch selection {
        case "Private - banner": return "Evergarden2Banner"
        case "Naruto - black": return "DopeBlackBanner"
        case "Why - white": return "DopeWhiteBanner"
        case "Brigs - banner": return "EyesBanner"
        default: return "Evergarden1Banner"
        }
    }

    private var brandHeader: some View {
        AnimatedGIFBanner(name: selectedBannerGIFName)
            .frame(maxWidth: .infinity)
            .frame(height: 82)
            .clipShape(RoundedRectangle(cornerRadius: 17, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 17, style: .continuous).stroke(Color.white.opacity(0.14), lineWidth: 1))
            .padding(.horizontal, 14)
            .padding(.top, 5)
            .padding(.bottom, 5)
            .accessibilityLabel("PRIVATE")
    }

    private var bottomNavigation: some View {
        VStack(spacing: 2) {
            if categoriesVisible {
                HStack(spacing: 5) {
                    categoryButton(title: "Funciones", symbol: "square.grid.2x2.fill", index: 0)
                    categoryButton(title: "Partidas", symbol: "gamecontroller.fill", index: 1)
                    categoryButton(title: "Bypass", symbol: "eye.slash.fill", index: 2)
                    categoryButton(title: "Info", symbol: "info.circle.fill", index: 3)
                }
                .padding(5)
                .background { Capsule().fill(.ultraThinMaterial) }
                .background { Capsule().fill(LinearGradient(colors: [accent.opacity(0.22), Color.white.opacity(0.045), accent.opacity(0.13)], startPoint: .topLeading, endPoint: .bottomTrailing)) }
                .overlay(Capsule().stroke(LinearGradient(colors: [Color.white.opacity(0.42), accent.opacity(0.30), Color.white.opacity(0.12)], startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1))
                .shadow(color: accent.opacity(0.16), radius: 18, y: 7)
                .shadow(color: .black.opacity(0.22), radius: 14, y: 6)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }

            Button {
                withAnimation(.spring(response: 0.38, dampingFraction: 0.82)) {
                    categoriesVisible.toggle()
                }
            } label: {
                Image(systemName: categoriesVisible ? "chevron.down" : "chevron.up")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(.white.opacity(0.82))
                    .frame(width: 34, height: 17)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(categoriesVisible ? "Ocultar categorías" : "Mostrar categorías")
        }
        .padding(.horizontal, 22)
        .padding(.top, 5)
        .padding(.bottom, 3)
        .animation(.spring(response: 0.38, dampingFraction: 0.82), value: categoriesVisible)
    }

    private func categoryButton(title: String, symbol: String, index: Int) -> some View {
        Button {
            withAnimation(.spring(response: 0.32, dampingFraction: 0.82)) { selectedCategory = index }
        } label: {
            VStack(spacing: 6) {
                Image(systemName: symbol).font(.system(size: 18, weight: .semibold))
                Text(title).font(.system(size: 11, weight: .semibold)).lineLimit(1).minimumScaleFactor(0.8)
            }
            .foregroundStyle(.primary)
            .frame(maxWidth: .infinity)
            .frame(height: 60)
            .background {
                if selectedCategory == index {
                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [accent.opacity(0.58), accent.opacity(0.24), accent.opacity(0.42)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .background(.ultraThinMaterial, in: Capsule())
                        .overlay(Capsule().stroke(Color.white.opacity(0.48), lineWidth: 1))
                        .shadow(color: accent.opacity(0.52), radius: 13, y: 3)
                        .matchedGeometryEffect(id: "private.category.bubble", in: categoryBubbleAnimation)
                }
            }
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selectedCategory == index ? .isSelected : [])
    }

    private var partidasView: some View {
        ScrollView { PatchProjectsView(partidasOnly: true) }
    }

    private var bypassView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("BYPASS")
                    .font(.system(size: 25, weight: .black, design: .rounded))
                    .padding(.top, 8)
                visualOption("Limpar análise e melhorias", detail: "Ferramenta visual • Sem patch asignado")
                visualOption("Limpar sysdiagnose", detail: "Ferramenta visual • Sem patch asignado")
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 24)
        }
        .background(Color(uiColor: .systemGroupedBackground))
    }

    private func showHologramToast(_ message: String) {
        withAnimation(.spring(response: 0.32, dampingFraction: 0.82)) {
            hologramToast = message
        }
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 2_800_000_000)
            guard hologramToast == message else { return }
            withAnimation(.easeOut(duration: 0.22)) { hologramToast = nil }
        }
    }

    private func visualOption(_ title: String, detail: String) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 5) {
                Text(title).font(.system(size: 16, weight: .semibold))
                Text(detail).font(.system(size: 13, weight: .medium)).foregroundStyle(.secondary)
            }
            Spacer(minLength: 8)
            WadeSwitch(isOn: .constant(false), accent: accent, label: title)
                .disabled(true)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 18)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 23, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 23, style: .continuous).stroke(Color.primary.opacity(0.06), lineWidth: 1))
        .shadow(color: .black.opacity(0.055), radius: 11, y: 5)
    }

    private var configuracionView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text("INFO")
                    .font(.system(size: 24, weight: .black, design: .rounded))
                    .padding(.top, 8)

                HStack(spacing: 14) {
                    PhotosPicker(selection: $selectedProfilePhoto, matching: .images) {
                        Group {
                            if let profileImage {
                                Image(uiImage: profileImage).resizable().scaledToFill()
                            } else if !profilePhotoBase64.isEmpty,
                                      let data = Data(base64Encoded: profilePhotoBase64),
                                      let image = UIImage(data: data) {
                                Image(uiImage: image).resizable().scaledToFill()
                            } else {
                                Image(systemName: "person.crop.circle.fill")
                                    .resizable().scaledToFit().padding(5)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .frame(width: 70, height: 70)
                        .clipShape(Circle())
                    }
                    VStack(alignment: .leading, spacing: 5) {
                        TextField("Nombre", text: $profileName)
                            .font(.system(size: 17, weight: .semibold))
                            .textInputAutocapitalization(.words)
                        Text(licenseManager.expiresAt.map { $0.formatted(date: .numeric, time: .shortened) } ?? "Licencia permanente")
                            .font(.system(size: 12, weight: .medium)).foregroundStyle(.secondary)
                        TimelineView(.periodic(from: .now, by: 1)) { context in
                            Text(licenseManager.expiresAt.map { remainingTime(until: $0, now: context.date) } ?? "Licencia activa")
                        }
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                    }
                    Spacer(minLength: 0)
                    VStack(spacing: 8) {
                        HStack(spacing: 8) {
                            Button { showPalette = true } label: {
                                Image(systemName: "paintpalette.fill")
                                    .font(.system(size: 15, weight: .semibold))
                                    .frame(width: 36, height: 36)
                                    .background(accent.opacity(0.18), in: Circle())
                            }
                            .buttonStyle(.plain)
                            Button { showBannerPicker = true } label: {
                                Image(systemName: "photo.fill")
                                    .font(.system(size: 15, weight: .semibold))
                                    .frame(width: 36, height: 36)
                                    .background(Color.primary.opacity(0.07), in: Circle())
                            }
                            .buttonStyle(.plain)
                        }
                        Button { isDarkAppearance.toggle() } label: {
                            Image(systemName: isDarkAppearance ? "moon.fill" : "sun.max.fill")
                                .font(.system(size: 15, weight: .semibold))
                                .frame(width: 36, height: 36)
                                .background(Color.primary.opacity(0.07), in: Circle())
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(16)
                .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 23, style: .continuous))

                infoCard(title: "Estado de la cuenta", rows: [("checkmark.circle.fill", "Estado", licenseManager.isLicensed ? "Activo" : "Inactivo")])

                VStack(alignment: .leading, spacing: 16) {
                    Text("LICENCIA").font(.system(size: 13, weight: .bold, design: .rounded)).tracking(2)
                    HStack(spacing: 12) {
                        Image(systemName: "key.fill").foregroundStyle(.secondary).frame(width: 22)
                        VStack(alignment: .leading, spacing: 3) {
                            Text("Key").font(.system(size: 13)).foregroundStyle(.secondary)
                            Text(licenseManager.storedLicenseKey.map { showLicenseKey ? $0 : String(repeating: "•", count: max(10, min($0.count, 24))) } ?? "No disponible")
                                .font(.system(size: 16, weight: .semibold, design: .rounded).monospaced())
                                .lineLimit(1).minimumScaleFactor(0.65)
                        }
                        Spacer(minLength: 0)
                        Button { showLicenseKey.toggle() } label: {
                            Image(systemName: showLicenseKey ? "eye" : "eye.slash")
                                .foregroundStyle(.secondary)
                        }
                        .buttonStyle(.plain)
                    }
                    licenseInfoRow("calendar", "Validez", licenseManager.expiresAt?.formatted(date: .numeric, time: .standard) ?? "Permanente")
                    TimelineView(.periodic(from: .now, by: 1)) { context in
                        licenseInfoRow("clock.fill", "Tiempo restante", licenseManager.expiresAt.map { remainingTime(until: $0, now: context.date) } ?? "Permanente")
                    }
                }
                .padding(18)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 23, style: .continuous))

                infoCard(title: "DISPOSITIVO", rows: [
                    ("iphone", "Modelo", AppInfo.displayMachineName),
                    ("gearshape.fill", "iOS", "\(AppInfo.osVersion) (\(AppInfo.osBuild))"),
                    ("checkmark.circle.fill", "Compatibilidad", appState.isSupported ? "Compatible" : "No compatible")
                ])

                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("JOGO").font(.system(size: 13, weight: .bold, design: .rounded)).tracking(2)
                        Spacer()
                        Text("\(selectedGame)" ).font(.system(size: 12, weight: .semibold)).foregroundStyle(accent)
                    }
                    HStack(spacing: 10) {
                        gameChoice("Free Fire")
                        gameChoice("Free Fire MAX")
                    }
                    Text("Selecione o jogo").font(.system(size: 11, weight: .medium)).foregroundStyle(.secondary)
                }
                .padding(16)
                .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20, style: .continuous))

                Button {
                    UIPasteboard.general.string = licenseManager.storedLicenseKey
                } label: {
                    Label("Copiar key", systemImage: "doc.on.doc")
                        .font(.system(size: 17, weight: .semibold))
                        .frame(maxWidth: .infinity).padding(.vertical, 17)
                        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20))
                }
                .buttonStyle(.plain)
                .disabled(licenseManager.storedLicenseKey == nil)

                Button {
                    if let url = URL(string: "https://t.me/c4rtierOfc") {
                        UIApplication.shared.open(url)
                    }
                } label: {
                    Label("Tienda oficial", systemImage: "cart.fill")
                        .font(.system(size: 17, weight: .semibold))
                        .frame(maxWidth: .infinity).padding(.vertical, 17)
                        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20))
                }
                .buttonStyle(.plain)


            }
            .padding(.horizontal, 18)
            .padding(.bottom, 24)
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .onChange(of: selectedProfilePhoto) { item in
            guard let item else { return }
            Task {
                if let data = try? await item.loadTransferable(type: Data.self),
                   let image = UIImage(data: data),
                   let compressed = image.jpegData(compressionQuality: 0.82) {
                    profilePhotoBase64 = compressed.base64EncodedString()
                    profileImage = image
                }
            }
        }
    }

    private func gameChoice(_ title: String) -> some View {
        Button { selectedGame = title } label: {
            Text(title)
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(selectedGame == title ? .white : .primary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 13)
                .background(selectedGame == title ? accent : Color.primary.opacity(0.07), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private func licenseInfoRow(_ symbol: String, _ title: String, _ value: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: symbol).foregroundStyle(.secondary).frame(width: 22)
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.system(size: 13)).foregroundStyle(.secondary)
                Text(value).font(.system(size: 16, weight: .semibold, design: .rounded).monospaced())
            }
            Spacer(minLength: 0)
        }
    }

    private func infoCard(title: String, rows: [(String, String, String)]) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(title).font(.system(size: 13, weight: .bold, design: .rounded)).tracking(2)
            ForEach(Array(rows.enumerated()), id: \.offset) { _, row in
                HStack(spacing: 12) {
                    Image(systemName: row.0).foregroundStyle(.secondary).frame(width: 22)
                    VStack(alignment: .leading, spacing: 3) {
                        Text(row.1).font(.system(size: 13)).foregroundStyle(.secondary)
                        Text(row.2).font(.system(size: 16, weight: .semibold, design: .rounded))
                    }
                    Spacer(minLength: 0)
                }
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 23, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 23).stroke(Color.primary.opacity(0.06), lineWidth: 1))
        .shadow(color: .black.opacity(0.05), radius: 10, y: 4)
    }

    private func remainingTime(until date: Date, now: Date) -> String {
        let seconds = max(0, Int(ceil(date.timeIntervalSince(now))))
        let days = seconds / 86_400
        let hours = (seconds % 86_400) / 3_600
        let minutes = (seconds % 3_600) / 60
        let secs = seconds % 60
        return "\(days)d \(String(format: "%02d:%02d:%02d", hours, minutes, secs))"
    }

}

// The two holograms are loaded only from the app bundle, never from user files.
private struct BundledHologramRow: View {
    let filename: String
    let detail: String
    let notify: (String) -> Void
    @State private var active = false
    @State private var busy = false
    @State private var item: PatchLibraryItem?
    @State private var errorMessage: String?

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 5) {
                Text("Holograma").font(.system(size: 16, weight: .semibold))
                Text(detail).font(.system(size: 13, weight: .medium)).foregroundStyle(.secondary)
                if let errorMessage {
                    Text(errorMessage).font(.caption).foregroundStyle(.red)
                }
            }
            Spacer(minLength: 8)
            if busy { ProgressView().controlSize(.small) }
            Toggle("Holograma \(detail)", isOn: Binding(
                get: { active },
                set: { changeActive($0) }
            ))
            .labelsHidden()
            .disabled(busy || item == nil)
            .accessibilityLabel("Holograma \(detail)")
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 18)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 23, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 23).stroke(Color.primary.opacity(0.06), lineWidth: 1))
        .shadow(color: .black.opacity(0.055), radius: 11, y: 5)
        .onAppear(perform: load)
    }

    private func load() {
        guard !busy else { return }
        do {
            guard let url = Bundle.main.url(forResource: filename, withExtension: nil, subdirectory: "BundledPatches") else {
                errorMessage = "Archivo integrado no disponible"
                return
            }
            let data = try PatchProjectLibrary.readPackage(at: url)
            let summary = try PatchPackageCodec.inspect(data)
            let decoded = try PatchPackageCodec.decode(data, password: nil)
            item = PatchLibraryItem(summary: summary, project: decoded.project, contentKey: decoded.contentKey, packageURL: url)
            active = DevicePatchService.latestReceipt(projectID: summary.packageID) != nil
            errorMessage = nil
        } catch {
            item = nil
            errorMessage = "No se pudo cargar el holograma"
        }
    }

    private func changeActive(_ value: Bool) {
        guard let item, let project = item.project, !busy else { return }
        busy = true
        errorMessage = nil
        Task {
            do {
                try await Task.detached(priority: .userInitiated) {
                    if value {
                        _ = try DevicePatchService.apply(project: project)
                    } else {
                        guard let receipt = DevicePatchService.latestReceipt(projectID: item.id) else {
                            throw PatchPackageError.restoreFailed
                        }
                        try DevicePatchService.restore(receipt: receipt)
                    }
                }.value
            } catch {
                errorMessage = "No se pudo cambiar el estado del holograma"
            }
            active = DevicePatchService.latestReceipt(projectID: item.id) != nil
            if let errorMessage {
                notify(errorMessage)
            } else if active == value {
                notify(value ? "El patch ha sido activado correctamente" : "El patch ha sido desactivado correctamente")
            } else {
                notify("No se pudo cambiar el estado del holograma")
            }
            busy = false
        }
    }
}


enum WadePalette {
    static let colors: [(name: String, color: Color)] = [
        ("Blanco", .white), ("Negro", .black), ("Gris", .gray), ("Rojo", .red), ("Azul", .blue), ("Verde", .green),
        ("Morado", .purple), ("Naranja", .orange), ("Rosa", .pink), ("Amarillo", .yellow),
        ("Cian", .cyan), ("Turquesa", .teal),
        ("Granate", Color(red: 0.55, green: 0.08, blue: 0.12)),
        ("Azul marino", Color(red: 0.12, green: 0.23, blue: 0.48)),
        ("Lavanda", Color(red: 0.65, green: 0.53, blue: 0.85)),
        ("Esmeralda", Color(red: 0.0, green: 0.55, blue: 0.35)),
        ("Coral", Color(red: 0.98, green: 0.38, blue: 0.34)),
        ("Dorado", Color(red: 0.76, green: 0.58, blue: 0.16))
    ]
}


private struct AnimatedGIFBanner: UIViewRepresentable {
    let name: String

    func makeUIView(context: Context) -> UIImageView {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.accessibilityIdentifier = name
        imageView.image = Self.loadAnimatedGIF(named: name)
        return imageView
    }

    func updateUIView(_ imageView: UIImageView, context: Context) {
        guard imageView.accessibilityIdentifier != name else { return }
        imageView.accessibilityIdentifier = name
        imageView.image = Self.loadAnimatedGIF(named: name)
    }

    private static func loadAnimatedGIF(named name: String) -> UIImage? {
        guard let url = Bundle.main.url(forResource: name, withExtension: "gif"),
              let source = CGImageSourceCreateWithURL(url as CFURL, nil) else {
            return nil
        }

        let frameCount = CGImageSourceGetCount(source)
        guard frameCount > 1 else {
            guard let frame = CGImageSourceCreateImageAtIndex(source, 0, nil) else { return nil }
            return UIImage(cgImage: frame)
        }

        var frames: [UIImage] = []
        var totalDuration: TimeInterval = 0

        for index in 0..<frameCount {
            guard let cgImage = CGImageSourceCreateImageAtIndex(source, index, nil) else { continue }
            let properties = CGImageSourceCopyPropertiesAtIndex(source, index, nil) as? [CFString: Any]
            let gifProperties = properties?[kCGImagePropertyGIFDictionary] as? [CFString: Any]
            let unclampedDelay = gifProperties?[kCGImagePropertyGIFUnclampedDelayTime] as? NSNumber
            let clampedDelay = gifProperties?[kCGImagePropertyGIFDelayTime] as? NSNumber
            let delay = max(0.02, unclampedDelay?.doubleValue ?? clampedDelay?.doubleValue ?? 0.1)
            totalDuration += delay
            frames.append(UIImage(cgImage: cgImage))
        }

        guard !frames.isEmpty else { return nil }
        return UIImage.animatedImage(with: frames, duration: max(totalDuration, 0.1))
    }
}
