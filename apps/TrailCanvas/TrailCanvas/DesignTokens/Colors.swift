import SwiftUI

enum AppColors {
    static let deepSpace = Color(red: 0.04, green: 0.05, blue: 0.09)
    static let surface = Color(red: 0.08, green: 0.10, blue: 0.16)
    static let card = Color(red: 0.11, green: 0.13, blue: 0.20)
    static let aurora = Color(red: 0.0, green: 0.90, blue: 0.63)
    static let violet = Color(red: 0.65, green: 0.55, blue: 0.98)
    static let coral = Color(red: 1.0, green: 0.42, blue: 0.42)
    static let textPrimary = Color.white
    static let textSecondary = Color.white.opacity(0.68)
    static let border = Color.white.opacity(0.12)
}

extension Color {
    static let appDeepSpace = AppColors.deepSpace
    static let appSurface = AppColors.surface
    static let appCard = AppColors.card
    static let appAurora = AppColors.aurora
    static let appViolet = AppColors.violet
    static let appCoral = AppColors.coral
    static let appTextPrimary = AppColors.textPrimary
    static let appTextSecondary = AppColors.textSecondary
    static let appBorder = AppColors.border
}
