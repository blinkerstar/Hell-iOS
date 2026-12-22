import SwiftUI
import UIKit
import PhotosUI

struct ContentView: View {
    @EnvironmentObject private var patchDraftCoordinator: PatchDraftCoordinator
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var licenseManager: HellsLicenseManager
    @AppStorage("CARTIER.appearance.dark") private var isDarkAppearance = false
    @AppStorage("CARTIER.profile.name") private var profileName = "Usuario"
    @AppStorage("CARTIER.profile.photo") private var profilePhotoBase64 = ""
    @State private var selectedProfilePhoto: PhotosPickerItem?
    @State private var profileImage: UIImage?
    @State private var showLicenseKey = false
    @State private var showSettings = false
    @State private var selectedCategory = 0

    var body: some View {
        CartierDashboardView(showSettings: $showSettings, selectedCategory: $selectedCategory)
            .preferredColorScheme(ColorScheme.dark)
            .tint(Color(red: 0.20, green: 0.78, blue: 0.96))
        .sheet(isPresented: $showSettings) {
            configuracionView
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
                .background(Color.clear)
                .modifier(CartierTransparentSheetBackground())
        }
        .onChange(of: patchDraftCoordinator.request?.id) { id in
            if id != nil { selectedCategory = 0 }
        }
        .onChange(of: patchDraftCoordinator.importRequest?.id) { id in
            if id != nil { selectedCategory = 0 }
        }
    }

    private var configuracionView: some View {
        NavigationStack {
            settingsScrollContent
                .background(Color.clear)
                .navigationTitle("Configuración")
                .navigationBarTitleDisplayMode(.inline)
                .toolbarBackground(Color.black.opacity(0.25), for: .navigationBar)
                .toolbarColorScheme(.dark, for: .navigationBar)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Listo") { showSettings = false }
                            .foregroundStyle(cartierBlue)
                    }
                }
                .onChange(of: selectedProfilePhoto) { item in
                    handleProfilePhotoChange(item)
                }
        }
    }

    // Keeping the navigation root small helps Swift's type checker and keeps
    // each settings section independently understandable.
    private var settingsScrollContent: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                profileCard
                saveProfileButton
                accountStatusCard
                licenseCard
                deviceCard
                copyLicenseKeyButton
                officialStoreButton
            }
            .padding(.horizontal, 18)
            .padding(.top, 18)
            .padding(.bottom, 28)
        }
        .background(Color.clear)
        .foregroundStyle(cartierBlue)
    }

    private var cartierBlue: Color {
        Color(red: 0.20, green: 0.78, blue: 0.96)
    }

    private var profileCard: some View {
        HStack(spacing: 14) {
            PhotosPicker(selection: $selectedProfilePhoto, matching: .images) {
                profilePhotoContent
                    .frame(width: 70, height: 70)
                    .clipShape(Circle())
            }

            VStack(alignment: .leading, spacing: 5) {
                TextField("Nombre", text: $profileName)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(cartierBlue)
                    .textInputAutocapitalization(.words)

                Text(licenseManager.expiresAt.map { $0.formatted(date: .numeric, time: .shortened) } ?? "Licencia permanente")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(cartierBlue.opacity(0.72))

                TimelineView(.periodic(from: .now, by: 1)) { context in
                    Text(licenseManager.expiresAt.map { remainingTime(until: $0, now: context.date) } ?? "Licencia activa")
                }
                .font(.system(size: 20, weight: .bold, design: .rounded))
            }
            Spacer(minLength: 0)
        }
        .padding(16)
        .background(Color.clear, in: RoundedRectangle(cornerRadius: 23, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 23, style: .continuous).stroke(cartierBlue.opacity(0.48), lineWidth: 1))
    }

    @ViewBuilder
    private var profilePhotoContent: some View {
        if let profileImage {
            Image(uiImage: profileImage).resizable().scaledToFill()
        } else if let data = Data(base64Encoded: profilePhotoBase64),
                  !profilePhotoBase64.isEmpty,
                  let image = UIImage(data: data) {
            Image(uiImage: image).resizable().scaledToFill()
        } else {
            Image(systemName: "person.crop.circle.fill")
                .resizable()
                .scaledToFit()
                .padding(5)
                .foregroundStyle(cartierBlue.opacity(0.72))
        }
    }

    private var saveProfileButton: some View {
        Button("Guardar perfil") {
            profileName = profileName.trimmingCharacters(in: .whitespacesAndNewlines)
            if profileName.isEmpty { profileName = "Usuario" }
        }
        .font(.system(size: 15, weight: .semibold))
        .foregroundStyle(cartierBlue)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Color.clear, in: RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(cartierBlue.opacity(0.48), lineWidth: 1))
    }

    private var accountStatusCard: some View {
        infoCard(
            title: "Estado de la cuenta",
            rows: [("checkmark.circle.fill", "Estado", licenseManager.isLicensed ? "Activo" : "Inactivo")]
        )
    }

    private var licenseCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("LICENCIA")
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .tracking(2)

            HStack(spacing: 12) {
                Image(systemName: "key.fill")
                    .foregroundStyle(cartierBlue)
                    .frame(width: 22)

                VStack(alignment: .leading, spacing: 3) {
                    Text("Key")
                        .font(.system(size: 13))
                        .foregroundStyle(cartierBlue.opacity(0.72))
                    Text(displayedLicenseKey)
                        .font(.system(size: 16, weight: .semibold, design: .rounded).monospaced())
                        .lineLimit(1)
                        .minimumScaleFactor(0.65)
                }

                Spacer(minLength: 0)

                Button { showLicenseKey.toggle() } label: {
                    Image(systemName: showLicenseKey ? "eye" : "eye.slash")
                        .foregroundStyle(cartierBlue.opacity(0.72))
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
        .background(Color.clear, in: RoundedRectangle(cornerRadius: 23, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 23, style: .continuous).stroke(cartierBlue.opacity(0.48), lineWidth: 1))
    }

    private var displayedLicenseKey: String {
        guard let key = licenseManager.storedLicenseKey else { return "No disponible" }
        return showLicenseKey ? key : String(repeating: "•", count: max(10, min(key.count, 24)))
    }

    private var deviceCard: some View {
        infoCard(title: "DISPOSITIVO", rows: [
            ("iphone", "Modelo", AppInfo.displayMachineName),
            ("gearshape.fill", "iOS", "\(AppInfo.osVersion) (\(AppInfo.osBuild))"),
            ("checkmark.circle.fill", "Compatibilidad", appState.isSupported ? "Compatible" : "No compatible")
        ])
    }

    private var copyLicenseKeyButton: some View {
        Button {
            UIPasteboard.general.string = licenseManager.storedLicenseKey
        } label: {
            Label("Copiar key", systemImage: "doc.on.doc")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(cartierBlue)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 17)
                .background(Color.clear, in: RoundedRectangle(cornerRadius: 20))
                .overlay(RoundedRectangle(cornerRadius: 20).stroke(cartierBlue.opacity(0.48), lineWidth: 1))
        }
        .buttonStyle(.plain)
        .disabled(licenseManager.storedLicenseKey == nil)
    }

    private var officialStoreButton: some View {
        Button {
            guard let url = URL(string: "https://t.me/c4rtierOfc") else { return }
            UIApplication.shared.open(url)
        } label: {
            Label("Tienda oficial", systemImage: "cart.fill")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(cartierBlue)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 17)
                .background(Color.clear, in: RoundedRectangle(cornerRadius: 20))
                .overlay(RoundedRectangle(cornerRadius: 20).stroke(cartierBlue.opacity(0.48), lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private func handleProfilePhotoChange(_ item: PhotosPickerItem?) {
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

    private func licenseInfoRow(_ symbol: String, _ title: String, _ value: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: symbol).foregroundStyle(Color(red: 0.20, green: 0.78, blue: 0.96)).frame(width: 22)
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.system(size: 13)).foregroundStyle(Color(red: 0.20, green: 0.78, blue: 0.96).opacity(0.72))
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
                    Image(systemName: row.0).foregroundStyle(Color(red: 0.20, green: 0.78, blue: 0.96)).frame(width: 22)
                    VStack(alignment: .leading, spacing: 3) {
                        Text(row.1).font(.system(size: 13)).foregroundStyle(Color(red: 0.20, green: 0.78, blue: 0.96).opacity(0.72))
                        Text(row.2).font(.system(size: 16, weight: .semibold, design: .rounded))
                    }
                    Spacer(minLength: 0)
                }
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.clear, in: RoundedRectangle(cornerRadius: 23, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 23, style: .continuous).stroke(Color(red: 0.20, green: 0.78, blue: 0.96).opacity(0.48), lineWidth: 1))
        .shadow(color: .black.opacity(0.16), radius: 10, y: 4)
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

// Keep the settings sheet itself transparent instead of allowing the system
// presentation surface to introduce a white or opaque background.
private struct CartierTransparentSheetBackground: ViewModifier {
    func body(content: Content) -> some View {
        if #available(iOS 16.4, *) {
            content.presentationBackground(.clear)
        } else {
            content
        }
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
                    Text(detail).font(.system(size: 13, weight: .medium)).foregroundStyle(Color(red: 0.20, green: 0.78, blue: 0.96).opacity(0.72))
                }
                if let errorMessage {
                    Text(errorMessage).font(.caption).foregroundStyle(Color(red: 0.20, green: 0.78, blue: 0.96))
                }
            }
            Spacer(minLength: 8)
            if busy { ProgressView().controlSize(.small).tint(Color(red: 0.20, green: 0.78, blue: 0.96)) }
            Toggle(title, isOn: Binding(
                get: { active },
                set: { changeActive($0) }
            ))
            .labelsHidden()
            .disabled(busy || item == nil)
            .accessibilityLabel(title)
            .tint(Color(red: 0.20, green: 0.78, blue: 0.96))
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 18)
        .background(Color.clear, in: RoundedRectangle(cornerRadius: 23, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 23, style: .continuous).stroke(Color(red: 0.20, green: 0.78, blue: 0.96).opacity(0.48), lineWidth: 1))
        .foregroundStyle(Color(red: 0.20, green: 0.78, blue: 0.96))
        .shadow(color: .black.opacity(0.12), radius: 11, y: 5)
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
