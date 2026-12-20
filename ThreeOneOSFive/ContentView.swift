import SwiftUI
import UIKit

struct ContentView: View {
    @EnvironmentObject private var patchDraftCoordinator: PatchDraftCoordinator
    @EnvironmentObject private var appState: AppState
    @State private var selectedCategory = 0
    @State private var filesSession = FilesTabSession()
    @AppStorage(FeatureVisibility.cleanerStorageKey) private var cleanerEnabled = true
    @AppStorage(FeatureVisibility.wallpapersStorageKey) private var wallpapersEnabled = true
    @AppStorage("CARTIER.appearance.dark") private var isDarkAppearance = false

    var body: some View {
        VStack(spacing: 0) {
            brandHeader
            Group {
                switch selectedCategory {
                case 0: PatchProjectsView()
                case 1: partidasView
                default: configuracionView
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            bottomNavigation
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .preferredColorScheme(isDarkAppearance ? .dark : .light)
        .tint(.primary)
        .onChange(of: patchDraftCoordinator.request?.id) { id in
            if id != nil { selectedCategory = 0 }
        }
        .onChange(of: patchDraftCoordinator.importRequest?.id) { id in
            if id != nil { selectedCategory = 0 }
        }
    }

    private var brandHeader: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 25, style: .continuous).fill(Color.black)
            VStack(spacing: 5) {
                Text("CARTIER")
                    .font(.system(size: 35, weight: .black, design: .serif))
                    .tracking(5)
                    .foregroundStyle(.white)
                Text("THREEONEOSFIVE")
                    .font(.system(size: 9, weight: .semibold, design: .rounded))
                    .tracking(3.5)
                    .foregroundStyle(.white.opacity(0.68))
            }
            .padding(.vertical, 26)
        }
        .frame(height: 112)
        .padding(.horizontal, 18)
        .padding(.top, 8)
        .padding(.bottom, 14)
        .shadow(color: .black.opacity(0.12), radius: 12, y: 5)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("CARTIER, THREEONEOSFIVE")
    }

    private var bottomNavigation: some View {
        HStack(spacing: 5) {
            categoryButton(title: "Funciones", symbol: "square.grid.2x2.fill", index: 0)
            categoryButton(title: "Partidas", symbol: "gamecontroller.fill", index: 1)
            categoryButton(title: "Configuración", symbol: "person.crop.circle.fill", index: 2)
        }
        .padding(6)
        .background(.ultraThinMaterial, in: Capsule())
        .overlay(Capsule().stroke(Color.primary.opacity(0.12), lineWidth: 1))
        .shadow(color: .black.opacity(0.12), radius: 15, y: 6)
        .padding(.horizontal, 18)
        .padding(.top, 9)
        .padding(.bottom, 8)
        .background(Color(uiColor: .systemGroupedBackground))
    }

    private func categoryButton(title: String, symbol: String, index: Int) -> some View {
        Button {
            withAnimation(.spring(response: 0.32, dampingFraction: 0.82)) { selectedCategory = index }
        } label: {
            VStack(spacing: 6) {
                Image(systemName: symbol).font(.system(size: 18, weight: .semibold))
                Text(title).font(.system(size: 11, weight: .semibold)).lineLimit(1).minimumScaleFactor(0.8)
            }
            .foregroundStyle(.primary)
            .frame(maxWidth: .infinity)
            .frame(height: 60)
            .background {
                if selectedCategory == index {
                    Capsule().fill(Color.primary.opacity(0.10))
                        .overlay(Capsule().stroke(Color.primary.opacity(0.16), lineWidth: 1))
                        .shadow(color: .black.opacity(0.08), radius: 5, y: 2)
                }
            }
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selectedCategory == index ? .isSelected : [])
    }

    private var partidasView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("PARTIDAS")
                    .font(.system(size: 25, weight: .black, design: .rounded))
                    .padding(.horizontal, 20)
                    .padding(.top, 8)

                VStack(spacing: 14) {
                    visualOption("Panel", detail: "Ensamblaje")
                    visualOption("Aimbot y ESP", detail: "Ensamblaje")
                    visualOption("120/144 FPS", detail: "Forzar el límite de fotogramas")
                }
                .padding(.horizontal, 18)

                Text("TEXTURAS")
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .tracking(3)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 20)
                    .padding(.top, 2)

                VStack(spacing: 14) {
                    visualOption("Textura celestial", detail: "Personaje Santino")
                    visualOption("Textura Mordecai", detail: "Personaje Alok Despertado")
                    visualOption("Textura Hombre Araña", detail: "Personaje Alok Despertado")
                    visualOption("Textura Alien-X", detail: "Personaje Alok Despertado")
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 24)
            }
        }
        .background(Color(uiColor: .systemGroupedBackground))
    }

    private func visualOption(_ title: String, detail: String) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 5) {
                Text(title).font(.system(size: 16, weight: .semibold))
                Text(detail).font(.system(size: 13, weight: .medium)).foregroundStyle(.secondary)
            }
            Spacer(minLength: 8)
            Toggle(title, isOn: .constant(false))
                .labelsHidden()
                .disabled(true)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 18)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 23, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 23, style: .continuous).stroke(Color.primary.opacity(0.06), lineWidth: 1))
        .shadow(color: .black.opacity(0.055), radius: 11, y: 5)
    }

    private var configuracionView: some View {
        NavigationStack {
            List {
                Section {
                    NavigationLink {
                        AppDataBrowserView(tabSession: Binding(get: { filesSession }, set: { filesSession = $0 }))
                    } label: {
                        menuRow("Archivos", detail: "Explorar los archivos de la aplicación", symbol: "folder.fill")
                    }
                    NavigationLink { CleanerView() } label: {
                        menuRow("Limpiador", detail: "Administrar datos y espacio", symbol: "sparkles")
                    }
                    NavigationLink { WallpaperLabView() } label: {
                        menuRow("Fondos de pantalla", detail: "Administrar paquetes de fondos", symbol: "photo.on.rectangle.angled")
                    }
                    NavigationLink { SettingsView() } label: {
                        menuRow("Ajustes", detail: "Idioma, información y enlaces oficiales", symbol: "gearshape.fill")
                    }
                    NavigationLink { LogView() } label: {
                        menuRow("Registros", detail: "Consultar registros de la aplicación", symbol: "doc.text.magnifyingglass")
                    }
                } header: { Text("HERRAMIENTAS") }

                Section {
                    HStack(spacing: 14) {
                        Image(systemName: "iphone").font(.system(size: 21, weight: .medium)).frame(width: 34)
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Dispositivo").font(.subheadline).foregroundStyle(.secondary)
                            Text(AppInfo.displayMachineName).font(.system(size: 16, weight: .semibold, design: .rounded).monospaced())
                            Text("iOS \(AppInfo.osVersion) (\(AppInfo.osBuild))").font(.caption).foregroundStyle(.secondary)
                        }
                    }
                    HStack(spacing: 10) {
                        Image(systemName: appState.isSupported ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
                        Text("Compatibilidad")
                        Spacer()
                        Text(appState.isSupported ? "Compatible" : "No compatible").fontWeight(.semibold)
                    }
                } header: { Text("ESTADO DEL DISPOSITIVO") }

                Section {
                    Toggle("Apariencia oscura", isOn: $isDarkAppearance)
                    Toggle("Mostrar Limpiador", isOn: $cleanerEnabled)
                    Toggle("Mostrar Fondos de pantalla", isOn: $wallpapersEnabled)
                        .disabled(!WallpaperFeatureSupportPolicy.isSupported(major: AppInfo.versionTuple.major))
                } header: { Text("PREFERENCIAS") }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .background(Color(uiColor: .systemGroupedBackground))
            .navigationTitle("Configuración")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func menuRow(_ title: String, detail: String, symbol: String) -> some View {
        HStack(spacing: 13) {
            Image(systemName: symbol).font(.system(size: 17, weight: .semibold))
                .foregroundStyle(.primary).frame(width: 34, height: 34)
                .background(Color.primary.opacity(0.08), in: RoundedRectangle(cornerRadius: 10))
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.system(size: 16, weight: .semibold))
                Text(detail).font(.system(size: 12)).foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 5)
    }
}
