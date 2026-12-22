import SwiftUI
import UIKit
import PhotosUI

struct ContentView: View {
    @EnvironmentObject private var patchDraftCoordinator: PatchDraftCoordinator
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var licenseManager: HellsLicenseManager
    @State private var selectedCategory = 0
    @State private var filesSession = FilesTabSession()
    @AppStorage(FeatureVisibility.cleanerStorageKey) private var cleanerEnabled = true
    @AppStorage(FeatureVisibility.wallpapersStorageKey) private var wallpapersEnabled = true
    @AppStorage("CARTIER.appearance.dark") private var isDarkAppearance = false
    @AppStorage("CARTIER.profile.name") private var profileName = "Usuario"
    @AppStorage("CARTIER.profile.photo") private var profilePhotoBase64 = ""
    @State private var selectedProfilePhoto: PhotosPickerItem?
    @State private var profileImage: UIImage?
    @State private var showLicenseKey = false
    @State private var showSettings = false
    @State private var hologramToast: String?

    var body: some View {
        CartierDashboardView(showSettings: $showSettings)
            .preferredColorScheme(ColorScheme.dark)
            .tint(Color(red: 0.20, green: 0.78, blue: 0.96))
        .sheet(isPresented: $showSettings) {
            configuracionView
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
        }
        .onChange(of: patchDraftCoordinator.request?.id) { id in
            if id != nil { selectedCategory = 0 }
        }
        .onChange(of: patchDraftCoordinator.importRequest?.id) { id in
            if id != nil { selectedCategory = 0 }
        }
    }

    private var brandHeader: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 25, style: .continuous).fill(Color.black)
            VStack(spacing: 5) {
                Text("CARTIER")
                    .font(.system(size: 35, weight: .black, design: .serif))
                    .tracking(5)
                    .foregroundStyle(.white)
                Text("gg/c4rtier")
                    .font(.system(size: 9, weight: .semibold, design: .rounded))
                    .tracking(3.5)
                    .foregroundStyle(.white.opacity(0.68))
            }
            .padding(.vertical, 26)
        }
        .overlay(alignment: .topTrailing) {
            Button {
                showSettings = true
            } label: {
                Image(systemName: "gearshape.fill")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 40, height: 40)
                    .background(Color.white.opacity(0.13), in: Circle())
                    .overlay(Circle().stroke(Color.white.opacity(0.22), lineWidth: 1))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Configuración")
            .padding(12)
        }
        .frame(height: 112)
        .padding(.horizontal, 18)
        .padding(.top, 8)
        .padding(.bottom, 14)
        .shadow(color: .black.opacity(0.12), radius: 12, y: 5)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("CARTIER, gg/c4rtier")
    }

    private var bottomNavigation: some View {
        HStack(spacing: 5) {
            categoryButton(title: "Funciones", symbol: "square.grid.2x2.fill", index: 0)
            categoryButton(title: "Partidas", symbol: "gamecontroller.fill", index: 1)
        }
        .padding(6)
        .background(.ultraThinMaterial, in: Capsule())
        .overlay(Capsule().stroke(Color.primary.opacity(0.12), lineWidth: 1))
        .shadow(color: .black.opacity(0.12), radius: 15, y: 6)
        .padding(.horizontal, 18)
        .padding(.top, 9)
        .padding(.bottom, 8)
        .background(Color(uiColor: .systemGroupedBackground))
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
                    Capsule().fill(Color.primary.opacity(0.10))
                        .overlay(Capsule().stroke(Color.primary.opacity(0.16), lineWidth: 1))
                        .shadow(color: .black.opacity(0.08), radius: 5, y: 2)
                }
            }
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selectedCategory == index ? .isSelected : [])
    }

    private var partidasView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("PARTIDAS")
                    .font(.system(size: 25, weight: .black, design: .rounded))
                    .padding(.horizontal, 20)
                    .padding(.top, 8)

                VStack(spacing: 14) {
                    visualOption("Panel", detail: "Ensamblaje")
                    visualOption("Aimbot y ESP", detail: "Ensamblaje")
                    visualOption("120/144 FPS", detail: "Forzar el límite de fotogramas")
                }
                .padding(.horizontal, 18)

                Text("ESENCIAL 1")
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .tracking(3)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 20)
                    .padding(.top, 2)

                VStack(spacing: 14) {
                }
                .padding(.horizontal, 18)

                Text("ESENCIAL 2")
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .tracking(3)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 20)
                    .padding(.top, 2)

                Text("HOLO PJ")
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .tracking(3)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 20)
                    .padding(.top, 2)

                BundledHologramRow(filename: "Holograma Venom.3105", title: "Rojo + bordes negros", detail: "", notify: showHologramToast)
                    .padding(.horizontal, 18)

                Text("HOLO ARM")
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .tracking(3)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 20)
                    .padding(.top, 2)

                BundledHologramRow(filename: "Venom V1.3105", title: "Rojo oscuro", detail: "", notify: showHologramToast)
                    .padding(.horizontal, 18)

                Text("TEXTURAS")
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .tracking(3)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 20)
                    .padding(.top, 2)

                VStack(spacing: 14) {
                    visualOption("Textura celestial", detail: "Personaje Santino")
                    visualOption("Textura Mordecai", detail: "Personaje Alok Despertado")
                    visualOption("Textura Hombre Araña", detail: "Personaje Alok Despertado")
                    visualOption("Textura Alien-X", detail: "Personaje Alok Despertado")
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 24)
            }
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .overlay(alignment: .top) {
            if let hologramToast {
                Text(hologramToast)
                    .font(.subheadline.weight(.semibold))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .frame(maxWidth: .infinity)
                    .background(Color.black.opacity(0.90), in: Capsule())
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                    .allowsHitTesting(false)
            }
        }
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
            Toggle(title, isOn: .constant(false))
                .labelsHidden()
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
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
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
                    }
                    .padding(16)
                    .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 23, style: .continuous))

                    Button("Guardar perfil") {
                        profileName = profileName.trimmingCharacters(in: .whitespacesAndNewlines)
                        if profileName.isEmpty { profileName = "Usuario" }
                    }
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.primary)
                    .frame(maxWidth: .infinity).padding(.vertical, 12)
                    .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))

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

                    Button {
                        UIPasteboard.general.string = licenseManager.storedLicenseKey
                    } label: {
                        Label("Copiar key", systemImage: "doc.on.doc")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(.primary)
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
                            .foregroundStyle(.primary)
                            .frame(maxWidth: .infinity).padding(.vertical, 17)
                            .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20))
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 18)
                .padding(.top, 18)
                .padding(.bottom, 28)
            }
            .background(Color(uiColor: .systemGroupedBackground))
            .navigationTitle("Configuración")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Listo") { showSettings = false }
                        .foregroundStyle(.primary)
                }
            }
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
struct BundledHologramRow: View {
    let filename: String
    let title: String
    let detail: String
    let notify: (String) -> Void
    @State private var active = false
    @State private var busy = false
    @State private var item: PatchLibraryItem?
    @State private var errorMessage: String?

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 5) {
                Text(title).font(.system(size: 16, weight: .semibold))
                if !detail.isEmpty {
                    Text(detail).font(.system(size: 13, weight: .medium)).foregroundStyle(.secondary)
                }
                if let errorMessage {
                    Text(errorMessage).font(.caption).foregroundStyle(.red)
                }
            }
            Spacer(minLength: 8)
            if busy { ProgressView().controlSize(.small) }
            Toggle(title, isOn: Binding(
                get: { active },
                set: { changeActive($0) }
            ))
            .labelsHidden()
            .disabled(busy || item == nil)
            .accessibilityLabel(title)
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
