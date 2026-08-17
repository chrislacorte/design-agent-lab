import SwiftUI

/// Spiegelt tokens/Colors.swift — vom Design-SubAgent synchron halten.
enum AppColors {
    static let background = Color(nsColor: .controlBackgroundColor)
    static let textPrimary = Color.primary
    static let textSecondary = Color.secondary
    static let accent = Color.accentColor
    static let destructive = Color.red
    static let border = Color(nsColor: .separatorColor)
}

extension Color {
    static let appBackground = AppColors.background
    static let appTextPrimary = AppColors.textPrimary
    static let appTextSecondary = AppColors.textSecondary
    static let appAccent = AppColors.accent
    static let appDestructive = AppColors.destructive
    static let appBorder = AppColors.border
}
