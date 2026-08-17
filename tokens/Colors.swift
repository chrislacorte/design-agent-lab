import SwiftUI

/// Design-Tokens — FocusGarden (glass-inspired palette)
enum AppColors {
    static let background = Color(nsColor: .windowBackgroundColor)
    static let textPrimary = Color.primary
    static let textSecondary = Color.secondary
    static let accent = Color.accentColor
    static let destructive = Color.red
    static let border = Color(nsColor: .separatorColor)
    static let gardenSoil = Color(red: 0.45, green: 0.32, blue: 0.22)
    static let gardenGrass = Color(red: 0.35, green: 0.62, blue: 0.38)
    static let glassTint = Color.white.opacity(0.12)
}

extension Color {
    static let appBackground = AppColors.background
    static let appTextPrimary = AppColors.textPrimary
    static let appTextSecondary = AppColors.textSecondary
    static let appAccent = AppColors.accent
    static let appDestructive = AppColors.destructive
    static let appBorder = AppColors.border

    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r, g, b: Double
        switch hex.count {
        case 6:
            r = Double((int >> 16) & 0xFF) / 255
            g = Double((int >> 8) & 0xFF) / 255
            b = Double(int & 0xFF) / 255
        default:
            r = 1; g = 1; b = 1
        }
        self.init(red: r, green: g, blue: b)
    }
}
