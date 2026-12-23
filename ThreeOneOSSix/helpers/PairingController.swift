import Foundation
import SwiftUI
import UIKit
import Network
import UserNotifications
#if !targetEnvironment(simulator)
import idevice
import Darwin
#endif

@MainActor
final class PairingController: ObservableObject {
    static let shared = PairingController()
    @Published private(set) var hasFile = false
    @Published private(set) var workerRunning = false
    @Published private(set) var isPairing = false
    @Published private(set) var checking = false
    @Published private(set) var verifiedAt: Date?
    @Published private(set) var pin: String?
    @Published private(set) var messageKey: String?
    private var generation = UUID()
    private var checkGeneration = UUID()
    private var loopbackPort: UInt16?
    private var cancellationConnection: NWConnection?
    private var backgroundTask = UIBackgroundTaskIdentifier.invalid
    #if !targetEnvironment(simulator)
    private let advertiser = PairableHostAdvertiser()
    #endif

    var pairingURL: URL {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Pairing", isDirectory: true)
            .appendingPathComponent("rp_pairing_file.plist")
    }

    private init() { refresh() }

    func refresh() {
        hasFile = (try? Data(contentsOf: pairingURL)).map(Self.validPairing) ?? false
    }

    nonisolated static func validPairing(_ data: Data) -> Bool {
        guard !data.isEmpty, data.count <= 1024 * 1024 else { return false }
        #if targetEnvironment(simulator)
        return false
        #else
        var handle: OpaquePointer?
        let error = data.withUnsafeBytes { bytes in
            rp_pairing_file_from_bytes(bytes.bindMemory(to: UInt8.self).baseAddress, UInt(data.count), &handle)
        }
        defer { if let handle { rp_pairing_file_free(handle) } }
        if let error { idevice_error_free(error); return false }
        return handle != nil
        #endif
    }

    func importFile(_ url: URL) throws {
        guard !workerRunning, !checking else { return }
        let access = url.startAccessingSecurityScopedResource()
        defer { if access { url.stopAccessingSecurityScopedResource() } }
        // Bound before allocating the payload; pairing credentials are small.
        let values = try url.resourceValues(forKeys: [.fileSizeKey, .isRegularFileKey])
        guard values.isRegularFile == true, let size = values.fileSize, size > 0, size <= 1024 * 1024 else {
            messageKey = "pair.invalid"; return
        }
        let data = try Data(contentsOf: url)
        guard Self.validPairing(data) else { messageKey = "pair.invalid"; return }
        try save(data)
        messageKey = "pair.saved"
    }

    func remove() throws {
        guard !workerRunning, !checking else { return }
        if FileManager.default.fileExists(atPath: pairingURL.path) {
            try FileManager.default.removeItem(at: pairingURL)
        }
        verifiedAt = nil
        messageKey = nil
        refresh()
    }

    func fileError() { messageKey = "pair.file_error" }

    private func save(_ data: Data) throws {
        let directory = pairingURL.deletingLastPathComponent()
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        var privateDirectory = directory
        var values = URLResourceValues()
        values.isExcludedFromBackup = true
        try privateDirectory.setResourceValues(values)
        try data.write(to: pairingURL, options: [.atomic, .completeFileProtection])
        try FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: pairingURL.path)
        verifiedAt = nil
        refresh()
    }

    func start() {
        guard !workerRunning, !checking else { return }
        #if targetEnvironment(simulator)
        messageKey = "pair.simulator"
        #else
        let v = AppInfo.versionTuple
        guard OnDevicePairingPolicy.canStart(major: v.major, minor: v.minor, patch: v.patch) else {
            messageKey = "pair.ios_required"; return
        }
        workerRunning = true
        isPairing = true
        verifiedAt = nil
        pin = nil
        loopbackPort = nil
        generation = UUID()
        let run = generation
        let box = PairingCallbacks(owner: self, run: run)
        messageKey = "pair.waiting"
        clearPINNotifications()
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, _ in }
        backgroundTask = UIApplication.shared.beginBackgroundTask(withName: "Music.pairing") { [weak self] in
            Task { @MainActor in
                self?.cancel()
                self?.messageKey = "pair.timeout"
            }
        }
        advertiser.onFailure = { [weak self] in
            Task { @MainActor in
                guard let self, self.generation == run, self.isPairing else { return }
                self.cancel()
                self.messageKey = "pair.failure"
            }
        }
        DispatchQueue.global(qos: .userInitiated).async {
            let data = Self.acceptPairing(box: box)
            DispatchQueue.main.async { [weak self] in
                guard let self, self.generation == run else { return }
                let shouldSave = self.isPairing
                self.workerRunning = false
                self.isPairing = false
                self.teardown()
                guard shouldSave else { return }
                guard let data, Self.validPairing(data) else { self.messageKey = "pair.failure"; return }
                do { try self.save(data); self.messageKey = "pair.saved" }
                catch { self.messageKey = "pair.file_error" }
            }
        }
        #endif
    }

    func cancel() {
        guard workerRunning else { return }
        isPairing = false
        messageKey = nil
        // The FFI has no cancellation API. Close a relay or wake its blocking accept
        // with an invalid loopback handshake. A new run stays disabled until it exits.
        #if !targetEnvironment(simulator)
        advertiser.stop()
        #endif
        wakeCancelledAccept()
        endBackgroundTask()
        pin = nil
        clearPINNotifications()
    }

    private func wakeCancelledAccept() {
        guard !isPairing, workerRunning, cancellationConnection == nil,
              let port = loopbackPort, let endpoint = NWEndpoint.Port(rawValue: port) else { return }
        let connection = NWConnection(host: "127.0.0.1", port: endpoint, using: .tcp)
        cancellationConnection = connection
        connection.stateUpdateHandler = { [weak connection] state in
            if case .ready = state {
                connection?.send(content: Data([0]), isComplete: true, completion: .contentProcessed { _ in
                    connection?.cancel()
                })
            }
        }
        connection.start(queue: .global(qos: .utility))
    }

    private func teardown() {
        #if !targetEnvironment(simulator)
        advertiser.stop()
        #endif
        cancellationConnection?.stateUpdateHandler = nil
        cancellationConnection?.cancel()
        cancellationConnection = nil
        loopbackPort = nil
        pin = nil
        clearPINNotifications()
        endBackgroundTask()
    }

    private func endBackgroundTask() {
        guard backgroundTask != .invalid else { return }
        UIApplication.shared.endBackgroundTask(backgroundTask)
        backgroundTask = .invalid
    }

    private func clearPINNotifications() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["Music.pairing.pin"])
        UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: ["Music.pairing.pin"])
    }

    #if !targetEnvironment(simulator)
    fileprivate func listening(_ service: PairingService, run: UUID) {
        guard generation == run, workerRunning else { return }
        loopbackPort = service.port
        guard isPairing else { wakeCancelledAccept(); return }
        advertiser.publish(port: service.port, serviceIdentifier: service.identifier,
                           name: service.name, model: service.model, authTag: service.authTag,
                           ver: service.version, minVer: service.minimumVersion)
    }

    fileprivate func showPIN(_ value: String, run: UUID) {
        guard generation == run, isPairing else { return }
        pin = value
        messageKey = nil
        let content = UNMutableNotificationContent()
        let language = AppLanguage(rawValue: UserDefaults.standard.string(forKey: AppLanguage.storageKey) ?? "es") ?? .spanish
        content.title = language.text("pair.pin")
        content.body = value
        content.sound = .default
        UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: "Music.pairing.pin", content: content, trigger: nil))
    }

    fileprivate func phoneConnected(run: UUID) {
        guard generation == run, isPairing else { return }
        messageKey = "pair.connected_phone"
    }

    nonisolated private static func acceptPairing(box: PairingCallbacks) -> Data? {
        defer { withExtendedLifetime(box) {} }
        idevice_set_global_timeout(60)
        var pairing: OpaquePointer?
        var irk = [UInt8](repeating: 0, count: 16)
        let context = Unmanaged.passUnretained(box).toOpaque()
        let error = pairable_host_accept("Music", "Mac17,7", 0, pairingPINCallback, context,
                                        pairingListeningCallback, context, pairingConnectedCallback,
                                        context, &irk, &pairing)
        defer { if let pairing { rp_pairing_file_free(pairing) } }
        if let error { idevice_error_free(error); return nil }
        guard let pairing else { return nil }
        var bytes: UnsafeMutablePointer<UInt8>?
        var count: UInt = 0
        let serializationError = rp_pairing_file_to_bytes(pairing, &bytes, &count)
        defer { if let bytes { idevice_data_free(bytes, count) } }
        if let serializationError { idevice_error_free(serializationError); return nil }
        guard let bytes, count > 0, count <= 1024 * 1024 else { return nil }
        return Data(bytes: bytes, count: Int(count))
    }
    #endif

    func invalidateCheck() {
        verifiedAt = nil
        checkGeneration = UUID()
    }

    func checkTunnel(address: String) {
        guard !checking, !workerRunning else { return }
        refresh()
        guard hasFile else { messageKey = "pair.invalid"; return }
        guard let host = OnDevicePairingPolicy.normalizedIPv4(address) else {
            messageKey = "pair.invalid_address"; return
        }
        #if targetEnvironment(simulator)
        messageKey = "pair.simulator"
        #else
        checking = true
        verifiedAt = nil
        messageKey = nil
        let run = UUID()
        checkGeneration = run
        let path = pairingURL.path
        DispatchQueue.global(qos: .userInitiated).async {
            let verified = Self.verifyTunnel(host: host, path: path)
            DispatchQueue.main.async { [weak self] in
                guard let self else { return }
                self.checking = false
                guard self.checkGeneration == run else { return }
                self.verifiedAt = verified ? Date() : nil
                self.messageKey = verified ? nil : "pair.tunnel_failure"
            }
        }
        #endif
    }

    #if !targetEnvironment(simulator)
    // Verify RPPairing + RSD, not just reachability or the presence of a VPN interface.
    // Always release the tunnel: the UI explicitly labels this as a point-in-time check.
    nonisolated private static func verifyTunnel(host: String, path: String) -> Bool {
        idevice_set_global_timeout(15)
        var address = sockaddr_in()
        address.sin_len = UInt8(MemoryLayout<sockaddr_in>.stride)
        address.sin_family = sa_family_t(AF_INET)
        address.sin_port = in_port_t(49152).bigEndian
        guard host.withCString({ inet_pton(AF_INET, $0, &address.sin_addr) }) == 1 else { return false }
        var pairing: OpaquePointer?
        var adapter: OpaquePointer?
        var handshake: OpaquePointer?
        defer {
            if let handshake { rsd_handshake_free(handshake) }
            if let adapter { adapter_free(adapter) }
            if let pairing { rp_pairing_file_free(pairing) }
        }
        let readError = path.withCString { rp_pairing_file_read($0, &pairing) }
        if let readError { idevice_error_free(readError); return false }
        guard pairing != nil else { return false }
        let error = withUnsafePointer(to: &address) { pointer in
            pointer.withMemoryRebound(to: sockaddr.self, capacity: 1) {
                tunnel_create_rppairing($0, socklen_t(MemoryLayout<sockaddr_in>.stride), "Music", pairing, nil, nil, &adapter, &handshake)
            }
        }
        if let error { idevice_error_free(error); return false }
        return adapter != nil && handshake != nil
    }
    #endif
}

#if !targetEnvironment(simulator)
private final class PairingCallbacks: @unchecked Sendable {
    weak var owner: PairingController?
    let run: UUID
    init(owner: PairingController, run: UUID) { self.owner = owner; self.run = run }
}

fileprivate struct PairingService {
    let port: UInt16
    let identifier: String
    let name: String
    let model: String
    let authTag: String
    let version: String
    let minimumVersion: String
}

private func pairingPINCallback(_ pin: UnsafePointer<CChar>?, _ context: UnsafeMutableRawPointer?) {
    guard let pin, let context else { return }
    let value = String(cString: pin)
    let box = Unmanaged<PairingCallbacks>.fromOpaque(context).takeUnretainedValue()
    DispatchQueue.main.async { box.owner?.showPIN(value, run: box.run) }
}

private func pairingListeningCallback(_ port: UInt16, _ identifier: UnsafePointer<CChar>?,
    _ name: UnsafePointer<CChar>?, _ model: UnsafePointer<CChar>?, _ auth: UnsafePointer<CChar>?,
    _ version: UnsafePointer<CChar>?, _ minimum: UnsafePointer<CChar>?, _ context: UnsafeMutableRawPointer?) {
    guard let context else { return }
    let box = Unmanaged<PairingCallbacks>.fromOpaque(context).takeUnretainedValue()
    let service = PairingService(port: port, identifier: identifier.map { String(cString: $0) } ?? "",
        name: name.map { String(cString: $0) } ?? "Music", model: model.map { String(cString: $0) } ?? "Mac17,7",
        authTag: auth.map { String(cString: $0) } ?? "", version: version.map { String(cString: $0) } ?? "26",
        minimumVersion: minimum.map { String(cString: $0) } ?? "17")
    DispatchQueue.main.async { box.owner?.listening(service, run: box.run) }
}

private func pairingConnectedCallback(_ context: UnsafeMutableRawPointer?) {
    guard let context else { return }
    let box = Unmanaged<PairingCallbacks>.fromOpaque(context).takeUnretainedValue()
    DispatchQueue.main.async { box.owner?.phoneConnected(run: box.run) }
}
#endif
