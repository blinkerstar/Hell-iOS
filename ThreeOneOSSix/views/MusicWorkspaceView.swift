import SwiftUI
import UIKit
import AppIntents

struct MusicWorkspaceView: View {
    @EnvironmentObject private var session: PantherSession
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var patchStore: PatchProjectStore
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var menu = ROJ4NormalMenuStore()
    @State private var selectedSection = "home"
    @State private var showSettings = false
    @StateObject private var scanCoordinator = ScanCoordinator()
    @State private var showTools = false
    @State private var showUnlock = false
    @State private var showOffline = false
    @State private var message: String?
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            ROJ4Theme.background.ignoresSafeArea()
            // Keep selection drafts mounted while moving between the four tabs.
            patchContent
                .opacity(selectedSection == "patches" ? 1 : 0)
                .allowsHitTesting(selectedSection == "patches")
                .accessibilityHidden(selectedSection != "patches")
            if selectedSection == "home" { homeContent }
            if selectedSection == "cleaner" {
                CleanerView(onOpenSettings: { showSettings = true })
                    .environmentObject(scanCoordinator)
            }
            if selectedSection == "intel" { intelContent }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { bottomNavigation }
        .sheet(isPresented: $showSettings) { MusicSettingsView() }
        .sheet(isPresented: $scanCoordinator.isPresented) {
            ScanProgressSheet().environmentObject(scanCoordinator)
        }
        .tint(ROJ4Theme.patchAccent)
        .preferredColorScheme(.dark)
    }

    private var studioHeader: some View {
        HStack(spacing: 12) {
            Image(systemName: "scope").font(.title2).foregroundStyle(ROJ4Theme.patchAccent)
                .frame(width: 46, height: 46).background(ROJ4Theme.patchControl, in: Circle())
            VStack(alignment: .leading, spacing: 4) {
                Text("SENSI ROJAS").font(.system(size: 23, weight: .heavy))
                Text("FREE FIRE · CONTROL DE PARCHES")
                    .font(.system(size: 8, weight: .bold)).tracking(1.5).foregroundStyle(ROJ4Theme.secondaryText)
            }
            Spacer(minLength: 0)

        }.foregroundStyle(.white)
    }

    private var compatible: Bool {
        let v = AppInfo.versionTuple
        return ExploitSupportPolicy.isSupported(major: v.major, minor: v.minor, patch: v.patch,
            build: AppInfo.osBuild, isA10: DeviceCPU.isA10)
    }

    private var thermalState: String {
        switch ProcessInfo.processInfo.thermalState {
        case .nominal: return "Nominal"
        case .fair: return "Moderado"
        case .serious: return "Elevado"
        case .critical: return "Crítico"
        @unknown default: return "Desconocido"
        }
    }

    private var homeContent: some View {
        ScrollView {
            VStack(spacing: 18) {
                studioHeader
                VStack(spacing: 0) {
                    HStack {
                        Label("CONTROL DE PARCHES", systemImage: "circle.fill").font(.system(size: 10, weight: .bold))
                        Spacer()
                        Text("SENSI ROJAS").font(.system(size: 10, weight: .heavy)).foregroundStyle(ROJ4Theme.patchAccent)
                    }.padding(16)
                    Image("ROJ4HomeCharacter").resizable().scaledToFit()
                        .accessibilityLabel("Personaje sobre plataforma azul, sin letras detrás")
                    HStack {
                        Label("\(menu.activeIDs.count) / \(menu.entries.count)", systemImage: "scope")
                        Spacer()
                        Label(compatible ? "Compatible" : "No compatible", systemImage: compatible ? "checkmark.seal.fill" : "exclamationmark.triangle")
                    }.font(.system(size: 11, weight: .bold)).foregroundStyle(ROJ4Theme.patchAccent).padding(14)
                }.background(ROJ4Theme.patchPanel, in: RoundedRectangle(cornerRadius: 22))
                    .overlay(RoundedRectangle(cornerRadius: 22).stroke(ROJ4Theme.patchAccent.opacity(0.35)))
                VStack(alignment: .leading, spacing: 14) {
                    Text("ESTADO DEL SISTEMA").font(.system(size: 20, weight: .heavy))
                    Text("SALUD DEL DISPOSITIVO").font(.system(size: 9, weight: .bold)).tracking(2).foregroundStyle(ROJ4Theme.patchAccent)
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                        systemTile("Modelo de hardware", value: AppInfo.machineName, symbol: "iphone")
                        systemTile("Versión de iOS", value: "iOS \(AppInfo.osVersion) (\(AppInfo.osBuild))", symbol: "gearshape.2")
                        systemTile("TÉRMICO", value: thermalState, symbol: "thermometer.medium")
                        systemTile("Compatibilidad", value: compatible ? "Compatible" : "No compatible", symbol: "checkmark.shield")
                    }
                }.padding(16).background(ROJ4Theme.patchPanel, in: RoundedRectangle(cornerRadius: 22))
                    .overlay(RoundedRectangle(cornerRadius: 22).stroke(ROJ4Theme.patchAccent.opacity(0.3)))
            }.padding(14).frame(maxWidth: 580).frame(maxWidth: .infinity)
        }.background(ROJ4Theme.background).foregroundStyle(.white)
    }

    private func systemTile(_ title: String, value: String, symbol: String) -> some View {
        VStack(alignment: .leading, spacing: 20) {
            Label(title, systemImage: symbol).font(.system(size: 10, weight: .medium)).foregroundStyle(ROJ4Theme.secondaryText)
            Text(value).font(.system(size: 15, weight: .semibold)).lineLimit(2).minimumScaleFactor(0.75)
                .frame(maxWidth: .infinity, alignment: .leading)
        }.padding(14).frame(maxWidth: .infinity, minHeight: 116, alignment: .leading)
            .background(ROJ4Theme.background, in: RoundedRectangle(cornerRadius: 16))
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(ROJ4Theme.patchAccent.opacity(0.18)))
    }

    private var intelContent: some View {
        ScrollView {
            VStack(spacing: 22) {
                studioHeader
                VStack(alignment: .leading, spacing: 24) {
                    HStack(spacing: 14) {
                        Image(systemName: "apple.logo").font(.largeTitle).frame(width: 62, height: 62)
                            .background(ROJ4Theme.background, in: Circle())
                            .overlay(Circle().stroke(ROJ4Theme.patchAccent))
                        VStack(alignment: .leading, spacing: 5) {
                            Text("SENSI ROJAS").font(.title2.bold())
                            Text("Acceso libre · Modo invitado").font(.subheadline).foregroundStyle(ROJ4Theme.secondaryText)
                        }
                        Spacer(minLength: 0)
                        Image(systemName: "checkmark.seal.fill").foregroundStyle(ROJ4Theme.online)
                    }
                    Divider()
                    licenseRow("Acceso", value: "Libre, sin key", symbol: "lock.open.fill", copyable: false)
                    licenseRow("Usuario", value: "Invitado", symbol: "person.fill", copyable: false)
                }.padding(20).background(ROJ4Theme.patchPanel, in: RoundedRectangle(cornerRadius: 24))
                    .overlay(RoundedRectangle(cornerRadius: 24).stroke(ROJ4Theme.patchAccent.opacity(0.3)))

            }.padding(14).frame(maxWidth: 580).frame(maxWidth: .infinity)
        }.background(ROJ4Theme.background).foregroundStyle(.white)
    }

    private func licenseRow(_ title: String, value: String, symbol: String, copyable: Bool) -> some View {
        HStack(spacing: 10) {
            Image(systemName: symbol).frame(width: 22).foregroundStyle(ROJ4Theme.patchAccent)
            Text(title).font(.system(size: 13)).foregroundStyle(ROJ4Theme.secondaryText)
            Spacer(minLength: 4)
            Text(value).font(.system(size: 12, weight: .medium, design: .monospaced))
                .multilineTextAlignment(.trailing).textSelection(.enabled).privacySensitive()
            if copyable {
                Button { UIPasteboard.general.string = value } label: {
                    Image(systemName: "doc.on.doc").frame(width: 32, height: 44)
                }.accessibilityLabel("Copiar " + title)
            }
        }
    }

    private var bottomNavigation: some View {
        HStack(spacing: 2) {
            navigationItem("Inicio", symbol: "house.fill", section: "home")
            navigationItem("Parches", symbol: "square.grid.2x2.fill", section: "patches")
            navigationItem("Limpieza", symbol: "sparkles", section: "cleaner")
            navigationItem("Intel", symbol: "person.crop.square.fill", section: "intel")
        }
        .padding(6)
        .background(Color(white: 0.065), in: Capsule())
        .overlay(Capsule().stroke(Color.white.opacity(0.10), lineWidth: 1))
        .padding(.horizontal, 12).padding(.vertical, 8)
        .background(Color.black)
    }

    private func navigationItem(_ title: String, symbol: String, section: String) -> some View {
        let selected = selectedSection == section
        return Button { selectedSection = section } label: {
            VStack(spacing: 6) {
                Image(systemName: symbol).font(.system(size: 20, weight: .semibold))
                Text(title).font(.system(size: 10, weight: .semibold)).lineLimit(1)
            }
            .frame(maxWidth: .infinity, minHeight: 48)
            .foregroundStyle(selected ? ROJ4Theme.patchAccent : Color.white)
            .background(selected ? Color.white.opacity(0.08) : Color.clear, in: Capsule())
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    // Display labels only: keep catalog codes, IDs, receipts and package hashes unchanged.
    private func patchTitle(code: String, fallback: String) -> String {
        switch code {
        case "HEAD": return "CABEZA"
        case "NECK": return "CUELLO"
        case "CHEST": return "PECHO"
        case "DRAG": return "ARRASTRE"
        case "BALAS_MAGICAS": return "BALAS MÁGICAS"
        default: return fallback
        }
    }

    private func patchSymbol(code: String) -> String {
        switch code {
        case "HEAD": return "scope"
        case "NECK": return "person.fill"
        case "CHEST": return "lungs.fill"
        case "DRAG": return "arrow.up.to.line"
        case "BALAS_MAGICAS": return "gearshape.fill"
        default: return "scope"
        }
    }

    private var patchContent: some View {
        VStack(spacing: 0) {
            HStack {
                if appState.needsUnlock {
                    Button("Desbloquear acceso") { showUnlock = true }
                }
                Button("Paquetes incluidos") { showOffline = true }
                Spacer(minLength: 4)
                if session.role == "admin" {
                    Button("Herramientas 3106") { showTools = true }
                }
            }
            .font(.caption.bold()).buttonStyle(.bordered).tint(.cyan)
            .padding(.horizontal, 12).padding(.top, 4)
            ROJ4PatchMenu(
                actions: menu.entries.filter {
                    $0.group == "aimbot" && AppleTVProductConfiguration.aimbotCodes.contains($0.code)
                }.map { entry in
                    ROJ4MenuAction(id: entry.slot, code: entry.code, title: patchTitle(code: entry.code, fallback: entry.title),
                        symbol: patchSymbol(code: entry.code), isActive: menu.activeIDs.contains(entry.id), isBusy: menu.busyID == entry.id)
                },
                holograms: menu.entries.filter { $0.group == "hologram" }.map { entry in
                    ROJ4HologramChoice(id: entry.code, title: entry.title,
                        imageAsset: entry.imageAsset ?? "ROJ4HologramArmaAzul",
                        isActive: menu.activeIDs.contains(entry.id), isBusy: menu.busyID == entry.id)
                },
                storeWorking: menu.busyID != nil,
                saveConfiguration: { try AppleTVProductConfiguration.save($0) },
                clearConfiguration: { AppleTVProductConfiguration.clear() },
                activateConfiguration: {
                    defer { menu.refresh() }
                    try await AppleTVProductController.shared.activate()
                },
                deactivateAll: {
                    defer { menu.refresh() }
                    try await AppleTVProductController.shared.deactivate()
                }
            )
        }
        .background(Color.black).preferredColorScheme(.dark)
        .fullScreenCover(isPresented: $showTools, onDismiss: { menu.refresh(); patchStore.reload() }) {
            VStack(spacing: 0) {
                HStack {
                    Button("Volver a SENSI ROJAS") { showTools = false }
                    Spacer()
                }.padding()
                ContentView()
            }
        }
        .sheet(isPresented: $showUnlock) { NavigationStack { UnlockView() } }
        .sheet(isPresented: $showOffline, onDismiss: { menu.refresh(); patchStore.reload() }) { MusicOfflinePackagesView() }
        .alert("SENSI ROJAS", isPresented: Binding(get: { message != nil || menu.errorMessage != nil }, set: { if !$0 { message = nil; menu.errorMessage = nil } })) {
            Button("Aceptar", role: .cancel) { message = nil; menu.errorMessage = nil }
        } message: { Text(message ?? menu.errorMessage ?? "") }
        .onReceive(timer) { _ in session.checkExpiry() }
        .onAppear { menu.refresh() }
        .onChange(of: scenePhase) { phase in if phase == .active { menu.refresh() } }
    }
}

/// The supplied MAX alternatives stay outside the general library: 3106
/// intentionally disallows installing overlapping projects into that library.
struct MusicOfflinePackagesView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var session: PantherSession
    @State private var projects: [PatchProject] = []
    @State private var activeIDs: Set<UUID> = []
    @State private var busy = false
    @State private var message: String?

    @State private var keyCopied = false

    private var keyRow: some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text("KEY").font(.system(size: 10, weight: .bold)).tracking(1.5)
                    .foregroundStyle(ROJ4Theme.mutedText)
                Text(ROJ4IncludedPackages.flouriteKey)
                    .font(.system(size: 16, weight: .semibold, design: .monospaced))
                    .textSelection(.enabled)
            }
            Spacer(minLength: 8)
            Button {
                UIPasteboard.general.string = ROJ4IncludedPackages.flouriteKey
                keyCopied = true
                Task {
                    try? await Task.sleep(nanoseconds: 2_000_000_000)
                    keyCopied = false
                }
            } label: {
                Label(keyCopied ? "Copiado" : "Copiar", systemImage: keyCopied ? "checkmark" : "doc.on.doc")
                    .font(.system(size: 13, weight: .bold))
            }
            .buttonStyle(.borderedProminent)
            .tint(ROJ4Theme.official)
            .accessibilityLabel("Copiar key \(ROJ4IncludedPackages.flouriteKey)")
        }
    }

    private func refresh() {
        activeIDs = Set(projects.filter { DevicePatchService.latestReceipt(projectID: $0.id) != nil }.map(\.id))
    }

    var body: some View {
        NavigationStack {
            List {
                Section("Free Fire MAX · originales incluidos") {
                    ForEach(projects) { project in
                        VStack(alignment: .leading, spacing: 14) {
                            Toggle(isOn: Binding(
                                get: { activeIDs.contains(project.id) },
                                set: { _ in toggle(project) }
                            )) {
                                Text(project.name).font(.system(size: 22, weight: .heavy))
                            }
                            .toggleStyle(.switch)
                            .tint(ROJ4Theme.official)
                            .disabled(busy)
                            if project.id == ROJ4IncludedPackages.flourite.id { keyRow }
                        }
                        .padding(.vertical, 6)
                    }
                    if busy { ProgressView("Procesando…") }
                }
                Section {
                    Text("Las alternativas que modifican el mismo archivo no se activan juntas. Se restaura la anterior antes de cambiar. Una selección no se anuncia aplicada sin su recibo.")
                    Text("El holograma MAX usa la copia compatible ya incluida en Music; el original de formato 9 se conserva sin alterar como recurso, no se fuerza su lectura.")
                }
            }
            .navigationTitle("Paquetes incluidos")
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Cerrar") { dismiss() }.disabled(busy) } }
            .interactiveDismissDisabled(busy)
            .onAppear {
                guard projects.isEmpty else { refresh(); return }
                do { projects = [try ROJ4IncludedPackages.flouriteProject()] }
                catch { message = error.localizedDescription }
                refresh()
            }
            .alert("Paquetes", isPresented: Binding(get: { message != nil }, set: { if !$0 { message = nil } })) {
                Button("Aceptar") { message = nil }
            } message: { Text(message ?? "") }
        }
    }

    private func toggle(_ project: PatchProject) {
        guard !busy else { return }
        session.checkExpiry()
        let wasActive = activeIDs.contains(project.id)
        guard wasActive || session.role != nil else { message = "Verifica tu licencia antes de activar."; return }
        busy = true
        let alternatives = projects
        Task {
            do {
                try await Task.detached(priority: .userInitiated) {
                    if let receipt = DevicePatchService.latestReceipt(projectID: project.id) {
                        try DevicePatchService.restore(receipt: receipt)
                        return
                    }
                    let targets = Set(project.rules.map { $0.bundleID + "/" + $0.relativePath })
                    var restored: [PatchProject] = []
                    do {
                        for peer in alternatives where peer.id != project.id {
                            guard peer.rules.contains(where: { targets.contains($0.bundleID + "/" + $0.relativePath) }),
                                  let receipt = DevicePatchService.latestReceipt(projectID: peer.id) else { continue }
                            try DevicePatchService.restore(receipt: receipt)
                            restored.append(peer)
                        }
                        _ = try DevicePatchService.apply(project: project)
                    } catch {
                        var recoveryFailed = false
                        for peer in restored {
                            do { _ = try DevicePatchService.apply(project: peer) }
                            catch { recoveryFailed = true }
                        }
                        if recoveryFailed { throw ROJ4MenuError.recoveryFailed }
                        throw error
                    }
                }.value
            } catch { message = error.localizedDescription }
            refresh()
            let nowActive = activeIDs.contains(project.id)
            if nowActive != wasActive { ROJ4Sounds.play(nowActive ? .patchOn : .patchOff) }
            busy = false
        }
    }
}
