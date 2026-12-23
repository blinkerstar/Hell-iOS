import SwiftUI

enum ROJ4Theme {
    // Cyan-on-black reference menu, shared by both game editions.
    static let patchAccent = Color(red: 0.12, green: 0.43, blue: 1.0)
    static let patchPanel = Color(red: 0.02, green: 0.045, blue: 0.065).opacity(0.96)
    static let patchControl = Color(red: 0.02, green: 0.07, blue: 0.095).opacity(0.97)
    static let target = Color(red: 1.0, green: 0.10, blue: 0.19)
    static let neck = Color(red: 0.68, green: 0.19, blue: 0.96)
    static let patchRadius: CGFloat = 16
    static let background = Color(red: 0.015, green: 0.035, blue: 0.075)
    static let text = Color.white
    static let secondaryText = Color.white.opacity(0.76)
    static let mutedText = Color.white.opacity(0.43)
    static let loginAccent = Color(red: 1.0, green: 0.025, blue: 0.10)
    static let loginBorder = Color(red: 1.0, green: 0.13, blue: 0.24)
    static let online = Color(red: 0.10, green: 0.94, blue: 0.18)
    static let official = Color(red: 0.0, green: 0.77, blue: 1.0)
    static let maxEdition = Color(red: 0.83, green: 0.24, blue: 0.98)
    static let loginPanel = LinearGradient(
        colors: [loginAccent.opacity(0.13), background.opacity(0.85), loginAccent.opacity(0.10)],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
    static let loginButton = LinearGradient(
        colors: [loginAccent, Color(red: 0.32, green: 0.0, blue: 0.025), loginAccent],
        startPoint: .leading, endPoint: .trailing
    )
}
