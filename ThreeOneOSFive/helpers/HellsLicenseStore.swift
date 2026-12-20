import Foundation
import Combine
import Security
import UIKit

@MainActor
final class HellsLicenseManager: ObservableObject {
    @Published private(set) var isLicensed = false
    @Published private(set) var isChecking = true
    @Published private(set) var isWorking = false
    @Published private(set) var message: String?
    @Published private(set) var expiresAt: Date?

    private let apiURL = URL(string: "https://hells-stars.sybauruzzo.workers.dev/api/license/validate")!
    private let keychainService = "com.hells.license"
    private let keychainAccount = "hells-ios-license"
    private var lastValidation: Date?

    // Read-only presentation access; the Keychain storage and validation flow remain unchanged.
    var storedLicenseKey: String? { readKey() }

    func validateStoredLicense() async {
        guard !isWorking else { return }
        guard let savedKey = readKey() else {
            isLicensed = false
            isChecking = false
            return
        }
        await validate(key: savedKey, saveOnSuccess: false, showChecking: true)
    }

    func validateOnForeground() async {
        guard !isWorking, let savedKey = readKey() else { return }
        // Avoid duplicate validation when the app becomes active repeatedly in a very short interval.
        if let lastValidation, Date().timeIntervalSince(lastValidation) < 3 { return }
        await validate(key: savedKey, saveOnSuccess: false, showChecking: true)
    }

    func activate(key: String) async {
        await validate(key: key, saveOnSuccess: true, showChecking: false)
    }

    func clearLicense() {
        deleteKey()
        isLicensed = false
        expiresAt = nil
        message = nil
    }

    private func validate(key rawKey: String, saveOnSuccess: Bool, showChecking: Bool) async {
        let key = rawKey.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !key.isEmpty else {
            message = "Introduce tu licencia HELLS para continuar."
            isChecking = false
            return
        }
        guard !isWorking else { return }
        isWorking = true
        if showChecking { isChecking = true }
        message = nil
        defer {
            isWorking = false
            isChecking = false
            lastValidation = Date()
        }

        let deviceID = Self.deviceIdentifier
        let payload: [String: String] = [
            "key": key,
            "deviceId": deviceID,
            "deviceLabel": UIDevice.current.name,
            "requestedProduct": "hells_ios"
        ]

        do {
            var request = URLRequest(url: apiURL)
            request.httpMethod = "POST"
            request.timeoutInterval = 20
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = try JSONSerialization.data(withJSONObject: payload)
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let http = response as? HTTPURLResponse else {
                throw LicenseError.server("No se recibió una respuesta válida del servidor.")
            }
            let result = try JSONDecoder().decode(ValidationResponse.self, from: data)
            guard (200..<300).contains(http.statusCode), result.valid else {
                isLicensed = false
                if saveOnSuccess == false && result.code != "NETWORK_ERROR" { deleteKey() }
                message = result.message ?? "La licencia no es válida para HELLS iOS."
                return
            }
            if saveOnSuccess { try saveKey(key) }
            isLicensed = true
            message = nil
            // The Worker may return camelCase or snake_case depending on its
            // deployment version. Only a genuinely absent/null expiry is permanent.
            if let value = result.expiresAt ?? result.expires_at {
                let fractional = ISO8601DateFormatter()
                fractional.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
                let standard = ISO8601DateFormatter()
                expiresAt = fractional.date(from: value) ?? standard.date(from: value)
                if expiresAt == nil {
                    isLicensed = false
                    deleteKey()
                    message = "El servidor devolvió una fecha de vencimiento no válida."
                }
            } else {
                expiresAt = nil
            }
        } catch let error as LicenseError {
            isLicensed = false
            message = error.localizedDescription
        } catch {
            isLicensed = false
            message = "No se pudo conectar con el servidor. Comprueba tu conexión e inténtalo de nuevo."
        }
    }

    private static var deviceIdentifier: String {
        if let vendorID = UIDevice.current.identifierForVendor?.uuidString { return vendorID }
        let defaults = UserDefaults.standard
        let key = "hells.license.device-id"
        if let saved = defaults.string(forKey: key) { return saved }
        let generated = UUID().uuidString
        defaults.set(generated, forKey: key)
        return generated
    }

    private func saveKey(_ key: String) throws {
        let data = Data(key.utf8)
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: keychainService,
            kSecAttrAccount as String: keychainAccount
        ]
        SecItemDelete(query as CFDictionary)
        var attributes = query
        attributes[kSecValueData as String] = data
        attributes[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        let status = SecItemAdd(attributes as CFDictionary, nil)
        guard status == errSecSuccess else {
            throw LicenseError.server("No se pudo guardar la licencia de forma segura en este iPhone.")
        }
    }

    private func readKey() -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: keychainService,
            kSecAttrAccount as String: keychainAccount,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        var result: CFTypeRef?
        guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess,
              let data = result as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }

    private func deleteKey() {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: keychainService,
            kSecAttrAccount as String: keychainAccount
        ]
        SecItemDelete(query as CFDictionary)
    }

    private struct ValidationResponse: Decodable {
        let valid: Bool
        let message: String?
        let expiresAt: String?
        let expires_at: String?
        let code: String?
    }

    private enum LicenseError: LocalizedError {
        case server(String)
        var errorDescription: String? {
            if case .server(let message) = self { return message }
            return "No se pudo validar la licencia."
        }
    }
}
