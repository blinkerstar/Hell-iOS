import SwiftUI
import UIKit

/// Main Prívate workspace. Each switch reflects a verified apply/restore receipt.
struct MusicWorkspaceView: View {
    @AppStorage("CARTIER.profile.name") private var profileName = "Usuario"
    @StateObject private var patchStore = ROJ4NormalMenuStore()
    @Environment(\.scenePhase) private var scenePhase
    @State private var selectedCategory = 0
    @State private var deviceRefreshDate = Date()

    private let neonBlue = Color(red: 0.12, green: 0.73, blue: 0.92)
    private let panelBlack = Color.black.opacity(0.64)
    private let deepBlack = Color.black.opacity(0.76)
    private let blueBorder = Color(red: 0.12, green: 0.73, blue: 0.92).opacity(0.82)

    private var hsEntries: [ROJ4MenuEntry] {
        patchStore.entries.filter { $0.group == "aimbot" && $0.section == "Hs" }
    }

    private var hsAntennaEntries: [ROJ4MenuEntry] {
        patchStore.entries.filter { $0.group == "aimbot" && $0.section == "Hs + Antena" }
    }

    private var hologramEntries: [ROJ4MenuEntry] {
        patchStore.entries.filter { $0.group == "hologram" }
    }

    var body: some View {
        VStack(spacing: 0) {
            Group {
                switch selectedCategory {
                case 0: hsView
                case 1: hologramasView
                default: configuracionView
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            bottomNavigation
        }
        .background {
            GeometryReader { proxy in
                Image("PrivateBackground")
                    .resizable()
                    .scaledToFill()
                    .frame(width: proxy.size.width, height: proxy.size.height)
                    .clipped()
                    .overlay(deepBlack)
            }
            .ignoresSafeArea()
        }
        .preferredColorScheme(.dark)
        .tint(neonBlue)
        .alert("No se pudo completar la operación", isPresented: Binding(
            get: { patchStore.errorMessage != nil },
            set: { if !$0 { patchStore.errorMessage = nil } }
        )) {
            Button("Aceptar", role: .cancel) { patchStore.errorMessage = nil }
        } message: {
            Text(patchStore.errorMessage ?? "")
        }
        .onAppear {
            deviceRefreshDate = Date()
            patchStore.refresh()
        }
        .onChange(of: scenePhase) { phase in
            guard phase == .active else { return }
            deviceRefreshDate = Date()
            patchStore.refresh()
        }
    }

    private var brandHeader: some View {
        HStack {
            Spacer(minLength: 0)
            Image("PrivateLogo")
                .resizable()
                .scaledToFit()
                .frame(maxWidth: 190, maxHeight: 94)
            Spacer(minLength: 0)
        }
        .padding(.top, 4)
        .padding(.bottom, 8)
    }

    private var hsView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                brandHeader
                sectionTitle("Hs")
                patchList(hsEntries)
                sectionTitle("Hs + Antena")
                patchList(hsAntennaEntries)
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 18)
        }
        .scrollIndicators(.hidden)
        .background(Color.clear)
        .refreshable { _ = patchStore.reload() }
    }

    private var hologramasView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                brandHeader
                sectionTitle("Hologramas Armas")
                patchList(hologramEntries)
                sectionTitle("Hologramas PJ")
                emptyPatchArea
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 18)
        }
        .scrollIndicators(.hidden)
        .background(Color.clear)
        .refreshable { _ = patchStore.reload() }
    }

    @ViewBuilder
    private func patchList(_ entries: [ROJ4MenuEntry]) -> some View {
        if entries.isEmpty {
            emptyPatchArea
        } else {
            VStack(spacing: 9) {
                ForEach(entries) { entry in
                    patchRow(entry)
                }
            }
        }
    }

    private func patchRow(_ entry: ROJ4MenuEntry) -> some View {
        let active = patchStore.activeIDs.contains(entry.id)
        let busy = patchStore.busyID == entry.id
        return HStack(spacing: 12) {
            Image(systemName: entry.group == "hologram" ? "square.stack.3d.up" : "scope")
                .font(.system(size: 18, weight: .medium))
                .frame(width: 38, height: 38)
                .foregroundStyle(neonBlue)
                .background(panelBlack, in: RoundedRectangle(cornerRadius: 11))
                .overlay(RoundedRectangle(cornerRadius: 11).stroke(blueBorder, lineWidth: 1))
            VStack(alignment: .leading, spacing: 4) {
                Text(entry.title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.white)
                Text(active ? "ACTIVO" : "INACTIVO")
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .foregroundStyle(active ? neonBlue : .white.opacity(0.55))
            }
            Spacer(minLength: 4)
            if busy {
                ProgressView().tint(neonBlue)
            } else {
                Toggle(entry.title, isOn: Binding(
                    get: { patchStore.activeIDs.contains(entry.id) },
                    set: { _ in patchStore.toggle(entry) }
                ))
                .labelsHidden()
                .tint(neonBlue)
                .disabled(patchStore.busyID != nil)
                .accessibilityLabel(entry.title)
            }
        }
        .padding(12)
        .background(panelBlack, in: RoundedRectangle(cornerRadius: 17, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 17, style: .continuous).stroke(blueBorder, lineWidth: 1))
    }

    private var emptyPatchArea: some View {
        VStack(spacing: 8) {
            Image(systemName: "square.stack.3d.up")
                .font(.system(size: 23, weight: .medium))
                .foregroundStyle(neonBlue.opacity(0.85))
            Text("Aquí aparecerán tus PATCH")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(neonBlue.opacity(0.72))
        }
        .frame(maxWidth: .infinity)
        .frame(minHeight: 104)
        .background(panelBlack, in: RoundedRectangle(cornerRadius: 19, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 19, style: .continuous).stroke(blueBorder, lineWidth: 1))
    }

    private func sectionTitle(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 19, weight: .bold, design: .rounded))
            .foregroundStyle(neonBlue)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 3)
    }

    private var configuracionView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                brandHeader
                Text("CONFIG")
                    .font(.system(size: 24, weight: .black, design: .rounded))
                    .foregroundStyle(neonBlue)
                    .padding(.top, 4)

                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 12) {
                        Image(systemName: "person.crop.circle")
                            .font(.system(size: 34, weight: .regular))
                            .foregroundStyle(neonBlue)
                        VStack(alignment: .leading, spacing: 4) {
                            TextField("Nombre de perfil", text: $profileName)
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundStyle(.white)
                                .tint(neonBlue)
                                .textInputAutocapitalization(.words)
                            Text("Perfil local")
                                .font(.system(size: 11, weight: .medium))
                                .foregroundStyle(.white.opacity(0.58))
                        }
                    }
                    Divider().overlay(blueBorder)
                    statusLine("person.crop.circle", title: "Estado de la cuenta",
                               value: "Sin cuenta vinculada")
                    statusLine("key", title: "Licencia",
                               value: "Proveedor de licencias no configurado")
                    Divider().overlay(blueBorder)
                    statusLine("iphone", title: "Dispositivo",
                               value: UIDevice.current.model)
                    statusLine("number", title: "Versión de iOS",
                               value: UIDevice.current.systemVersion)
                    statusLine("arrow.clockwise", title: "Última actualización",
                               value: deviceRefreshDate.formatted(date: .omitted, time: .standard))
                }
                .padding(16)
                .background(panelBlack, in: RoundedRectangle(cornerRadius: 23, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 23, style: .continuous).stroke(blueBorder, lineWidth: 1))

                Text("La información del dispositivo se actualiza al abrir la sección o volver a la app. El estado de cuenta y licencia no puede consultarse en tiempo real hasta conectar el servicio de autenticación/licencias correspondiente.")
                    .font(.system(size: 11, weight: .regular))
                    .foregroundStyle(.white.opacity(0.65))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 18)
        }
        .scrollIndicators(.hidden)
        .background(Color.clear)
    }

    private func statusLine(_ symbol: String, title: String, value: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: symbol)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(neonBlue)
                .frame(width: 22)
            Text(title)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(.white.opacity(0.78))
            Spacer(minLength: 6)
            Text(value)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(.white)
                .multilineTextAlignment(.trailing)
        }
    }

    private var bottomNavigation: some View {
        HStack(spacing: 5) {
            categoryButton(title: "Hs", symbol: "scope", index: 0)
            categoryButton(title: "Hologramas", symbol: "square.stack.3d.up", index: 1)
            categoryButton(title: "Config", symbol: "gearshape", index: 2)
        }
        .padding(6)
        .background(panelBlack, in: Capsule())
        .overlay(Capsule().stroke(blueBorder, lineWidth: 1))
        .shadow(color: .black.opacity(0.2), radius: 15, y: 6)
        .padding(.horizontal, 18)
        .padding(.top, 9)
        .padding(.bottom, 8)
        .background(Color.black.opacity(0.45))
    }

    private func categoryButton(title: String, symbol: String, index: Int) -> some View {
        Button {
            withAnimation(.spring(response: 0.32, dampingFraction: 0.82)) {
                selectedCategory = index
            }
            if index == 2 { deviceRefreshDate = Date() }
        } label: {
            VStack(spacing: 6) {
                Image(systemName: symbol)
                    .font(.system(size: 18, weight: .medium))
                Text(title)
                    .font(.system(size: 11, weight: .semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .foregroundStyle(neonBlue)
            .frame(maxWidth: .infinity)
            .frame(height: 60)
            .background {
                if selectedCategory == index {
                    Capsule()
                        .fill(Color.black.opacity(0.72))
                        .overlay(Capsule().stroke(blueBorder, lineWidth: 1))
                }
            }
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selectedCategory == index ? .isSelected : [])
    }
}
