import SwiftUI

struct HellsLicenseGateView: View {
    @EnvironmentObject private var licenseManager: HellsLicenseManager
    @State private var licenseKey = ""
    @FocusState private var keyFieldFocused: Bool

    var body: some View {
        ZStack {
            Color(red: 0.025, green: 0.027, blue: 0.035).ignoresSafeArea()
            Circle()
                .fill(Color.white.opacity(0.055))
                .frame(width: 300, height: 300)
                .blur(radius: 90)
                .offset(x: 130, y: -260)
            Circle()
                .fill(Color.white.opacity(0.035))
                .frame(width: 260, height: 260)
                .blur(radius: 85)
                .offset(x: -140, y: 250)

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    Spacer(minLength: 54)
                    ZStack {
                        RoundedRectangle(cornerRadius: 23, style: .continuous)
                            .fill(LinearGradient(colors: [Color.white.opacity(0.16), Color.white.opacity(0.045)], startPoint: .topLeading, endPoint: .bottomTrailing))
                            .frame(width: 76, height: 76)
                        RoundedRectangle(cornerRadius: 23, style: .continuous)
                            .stroke(Color.white.opacity(0.2), lineWidth: 1)
                            .frame(width: 76, height: 76)
                        Image("PrivateLogo")
                            .resizable()
                            .scaledToFill()
                            .frame(width: 76, height: 76)
                            .clipShape(RoundedRectangle(cornerRadius: 23, style: .continuous))
                    }
                    .padding(.bottom, 24)

                    Text("PRIVATE")
                        .font(.system(size: 31, weight: .black, design: .rounded))
                        .tracking(5)
                        .foregroundStyle(.white)
                    Text("ACCESO PRIVADO")
                        .font(.system(size: 10, weight: .bold, design: .rounded))
                        .tracking(3.2)
                        .foregroundStyle(.white.opacity(0.48))
                        .padding(.top, 9)

                    VStack(alignment: .leading, spacing: 17) {
                        VStack(alignment: .leading, spacing: 7) {
                            Text("ACTIVA TU LICENCIA")
                                .font(.system(size: 12, weight: .bold, design: .rounded))
                                .tracking(1.3)
                                .foregroundStyle(.white)
                            Text("Introduce tu key PRIVATE para desbloquear la aplicación.")
                                .font(.system(size: 13))
                                .foregroundStyle(.white.opacity(0.55))
                                .fixedSize(horizontal: false, vertical: true)
                        }

                        VStack(alignment: .leading, spacing: 8) {
                            Text("LICENCIA")
                                .font(.system(size: 10, weight: .bold))
                                .tracking(1.5)
                                .foregroundStyle(.white.opacity(0.62))
                            HStack(spacing: 10) {
                                Image(systemName: "key.horizontal.fill")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundStyle(.white.opacity(0.48))
                                TextField("Introduce tu key", text: $licenseKey)
                                    .font(.system(size: 13, weight: .medium, design: .monospaced))
                                    .textInputAutocapitalization(.never)
                                    .autocorrectionDisabled()
                                    .keyboardType(.asciiCapable)
                                    .submitLabel(.go)
                                    .focused($keyFieldFocused)
                                    .foregroundStyle(.white)
                                    .tint(.white)
                                    .onSubmit { submitKey() }
                            }
                            .padding(.horizontal, 15)
                            .frame(height: 54)
                            .background(Color.white.opacity(0.055), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Color.white.opacity(0.13), lineWidth: 1))
                        }

                        if let message = licenseManager.message, !message.isEmpty {
                            HStack(alignment: .top, spacing: 8) {
                                Image(systemName: "exclamationmark.circle.fill")
                                Text(message).fixedSize(horizontal: false, vertical: true)
                            }
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(Color(red: 1, green: 0.55, blue: 0.55))
                        }

                        Button(action: submitKey) {
                            HStack(spacing: 9) {
                                if licenseManager.isWorking { ProgressView().tint(.black) }
                                Text(licenseManager.isWorking ? "VERIFICANDO…" : "INICIAR SESIÓN")
                                    .font(.system(size: 12, weight: .black, design: .rounded))
                                    .tracking(1.4)
                                if !licenseManager.isWorking { Image(systemName: "arrow.right") }
                            }
                            .foregroundStyle(.black)
                            .frame(maxWidth: .infinity)
                            .frame(height: 53)
                            .background(Color.white, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }
                        .disabled(licenseManager.isWorking || licenseKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                        .opacity(licenseManager.isWorking || licenseKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.55 : 1)

                        HStack(spacing: 7) {
                            Image(systemName: "lock.shield.fill")
                            Text("Conexión segura · Licencia verificada por PRIVATE")
                        }
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(.white.opacity(0.38))
                        .frame(maxWidth: .infinity)
                    }
                    .padding(22)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 23, style: .continuous))
                    .background(Color.white.opacity(0.035), in: RoundedRectangle(cornerRadius: 23, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 23, style: .continuous).stroke(Color.white.opacity(0.11), lineWidth: 1))
                    .padding(.top, 34)
                    .padding(.horizontal, 22)

                    Text("PRIVATE  •  LICENSE SYSTEM")
                        .font(.system(size: 9, weight: .semibold, design: .rounded))
                        .tracking(1.6)
                        .foregroundStyle(.white.opacity(0.25))
                        .padding(.top, 28)
                    Spacer(minLength: 45)
                }
                .frame(maxWidth: 470)
                .frame(maxWidth: .infinity)
            }
        }
        .preferredColorScheme(.dark)
    }

    private func submitKey() {
        keyFieldFocused = false
        Task { await licenseManager.activate(key: licenseKey) }
    }
}

struct HellsLicenseCheckingView: View {
    var body: some View {
        ZStack {
            Color(red: 0.025, green: 0.027, blue: 0.035).ignoresSafeArea()
            VStack(spacing: 14) {
                ProgressView().tint(.white)
                Text("VERIFICANDO LICENCIA")
                    .font(.system(size: 11, weight: .bold, design: .rounded))
                    .tracking(2)
                    .foregroundStyle(.white.opacity(0.7))
            }
        }
        .preferredColorScheme(.dark)
    }
}
