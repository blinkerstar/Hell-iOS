import SwiftUI
import Foundation

struct ROJ4MenuAction: Identifiable {
    let id: String
    let code: String
    let title: String
    let symbol: String
    let isActive: Bool
    let isBusy: Bool
}

struct ROJ4HologramChoice: Identifiable {
    let id: String
    let title: String
    let imageAsset: String
    let isActive: Bool
    let isBusy: Bool
}

/// Switches display verified receipts, never a saved draft or an optimistic success.
struct ROJ4PatchMenu: View {
    let actions: [ROJ4MenuAction]
    let holograms: [ROJ4HologramChoice]
    let storeWorking: Bool
    let saveConfiguration: (AppleTVProductConfiguration) throws -> Void
    let clearConfiguration: () -> Void
    let activateConfiguration: () async throws -> Void
    let deactivateAll: () async throws -> Void
    @State private var previewHologramID: String?
    @State private var showHolograms = false
    @State private var category = "Parche V1"
    @State private var selectedActionID: String?
    @State private var isApplying = false
    @State private var errorMessage: String?
    @State private var showSavedToast = false
    @State private var toastMessage = "Cambios aplicados"

    private var previewHologram: ROJ4HologramChoice? {
        holograms.first(where: { $0.id == previewHologramID })
            ?? holograms.first(where: \.isActive) ?? holograms.first
    }
    private var isWorking: Bool {
        storeWorking || isApplying || actions.contains(where: \.isBusy) || holograms.contains(where: \.isBusy)
    }
    private var hasAppliedPatch: Bool { actions.contains(where: \.isActive) || holograms.contains(where: \.isActive) }
    private var currentConfiguration: AppleTVProductConfiguration {
        AppleTVProductConfiguration(aimbotCode: actions.first(where: \.isActive)?.code,
                                    hologramCode: holograms.first(where: \.isActive)?.id)
    }
    private var selectedAction: ROJ4MenuAction? {
        actions.first(where: { $0.id == selectedActionID })
            ?? actions.first(where: \.isActive)
            ?? actions.first
    }

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                ROJ4Theme.background.ignoresSafeArea()
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        navigationHeader
                        HStack {
                            Label(category.uppercased(), systemImage: "circle.fill")
                                .font(.system(size: 10, weight: .bold)).foregroundStyle(ROJ4Theme.patchAccent)
                            Spacer()
                            Text("CONTROL DE PARCHES").font(.system(size: 9, weight: .bold))
                                .foregroundStyle(ROJ4Theme.secondaryText)
                        }
                        if category == "Parche V1" { bodyPanel }
                        else if category == "Parche V2" { patchGrid }
                        else { hologramGrid }
                        if category != "Parche V2" {
                            Text("Usa los interruptores para aplicar o quitar cada opción. Los parches de apuntado son alternativas: solo uno puede estar activo a la vez.")
                                .font(.system(size: 11)).foregroundStyle(ROJ4Theme.secondaryText)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            footer
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.top, max(proxy.safeAreaInsets.top, 20) + 10)
                    .padding(.bottom, max(proxy.safeAreaInsets.bottom, 24))
                    .frame(maxWidth: 560).frame(maxWidth: .infinity)
                }
                .safeAreaInset(edge: .bottom, spacing: 0) {
                    if category == "Parche V2" { activationDock }
                }
            }
        }
        .foregroundStyle(ROJ4Theme.text)
        .tint(ROJ4Theme.patchAccent)
        .buttonStyle(.plain)
        .sheet(isPresented: $showHolograms) { hologramPicker }
        .overlay(alignment: .top) {
            if showSavedToast {
                Label(toastMessage, systemImage: "checkmark.circle.fill")
                    .font(.system(size: 14, weight: .semibold))
                    .padding(.horizontal, 18).padding(.vertical, 10)
                    .background(.ultraThinMaterial, in: Capsule())
                    .foregroundStyle(ROJ4Theme.patchAccent).padding(.top, 8)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.35), value: showSavedToast)
        .alert("No se pudo completar el cambio", isPresented: Binding(
            get: { errorMessage != nil }, set: { if !$0 { errorMessage = nil } }
        )) { Button("Aceptar") { errorMessage = nil } } message: { Text(errorMessage ?? "") }
    }

    private var navigationHeader: some View {
        HStack {
            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: 7) {
                    Text("SENSI").font(.system(size: 26, weight: .light))
                    Text("ROJAS").font(.system(size: 27, weight: .bold)).foregroundStyle(ROJ4Theme.patchAccent)
                }
                Text("FREE FIRE").font(.system(size: 10, design: .monospaced))
                    .foregroundStyle(ROJ4Theme.secondaryText)
            }
            Spacer(minLength: 4)
            Menu {
                Button("Parche V1") { category = "Parche V1" }
                Button("Parche V2") { category = "Parche V2" }
                Button("Hologramas") { category = "Hologramas" }
                Divider()
                Button(action: deactivate) { Label("Desactivar parches", systemImage: "power") }
                    .disabled(!hasAppliedPatch || isWorking)
            } label: {
                Image(systemName: "line.3.horizontal").font(.system(size: 22, weight: .bold))
                    .frame(width: 46, height: 46)
                    .background(ROJ4Theme.patchControl, in: RoundedRectangle(cornerRadius: 16))
                    .overlay(RoundedRectangle(cornerRadius: 16).stroke(ROJ4Theme.patchAccent.opacity(0.4)))
                    .foregroundStyle(ROJ4Theme.patchAccent)
            }.accessibilityLabel("Opciones")
        }
    }

    private var bodyPanel: some View {
        GeometryReader { scene in
            ZStack {
                Image("ROJ4PatchBackground").resizable().scaledToFill()
                    .frame(width: scene.size.width, height: scene.size.height).clipped()
                    .accessibilityHidden(true)
                Image("ROJ4PatchCharacter").resizable().scaledToFit()
                    .frame(width: scene.size.width * 0.62, height: scene.size.height * 0.79)
                    .position(x: scene.size.width * 0.5, y: scene.size.height * 0.46)
                    .accessibilityHidden(true)
                targetMarkers(in: scene.size)
                if let drag = actions.first(where: { $0.id == "drag" }) {
                    option(drag).frame(width: scene.size.width * 0.32)
                        .position(x: scene.size.width * 0.5, y: scene.size.height * 0.085)
                }
                if let head = actions.first(where: { $0.id == "head" }) {
                    option(head).frame(width: scene.size.width * 0.30)
                        .position(x: scene.size.width * 0.17, y: scene.size.height * 0.25)
                }
                if let neck = actions.first(where: { $0.id == "neck" }) {
                    option(neck).frame(width: scene.size.width * 0.30)
                        .position(x: scene.size.width * 0.83, y: scene.size.height * 0.30)
                }
                if let chest = actions.first(where: { $0.id == "chest" }) {
                    option(chest).frame(width: scene.size.width * 0.30)
                        .position(x: scene.size.width * 0.17, y: scene.size.height * 0.56)
                }
                if let magic = actions.first(where: { $0.id == "magic" }) {
                    option(magic).frame(width: scene.size.width * 0.43)
                        .position(x: scene.size.width * 0.44, y: scene.size.height * 0.90)
                }
                if let hologram = previewHologram {
                    VStack(spacing: 4) {
                        Button { showHolograms = true } label: {
                            Image(hologram.imageAsset).resizable().scaledToFit().frame(height: 45)
                        }.accessibilityLabel("Ver hologramas")
                        Text(hologram.title).font(.system(size: 8, weight: .bold))
                            .lineLimit(2).minimumScaleFactor(0.65)
                        hologramSwitch(hologram).labelsHidden()
                        if holograms.count > 1 {
                            HStack {
                                arrow("chevron.left", label: "Holograma anterior", direction: -1)
                                arrow("chevron.right", label: "Holograma siguiente", direction: 1)
                            }
                        }
                    }.padding(6)
                        .background(ROJ4Theme.patchControl.opacity(0.95), in: RoundedRectangle(cornerRadius: 14))
                        .overlay(RoundedRectangle(cornerRadius: 14).stroke(ROJ4Theme.patchAccent.opacity(0.6)))
                        .frame(width: scene.size.width * 0.30)
                        .position(x: scene.size.width * 0.83, y: scene.size.height * 0.66)
                }
            }
        }
        .aspectRatio(0.88, contentMode: .fit)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private func actionSwitch(_ action: ROJ4MenuAction) -> some View {
        Toggle(action.title, isOn: Binding(
            get: { action.isActive },
            set: { enabled in save(currentConfiguration.settingAim(action.code, enabled: enabled)) }
        ))
        .toggleStyle(.switch).tint(ROJ4Theme.patchAccent).controlSize(.small)
        .disabled(isWorking).accessibilityLabel(action.title)
    }

    private func hologramSwitch(_ hologram: ROJ4HologramChoice) -> some View {
        Toggle(hologram.title, isOn: Binding(
            get: { hologram.isActive },
            set: { enabled in save(currentConfiguration.settingHologram(hologram.id, enabled: enabled)) }
        ))
        .toggleStyle(.switch).tint(ROJ4Theme.patchAccent).controlSize(.small)
        .disabled(isWorking).accessibilityLabel(hologram.title)
    }

    private func option(_ action: ROJ4MenuAction) -> some View {
        VStack(spacing: 5) {
            HStack(spacing: 4) {
                Image(systemName: action.symbol)
                    .font(.system(size: 10, weight: .bold))
                    .frame(width: 21, height: 21)
                    .background(ROJ4Theme.patchAccent.opacity(0.18), in: Circle())
                    .overlay(Circle().stroke(ROJ4Theme.patchAccent.opacity(0.65)))
                    .shadow(color: ROJ4Theme.patchAccent.opacity(0.7), radius: 4)
                Text(action.title).font(.system(size: 10, weight: .bold))
                    .lineLimit(1).minimumScaleFactor(0.6)
                    .layoutPriority(1)
                Image(systemName: "chevron.right")
                    .font(.system(size: 8, weight: .heavy))
                    .foregroundStyle(ROJ4Theme.patchAccent)
            }
            actionSwitch(action).labelsHidden()
        }
        .padding(.horizontal, 8).padding(.vertical, 9).frame(maxWidth: .infinity)
        .background(ROJ4Theme.patchControl.opacity(0.96), in: ROJ4PatchControlShape())
        .overlay(ROJ4PatchControlShape().stroke(ROJ4Theme.patchAccent.opacity(action.isActive ? 1 : 0.6), lineWidth: 1.3))
        .shadow(color: ROJ4Theme.patchAccent.opacity(action.isActive ? 0.45 : 0.12), radius: action.isActive ? 10 : 4)
    }

    private var patchGrid: some View {
        VStack(spacing: 16) {
            HStack(spacing: 10) {
                Image(systemName: "scope")
                    .font(.system(size: 18, weight: .bold))
                    .frame(width: 38, height: 38)
                    .background(ROJ4Theme.patchAccent.opacity(0.16), in: Circle())
                    .overlay(Circle().stroke(ROJ4Theme.patchAccent.opacity(0.75)))
                VStack(alignment: .leading, spacing: 2) {
                    Text("PATCH STUDIO")
                        .font(.system(size: 19, weight: .heavy, design: .rounded))
                        .tracking(0.7)
                    Text("FREE FIRE  /  MODULE CONTROL")
                        .font(.system(size: 8, weight: .bold, design: .monospaced))
                        .tracking(1.2)
                        .foregroundStyle(ROJ4Theme.secondaryText)
                }
                Spacer(minLength: 4)
                Image(systemName: "slider.horizontal.3")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(ROJ4Theme.patchAccent)
            }
            .padding(12)
            .background(ROJ4Theme.patchPanel, in: RoundedRectangle(cornerRadius: 18))
            .overlay(RoundedRectangle(cornerRadius: 18).stroke(ROJ4Theme.patchAccent.opacity(0.5)))
            .overlay(alignment: .bottom) {
                Capsule()
                    .fill(ROJ4Theme.patchAccent)
                    .frame(width: 90, height: 2)
                    .shadow(color: ROJ4Theme.patchAccent, radius: 7)
                    .offset(y: 1)
            }

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(actions) { action in
                    patchStudioCard(action)
                }
            }
        }
    }

    private func patchStudioCard(_ action: ROJ4MenuAction) -> some View {
        let isSelected = selectedAction?.id == action.id
        let number = (actions.firstIndex(where: { $0.id == action.id }) ?? 0) + 1

        return Button {
            selectedActionID = action.id
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                ZStack(alignment: .top) {
                    Image("ROJ4PatchSamurai")
                        .resizable()
                        .scaledToFit()
                        .frame(height: 126)
                        .frame(maxWidth: .infinity)
                        .shadow(color: ROJ4Theme.patchAccent.opacity(action.isActive ? 0.85 : 0.3), radius: 9)
                        .accessibilityHidden(true)
                    HStack {
                        Image(systemName: "arrow.clockwise")
                        Spacer()
                        Image(systemName: isSelected ? "star.fill" : "star")
                    }
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(ROJ4Theme.secondaryText)
                    .padding(8)
                }
                .background(ROJ4Theme.background, in: RoundedRectangle(cornerRadius: 10))

                Text(action.title)
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .lineLimit(1)
                    .minimumScaleFactor(0.65)
                HStack {
                    Label(action.isActive ? "ACTIVO" : "LISTO", systemImage: "circle.fill")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(action.isActive ? ROJ4Theme.online : ROJ4Theme.secondaryText)
                    Spacer()
                    Text(String(format: "%02d", number))
                        .font(.system(size: 10, weight: .medium, design: .monospaced))
                        .foregroundStyle(ROJ4Theme.secondaryText)
                }
            }
            .padding(9)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(ROJ4Theme.patchControl, in: RoundedRectangle(cornerRadius: 15))
            .overlay(
                RoundedRectangle(cornerRadius: 15)
                    .stroke(ROJ4Theme.patchAccent.opacity(isSelected ? 1 : 0.3), lineWidth: isSelected ? 1.8 : 1)
            )
            .shadow(color: ROJ4Theme.patchAccent.opacity(isSelected ? 0.28 : 0), radius: 9)
        }
        .accessibilityLabel("Seleccionar \(action.title)")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var activationDock: some View {
        VStack(spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "hand.tap.fill")
                    .foregroundStyle(ROJ4Theme.patchAccent)
                Text(selectedAction.map { "Seleccionado: \($0.title)" } ?? "Elige un módulo para continuar")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(ROJ4Theme.secondaryText)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
                Spacer(minLength: 0)
            }

            Button(action: toggleSelectedPatch) {
                HStack(spacing: 9) {
                    if isWorking {
                        ProgressView().controlSize(.small).tint(ROJ4Theme.text)
                    } else {
                        Image(systemName: selectedAction?.isActive == true ? "power" : "checkmark.circle.fill")
                    }
                    Text(selectedAction?.isActive == true ? "DESACTIVAR PARCHE" : "ACTIVAR PARCHE")
                        .font(.system(size: 13, weight: .heavy))
                        .tracking(0.5)
                }
                .foregroundStyle(ROJ4Theme.text)
                .frame(maxWidth: .infinity, minHeight: 50)
                .background(ROJ4Theme.patchAccent, in: RoundedRectangle(cornerRadius: 14))
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(ROJ4Theme.text.opacity(0.25)))
            }
            .disabled(selectedAction == nil || isWorking)
            .opacity(selectedAction == nil ? 0.5 : 1)
            .accessibilityLabel(selectedAction?.isActive == true ? "Desactivar parche" : "Activar parche")
        }
        .padding(.horizontal, 14)
        .padding(.top, 11)
        .padding(.bottom, 10)
        .background(ROJ4Theme.background.opacity(0.98))
        .overlay(alignment: .top) {
            Rectangle().fill(ROJ4Theme.patchAccent.opacity(0.35)).frame(height: 1)
        }
    }

    private var hologramGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
            ForEach(holograms) { hologram in
                VStack(alignment: .leading, spacing: 12) {
                    Image(hologram.imageAsset).resizable().scaledToFit().frame(height: 112).frame(maxWidth: .infinity)
                    Text(hologram.title).font(.system(size: 12, weight: .bold)).lineLimit(2)
                    hologramSwitch(hologram).labelsHidden()
                    Text(hologram.isActive ? "APLICADO" : "DESACTIVADO")
                        .font(.system(size: 9, weight: .bold)).foregroundStyle(ROJ4Theme.patchAccent)
                }.padding(14).frame(maxWidth: .infinity, alignment: .leading)
                    .background(ROJ4Theme.patchControl, in: RoundedRectangle(cornerRadius: 18))
                    .overlay(RoundedRectangle(cornerRadius: 18).stroke(ROJ4Theme.patchAccent.opacity(hologram.isActive ? 1 : 0.3)))
            }
        }
    }

    private func targetMarkers(in size: CGSize) -> some View {
        let zones: [(id: String, y: CGFloat)] = [("head", 0.145), ("neck", 0.25), ("chest", 0.35)]
        return ForEach(zones, id: \.id) { zone in
            let active = actions.contains(where: { $0.id == zone.id && $0.isActive })
            Circle().fill(ROJ4Theme.patchAccent.opacity(active ? 0.9 : 0.5))
                .frame(width: active ? 16 : 6, height: active ? 16 : 6)
                .shadow(color: ROJ4Theme.patchAccent, radius: active ? 8 : 3)
                .position(x: size.width * 0.50, y: size.height * zone.y)
                .accessibilityHidden(true).allowsHitTesting(false)
        }
    }

    private var footer: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(actions.filter(\.isActive)) { action in
                Label(action.title + " aplicado", systemImage: "checkmark.circle.fill").font(.system(size: 10))
            }
            ForEach(holograms.filter(\.isActive)) { hologram in
                Label(hologram.title + " aplicado", systemImage: "checkmark.circle.fill").font(.system(size: 10))
            }
            if isWorking { ProgressView("Aplicando cambio…").font(.caption) }
            else if hasAppliedPatch {
                Button(action: deactivate) {
                    Label("Desactivar todos", systemImage: "power").font(.system(size: 12, weight: .bold))
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .overlay(Capsule().stroke(ROJ4Theme.patchAccent))
                }
            }
        }.foregroundStyle(ROJ4Theme.patchAccent).frame(maxWidth: .infinity, alignment: .leading)
    }

    private var hologramPicker: some View {
        NavigationStack {
            ScrollView { hologramGrid.padding() }
                .background(ROJ4Theme.background).navigationTitle("HOLOGRAMAS")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Cerrar") { showHolograms = false } } }
        }.tint(ROJ4Theme.patchAccent).preferredColorScheme(.dark)
    }

    private func arrow(_ symbol: String, label: String, direction: Int) -> some View {
        Button {
            guard !holograms.isEmpty else { return }
            let current = holograms.firstIndex(where: { $0.id == previewHologram?.id }) ?? 0
            previewHologramID = holograms[(current + direction + holograms.count) % holograms.count].id
        } label: { Image(systemName: symbol).frame(minWidth: 30, minHeight: 44) }
            .accessibilityLabel(label).disabled(isWorking)
    }

    private func save(_ configuration: AppleTVProductConfiguration) {
        guard !isWorking else { return }
        // Turning the final switch off restores all packages without saving an invalid empty configuration.
        guard !configuration.codes.isEmpty else { deactivate(); return }
        do { try saveConfiguration(configuration) }
        catch { errorMessage = error.localizedDescription; return }
        // The existing controller revalidates the license before applying any package.
        run(success: "Cambio aplicado") { try await activateConfiguration() }
    }

    private func toggleSelectedPatch() {
        guard let action = selectedAction, !isWorking else { return }
        selectedActionID = action.id
        save(currentConfiguration.settingAim(action.code, enabled: !action.isActive))
    }

    private func deactivate() {
        guard !isWorking else { return }
        run(success: "Parches desactivados") {
            try await deactivateAll()
            clearConfiguration()
        }
    }

    private func run(success: String, _ operation: @escaping () async throws -> Void) {
        isApplying = true
        showSavedToast = false
        Task { @MainActor in
            do {
                try await operation()
                toastMessage = success
                showSavedToast = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 2) { showSavedToast = false }
            } catch { errorMessage = error.localizedDescription }
            isApplying = false
        }
    }
}

// Both settings entry points share one native form and its persisted preferences.
struct ROJ4SettingsView: View {
    var body: some View { MusicSettingsView() }
}

/// Angular blue plates inspired by the supplied reference; controls remain native toggles.
private struct ROJ4PatchControlShape: Shape {
    func path(in rect: CGRect) -> Path {
        let cut = min(rect.width * 0.10, rect.height * 0.22)
        var path = Path()
        path.move(to: CGPoint(x: rect.minX + cut, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX - cut, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.maxX - cut, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX + cut, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY - cut))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY + cut))
        path.closeSubpath()
        return path
    }
}
