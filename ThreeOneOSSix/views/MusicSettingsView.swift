import SwiftUI
import UniformTypeIdentifiers
import UIKit

struct MusicSettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage(AppLanguage.storageKey) private var languageCode = AppLanguage.spanish.rawValue
    @AppStorage(AppAppearance.storageKey) private var appearanceCode = AppAppearance.system.rawValue
    @AppStorage("3105.localdevvpn.address") private var tunnelAddress = "10.7.0.1"
    @StateObject private var pairing = PairingController.shared
    @State private var showImporter = false
    @State private var showExporter = false
    @State private var showRemove = false
    @State private var exportDocument = PairingExport(data: Data())
    private var language: AppLanguage { AppLanguage(rawValue: languageCode) ?? .spanish }
    private var appearance: AppAppearance { AppAppearance(rawValue: appearanceCode) ?? .system }
    private var busy: Bool { pairing.workerRunning || pairing.checking }


    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack(spacing: 14) {
                        AppLogo()
                        VStack(alignment: .leading, spacing: 3) {
                            Text("SENSI ROJAS").font(.headline)
                            Text(language.text("common.version", appVersion)).font(.subheadline).foregroundStyle(.secondary)
                        }
                    }.padding(.vertical, 4)
                }
                Section(language.text("settings.language")) {
                    Picker(language.text("settings.language"), selection: $languageCode) {
                        ForEach(AppLanguage.allCases) { option in
                            Text(option.displayName).tag(option.rawValue)
                        }
                    }.pickerStyle(.menu).padding(.vertical, 6)
                }
                Section(language.text("settings.appearance")) {
                    Picker(language.text("settings.appearance"), selection: $appearanceCode) {
                        ForEach(AppAppearance.allCases) { option in
                            Text(language.text("appearance." + option.rawValue)).tag(option.rawValue)
                        }
                    }.pickerStyle(.segmented).labelsHidden().padding(.vertical, 6)
                }
                Section(language.text("common.device")) {
                    LabeledContent(language.text("dashboard.hardware_model"), value: AppInfo.machineName)
                    LabeledContent(language.text("settings.ios_version"), value: "\(AppInfo.osVersion) (\(AppInfo.osBuild))")
                }
                pairingSection
                versionsSection
                Section(language.text("settings.social_media")) {
                    socialRow("TikTok", "@yoelviszz", "https://www.tiktok.com/@yoelviszz")
                    socialRow("Telegram", language.text("settings.community"), "https://t.me/lx7maduro")
                    socialRow("Discord", language.text("settings.community"), "https://discord.gg/fECgskZug")
                }

            }
            .tint(.orange)
            .navigationTitle(language.text("settings.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(language.text("common.done")) { dismiss() }.fontWeight(.semibold)
                }
            }
        }
        .environment(\.locale, language.locale)
        .preferredColorScheme(appearance.colorScheme)
        .fileImporter(isPresented: $showImporter, allowedContentTypes: [.item]) { result in
            switch result {
            case .success(let url):
                do { try pairing.importFile(url) } catch { pairing.fileError() }
            case .failure(let error):
                if (error as NSError).code != NSUserCancelledError { pairing.fileError() }
            }
        }
        .fileExporter(isPresented: $showExporter, document: exportDocument,
                      contentType: .propertyList, defaultFilename: "rp_pairing_file.plist") { result in
            if case .failure(let error) = result, (error as NSError).code != NSUserCancelledError { pairing.fileError() }
            // Do not retain exported credentials in view state after the picker closes.
            exportDocument = PairingExport(data: Data())
        }
        .confirmationDialog(language.text("pair.remove"), isPresented: $showRemove, titleVisibility: .visible) {
            Button(language.text("pair.remove"), role: .destructive) {
                do { try pairing.remove() } catch { pairing.fileError() }
            }
            Button(language.text("common.cancel"), role: .cancel) {}
        } message: { Text(language.text("pair.remove_help")) }
        .onAppear { pairing.invalidateCheck(); pairing.refresh() }
        .onChange(of: tunnelAddress) { _ in pairing.invalidateCheck() }
        .onChange(of: scenePhase) { phase in
            if phase == .active { pairing.refresh() }
            else { pairing.invalidateCheck() }
        }
    }

    private var pairingSection: some View {
        Section {
            LabeledContent(language.text("pair.tunnel")) {
                HStack(spacing: 6) {
                    if pairing.checking { ProgressView() }
                    Text(language.text(pairing.checking ? "pair.checking" : pairing.verifiedAt != nil ? "pair.verified" : "pair.not_connected"))
                        .foregroundStyle(pairing.verifiedAt != nil ? Color.green : Color.secondary)
                }
            }
            if let date = pairing.verifiedAt {
                LabeledContent(language.text("pair.verified_time")) {
                    Text(date, style: .time).foregroundStyle(.secondary)
                }
            }
            TextField(language.text("pair.address"), text: $tunnelAddress)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .keyboardType(.numbersAndPunctuation)
                .disabled(busy)
            Button { pairing.checkTunnel(address: tunnelAddress) } label: {
                Label(language.text("pair.connect"), systemImage: "network")
            }.disabled(!pairing.hasFile || busy)
            LabeledContent(language.text("pair.heading"), value: language.text(pairing.hasFile ? "pair.configured" : "pair.missing"))
            if pairing.workerRunning {
                Button { pairing.cancel() } label: {
                    HStack {
                        Label(language.text(pairing.isPairing ? "pair.cancel" : "pair.cancelling"), systemImage: "link")
                        Spacer()
                        ProgressView()
                    }
                }.disabled(!pairing.isPairing)
            } else {
                Button { pairing.start() } label: {
                    Label(language.text("pair.start"), systemImage: "link.badge.plus")
                }.disabled(pairing.checking)
            }
            if let pin = pairing.pin {
                VStack(alignment: .leading, spacing: 6) {
                    Text(language.text("pair.pin")).font(.caption).foregroundStyle(.secondary)
                    Text(pin).font(.system(.largeTitle, design: .monospaced)).fontWeight(.bold)
                        .textSelection(.enabled).privacySensitive()
                }.padding(.vertical, 4)
            }
            if let key = pairing.messageKey {
                Text(language.text(key)).font(.footnote).foregroundStyle(.secondary)
            }
            Button { showImporter = true } label: {
                Label(language.text("pair.import"), systemImage: "square.and.arrow.down")
            }.disabled(busy)
            if pairing.hasFile {
                Button {
                    do {
                        let data = try Data(contentsOf: pairing.pairingURL)
                        guard PairingController.validPairing(data) else { pairing.fileError(); return }
                        exportDocument = PairingExport(data: data)
                        showExporter = true
                    } catch { pairing.fileError() }
                } label: {
                    Label(language.text("pair.export"), systemImage: "square.and.arrow.up")
                }.disabled(busy)
                Button(role: .destructive) { showRemove = true } label: {
                    Label(language.text("pair.remove"), systemImage: "trash")
                }.disabled(busy)
            }
        }
    }

    private var versionsSection: some View { MusicCompatibilitySection() }

    private var appVersion: String {
        Bundle.main.object(forInfoDictionaryKey: "AppReleaseDisplayVersion") as? String
            ?? Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.1.1"
    }

    private func socialRow(_ name: String, _ detail: String, _ address: String) -> some View {
        Group {
            if let url = URL(string: address) {
                Link(destination: url) {
                    HStack {
                        VStack(alignment: .leading, spacing: 3) {
                            Text(name).foregroundStyle(.primary)
                            Text(detail).font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Image(systemName: "arrow.up.right").foregroundStyle(.orange)
                    }.padding(.vertical, 3)
                }
            }
        }
    }
}

private struct PairingExport: FileDocument {
    static var readableContentTypes: [UTType] { [.propertyList] }
    var data: Data
    init(data: Data) { self.data = data }
    init(configuration: ReadConfiguration) throws { data = configuration.file.regularFileContents ?? Data() }
    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper { FileWrapper(regularFileWithContents: data) }
}

/// Both screens use the same device policy and supported-version copy.
struct MusicCompatibilityView: View {
    var body: some View {
        NavigationStack {
            Form { MusicCompatibilitySection() }
                .navigationTitle("Compatibilidad")
                .navigationBarTitleDisplayMode(.inline)
        }
    }
}

private struct MusicCompatibilitySection: View {
    @AppStorage(AppLanguage.storageKey) private var languageCode = AppLanguage.spanish.rawValue
    private var language: AppLanguage { AppLanguage(rawValue: languageCode) ?? .spanish }
    private var verified: Bool {
        let v = AppInfo.versionTuple
        return ExploitSupportPolicy.isSupported(major: v.major, minor: v.minor, patch: v.patch, build: AppInfo.osBuild, isA10: DeviceCPU.isA10)
    }

    var body: some View {
        Section {
            LabeledContent(language.text("settings.compatibility")) {
                Text(language.text(verified ? "settings.supported" : "settings.unsupported"))
                    .foregroundStyle(verified ? Color.green : Color.secondary)
            }
            DisclosureGroup("iOS 17") {
                // x includes every patch accepted by the existing support policy.
                ForEach(0...7, id: \.self) { minor in
                    Text("iOS 17.\(minor).x").foregroundStyle(.secondary)
                }
            }
            DisclosureGroup("iOS 18") {
                ForEach(0...6, id: \.self) { minor in
                    Text("iOS 18.\(minor).x").foregroundStyle(.secondary)
                }
                Text("iOS 18.7").foregroundStyle(.secondary)
                Text("iOS 18.7.1").foregroundStyle(.secondary)
            }
            DisclosureGroup("iOS 26") {
                ForEach(0...5, id: \.self) { minor in
                    Text("iOS 26.\(minor).x").foregroundStyle(.secondary)
                }
                Text("iOS 26.6").foregroundStyle(.secondary)
                Text("iOS 26.6.1").foregroundStyle(.secondary)
                Text("iOS 26.7").foregroundStyle(.secondary)
                Text("iOS 26.7.1").foregroundStyle(.secondary)
                Text("iOS 26.7.2").foregroundStyle(.secondary)
            }
            DisclosureGroup("iOS 27") {
                ForEach(0...2, id: \.self) { minor in
                    Text("iOS 27.\(minor).x").foregroundStyle(.secondary)
                }
                ForEach(ExploitSupportPolicy.verifiedIOS27Builds, id: \.self) { build in
                    LabeledContent("iOS " + ExploitSupportPolicy.verifiedIOS27BuildGatedRange, value: build)
                }
            }
        } header: {
            Text(language.text("settings.verified_versions"))
        } footer: {
            Text(language.text("settings.version_list_note"))
        }
    }
}
