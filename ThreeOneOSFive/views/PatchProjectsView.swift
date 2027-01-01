import SwiftUI
import UIKit
import UniformTypeIdentifiers

private enum PatchPackagePickerPolicy {
    static let packageType = UTType(filenameExtension: "3105") ?? .data
    static let allowedContentTypes: [UTType] = [packageType, .data]
    static let copiesSelectedDocument = true
}

struct PatchProjectsView: View {
    var footer: AnyView = AnyView(EmptyView())
    var salasOnly = false
    var partidasOnly = false
    @Environment(\.appLanguage) private var language
    @EnvironmentObject private var draftCoordinator: PatchDraftCoordinator
    @StateObject private var store = PatchProjectStore()
    @State private var showCreate = false
    @State private var showImporter = false
    @State private var searchText = ""
    @State private var workingPatchIDs: Set<UUID> = []
    @State private var pendingPatchStates: [UUID: Bool] = [:]
    @State private var toastMessage: String?
    @State private var patchResult: PatchResult?
    @State private var showAlternateHS = false

    private struct PatchResult: Identifiable {
        let id = UUID()
        let title: String
        let message: String
        let success: Bool
    }

    private var sectionItems: [PatchLibraryItem] {
        let partidas = ["Colores v1.3105", "Colores v2.3105", "Blanco v1.3105", "Marihuana v1.3105", "rosa v1.3105"]
        let standardHS = ["Hs alto.3105", "Hs Pecho.3105", "hs lados.3105", "Hs Cuello.3105", "Hs Magic.3105", "Hs legit.3105"]
        let alternateHS = ["hs precauci├│n.3105", "hs alto v2.3105", "Hs pecho-antena.3105", "Hs bajo-antena.3105"]
        // Partidas keeps its three empty assignment slots; its bundled patches remain
        // in the project but are not assigned to this category.
        if partidasOnly { return [] }
        if salasOnly { return [] }
        let selectedNames = showAlternateHS ? alternateHS : standardHS
        return selectedNames.compactMap { name in
            store.items.first { $0.packageURL.lastPathComponent == name }
        }
    }

    @AppStorage("WADE.ui.accent") private var accentIndex = 0
    private var wadeAccent: Color {
        WadePalette.colors[WadePalette.colors.indices.contains(accentIndex) ? accentIndex : 0].color
    }

    private func wadePatchDetail(_ item: PatchLibraryItem) -> String {
        switch item.packageURL.lastPathComponent {
        default: return "avatar"
        }
    }

    private var filteredItems: [PatchLibraryItem] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return store.items }
        return store.items.filter { item in
            if item.packageURL.lastPathComponent.localizedCaseInsensitiveContains(query) {
                return true
            }
            guard let project = item.project else { return false }
            return project.name.localizedCaseInsensitiveContains(query)
                || project.allBundleIdentifiers.contains {
                    $0.localizedCaseInsensitiveContains(query)
                }
                || project.directories.contains {
                    $0.relativePath.localizedCaseInsensitiveContains(query)
                }
                || project.rules.contains {
                    $0.relativePath.localizedCaseInsensitiveContains(query)
                        || $0.replacementFilename.localizedCaseInsensitiveContains(query)
                }
        }
    }

    init(footer: AnyView = AnyView(EmptyView()), salasOnly: Bool = false, partidasOnly: Bool = false) {
        self.footer = footer
        self.salasOnly = salasOnly
        self.partidasOnly = partidasOnly
#if targetEnvironment(simulator)
        _showCreate = State(
            initialValue: ProcessInfo.processInfo.arguments.contains("--simulate-patch-editor")
        )
#endif
    }

    var body: some View {
        Group {
            if salasOnly || partidasOnly {
                sectionContent
            } else {
                ScrollView { sectionContent }
            }
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .fullScreenCover(item: $patchResult) { result in
            ZStack {
                Color.black.opacity(0.55).ignoresSafeArea()
                VStack(spacing: 12) {
                    Image(systemName: result.success ? "checkmark" : "xmark")
                        .font(.system(size: 23, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 46, height: 46)
                        .background(result.success ? wadeAccent : Color(red: 0.72, green: 0.12, blue: 0.16), in: Circle())
                    Text(result.title).font(.headline)
                    Text(result.message).font(.subheadline).foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                    Button {
                        patchResult = nil
                    } label: {
                        Text("OK").font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(Color.primary.opacity(0.07), in: Capsule())
                    }
                    .buttonStyle(.plain)
                }
                .padding(20)
                .frame(maxWidth: 320)
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 24))
                .padding(.horizontal, 24)
            }
            .wadeTransparentPresentation()
        }
        .overlay {
            if !workingPatchIDs.isEmpty {
                ZStack {
                    Color.black.opacity(0.58).ignoresSafeArea()
                    VStack(spacing: 14) {
                        ProgressView().controlSize(.large).tint(wadeAccent)
                        Text(pendingPatchStates.values.first == true ? "Inyectando archivos…" : "Retirando patch…")
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundStyle(.primary)
                        Text("La operación está en curso. No cierres la aplicación.")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                        Text("Procesando archivos del patch")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(wadeAccent)
                    }
                    .padding(24)
                    .frame(maxWidth: 310)
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).stroke(Color.white.opacity(0.24), lineWidth: 1))
                    .shadow(color: .black.opacity(0.3), radius: 24, y: 12)
                    .padding(.horizontal, 28)
                }
                .transition(.opacity)
                .zIndex(20)
            }
        }
        .overlay(alignment: .top) {
            if let toastMessage {
                Text(toastMessage)
                    .font(.subheadline.weight(.semibold))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .frame(maxWidth: .infinity)
                    .background(Color.black.opacity(0.90), in: Capsule())
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
            }
        }
    }

    private var sectionContent: some View {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text(partidasOnly ? "PARTIDAS" : (salasOnly ? "FUNCIONES SALAS" : "FUNCIONES"))
                        .font(.system(size: 25, weight: .black, design: .rounded))
                    Spacer()
                    if !partidasOnly && !salasOnly {
                        Button {
                            withAnimation(.spring(response: 0.32, dampingFraction: 0.82)) {
                                showAlternateHS.toggle()
                            }
                        } label: {
                            Text("HS")
                                .font(.system(size: 10, weight: .heavy, design: .rounded))
                                .foregroundStyle(.white)
                                .frame(width: 30, height: 30)
                                .background(wadeAccent.opacity(0.9), in: Circle())
                                .overlay(Circle().stroke(Color.white.opacity(0.25), lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(showAlternateHS ? "Mostrar patches HS anteriores" : "Mostrar patches HS alternativos")
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)

                if sectionItems.isEmpty && !store.isBusy && !partidasOnly {
                    emptyState
                        .padding(.horizontal, 18)
                } else {
                    LazyVStack(spacing: 12) {
                        if partidasOnly {
                            ForEach(Array(["menu", "menu", "reset guest"].enumerated()), id: \.offset) { entry in
                                unassignedPartidaRow(entry.element)
                            }
                            Text("TEXTURAS")
                                .font(.system(size: 13, weight: .bold, design: .rounded))
                                .tracking(2.2)
                                .foregroundStyle(.secondary)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.top, 4)
                            ForEach(["textura silenciada", "textura 2", "textura 3", "textura 4", "textura 5"], id: \.self) { textureName in
                                unassignedTextureRow(textureName)
                            }
                        }
                        ForEach(sectionItems) { item in
                            itemRow(item)
                        }
                    }
                    .padding(.horizontal, 18)
                }
                footer
            }
            .padding(.bottom, 24)
    }

    // These three entries intentionally remain presentation-only until patches are assigned.
    private func unassignedPartidaRow(_ title: String) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 5) {
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.primary)
                Text("Sin patch asignado")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 8)
            WadeSwitch(isOn: .constant(false), accent: wadeAccent, label: title)
                .disabled(true)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, 16)
        .frame(maxWidth: .infinity)
        .frame(minHeight: 70)
        .background { PrivateChamferedCard(cut: 22).fill(.ultraThinMaterial) }
        .background { PrivateChamferedCard(cut: 22).fill(LinearGradient(colors: [wadeAccent.opacity(0.15), Color.white.opacity(0.035), wadeAccent.opacity(0.07)], startPoint: .topLeading, endPoint: .bottomTrailing)) }
        .clipShape(PrivateChamferedCard(cut: 22))
        .overlay(PrivateChamferedCard(cut: 22).stroke(Color.white.opacity(0.18), lineWidth: 1))
    }


    // Texture slots are intentionally unassigned until the user supplies the five packages.
    private func unassignedTextureRow(_ title: String) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 5) {
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.primary)
                Text("Sin patch asignado")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 8)
            WadeSwitch(isOn: .constant(false), accent: wadeAccent, label: title)
                .disabled(true)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, 16)
        .frame(maxWidth: .infinity)
        .frame(minHeight: 66)
        .background { PrivateChamferedCard(cut: 22).fill(.ultraThinMaterial) }
        .background { PrivateChamferedCard(cut: 22).fill(LinearGradient(colors: [wadeAccent.opacity(0.15), Color.white.opacity(0.035), wadeAccent.opacity(0.07)], startPoint: .topLeading, endPoint: .bottomTrailing)) }
        .clipShape(PrivateChamferedCard(cut: 22))
        .overlay(PrivateChamferedCard(cut: 22).stroke(Color.white.opacity(0.18), lineWidth: 1))
        .shadow(color: .black.opacity(0.035), radius: 7, y: 2)
    }

    @ViewBuilder
    private func itemRow(_ item: PatchLibraryItem) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 5) {
                Text(item.displayName)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                Text(partidasOnly ? "Patch" : wadePatchDetail(item))
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 8)
            WadeSwitch(isOn: Binding(
                get: { pendingPatchStates[item.id] ?? (DevicePatchService.latestReceipt(projectID: item.id) != nil) },
                set: { setPatchActive($0, for: item) }
            ), accent: wadeAccent, label: item.displayName)
            .disabled(item.isLocked || workingPatchIDs.contains(item.id) || store.isBusy)
            .accessibilityLabel(item.displayName)
            if workingPatchIDs.contains(item.id) {
                VStack(spacing: 2) {
                    ProgressView().controlSize(.small)
                    Text("Procesando…").font(.caption2)
                }
            }
        }
        .padding(.horizontal, 18)
        .frame(maxWidth: .infinity)
        .frame(minHeight: 82)
        .background { PrivateChamferedCard(cut: 24).fill(.ultraThinMaterial) }
        .background { PrivateChamferedCard(cut: 24).fill(LinearGradient(colors: [wadeAccent.opacity(0.16), Color.white.opacity(0.045), wadeAccent.opacity(0.08)], startPoint: .topLeading, endPoint: .bottomTrailing)) }
        .clipShape(PrivateChamferedCard(cut: 24))
        .overlay(PrivateChamferedCard(cut: 24).stroke(Color.white.opacity(0.19), lineWidth: 1))
        .shadow(color: wadeAccent.opacity(0.10), radius: 12, y: 5)
        .contentShape(PrivateChamferedCard(cut: 24))
    }

    private func setPatchActive(_ shouldActivate: Bool, for item: PatchLibraryItem) {
        guard !item.isLocked, !workingPatchIDs.contains(item.id) else { return }
        pendingPatchStates[item.id] = shouldActivate
        workingPatchIDs.insert(item.id)

        Task.detached(priority: .userInitiated) {
            do {
                if shouldActivate {
                    guard let baseProject = item.project else {
                        throw PatchPackageError.invalidProject
                    }
                    // Do not load editable workspaces when activating a bundled patch.
                    let project = baseProject
                    _ = try DevicePatchService.apply(project: project)
                } else {
                    guard let receipt = DevicePatchService.latestReceipt(projectID: item.id) else {
                        throw PatchPackageError.restoreFailed
                    }
                    try DevicePatchService.restore(receipt: receipt)
                }

                await MainActor.run {
                    store.reload()
                    workingPatchIDs.remove(item.id)
                    pendingPatchStates.removeValue(forKey: item.id)
                    patchResult = PatchResult(
                        title: shouldActivate ? "¡Patch activado correctamente!" : "¡Patch desactivado correctamente!",
                        message: shouldActivate ? "\(item.displayName) se ha aplicado correctamente." : "\(item.displayName) se ha retirado correctamente.",
                        success: true
                    )
                }
            } catch let error as PatchPackageError {
                await MainActor.run {
                    store.reload()
                    workingPatchIDs.remove(item.id)
                    pendingPatchStates.removeValue(forKey: item.id)
                    let reason = error.localizationArgument.map {
                        language.text(error.localizationKey, $0)
                    } ?? language.text(error.localizationKey)
                    let message = shouldActivate
                        ? "El patch no se pudo aplicar correctamente (\(reason))"
                        : "El patch no se pudo desactivar correctamente (\(reason))"
                    patchResult = PatchResult(title: "No se pudo completar", message: message, success: false)
                }
            } catch {
                await MainActor.run {
                    store.reload()
                    workingPatchIDs.remove(item.id)
                    pendingPatchStates.removeValue(forKey: item.id)
                    let reason = error.localizedDescription
                    let message = shouldActivate
                        ? "El patch no se pudo aplicar correctamente (\(reason))"
                        : "El patch no se pudo desactivar correctamente (\(reason))"
                    patchResult = PatchResult(title: "No se pudo completar", message: message, success: false)
                }
            }
        }
    }

    private func showPatchToast(_ message: String) {
        withAnimation(.spring(response: 0.32, dampingFraction: 0.82)) {
            toastMessage = message
        }
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 2_800_000_000)
            guard toastMessage == message else { return }
            withAnimation(.easeOut(duration: 0.22)) {
                toastMessage = nil
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "shippingbox")
                .font(.system(size: AppTheme.emptyIconSize, weight: .light))
                .foregroundStyle(AppTheme.accent)
            Text("No hay patches instalados")
                .font(.headline)
            Text("Los patches disponibles aparecerán aquí.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 64)
    }

    private var searchEmptyState: some View {
        VStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: AppTheme.emptyIconSize, weight: .light))
                .foregroundStyle(.secondary)
            Text(language.text("patch.search_empty"))
                .font(.headline)
            Text(language.text("patch.search_empty_message"))
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 64)
    }
}

private struct PatchProjectRow: View {
    let item: PatchLibraryItem
    let language: AppLanguage

    var body: some View {
        HStack(spacing: 12) {
            AppRowIcon(systemName: item.isLocked ? "lock.doc.fill" : "shippingbox.fill")
            VStack(alignment: .leading, spacing: 3) {
                Text(item.displayName)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(.primary)
                Text(item.isLocked
                     ? language.text("patch.tap_to_unlock")
                     : language.text(
                        item.summary.schemaVersion >= 2 ? "patch.workspace_items_count" : "patch.rules_count",
                        Int64((item.project?.rules.count ?? 0) + (item.project?.directories.count ?? 0))
                     ))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            if item.summary.isPasswordProtected {
                Image(systemName: "key.fill")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .accessibilityLabel(language.text("patch.password_protected"))
            }
        }
        .padding(.vertical, 4)
    }
}

private struct PatchUnlockView: View {
    @Environment(\.appLanguage) private var language
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var store: PatchProjectStore
    @State private var password = ""

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    SecureField(language.text("patch.password"), text: $password)
                        .textContentType(.password)
                        .submitLabel(.done)
                        .onSubmit(unlock)
                        .onChange(of: password) { _ in
                            store.clearUnlockError()
                        }
                    if let errorKey = store.unlockErrorKey {
                        Text(language.text(errorKey))
                            .font(.footnote)
                            .foregroundStyle(.primary)
                    }
                } footer: {
                    Text(language.text("patch.password_once_message"))
                }
            }
            .navigationTitle(language.text("patch.unlock"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(language.text("common.cancel")) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(language.text("patch.unlock"), action: unlock)
                        .disabled(password.isEmpty || store.isBusy)
                }
            }
        }
    }

    private func unlock() {
        guard !password.isEmpty else { return }
        store.unlock(password: password)
    }
}

private struct PatchProjectDetailView: View {
    @Environment(\.appLanguage) private var language
    @ObservedObject var store: PatchProjectStore
    let projectID: UUID
    @State private var showEditor = false
    @State private var editingRule: PatchRule?
    @State private var showApplyConfirmation = false
    @State private var showRestoreConfirmation = false
    @State private var isWorking = false
    @State private var actionAlert: PatchStoreAlert?
    @State private var shareRequest: PatchShareRequest?

    private var item: PatchLibraryItem? {
        store.items.first(where: { $0.id == projectID })
    }

    private var receipt: PatchTransactionReceipt? {
        DevicePatchService.latestReceipt(projectID: projectID)
    }

    private var isWorkspaceProject: Bool {
        (item?.summary.schemaVersion ?? 1) >= 2
    }

    var body: some View {
        List {
            if let item, let project = item.project {
                if isWorkspaceProject {
                    Section {
                        ForEach(project.allBundleIdentifiers, id: \.self) { bundleID in
                            Label {
                                Text(bundleID)
                                    .font(.subheadline.monospaced())
                            } icon: {
                                Image(systemName: "app.dashed")
                                    .foregroundStyle(AppTheme.accent)
                            }
                        }
                        LabeledContent(language.text("patch.files")) {
                            Text("\(project.rules.count)")
                        }
                        LabeledContent(language.text("patch.folders")) {
                            Text("\(project.directories.count)")
                        }
                        if let workspaceURL = item.workspaceURL {
                            NavigationLink {
                                FileBrowserView(
                                    containerPath: workspaceURL.path,
                                    title: project.name,
                                    bundleID: nil
                                )
                            } label: {
                                Label(
                                    language.text("patch.open_workspace"),
                                    systemImage: "folder"
                                )
                            }
                        }
                    } header: {
                        Text(language.text("patch.workspace"))
                    } footer: {
                        Text(language.text("patch.workspace_detail_footer"))
                    }
                } else {
                    Section {
                        ForEach(project.rules) { rule in
                            Button {
                                editingRule = rule
                            } label: {
                                HStack(spacing: 10) {
                                    ruleSummary(rule)
                                    Spacer(minLength: 8)
                                    Image(systemName: "chevron.right")
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(.tertiary)
                                }
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .accessibilityHint(language.text("patch.edit_rule_hint"))
                        }
                    } header: {
                        Text(language.text("patch.rules"))
                    } footer: {
                        Text(language.text("patch.legacy_footer"))
                    }
                }

                Section(language.text("patch.password")) {
                    HStack(spacing: 12) {
                        Image(systemName: item.summary.isPasswordProtected ? "lock.fill" : "lock.open")
                            .foregroundStyle(AppTheme.accent)
                            .frame(width: 24)
                        Text(language.text(item.summary.isPasswordProtected
                            ? "patch.password_locked"
                            : "patch.no_password"))
                            .font(.subheadline)
                    }
                }

                Section {
                    Button {
                        showApplyConfirmation = true
                    } label: {
                        actionLabel("patch.apply", systemImage: "checkmark.shield.fill")
                    }
                    .disabled(isWorking)

                    if receipt != nil {
                        Button(role: .destructive) {
                            showRestoreConfirmation = true
                        } label: {
                            actionLabel("patch.restore", systemImage: "arrow.uturn.backward.circle")
                        }
                        .disabled(isWorking)
                    }

                    Button(action: prepareExport) {
                        actionLabel("patch.export", systemImage: "square.and.arrow.up")
                    }
                    .disabled(isWorking)
                } footer: {
                    Text(language.text("patch.apply_footer"))
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle(item?.project?.name ?? language.text("patch.title"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                if isWorking {
                    ProgressView()
                } else if !isWorkspaceProject {
                    Button(language.text("patch.edit")) { showEditor = true }
                        .disabled(item?.project == nil)
                }
            }
        }
        .sheet(isPresented: $showEditor) {
            if let item, let project = item.project {
                PatchProjectEditorView(
                    existingProject: project,
                    passwordIsProtected: item.summary.isPasswordProtected
                ) { updatedProject, _ in
                    store.update(project: updatedProject)
                }
            }
        }
        .sheet(item: $editingRule) { rule in
            PatchRuleEditorView(rule: rule) { updatedRule in
                updateRule(updatedRule)
            }
        }
        .confirmationDialog(
            language.text("patch.apply_confirm_title"),
            isPresented: $showApplyConfirmation,
            titleVisibility: .visible
        ) {
            Button(language.text("patch.apply")) { apply() }
            Button(language.text("common.cancel"), role: .cancel) {}
        } message: {
            Text(language.text("patch.apply_confirm_message"))
        }
        .confirmationDialog(
            language.text("patch.restore_confirm_title"),
            isPresented: $showRestoreConfirmation,
            titleVisibility: .visible
        ) {
            Button(language.text("patch.restore"), role: .destructive) { restore() }
            Button(language.text("common.cancel"), role: .cancel) {}
        }
        .alert(item: $actionAlert) { alert in
            Alert(
                title: Text(language.text(alert.titleKey)),
                message: Text(alert.message(language: language)),
                dismissButton: .default(Text(language.text("common.ok")))
            )
        }
        .sheet(item: $shareRequest) { request in
            PatchActivityView(items: [request.url])
                .ignoresSafeArea()
        }
    }

    private func actionLabel(_ key: String, systemImage: String) -> some View {
        Label(language.text(key), systemImage: systemImage)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func ruleSummary(_ rule: PatchRule) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(rule.bundleID)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.primary)
            Text(rule.relativePath)
                .font(.caption.monospaced())
                .foregroundStyle(.secondary)
                .lineLimit(2)
            Label(rule.replacementFilename, systemImage: "arrow.triangle.2.circlepath")
                .font(.caption)
                .foregroundStyle(AppTheme.accent)
        }
        .padding(.vertical, 3)
    }

    private func updateRule(_ updatedRule: PatchRule) {
        guard var project = item?.project,
              let index = project.rules.firstIndex(where: { $0.id == updatedRule.id }) else {
            return
        }
        project.rules[index] = updatedRule
        project.updatedAt = Date()
        do {
            try PatchPackageCodec.validate(project)
            store.update(project: project)
        } catch let error as PatchPackageError {
            actionAlert = PatchStoreAlert(
                titleKey: "common.failed",
                messageKey: error.localizationKey,
                messageArgument: error.localizationArgument
            )
        } catch {
            actionAlert = PatchStoreAlert(
                titleKey: "common.failed",
                messageKey: "patch.error.invalid_project"
            )
        }
    }

    private func apply() {
        guard let item, let baseProject = item.project else { return }
        isWorking = true
        Task.detached(priority: .userInitiated) {
            do {
                let project = item.summary.schemaVersion >= 2
                    ? try PatchProjectLibrary.synchronizeWorkspace(item: item)
                    : baseProject
                _ = try DevicePatchService.apply(project: project)
                await MainActor.run {
                    store.reload()
                    isWorking = false
                    actionAlert = PatchStoreAlert(titleKey: "common.done", messageKey: "patch.applied_message")
                }
            } catch let error as PatchPackageError {
                await MainActor.run {
                    isWorking = false
                    actionAlert = PatchStoreAlert(
                        titleKey: "common.failed",
                        messageKey: error.localizationKey,
                        messageArgument: error.localizationArgument
                    )
                }
            } catch {
                await MainActor.run {
                    isWorking = false
                    actionAlert = PatchStoreAlert(titleKey: "common.failed", messageKey: "patch.error.apply")
                }
            }
        }
    }

    private func prepareExport() {
        guard let item else { return }
        isWorking = true
        Task.detached(priority: .userInitiated) {
            do {
                if item.summary.schemaVersion >= 2 {
                    _ = try PatchProjectLibrary.synchronizeWorkspace(item: item)
                }
                await MainActor.run {
                    store.reload()
                    isWorking = false
                    shareRequest = PatchShareRequest(url: item.packageURL)
                }
            } catch let error as PatchPackageError {
                await MainActor.run {
                    isWorking = false
                    actionAlert = PatchStoreAlert(
                        titleKey: "common.failed",
                        messageKey: error.localizationKey,
                        messageArgument: error.localizationArgument
                    )
                }
            } catch {
                await MainActor.run {
                    isWorking = false
                    actionAlert = PatchStoreAlert(
                        titleKey: "common.failed",
                        messageKey: "patch.error.invalid_project"
                    )
                }
            }
        }
    }

    private func restore() {
        guard let receipt else { return }
        isWorking = true
        Task.detached(priority: .userInitiated) {
            do {
                try DevicePatchService.restore(receipt: receipt)
                await MainActor.run {
                    isWorking = false
                    actionAlert = PatchStoreAlert(titleKey: "common.done", messageKey: "patch.restored_message")
                }
            } catch let error as PatchPackageError {
                await MainActor.run {
                    isWorking = false
                    actionAlert = PatchStoreAlert(
                        titleKey: "common.failed",
                        messageKey: error.localizationKey,
                        messageArgument: error.localizationArgument
                    )
                }
            } catch {
                await MainActor.run {
                    isWorking = false
                    actionAlert = PatchStoreAlert(titleKey: "common.failed", messageKey: "patch.error.restore")
                }
            }
        }
    }
}

private struct PatchShareRequest: Identifiable {
    let id = UUID()
    let url: URL
}

private struct PatchActivityView: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(
        _ uiViewController: UIActivityViewController,
        context: Context
    ) {}
}

private extension View {
    @ViewBuilder
    func wadeTransparentPresentation() -> some View {
        if #available(iOS 16.4, *) {
            self.presentationBackground(.clear)
        } else {
            self
        }
    }
}
