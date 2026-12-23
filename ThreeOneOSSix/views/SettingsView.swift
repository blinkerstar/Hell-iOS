import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.appLanguage) private var language
    @EnvironmentObject private var appState: AppState
    @AppStorage(AppLanguage.storageKey) private var languageCode = AppLanguage.english.rawValue
    // Gates high-risk experimental flows (Siri AI experimental mode) behind
    // an explicit opt-in; the flows stay hidden until this is on.
    @AppStorage(FeatureVisibility.developerModeStorageKey) private var experimentalFeaturesEnabled = false
    @State private var updateStatus: String?
    @State private var updateURL: URL?
    @State private var isCheckingUpdate = false
    @State private var expandedIOSFamily: Int? = 27

    private func checkUpdateManually() {
        isCheckingUpdate = true
        updateStatus = nil
        updateURL = nil
        Task {
            // Manual check uses the outcome-bearing probe: "already latest"
            // and "the probe itself failed" must not collapse into one line.
            let outcome = await AppUpdateChecker.checkWithOutcome()
            await MainActor.run {
                isCheckingUpdate = false
                switch outcome {
                case .updateAvailable(let offer):
                    updateStatus = language.text("settings.update_new", offer.version)
                    updateURL = offer.url
                case .upToDate:
                    updateStatus = language.text("settings.update_latest")
                case .failure(let reason):
                    updateURL = nil
                    switch reason {
                    case .offline:
                        updateStatus = language.text("update.failure.offline")
                    case .httpStatus(let code):
                        updateStatus = language.text("update.failure.http", Int64(code))
                    case .badResponse:
                        updateStatus = language.text("update.failure.bad_response")
                    case .other(let detail):
                        updateStatus = language.text("update.failure.other") + " " + detail
                    }
                }
            }
        }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack(spacing: 14) {
                        AppLogo()

                        VStack(alignment: .leading, spacing: 3) {
                            Text("SENSI ROJAS").font(.headline)
                            Text(language.text("common.version", appVersion))
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 4)
                }

                Section(language.text("settings.language")) {
                    // Inline, not segmented: with four languages the segmented
                    // control truncates "Tiếng Việt" to "Tiếng…" on a narrow
                    // device. Inline renders one row per language under the
                    // section header, which is also the platform idiom for a
                    // list this long.
                    Picker(language.text("settings.language"), selection: $languageCode) {
                        ForEach(AppLanguage.allCases) { option in
                            Text(option.displayName).tag(option.rawValue)
                        }
                    }
                    .pickerStyle(.inline)
                }

                Section {
                    NavigationLink {
                        BackupCenterView()
                    } label: {
                        Label(
                            language.text("backup.title"),
                            systemImage: "externaldrive.badge.timemachine"
                        )
                    }

                    RespringButton()
                } header: {
                    Text(language.text("settings.backup"))
                }

                Section {
                    // W5d: store-artwork fallback for icon-less migration
                    // rows; off keeps the app fully offline.
                    Toggle(isOn: Binding(
                        get: { StoreIconFallbackService.isEnabled },
                        set: { StoreIconFallbackService.setEnabled($0) }
                    )) {
                        Label(
                            language.text("settings.storeicon_fallback"),
                            systemImage: "network"
                        )
                    }
                }

                Section {
                    Button {
                        checkUpdateManually()
                    } label: {
                        HStack {
                            Label(
                                language.text("settings.check_update"),
                                systemImage: "arrow.triangle.down.circle"
                            )
                            Spacer()
                            if isCheckingUpdate {
                                ProgressView().controlSize(.small)
                            } else if let updateStatus {
                                Text(updateStatus)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    .disabled(isCheckingUpdate)

                    if let updateURL {
                        Link(destination: updateURL) {
                            Label(language.text("update.open_github"), systemImage: "safari")
                                .foregroundStyle(AppTheme.accent)
                        }
                    }
                } header: {
                    Text(language.text("settings.update_header"))
                } footer: {
                    Text(language.text("settings.update_footer"))
                }

                Section {
                    Toggle(isOn: $experimentalFeaturesEnabled) {
                        Label(
                            language.text("settings.experimental"),
                            systemImage: "flask"
                        )
                    }
                } header: {
                    Text(language.text("settings.experimental_header"))
                } footer: {
                    Text(language.text("settings.experimental_footer"))
                }

                if WallpaperFeatureSupportPolicy.isSupported(
                    major: AppInfo.versionTuple.major
                ) {
                    Section {
                        NavigationLink {
                            WallpaperResetSettingsView()
                        } label: {
                            Label(
                                language.text("wallpaper.reset"),
                                systemImage: "arrow.counterclockwise"
                            )
                        }
                    } header: {
                        Text(language.text("tab.wallpapers"))
                    } footer: {
                        Text(language.text("wallpaper.reset_settings_footer"))
                    }
                }

                Section(language.text("common.device")) {
                    LabeledContent(language.text("dashboard.hardware_model"), value: AppInfo.displayMachineName)
                    LabeledContent(language.text("settings.ios_version"), value: "\(AppInfo.osVersion) (\(AppInfo.osBuild))")
                    LabeledContent(language.text("settings.access_backend"), value: SandboxAccess.backend.displayName)
                    LabeledContent(language.text("settings.app_group"), value: appGroupStatus)
                    NavigationLink {
                        SandboxDiagnosticsView()
                    } label: {
                        Label(language.text("sandbox.diag.title"), systemImage: "stethoscope")
                    }
                }

                Section {
                    HStack {
                        Text(language.text("settings.compatibility"))
                        Spacer()
                        Text(language.text(appState.isSupported ? "settings.compatible" : "settings.not_compatible"))
                            .foregroundStyle(appState.isSupported ? Color.green : Color.red)
                    }

                    ForEach(IOSBuildCatalog.families) { family in
                        DisclosureGroup(isExpanded: Binding(
                            get: { expandedIOSFamily == family.major },
                            set: { expandedIOSFamily = $0 ? family.major : nil }
                        )) {
                            ForEach(family.releases) { release in
                                HStack(alignment: .top, spacing: 12) {
                                    Text("iOS \(release.version)")
                                    Spacer(minLength: 8)
                                    VStack(alignment: .trailing, spacing: 3) {
                                        Text(release.builds.joined(separator: ", "))
                                            .multilineTextAlignment(.trailing)
                                        if !release.isSupported {
                                            Text(language.text("settings.unsupported"))
                                                .font(.caption2)
                                                .foregroundStyle(.red)
                                        }
                                    }
                                }
                                .font(.callout)
                                .foregroundStyle(release.isSupported ? Color.primary : Color.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                                .padding(.vertical, 3)
                            }
                        } label: {
                            Text("iOS \(family.major)")
                                .font(.body)
                                .foregroundStyle(.primary)
                        }
                    }

                    if let reason = appState.unsupportedMessage {
                        Text(reason)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                } header: {
                    Text(language.text("settings.verified_versions"))
                } footer: {
                    Text(language.text("settings.supported_versions_footer"))
                }


            }
            .tint(AppTheme.accent)
            .navigationTitle(language.text("settings.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(language.text("common.done")) { dismiss() }
                        .fontWeight(.semibold)
                }
            }
        }
    }

    private var appVersion: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String
            ?? "1.0"
    }

    private var appGroupStatus: String {
        guard SandboxAccess.needsWorseQuery else { return "—" }
        return SandboxAccess.appGroup ?? language.text("settings.app_group_missing")
    }

    }