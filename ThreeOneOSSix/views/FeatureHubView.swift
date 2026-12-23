import SwiftUI

/// The landing page: a local feature hub instead of a remote repository feed.
/// Everything that used to occupy its own tab bar slot (market, sources,
/// installed patches) is reachable from here, keeping the bottom bar at five
/// fixed destinations.
struct FeatureHubView: View {
    @Environment(\.appLanguage) private var language
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @EnvironmentObject private var taskCenter: MigrationTaskCenter
    // Page-level single entrance: the whole card list fades/slides in once.
    // Per-row @State animations would replay when List recycles rows.
    @State private var entranceShown = false
    let onSelectTab: (AppSection) -> Void
    let onOpenSettings: () -> Void
    let onOpenLogs: () -> Void

    var body: some View {
        NavigationStack {
            List {
                Section {
                    LabeledContent(language.text("home.version"), value: appVersion)
                    LabeledContent(
                        language.text("home.backend"),
                        value: SandboxAccess.backend.displayName
                    )
                    if SandboxAccess.needsWorseQuery {
                        LabeledContent(
                            language.text("home.app_group"),
                            value: appGroupText
                        )
                        if SandboxAccess.appGroup == nil {
                            Text(language.text("home.app_group_warning"))
                                .font(.caption)
                                .foregroundStyle(.orange)
                        }
                    }
                } header: {
                    Text(language.text("home.status"))
                }

                Section {
                    NavigationLink {
                        GestaltCardsView()
                    } label: {
                        card(
                            "home.card.gestalt",
                            detail: "home.card.gestalt_detail",
                            icon: "cpu.fill"
                        )
                    }

                    NavigationLink {
                        KeypadThemeView()
                    } label: {
                        card(
                            "home.card.keypad",
                            detail: "home.card.keypad_detail",
                            icon: "circle.grid.3x3.fill"
                        )
                    }

                    NavigationLink {
                        SupervisedModeView()
                    } label: {
                        card(
                            "home.card.supervised",
                            detail: "home.card.supervised_detail",
                            icon: "checkmark.shield"
                        )
                    }

                    NavigationLink {
                        SystemSettingsView()
                    } label: {
                        card(
                            "home.card.systemsettings",
                            detail: "home.card.systemsettings_detail",
                            icon: "text.bubble"
                        )
                    }

                    NavigationLink {
                        LaunchArtworkView()
                    } label: {
                        card(
                            "home.card.launchartwork",
                            detail: "home.card.launchartwork_detail",
                            icon: "photo.on.rectangle.angled"
                        )
                    }

                    NavigationLink {
                        WallpaperLabView(
                            onOpenSettings: onOpenSettings,
                            onOpenLogs: onOpenLogs
                        )
                    } label: {
                        card(
                            "home.card.wallpapers",
                            detail: "home.card.wallpapers_detail",
                            icon: "photo.on.rectangle.angled"
                        )
                    }
                } header: {
                    Text(language.text("home.section.device"))
                }

                Section {
                    NavigationLink {
                        PatchProjectsView(
                            onOpenSettings: onOpenSettings,
                            onOpenLogs: onOpenLogs
                        )
                    } label: {
                        card(
                            "home.card.patches",
                            detail: "home.card.patches_detail",
                            icon: "square.stack.3d.up.fill"
                        )
                    }

                    NavigationLink {
                        ROJ4HologramArmasView()
                    } label: {
                        card(
                            "Hologramas Armas",
                            detail: "Negro · Colores · Marihuana · Blanco · Rosado",
                            icon: "sparkles"
                        )
                    }

                    NavigationLink {
                        ROJ4HsView()
                    } label: {
                        card(
                            "Hs",
                            detail: "Hs pecho · Hs legit · Hs magic · Hs alto · Hs bajo",
                            icon: "scope"
                        )
                    }

                    NavigationLink {
                        RepositoryNewView(
                            onOpenSettings: onOpenSettings,
                            onOpenLogs: onOpenLogs
                        )
                    } label: {
                        card(
                            "home.card.market",
                            detail: "home.card.market_detail",
                            icon: "sparkles"
                        )
                    }

                    NavigationLink {
                        RepositorySourcesView(
                            onOpenSettings: onOpenSettings,
                            onOpenLogs: onOpenLogs
                        )
                    } label: {
                        card(
                            "home.card.sources",
                            detail: "home.card.sources_detail",
                            icon: "shippingbox.fill"
                        )
                    }
                } header: {
                    Text(language.text("home.section.apps"))
                }

                Section {
                    Button {
                        onSelectTab(.files)
                    } label: {
                        card(
                            "home.card.files",
                            detail: "home.card.files_detail",
                            icon: "folder.fill"
                        )
                    }
                    .buttonStyle(.plain)

                    Button {
                        onSelectTab(.search)
                    } label: {
                        card(
                            "home.card.search",
                            detail: "home.card.search_detail",
                            icon: "magnifyingglass"
                        )
                    }
                    .buttonStyle(.plain)

                    Button {
                        onSelectTab(.cleaner)
                    } label: {
                        card(
                            "home.card.cleaner",
                            detail: "home.card.cleaner_detail",
                            icon: "sparkles"
                        )
                    }
                    .buttonStyle(.plain)

                    NavigationLink {
                        NotificationSoundView()
                    } label: {
                        card(
                            "home.card.sounds",
                            detail: "home.card.sounds_detail",
                            icon: "speaker.wave.2.fill"
                        )
                    }

                    NavigationLink {
                        BackupCenterView()
                    } label: {
                        card(
                            "home.card.backups",
                            detail: "home.card.backups_detail",
                            icon: "externaldrive.fill"
                        )
                    }

                    NavigationLink {
                        WiFiShareView()
                    } label: {
                        card(
                            "home.card.wifishare",
                            detail: "home.card.wifishare_detail",
                            icon: "wifi"
                        )
                    }

                    NavigationLink {
                        AppSaveBackupView()
                    } label: {
                        card(
                            "home.card.savebackups",
                            detail: "home.card.savebackups_detail",
                            icon: "arrow.down.doc.fill"
                        )
                    }

                    NavigationLink {
                        FileReplaceView()
                    } label: {
                        card(
                            "home.card.filereplace",
                            detail: "home.card.filereplace_detail",
                            icon: "arrowshape.replace.forward.fill"
                        )
                    }

                    NavigationLink {
                        MigrationView()
                    } label: {
                        card(
                            "home.card.migration",
                            detail: "home.card.migration_detail",
                            icon: "arrow.left.arrow.right.square.fill"
                        )
                    }
                    .badge(taskCenter.pendingResumes.count)
                } header: {
                    Text(language.text("home.section.data"))
                }

                Section {
                    NavigationLink {
                        LogView()
                    } label: {
                        card(
                            "home.card.logs",
                            detail: "home.card.logs_detail",
                            icon: "apple.terminal.fill"
                        )
                    }

                    NavigationLink {
                        AcknowledgementsView()
                    } label: {
                        card(
                            "home.card.ack",
                            detail: "home.card.ack_detail",
                            icon: "heart.text.square.fill"
                        )
                    }

                    RespringButton()

                    Button(action: onOpenSettings) {
                        card(
                            "home.card.settings",
                            detail: "home.card.settings_detail",
                            icon: "gear"
                        )
                    }
                    .buttonStyle(.plain)
                } header: {
                    Text(language.text("home.section.about"))
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle(language.text("tab.features"))
            .navigationBarTitleDisplayMode(.inline)
            .opacity(entranceShown ? 1 : 0)
            .offset(y: entranceShown ? 0 : 10)
            .onAppear {
                guard !entranceShown, !reduceMotion else {
                    entranceShown = true
                    taskCenter.refreshPendingResumes()
                    return
                }
                withAnimation(.easeOut(duration: 0.3)) {
                    entranceShown = true
                }
                taskCenter.refreshPendingResumes()
            }
            .toolbar {
                AppUtilityToolbar(
                    language: language,
                    onOpenSettings: onOpenSettings,
                    onOpenLogs: onOpenLogs
                )
            }
        }
    }

    private func card(
        _ titleKey: String,
        detail: String,
        icon: String
    ) -> some View {
        HStack(spacing: 12) {
            AppRowIcon(systemName: icon)
            VStack(alignment: .leading, spacing: 2) {
                Text(language.text(titleKey))
                    .foregroundStyle(.primary)
                Text(language.text(detail))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 2)
    }

    private var appVersion: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "?"
    }

    private var appGroupText: String {
        SandboxAccess.appGroup ?? language.text("home.app_group_missing")
    }
}

/// Five owner-supplied weapon hologram alternatives, driven by verified catalog receipts.
struct ROJ4HologramArmasView: View {
    @StateObject private var store = ROJ4NormalMenuStore()

    private var hologramEntries: [ROJ4MenuEntry] {
        store.entries.filter { $0.group == "hologram" }.sorted { $0.slot < $1.slot }
    }

    var body: some View {
        ZStack {
            ROJ4Theme.background.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    VStack(alignment: .leading, spacing: 5) {
                        Text("PRÍVATE").font(.system(size: 25, weight: .bold))
                            .foregroundStyle(ROJ4Theme.patchAccent)
                        Text("HOLOGRAMAS ARMAS").font(.system(size: 12, weight: .bold))
                            .foregroundStyle(ROJ4Theme.secondaryText)
                    }
                    ForEach(hologramEntries) { entry in
                        HStack(spacing: 12) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(entry.title).font(.system(size: 15, weight: .semibold))
                                    .foregroundStyle(ROJ4Theme.text)
                                Text(store.activeIDs.contains(entry.id) ? "ACTIVO" : "INACTIVO")
                                    .font(.system(size: 9, weight: .bold))
                                    .foregroundStyle(ROJ4Theme.patchAccent)
                            }
                            Spacer()
                            if store.busyID == entry.id {
                                ProgressView().tint(ROJ4Theme.patchAccent)
                            } else {
                                Toggle(entry.title, isOn: Binding(
                                    get: { store.activeIDs.contains(entry.id) },
                                    set: { _ in store.toggle(entry) }
                                )).labelsHidden().tint(ROJ4Theme.patchAccent)
                            }
                        }
                        .padding(14)
                        .background(ROJ4Theme.patchControl, in: RoundedRectangle(cornerRadius: 13))
                        .overlay(RoundedRectangle(cornerRadius: 13)
                            .stroke(ROJ4Theme.patchAccent.opacity(0.45), lineWidth: 1))
                        .disabled(store.busyID != nil)
                    }
                    if let message = store.errorMessage {
                        Text(message).font(.footnote).foregroundStyle(.red)
                    }
                    Text("Solo puede estar activo un holograma de armas a la vez. El estado se muestra después de verificar la operación.")
                        .font(.footnote).foregroundStyle(ROJ4Theme.secondaryText)
                }
                .padding(16)
            }
        }
        .navigationTitle("Hologramas Armas")
        .navigationBarTitleDisplayMode(.inline)
        .task { _ = store.reload() }
    }
}


/// Five Hs alternatives using the same verified catalog receipts and apply/restore flow as weapon holograms.
struct ROJ4HsView: View {
    @StateObject private var store = ROJ4NormalMenuStore()

    private var hsEntries: [ROJ4MenuEntry] {
        store.entries.filter { $0.group == "aimbot" && ($0.section ?? "Hs") == "Hs" }
            .sorted { $0.slot < $1.slot }
    }

    private var hsAntennaEntries: [ROJ4MenuEntry] {
        store.entries.filter { $0.group == "aimbot" && $0.section == "Hs + Antena" }
            .sorted { $0.slot < $1.slot }
    }

    var body: some View {
        ZStack {
            ROJ4Theme.background.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    VStack(alignment: .leading, spacing: 5) {
                        Text("PRÍVATE").font(.system(size: 25, weight: .bold))
                            .foregroundStyle(ROJ4Theme.patchAccent)
                        Text("HS").font(.system(size: 12, weight: .bold))
                            .foregroundStyle(ROJ4Theme.secondaryText)
                    }
                    ForEach(hsEntries) { entry in
                        HStack(spacing: 12) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(entry.title).font(.system(size: 15, weight: .semibold))
                                    .foregroundStyle(ROJ4Theme.text)
                                Text(store.activeIDs.contains(entry.id) ? "ACTIVO" : "INACTIVO")
                                    .font(.system(size: 9, weight: .bold))
                                    .foregroundStyle(ROJ4Theme.patchAccent)
                            }
                            Spacer()
                            if store.busyID == entry.id {
                                ProgressView().tint(ROJ4Theme.patchAccent)
                            } else {
                                Toggle(entry.title, isOn: Binding(
                                    get: { store.activeIDs.contains(entry.id) },
                                    set: { _ in store.toggle(entry) }
                                )).labelsHidden().tint(ROJ4Theme.patchAccent)
                            }
                        }
                        .padding(14)
                        .background(ROJ4Theme.patchControl, in: RoundedRectangle(cornerRadius: 13))
                        .overlay(RoundedRectangle(cornerRadius: 13)
                            .stroke(ROJ4Theme.patchAccent.opacity(0.45), lineWidth: 1))
                        .disabled(store.busyID != nil)
                    }
                    Text("Hs + Antena").font(.system(size: 12, weight: .bold))
                        .foregroundStyle(ROJ4Theme.secondaryText)
                        .padding(.top, 8)
                    ForEach(hsAntennaEntries) { entry in
                        HStack(spacing: 12) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(entry.title).font(.system(size: 15, weight: .semibold))
                                    .foregroundStyle(ROJ4Theme.text)
                                Text(store.activeIDs.contains(entry.id) ? "ACTIVO" : "INACTIVO")
                                    .font(.system(size: 9, weight: .bold))
                                    .foregroundStyle(ROJ4Theme.patchAccent)
                            }
                            Spacer()
                            if store.busyID == entry.id {
                                ProgressView().tint(ROJ4Theme.patchAccent)
                            } else {
                                Toggle(entry.title, isOn: Binding(
                                    get: { store.activeIDs.contains(entry.id) },
                                    set: { _ in store.toggle(entry) }
                                )).labelsHidden().tint(ROJ4Theme.patchAccent)
                            }
                        }
                        .padding(14)
                        .background(ROJ4Theme.patchControl, in: RoundedRectangle(cornerRadius: 13))
                        .overlay(RoundedRectangle(cornerRadius: 13)
                            .stroke(ROJ4Theme.patchAccent.opacity(0.45), lineWidth: 1))
                        .disabled(store.busyID != nil)
                    }
                    if let message = store.errorMessage {
                        Text(message).font(.footnote).foregroundStyle(.red)
                    }
                    Text("Los Hs de ambas secciones modifican el mismo archivo de destino. Solo uno puede estar activo a la vez; al apagarlo se restaura la copia original.")
                        .font(.footnote).foregroundStyle(ROJ4Theme.secondaryText)
                }
                .padding(16)
            }
        }
        .navigationTitle("Hs")
        .navigationBarTitleDisplayMode(.inline)
        .task { _ = store.reload() }
    }
}
