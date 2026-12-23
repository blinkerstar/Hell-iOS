import SwiftUI
import UIKit
import Security

// MARK: - Panther iOS license API (Lovable)
@MainActor
final class PantherSession: ObservableObject {
    /// True only while the user is typing in a key by hand (not when a saved key is restored at launch).
    var keyEnteredManually = false
    @Published var licenseName: String?
    @Published var role: String?
    @Published var selectedGame: String?
    @Published var expiresAt: Date?
    @Published var permanent = false
    @Published var expiredNotice = false
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var publishedPatches: [PantherPatch] = []
    @Published var catalogMessage: String?
    @Published var catalogLoading = false

    private let apiBase = (Bundle.main.object(forInfoDictionaryKey: "PantherAPIBaseURL") as? String ?? "")
        .trimmingCharacters(in: CharacterSet(charactersIn: "/"))
    // The key is saved in the iOS Keychain, never in a public app resource.
    private let savedKeyService = "PantherIOS.ActiveLicense"
    private let savedKeyAccount = "current-device"
    private var activeKey: String?
    private var activeUDID: String?
    var licenseKey: String? { activeKey }
    var licenseUDID: String? { activeUDID }

    private func saveKey(_ key: String, udid: String) {
        let query: [String: Any] = [kSecClass as String: kSecClassGenericPassword,
                                    kSecAttrService as String: savedKeyService,
                                    kSecAttrAccount as String: savedKeyAccount]
        SecItemDelete(query as CFDictionary)
        var item = query
        guard let credential = try? JSONSerialization.data(withJSONObject: ["key": key, "udid": udid]) else { return }
        item[kSecValueData as String] = credential
        item[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        let status = SecItemAdd(item as CFDictionary, nil)
        if status != errSecSuccess { print("Could not save license in Keychain: \(status)") }
    }

    private func readSavedKey() -> (key: String, udid: String)? {
        let query: [String: Any] = [kSecClass as String: kSecClassGenericPassword,
                                    kSecAttrService as String: savedKeyService,
                                    kSecAttrAccount as String: savedKeyAccount,
                                    kSecReturnData as String: true,
                                    kSecMatchLimit as String: kSecMatchLimitOne]
        var result: CFTypeRef?
        guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess,
              let data = result as? Data else { return nil }
        // Old key-only entries intentionally require key + UDID again.
        guard let credential = (try? JSONSerialization.jsonObject(with: data)) as? [String: String],
              let key = credential["key"], let udid = credential["udid"],
              SensiAccessPolicy.validUDID(udid) else { return nil }
        return (key, udid)
    }

    private func clearSavedKey() {
        SecItemDelete([kSecClass as String: kSecClassGenericPassword,
                       kSecAttrService as String: savedKeyService,
                       kSecAttrAccount as String: savedKeyAccount] as CFDictionary)
    }

    /// Starts a local guest session without requesting a key or contacting the license API.
    func enterAsGuest() {
        guard role == nil else { return }
        licenseName = "Invitado"
        expiresAt = nil
        permanent = true
        expiredNotice = false
        activeKey = nil
        activeUDID = nil
        role = "guest"
        ROJ4Sounds.play(.welcome)
    }

    func restoreSavedKey() async {
        guard role == nil, !isLoading, let saved = readSavedKey() else { return }
        await activate(key: saved.key, udid: saved.udid)
        // If revoked or expired, require a new key on the next launch.
        if role == nil, let errorMessage,
           errorMessage.contains("revocada") || errorMessage.contains("vencid") || errorMessage.contains("no existe") || errorMessage.contains("otro UDID") {
            clearSavedKey()
        }
    }
    private var deviceID: String {
        UIDevice.current.identifierForVendor?.uuidString ?? "unavailable-device"
    }

    private func post(_ path: String, key: String) async throws -> (Data, Int) {
        guard let url = URL(string: apiBase + path), url.scheme == "https" else {
            throw PantherAPIError.message("La URL HTTPS de Lovable no está configurada.")
        }
        guard let udid = activeUDID, SensiAccessPolicy.validUDID(udid) else {
            throw PantherAPIError.message("Introduce un UDID válido para continuar.")
        }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.timeoutInterval = 20
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        var systemInfo = utsname()
        uname(&systemInfo)
        let modelIdentifier = withUnsafePointer(to: &systemInfo.machine) {
            $0.withMemoryRebound(to: CChar.self, capacity: 1) { String(cString: $0) }
        }
        let payload: [String: String] = [
            "key": key,
            "device_id": udid,
            "udid": udid,
            "device_vendor_id": deviceID,
            "device_name": UIDevice.current.name,
            "device_model": modelIdentifier,
            "ios_version": UIDevice.current.systemVersion
        ]
        request.httpBody = try JSONSerialization.data(withJSONObject: payload)
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw PantherAPIError.message("Respuesta HTTP no válida.")
        }
        return (data, http.statusCode)
    }

    private func message(_ data: Data, status: Int) -> String {
        let body = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any] ?? [:]
        let code = body["error"] as? String ?? ""
        switch code {
        case "invalid_key", "invalid key": return "La key no existe."
        case "device_mismatch", "key bound to another device": return "Esta key está vinculada a otro UDID."
        case "revoked": return "Esta key fue revocada."
        case "expired", "key expired": return "La key ha vencido."
        case "not_activated": return "La key aún no está activada."
        case "invalid_request", "invalid request": return "La key o el identificador del dispositivo no es válido."
        default: return "El servidor rechazó la solicitud (HTTP \(status))."
        }
    }

    func activate(key: String, udid: String) async {
        let enteredKey = key.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !enteredKey.isEmpty else { errorMessage = "Introduce una key."; return }
        let enteredUDID = SensiAccessPolicy.normalizeUDID(udid)
        guard SensiAccessPolicy.validUDID(enteredUDID) else {
            errorMessage = "Introduce un UDID válido (40 caracteres hexadecimales o formato de iPhone reciente)."
            return
        }
        activeUDID = enteredUDID
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        do {
            let (data, status) = try await post("/api/public/activate", key: enteredKey)
            guard (200...299).contains(status) else {
                errorMessage = message(data, status: status)
                return
            }
            let result = try JSONDecoder().decode(PantherActivationResponse.self, from: data)
            guard result.ok else { errorMessage = "La API no autorizó el acceso."; return }
            let isAdmin = result.role == "admin" && result.menus.contains("all")
            let isUser = result.role == "user" && result.menus.contains("patches")
            guard isAdmin || isUser else { errorMessage = "Permisos de acceso desconocidos."; return }
            guard result.permanent == true || result.expiry != nil else { errorMessage = "El servidor no devolvió la fecha de vencimiento."; return }
            if let date = result.expiry, date <= Date(), result.permanent != true { errorMessage = "Key vencida."; return }
            licenseName = result.displayName
            expiresAt = result.expiry
            permanent = result.permanent == true
            expiredNotice = false
            activeKey = enteredKey
            saveKey(enteredKey, udid: enteredUDID)
            role = isAdmin ? "admin" : "patches"
            ROJ4Sounds.play(.welcome)
            await refreshCatalog()
        } catch {
            errorMessage = "No se pudo verificar la key: \(error.localizedDescription)"
        }
    }

    func checkExpiry() {
        if role != nil && !permanent, let expiresAt, Date() >= expiresAt { signOut(expired: true) }
    }
    func revalidate() async {
        guard let activeKey, role != nil else { return }
        do {
            let (data, status) = try await post("/api/public/activate", key: activeKey)
            guard (200...299).contains(status) else {
                let obj = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any]
                signOut(expired: (obj?["error"] as? String) == "expired")
                return
            }
            let result = try JSONDecoder().decode(PantherActivationResponse.self, from: data)
            guard result.ok, result.permanent == true || result.expiry != nil else { signOut(); return }
            licenseName = result.displayName
            expiresAt = result.expiry
            permanent = result.permanent == true
            checkExpiry()
        } catch { checkExpiry() }
    }
    func refreshCatalog() async {
        guard let activeKey else { return }
        catalogLoading = true
        catalogMessage = nil
        defer { catalogLoading = false }
        do {
            let (data, status) = try await post("/api/public/patches", key: activeKey)
            guard (200...299).contains(status) else {
                catalogMessage = message(data, status: status)
                return
            }
            let result = try JSONDecoder().decode(PantherPatchResponse.self, from: data)
            guard result.ok else { catalogMessage = "El catálogo no está disponible."; return }
            publishedPatches = result.patches
            if result.patches.isEmpty { catalogMessage = "No hay patches publicados todavía." }
        } catch {
            catalogMessage = "No se pudo actualizar el catálogo: \(error.localizedDescription)"
        }
    }

    // Descarga autenticada: el servidor debe validar key + dispositivo en cada solicitud.
    func downloadPatch(_ patch: PantherPatch) async throws -> URL {
        guard let activeKey else { throw PantherAPIError.message("Inicia sesión con una key válida.") }
        guard let identifier = patch.id.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) else {
            throw PantherAPIError.message("Identificador de patch inválido.")
        }
        let (data, status) = try await post("/api/public/patches/\(identifier)/download", key: activeKey)
        guard (200...299).contains(status) else { throw PantherAPIError.message(message(data, status: status)) }
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent("PantherRemotePatches", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let filename = UUID().uuidString + ".3105"
        let destination = directory.appendingPathComponent(filename)
        try data.write(to: destination, options: [.atomic, .completeFileProtection])
        return destination
    }

    func signOut(expired: Bool = false) {
        selectedGame = nil
        clearSavedKey()
        expiredNotice = expired
        expiresAt = nil
        permanent = false
        publishedPatches = []
        catalogMessage = nil
        role = nil
        licenseName = nil
        activeKey = nil
        activeUDID = nil
        errorMessage = nil
    }
}

private enum PantherAPIError: LocalizedError {
    case message(String)
    var errorDescription: String? {
        if case .message(let value) = self { return value }
        return nil
    }
}

private struct PantherActivationResponse: Decodable {
    let ok: Bool
    let role: String
    let menus: [String]
    let expires_at: String?
    let expires_at_ms: Double?
    let permanent: Bool?
    // Optional API fields. If the deployed server omits the name, never substitute
    // the device name or brand: Intel states that it was not supplied.
    let user_name: String?
    let license_name: String?
    let name: String?
    var displayName: String? {
        [license_name, user_name, name].compactMap { $0?.trimmingCharacters(in: .whitespacesAndNewlines) }.first { !$0.isEmpty }
    }
    var expiry: Date? {
        if let expires_at_ms { return Date(timeIntervalSince1970: expires_at_ms / 1000) }
        guard let expires_at else { return nil }
        if let n = Double(expires_at) { return Date(timeIntervalSince1970: n > 10_000_000_000 ? n / 1000 : n) }
        let parser = ISO8601DateFormatter()
        if let date = parser.date(from: expires_at) { return date }
        parser.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return parser.date(from: expires_at)
    }
}

private struct PantherPatchResponse: Decodable {
    let ok: Bool
    let patches: [PantherPatch]
}

struct PantherPatch: Decodable, Identifiable {
    let id: String
    let name: String
    let description: String?
    let version: String?
    let category: String?
    let download_url: String?
}

struct PantherLoginView: View {
    @ObservedObject var session: PantherSession
    @State private var key = ""
    @State private var udid = ""
    @State private var showKey = false
    @FocusState private var keyFocused: Bool

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .top) {
                Color.black.ignoresSafeArea()
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        Image(systemName: "apple.logo")
                            .font(.system(size: 64, weight: .regular))
                            .foregroundStyle(.white)
                            .padding(.top, max(40, proxy.size.height * 0.1))
                            .accessibilityHidden(true)

                        Text("Iniciar sesión")
                            .font(.system(size: 26, weight: .heavy, design: .rounded))
                            .foregroundStyle(ROJ4Theme.text)
                            .padding(.top, 26)
                        Text("Introduce tu key y el UDID de tu iPhone.")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(ROJ4Theme.secondaryText)
                            .multilineTextAlignment(.center)
                            .padding(.top, 6)
                            .padding(.bottom, 26)

                        HStack(spacing: 10) {
                            Button { showKey.toggle() } label: {
                                Image(systemName: showKey ? "eye" : "key.fill")
                                    .font(.system(size: 17, weight: .semibold))
                                    .foregroundStyle(ROJ4Theme.secondaryText)
                                    .frame(width: 25, height: 36)
                            }
                            .accessibilityLabel(showKey ? "Ocultar licencia" : "Mostrar licencia")
                            Group {
                                if showKey {
                                    TextField("", text: $key, prompt: Text("Pega tu key aquí")
                                        .foregroundColor(ROJ4Theme.mutedText))
                                } else {
                                    SecureField("", text: $key, prompt: Text("Pega tu key aquí")
                                        .foregroundColor(ROJ4Theme.mutedText))
                                }
                            }
                            .focused($keyFocused)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .font(.system(size: 15, weight: .medium))
                            .foregroundStyle(ROJ4Theme.text)
                            .submitLabel(.go)
                            .onSubmit { activate() }
                            .accessibilityLabel("Licencia de acceso")
                            Button("PEGAR") { key = UIPasteboard.general.string ?? key }
                                .font(.system(size: 11, weight: .heavy))
                                .foregroundStyle(ROJ4Theme.text)
                                .frame(minHeight: 36)
                        }
                        .padding(.horizontal, 14)
                        .frame(height: 52)
                        .background(Color.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 14))
                        .overlay(RoundedRectangle(cornerRadius: 14)
                            .stroke(Color.white.opacity(0.18), lineWidth: 0.8))

                        HStack(spacing: 10) {
                            Image(systemName: "iphone.gen3")
                                .frame(width: 25)
                                .foregroundStyle(ROJ4Theme.secondaryText)
                            TextField("UDID de tu iPhone", text: $udid)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                                .font(.system(size: 15, weight: .medium))
                                .foregroundStyle(ROJ4Theme.text)
                                .accessibilityLabel("UDID del dispositivo")
                                .submitLabel(.go)
                                .onSubmit { activate() }
                            Button("PEGAR") { udid = UIPasteboard.general.string ?? udid }
                                .font(.system(size: 11, weight: .heavy))
                                .foregroundStyle(ROJ4Theme.text)
                                .frame(minHeight: 36)
                                .accessibilityLabel("Pegar UDID")
                        }
                        .padding(.horizontal, 14)
                        .frame(height: 52)
                        .background(Color.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 14))
                        .overlay(RoundedRectangle(cornerRadius: 14)
                            .stroke(Color.white.opacity(0.18), lineWidth: 0.8))
                        .padding(.top, 12)

                        if session.expiredNotice {
                            notice("Licencia vencida")
                        } else if let message = session.errorMessage {
                            notice(message)
                        }

                        Button { activate() } label: {
                            HStack(spacing: 10) {
                                if session.isLoading {
                                    ProgressView().tint(.black)
                                    Text("Verificando…")
                                } else {
                                    Image(systemName: "person.crop.circle.fill")
                                        .font(.system(size: 20))
                                    Text("Entrar")
                                }
                            }
                            .font(.system(size: 17, weight: .bold))
                            .foregroundStyle(.black)
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                            .background(Color.white, in: RoundedRectangle(cornerRadius: 14))
                        }
                        .disabled(session.isLoading || !SensiAccessPolicy.canSubmit(key: key, udid: udid))
                        .opacity(SensiAccessPolicy.canSubmit(key: key, udid: udid) ? 1 : 0.6)
                        .padding(.top, 16)

                        HStack(spacing: 10) {
                            contactCard(
                                title: "Contacto",
                                service: "Telegram",
                                symbol: "paperplane.fill",
                                color: .white,
                                destination: "https://t.me/yolvisrojas"
                            )
                            contactCard(
                                title: "Contacto",
                                service: "WhatsApp",
                                symbol: "phone.fill",
                                color: .white,
                                destination: "https://wa.me/525629162998"
                            )
                        }
                        .padding(.top, 16)

                        Text("SENSI ROJAS")
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                            .foregroundStyle(ROJ4Theme.mutedText)
                            .padding(.top, 22)
                        HStack(spacing: 6) {
                            Image(systemName: "checkmark.shield.fill")
                            Text("Tu licencia se valida con el servidor")
                        }
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(ROJ4Theme.secondaryText)
                        .padding(.top, 8)
                    }
                    .buttonStyle(.plain)
                    .frame(width: min(proxy.size.width * 0.86, 400))
                    .frame(maxWidth: .infinity)
                    .padding(.bottom, 30)
                }
                .scrollDismissesKeyboard(.interactively)
            }
        }
        .background(ROJ4Theme.background.ignoresSafeArea())
        .ignoresSafeArea(.container)
        .statusBarHidden(false)
        .preferredColorScheme(.dark)
    }

    private func contactCard(
        title: String,
        service: String,
        symbol: String,
        color: Color,
        destination: String
    ) -> some View {
        Group {
            if let url = URL(string: destination) {
                Link(destination: url) {
                    HStack(spacing: 6) {
                        Image(systemName: symbol)
                            .font(.system(size: 13, weight: .semibold))
                            .accessibilityHidden(true)
                        Text(title)
                            .font(.system(size: 11, weight: .semibold, design: .rounded))
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .foregroundStyle(color)
                    .frame(maxWidth: .infinity, minHeight: 28)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 4)
                    .background(color.opacity(0.08), in: RoundedRectangle(cornerRadius: 16))
                    .overlay(RoundedRectangle(cornerRadius: 16)
                        .stroke(color.opacity(0.32), lineWidth: 1))
                    .contentShape(RoundedRectangle(cornerRadius: 16))
                }
                .accessibilityLabel("\(title), \(service)")
                .accessibilityHint("Abre el contacto en \(service)")
            }
        }
    }

    private func notice(_ message: String) -> some View {
        Text(message)
            .font(.system(size: 12, weight: .medium))
            .foregroundStyle(ROJ4Theme.loginAccent)
            .multilineTextAlignment(.center)
            .padding(.top, 8)
    }

    private func activate() {
        guard !session.isLoading, SensiAccessPolicy.canSubmit(key: key, udid: udid) else { return }
        keyFocused = false
        session.keyEnteredManually = true
        Task {
            await session.activate(key: key, udid: udid)
            if session.role == nil { session.keyEnteredManually = false }
        }
    }
}


struct MusicLaunchView: View {
    @State private var progress: CGFloat = 0

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color.black.ignoresSafeArea()
                // Black boot-style loading: logo in the middle, thin bar that fills at the bottom.
                Image(systemName: "apple.logo")
                    .font(.system(size: 68, weight: .regular))
                    .foregroundStyle(.white)
                    .position(x: geo.size.width / 2, y: geo.size.height * 0.5)
                    .accessibilityHidden(true)
                let barWidth = geo.size.width * 0.38
                Capsule().fill(Color.white.opacity(0.22))
                    .frame(width: barWidth, height: 2.5)
                    .overlay(alignment: .leading) {
                        Capsule().fill(Color.white)
                            .frame(width: barWidth * progress, height: 2.5)
                    }
                    .position(x: geo.size.width / 2, y: geo.size.height * 0.88)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("Cargando SENSI ROJAS")
            }
        }
        .statusBarHidden(true)
        .preferredColorScheme(.dark)
        .onAppear {
            withAnimation(.easeInOut(duration: 2.6)) { progress = 1 }
        }
    }
}

// MARK: - SENSI access policy (Foundation-only)
enum SensiAccessPolicy {
    static func normalizeUDID(_ value: String) -> String {
        value.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
    }

    static func validUDID(_ value: String) -> Bool {
        let normalized = normalizeUDID(value)
        return normalized.range(of: "^(?:[0-9A-F]{40}|[0-9A-F]{8}-[0-9A-F]{16})$", options: .regularExpression) != nil
    }

    static func canSubmit(key: String, udid: String) -> Bool {
        !key.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && validUDID(udid)
    }
}
// MARK: - End SENSI access policy

// MARK: - License time presentation (Foundation-only)
enum SensiLicenseTime {
    static func display(expiresAt: Date?, permanent: Bool, now: Date) -> String {
        if permanent { return "Permanente" }
        guard let expiresAt else { return "No disponible" }
        let interval = expiresAt.timeIntervalSince(now)
        guard interval.isFinite else { return "No disponible" }
        // Bound before Int conversion, including malformed dates supplied by a server.
        let seconds = Int(min(max(interval.rounded(.up), 0), 315_576_000_000))
        let days = seconds / 86_400
        let hours = (seconds % 86_400) / 3_600
        let minutes = (seconds % 3_600) / 60
        return "\(days)d \(hours)h \(minutes)m \(seconds % 60)s"
    }
}
// MARK: - End license time presentation
