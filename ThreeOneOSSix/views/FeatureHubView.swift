import SwiftUI

/// WANNA CRY category landing page.
/// Only the two user-requested external destinations are presented here.
/// Original feature implementations remain in the project and are not deleted.
struct FeatureHubView: View {
    @State private var pendingLinkNotice: String?

    // Kept in the initializer contract so existing call sites remain compatible.
    let onSelectTab: (AppSection) -> Void
    let onOpenSettings: () -> Void
    let onOpenLogs: () -> Void

    var body: some View {
        NavigationStack {
            VStack(spacing: 26) {
                VStack(spacing: 12) {
                    AppLogo(size: 82)
                    Text("WANNA CRY")
                        .font(.system(size: 25, weight: .bold, design: .rounded))
                        .tracking(1.5)
                    Text(" ")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(.top, 34)

                VStack(spacing: 14) {
                    Button {
                        pendingLinkNotice = "El enlace de tu tienda de Telegram se conectará cuando lo proporciones."
                    } label: {
                        brandedActionButton(title: "SHOP", symbol: "cart")
                    }
                    .buttonStyle(.plain)

                    Button {
                        pendingLinkNotice = "El enlace de tu servidor de Discord se conectará cuando lo proporciones."
                    } label: {
                        brandedActionButton(title: "UPDATES", symbol: "arrow.triangle.2.circlepath")
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 22)

                Spacer(minLength: 20)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(uiColor: .systemGroupedBackground))
            .navigationTitle("WANNA CRY")
            .navigationBarTitleDisplayMode(.inline)
            .alert(
                "Enlace pendiente",
                isPresented: Binding(
                    get: { pendingLinkNotice != nil },
                    set: { if !$0 { pendingLinkNotice = nil } }
                )
            ) {
                Button("OK", role: .cancel) { pendingLinkNotice = nil }
            } message: {
                Text(pendingLinkNotice ?? "")
            }
        }
    }

    private func brandedActionButton(title: String, symbol: String) -> some View {
        HStack(spacing: 13) {
            Image(systemName: symbol)
                .font(.system(size: 19, weight: .semibold))
                .frame(width: 28)
            Text(title)
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .tracking(1.2)
            Spacer()
            Image(systemName: "arrow.up.right")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.secondary)
        }
        .foregroundStyle(Color.primary)
        .padding(.horizontal, 20)
        .frame(maxWidth: .infinity, minHeight: 66)
        .background(
            Color(uiColor: .secondarySystemGroupedBackground),
            in: RoundedRectangle(cornerRadius: 19, style: .continuous)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 19, style: .continuous)
                .stroke(Color.primary.opacity(0.10), lineWidth: 0.8)
        )
    }
}
