import Foundation
import Combine
import CryptoKit

/// The two editions never share a catalog or a destination bundle identifier.
struct ROJ4MenuEntry: Decodable, Identifiable {
    let id: UUID
    let code: String
    let title: String
    let group: String
    let slot: String
    let filename: String
    let bundleID: String
    let sha256: String
    let imageAsset: String?
}

enum ROJ4MenuCatalog {
    static let normalBundleID = "com.dts.freefireth"

    // Local obfuscation only: a client-held key cannot guarantee secrecy against extraction.
    private static let containerMagic = Data("SENSIBIN1".utf8)
    private static let containerKeyBytes: [UInt8] = [174, 174, 213, 55, 183, 238, 231, 116, 240, 155, 172, 18, 5, 38, 139, 233, 8, 97, 203, 80, 2, 219, 133, 76, 7, 166, 200, 10, 162, 75, 45, 33]

    static func packageData(for entry: ROJ4MenuEntry) throws -> Data {
        guard entry.filename == URL(fileURLWithPath: entry.filename).lastPathComponent,
              entry.filename == entry.id.uuidString + ".bin",
              let url = Bundle.main.url(forResource: entry.filename, withExtension: nil, subdirectory: "MenuPackages") else {
            throw ROJ4MenuError.missingPackage
        }
        let wrapped = try PatchProjectLibrary.readPackage(at: url)
        guard wrapped.starts(with: containerMagic) else { throw ROJ4MenuError.invalidCatalog }
        do {
            let box = try AES.GCM.SealedBox(combined: Data(wrapped.dropFirst(containerMagic.count)))
            return try AES.GCM.open(box, using: SymmetricKey(data: Data(containerKeyBytes)),
                                    authenticating: Data(entry.id.uuidString.utf8))
        } catch { throw ROJ4MenuError.invalidCatalog }
    }


    static func entries() throws -> [ROJ4MenuEntry] {
        guard let url = Bundle.main.url(forResource: "catalog", withExtension: "json", subdirectory: "MenuPackages") else {
            throw ROJ4MenuError.missingCatalog
        }
        let entries = try JSONDecoder().decode([ROJ4MenuEntry].self, from: Data(contentsOf: url))
        guard Set(entries.map(\.id)).count == entries.count,
              Set(entries.map(\.slot)).count == entries.count,
              entries.allSatisfy({ $0.bundleID == normalBundleID && ["aimbot", "hologram"].contains($0.group) }) else {
            throw ROJ4MenuError.invalidCatalog
        }
        return entries
    }

    static func project(for entry: ROJ4MenuEntry) throws -> PatchProject {
        guard entry.bundleID == normalBundleID else { throw ROJ4MenuError.wrongEdition }
        let data = try packageData(for: entry)
        let digest = SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
        guard digest == entry.sha256 else { throw ROJ4MenuError.invalidCatalog }
        let project = try PatchPackageCodec.decode(data, password: nil).project
        guard project.id == entry.id, project.allBundleIdentifiers == [normalBundleID] else {
            throw ROJ4MenuError.wrongEdition
        }
        return project
    }

    /// These supplied alternatives replace the same file within each group.
    /// Restore the previous option first so backups never capture another patch.
    static func toggle(_ entry: ROJ4MenuEntry, entries: [ROJ4MenuEntry]) throws {
        if let receipt = DevicePatchService.latestReceipt(projectID: entry.id) {
            try DevicePatchService.restore(receipt: receipt)
            return
        }
        let project = try self.project(for: entry) // Verify before touching any existing option.
        let peers = entries.filter { $0.group == entry.group && $0.id != entry.id }
        var restored: [ROJ4MenuEntry] = []
        do {
            for peer in peers {
                if let receipt = DevicePatchService.latestReceipt(projectID: peer.id) {
                    _ = try self.project(for: peer)
                    try DevicePatchService.restore(receipt: receipt)
                    restored.append(peer)
                }
            }
            _ = try DevicePatchService.apply(project: project)
        } catch {
            // Best-effort recovery of the previous choice, never report false activation.
            var recoveryFailed = false
            for peer in restored {
                do { _ = try DevicePatchService.apply(project: self.project(for: peer)) }
                catch { recoveryFailed = true }
            }
            if recoveryFailed { throw ROJ4MenuError.recoveryFailed }
            throw error
        }
    }
}

/// Free Fire MAX package shown only in "Paquetes incluidos". It is not part of catalog.json,
/// so the normal-edition menu and its saved configuration never see it.
enum ROJ4IncludedPackages {
    static let maxBundleID = "com.dts.freefiremax"
    static let flouriteKey = "@khatri_ashok04"
    static let flourite = ROJ4MenuEntry(
        id: UUID(uuidString: "3D3DC51F-8DA2-4E19-80BE-D91EFC70E8E9")!,
        code: "FLOURITE", title: "FLOURITE", group: "included", slot: "flourite",
        filename: "3D3DC51F-8DA2-4E19-80BE-D91EFC70E8E9.bin", bundleID: maxBundleID,
        sha256: "95ba40c80a056ebc66ab4e394a33bd8a8d4641c198bc70542df691061ed9a5a8", imageAsset: nil)

    static func flouriteProject() throws -> PatchProject {
        let entry = flourite
        let data = try ROJ4MenuCatalog.packageData(for: entry)
        let digest = SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
        guard digest == entry.sha256 else { throw ROJ4MenuError.invalidCatalog }
        var project = try PatchPackageCodec.decode(data, password: nil).project
        guard project.id == entry.id, project.allBundleIdentifiers == [maxBundleID] else {
            throw ROJ4MenuError.wrongEdition
        }
        project.name = entry.title
        return project
    }
}

enum ROJ4MenuError: LocalizedError {
    case missingCatalog, invalidCatalog, missingPackage, wrongEdition, recoveryFailed
    var errorDescription: String? {
        switch self {
        case .missingCatalog: return "No se encontró el catálogo de Free Fire normal en la app."
        case .invalidCatalog: return "El catálogo o uno de sus archivos no pasó la verificación de integridad."
        case .missingPackage: return "No se encontró el paquete seleccionado dentro de la app."
        case .wrongEdition: return "Este paquete no corresponde a Free Fire normal. No se modificó el juego."
        case .recoveryFailed: return "No se pudo completar el cambio ni recuperar la opción anterior. Revisa las copias de seguridad antes de continuar."
        }
    }
}

@MainActor
final class ROJ4NormalMenuStore: ObservableObject {
    @Published private(set) var entries: [ROJ4MenuEntry] = []
    @Published private(set) var activeIDs: Set<UUID> = []
    @Published private(set) var busyID: UUID?
    @Published var errorMessage: String?

    init() {
        _ = reload()
    }

    /// Reload and verify bundled packages; never apply them or change the saved draft.
    /// A failed retry keeps the last valid catalog and remains visible to the user.
    @discardableResult
    func reload() -> Bool {
        guard busyID == nil else {
            errorMessage = "Espera a que termine la operación antes de actualizar."
            return false
        }
        do {
            let updated = try ROJ4MenuCatalog.entries()
            for entry in updated { _ = try ROJ4MenuCatalog.project(for: entry) }
            entries = updated
            errorMessage = nil
            refresh()
            return true
        } catch {
            errorMessage = "No se pudieron recargar los parches: \(error.localizedDescription) Cierra y vuelve a abrir la app para reintentarlo."
            return false
        }
    }

    func refresh() {
        activeIDs = Set(entries.filter { DevicePatchService.latestReceipt(projectID: $0.id) != nil }.map(\.id))
    }

    func toggle(_ entry: ROJ4MenuEntry) {
        guard busyID == nil, entries.contains(where: { $0.id == entry.id }) else { return }
        busyID = entry.id
        let catalog = entries
        let wasActive = activeIDs.contains(entry.id)
        Task {
            do {
                try await Task.detached(priority: .userInitiated) {
                    try ROJ4MenuCatalog.toggle(entry, entries: catalog)
                }.value
            } catch {
                errorMessage = "No se pudo completar la operación: \(error.localizedDescription)"
            }
            refresh()
            let nowActive = activeIDs.contains(entry.id)
            if nowActive != wasActive { ROJ4Sounds.play(nowActive ? .patchOn : .patchOff) }
            busyID = nil
        }
    }
}

// MARK: - Music product configuration (Foundation-only, tested on Linux)
struct AppleTVProductConfiguration: Codable, Equatable {
    var aimbotCode: String?
    var hologramCode: String?
    static let storageKey = "AppleTV.ProductConfiguration.v1"
    /// Owner-supplied alternatives share one target file; only one aim option is saved.
    static let aimbotCodes: Set<String> = ["HEAD", "NECK", "CHEST", "DRAG", "BALAS_MAGICAS"]
    /// No longer selectable, but still restored if an earlier version left them applied.
    static let retiredAimbotCodes: Set<String> = ["BODY"]
    static let hologramCodes: Set<String> = ["HOLO_ARMA_AZUL"]

    var codes: Set<String> { Set([aimbotCode, hologramCode].compactMap { $0 }) }

    /// Each supplied aim package replaces the same file: switching on selects one, never combines bytes.
    func settingAim(_ code: String, enabled: Bool) -> Self {
        var result = self
        if enabled { result.aimbotCode = code }
        else if result.aimbotCode == code { result.aimbotCode = nil }
        return result
    }

    func settingHologram(_ code: String, enabled: Bool) -> Self {
        var result = self
        if enabled { result.hologramCode = code }
        else if result.hologramCode == code { result.hologramCode = nil }
        return result
    }


    func validate() throws {
        guard !codes.isEmpty else { throw AppleTVProductError.emptyConfiguration }
        if let code = aimbotCode, !Self.aimbotCodes.contains(code) { throw AppleTVProductError.invalidConfiguration }
        if let code = hologramCode, !Self.hologramCodes.contains(code) { throw AppleTVProductError.invalidConfiguration }
    }
    /// A repeated activation must never toggle an already-active selection off.
    func codesToActivate(activeCodes: Set<String>) throws -> Set<String> {
        try validate()
        return codes.subtracting(activeCodes)
    }
    /// Groups deliberately left empty are restored; peers of selected codes use the existing catalog transaction.
    func codesToRestore(activeCodes: Set<String>) throws -> Set<String> {
        try validate()
        var result: Set<String> = []
        if aimbotCode == nil { result.formUnion(activeCodes.intersection(Self.aimbotCodes.union(Self.retiredAimbotCodes))) }
        if hologramCode == nil { result.formUnion(activeCodes.intersection(Self.hologramCodes)) }
        return result
    }
}

enum AppleTVProductError: Error {
    case emptyConfiguration, invalidConfiguration, busy, licenseRequired, gameUnavailable
    var errorDescription: String? {
        switch self {
        case .emptyConfiguration: return "Selecciona al menos un parche o un holograma y pulsa Guardar."
        case .invalidConfiguration: return "La selección guardada no pertenece al catálogo de esta app. Vuelve a guardarla."
        case .busy: return "Hay otra operación en curso. Espera a que termine."
        case .licenseRequired: return "Tu licencia no está verificada o venció. Vuelve a entrar con tu key antes de activar."
        case .gameUnavailable: return "No se pudo abrir Free Fire con su enlace. Comprueba que esté instalado; esta versión puede requerir abrirlo desde su icono."
        }
    }
}
// MARK: - End Foundation-only product policy

extension AppleTVProductError: LocalizedError {}

extension AppleTVProductConfiguration {
    /// Clear only after every applied package was successfully restored.
    static func clear(defaults: UserDefaults = .standard) {
        defaults.removeObject(forKey: storageKey)
    }
    static func save(_ configuration: Self, defaults: UserDefaults = .standard) throws {
        try configuration.validate()
        let data = try JSONEncoder().encode(configuration)
        defaults.set(data, forKey: storageKey)
    }
    static func load(defaults: UserDefaults = .standard) throws -> Self {
        guard let data = defaults.data(forKey: storageKey) else { throw AppleTVProductError.emptyConfiguration }
        let configuration = try JSONDecoder().decode(Self.self, from: data)
        try configuration.validate()
        return configuration
    }
}


import AppIntents
import UIKit

/// The in-app save button and the optional intents share one serialized coordinator. No new exploit or permission path is added.
@MainActor
final class AppleTVProductController {
    static let shared = AppleTVProductController()
    private var working = false

    func activate() async throws {
        guard !working else { throw AppleTVProductError.busy }
        working = true
        defer { working = false }
        let configuration = try AppleTVProductConfiguration.load()
        // Use the original Keychain + license validation. A saved configuration is never authorization.
        let session = PantherSession()
        await session.restoreSavedKey()
        session.checkExpiry()
        guard session.role != nil else { throw AppleTVProductError.licenseRequired }
        let entries = try ROJ4MenuCatalog.entries()
        let active = Set(entries.filter { DevicePatchService.latestReceipt(projectID: $0.id) != nil }.map(\.code))
        let restore = try configuration.codesToRestore(activeCodes: active)
        let apply = try configuration.codesToActivate(activeCodes: active)
        do {
            try await Task.detached(priority: .userInitiated) {
                for entry in entries where restore.contains(entry.code) {
                    _ = try ROJ4MenuCatalog.project(for: entry)
                    if let receipt = DevicePatchService.latestReceipt(projectID: entry.id) {
                        try DevicePatchService.restore(receipt: receipt)
                    }
                }
                for entry in entries where apply.contains(entry.code) {
                    // Existing catalog handles integrity checks, mutually-exclusive peers and backups.
                    try ROJ4MenuCatalog.toggle(entry, entries: entries)
                }
            }.value
        } catch {
            throw NSError(domain: "AppleTV.Product", code: 1, userInfo: [NSLocalizedDescriptionKey:
                "No se completó toda la configuración: \(error.localizedDescription) Revisa el menú; puede haber cambios parciales. Pulsa Desactivar para restaurarlos."])
        }
        let final = Set(entries.filter { DevicePatchService.latestReceipt(projectID: $0.id) != nil }.map(\.code))
        guard final == configuration.codes else { throw AppleTVProductError.invalidConfiguration }
        if !apply.isEmpty { ROJ4Sounds.play(.patchOn) } else if !restore.isEmpty { ROJ4Sounds.play(.patchOff) }
    }

    func deactivate() async throws {
        guard !working else { throw AppleTVProductError.busy }
        working = true
        defer { working = false }
        // Restoration remains available even if a license has expired. It grants no product access.
        let entries = try ROJ4MenuCatalog.entries()
        try await Task.detached(priority: .userInitiated) {
            for entry in entries {
                if let receipt = DevicePatchService.latestReceipt(projectID: entry.id) {
                    try DevicePatchService.restore(receipt: receipt)
                }
            }
        }.value
        guard !entries.contains(where: { DevicePatchService.latestReceipt(projectID: $0.id) != nil }) else {
            throw AppleTVProductError.invalidConfiguration
        }
        ROJ4Sounds.play(.patchOff)
    }

    func openGame() async throws {
        guard let url = URL(string: "freefire://") else { throw AppleTVProductError.gameUnavailable }
        let opened = await UIApplication.shared.open(url, options: [:])
        guard opened else { throw AppleTVProductError.gameUnavailable }
    }
}

struct AppleTVActivateProductIntent: AppIntent {
    static var title: LocalizedStringResource = "ACTIVAR PRODUCTO"
    static var description = IntentDescription("Aplica la última configuración guardada en Music. Requiere una licencia válida y los permisos existentes del dispositivo.")
    static var openAppWhenRun = true
    static var authenticationPolicy: IntentAuthenticationPolicy = .requiresLocalDeviceAuthentication
    @MainActor func perform() async throws -> some IntentResult & ProvidesDialog {
        try await AppleTVProductController.shared.activate()
        return .result(dialog: "Producto activado con la configuración guardada.")
    }
}
struct AppleTVDeactivateProductIntent: AppIntent {
    static var title: LocalizedStringResource = "DESACTIVAR PRODUCTO"
    static var description = IntentDescription("Restaura las copias de seguridad de los parches aplicados por el catálogo de Music.")
    static var openAppWhenRun = true
    static var authenticationPolicy: IntentAuthenticationPolicy = .requiresLocalDeviceAuthentication
    @MainActor func perform() async throws -> some IntentResult & ProvidesDialog {
        try await AppleTVProductController.shared.deactivate()
        return .result(dialog: "Producto desactivado; copias de seguridad restauradas.")
    }
}
struct AppleTVOpenFreeFireIntent: AppIntent {
    static var title: LocalizedStringResource = "ABRIR FREE FIRE"
    static var description = IntentDescription("Intenta abrir la versión instalada de Free Fire mediante su enlace.")
    static var openAppWhenRun = true
    static var authenticationPolicy: IntentAuthenticationPolicy = .requiresLocalDeviceAuthentication
    @MainActor func perform() async throws -> some IntentResult {
        try await AppleTVProductController.shared.openGame()
        return .result()
    }
}
struct AppleTVShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(intent: AppleTVOpenFreeFireIntent(), phrases: ["Abrir Free Fire con \(.applicationName)"], shortTitle: "ABRIR FREE FIRE", systemImageName: "gamecontroller")
        AppShortcut(intent: AppleTVDeactivateProductIntent(), phrases: ["Desactivar producto en \(.applicationName)"], shortTitle: "DESACTIVAR PRODUCTO", systemImageName: "power")
        AppShortcut(intent: AppleTVActivateProductIntent(), phrases: ["Activar producto en \(.applicationName)"], shortTitle: "ACTIVAR PRODUCTO", systemImageName: "bolt.fill")
    }
}
