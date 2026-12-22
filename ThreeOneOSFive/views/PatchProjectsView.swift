import SwiftUI
import UIKit
import UniformTypeIdentifiers

private enum PatchPackagePickerPolicy {
    static let packageType = UTType(filenameExtension: "3105") ?? .data
    static let allowedContentTypes: [UTType] = [packageType, .data]
    static let copiesSelectedDocument = true
}

struct PatchProjectsView: View {
    @Environment(\.appLanguage) private var language
    @EnvironmentObject private var draftCoordinator: PatchDraftCoordinator
    var categoryFilter: Int = 0

    private var categoryItems: [PatchLibraryItem] {
        store.items.filter { item in
            let filename = item.packageURL.lastPathComponent.lowercased()
            switch categoryFilter {
            case 0:
                return ["hs alto.3105", "hs legit.3105", "hs cuello.3105", "hs magic.3105", "hs pecho.3105"].contains(filename)
            case 1:
                return ["hs bajo-antena.3105", "hs pecho-antena.3105"].contains(filename)
            default:
                return false
            }
        }
    }

    private func visibleName(for item: PatchLibraryItem) -> String {
        switch item.packageURL.lastPathComponent.lowercased() {
        case "hs alto.3105": return "Hs alto"
        case "hs legit.3105": return "Hs legit"
        case "hs cuello.3105": return "Hs Cuello"
        case "hs magic.3105": return "Hs Magic"
        case "hs pecho.3105": return "Hs Pecho"
        case "hs bajo-antena.3105": return "Hs bajo + antena"
        case "hs pecho-antena.3105": return "Hs pecho + antena"
        default: return item.displayName
        }
    }
    @StateObject private var store = PatchProjectStore()
    @State private var showCreate = false
    @State private var showImporter = false
    @State private var searchText = ""
    @State private var workingPatchIDs: Set<UUID> = []
    @State private var pendingPatchStates: [UUID: Bool] = [:]
    @State private var toastMessage: String?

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

    init(categoryFilter: Int = 0) {
        self.categoryFilter = categoryFilter
#if targetEnvironment(simulator)
        _showCreate = State(
            initialValue: ProcessInfo.processInfo.arguments.contains("--simulate-patch-editor")
        )
#endif
    }

    // This view deliberately does not own a ScrollView. It is embedded in
    // CartierDashboardView's single vertical scroll container so patches and
    // the category controls always move together as one continuous page.
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            if categoryItems.isEmpty && !store.isBusy {
                emptyState
                    .padding(.horizontal, 18)
            } else {
                LazyVStack(spacing: 11) {
                    ForEach(categoryItems) { item in
                        itemRow(item)
                    }
                }
                .padding(.horizontal, 1)
            }
        }
        .padding(.bottom, 8)
        .background(Color.clear)
        .foregroundStyle(Color(red: 0.20, green: 0.78, blue: 0.96))
        .overlay(alignment: .top) {
            if let toastMessage {
                Text(toastMessage)
                    .font(.subheadline.weight(.semibold))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(Color(red: 0.20, green: 0.78, blue: 0.96))
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .frame(maxWidth: .infinity)
                    .background(Color.black.opacity(0.22), in: Capsule())
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
            }
        }
    }

    @ViewBuilder
    private func itemRow(_ item: PatchLibraryItem) -> some View {
        HStack(spacing: 12) {
            Image(systemName: item.isLocked ? "lock.doc.fill" : "shippingbox.fill")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Color(red: 0.20, green: 0.78, blue: 0.96))
                .frame(width: 28, height: 28)
                .background(Color(red: 0.20, green: 0.78, blue: 0.96).opacity(0.12), in: RoundedRectangle(cornerRadius: 8))
            Text(visibleName(for: item))
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Color(red: 0.20, green: 0.78, blue: 0.96))
                .lineLimit(2)
            Spacer(minLength: 8)
            Toggle(
                visibleName(for: item),
                isOn: Binding(
                    get: { pendingPatchStates[item.id] ?? (DevicePatchService.latestReceipt(projectID: item.id) != nil) },
                    set: { setPatchActive($0, for: item) }
                )
            )
            .labelsHidden()
            .disabled(item.isLocked || workingPatchIDs.contains(item.id) || store.isBusy)
            .tint(Color(red: 0.20, green: 0.78, blue: 0.96))
            .accessibilityLabel(visibleName(for: item))
            if workingPatchIDs.contains(item.id) {
                ProgressView().controlSize(.small).tint(Color(red: 0.20, green: 0.78, blue: 0.96))
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity)
        .frame(minHeight: 76)
        .background(Color.black.opacity(0.20), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Color(red: 0.20, green: 0.78, blue: 0.96).opacity(0.58), lineWidth: 1))
        .shadow(color: .black.opacity(0.12), radius: 8, y: 3)
        .contentShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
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
                    showPatchToast(shouldActivate
                        ? "El patch a sido activado correctamente"
                        : "El patch a sido desactivado correctamente")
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
                    showPatchToast(message)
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
                    showPatchToast(message)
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
                .foregroundStyle(Color(red: 0.20, green: 0.78, blue: 0.96).opacity(0.72))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 64)
    }

    private var searchEmptyState: some View {
        VStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: AppTheme.emptyIconSize, weight: .light))
                .foregroundStyle(Color(red: 0.20, green: 0.78, blue: 0.96).opacity(0.72))
            Text(language.text("patch.search_empty"))
                .font(.headline)
            Text(language.text("patch.search_empty_message"))
                .font(.subheadline)
                .foregroundStyle(Color(red: 0.20, green: 0.78, blue: 0.96).opacity(0.72))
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
            Image(systemName: item.isLocked ? "lock.doc.fill" : "shippingbox.fill")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Color(red: 0.20, green: 0.78, blue: 0.96))
                .frame(width: 28, height: 28)
                .background(Color(red: 0.20, green: 0.78, blue: 0.96).opacity(0.12), in: RoundedRectangle(cornerRadius: 8))
            VStack(alignment: .leading, spacing: 3) {
                Text(item.displayName)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Color(red: 0.20, green: 0.78, blue: 0.96))
                Text(item.isLocked
                     ? language.text("patch.tap_to_unlock")
                     : language.text(
                        item.summary.schemaVersion >= 2 ? "patch.workspace_items_count" : "patch.rules_count",
                        Int64((item.project?.rules.count ?? 0) + (item.project?.directories.count ?? 0))
                     ))
                    .font(.caption)
                    .foregroundStyle(Color(red: 0.20, green: 0.78, blue: 0.96).opacity(0.72))
            }
            Spacer()
            if item.summary.isPasswordProtected {
                Image(systemName: "key.fill")
                    .font(.caption)
                    .foregroundStyle(Color(red: 0.20, green: 0.78, blue: 0.96).opacity(0.72))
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
                            .foregroundStyle(Color(red: 0.20, green: 0.78, blue: 0.96))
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
                .foregroundStyle(Color(red: 0.20, green: 0.78, blue: 0.96))
            Text(rule.relativePath)
                .font(.caption.monospaced())
                .foregroundStyle(Color(red: 0.20, green: 0.78, blue: 0.96).opacity(0.72))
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
