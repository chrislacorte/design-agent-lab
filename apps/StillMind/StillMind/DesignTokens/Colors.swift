import SwiftUI

/// Meditations-Farbpalette — StillMind
enum AppColors {
    static let background = Color(uiColor: .systemBackground)
    static let secondaryBackground = Color(uiColor: .secondarySystemBackground)
    static let textPrimary = Color.primary
    static let textSecondary = Color.secondary
    static let accent = Color(red: 0.35, green: 0.72, blue: 0.65)
    static let timerTrack = Color(uiColor: .tertiarySystemFill)
    static let calmIndigo = Color(red: 0.45, green: 0.38, blue: 0.75)
}

extension Color {
    static let appBackground = AppColors.background
    static let appSecondaryBackground = AppColors.secondaryBackground
    static let appTextPrimary = AppColors.textPrimary
    static let appTextSecondary = AppColors.textSecondary
    static let appAccent = AppColors.accent
    static let appTimerTrack = AppColors.timerTrack
    static let appCalmIndigo = AppColors.calmIndigo
}
