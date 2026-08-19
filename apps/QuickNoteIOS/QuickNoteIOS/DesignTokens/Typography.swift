import SwiftUI

/// Spiegelt tokens/Typography.swift — vom Design-SubAgent synchron halten.
enum AppTypography {
    static let largeTitle = Font.system(.largeTitle, design: .rounded, weight: .bold)
    static let title = Font.system(.title3, design: .rounded, weight: .semibold)
    static let body = Font.system(.body, design: .default)
    static let caption = Font.system(.caption, design: .default)
    static let mono = Font.system(.caption, design: .monospaced)
}

extension Font {
    static let appLargeTitle = AppTypography.largeTitle
    static let appTitle = AppTypography.title
    static let appBody = AppTypography.body
    static let appCaption = AppTypography.caption
    static let appMono = AppTypography.mono
}

enum AppSpacing {
    static let xs: CGFloat = 4
    static let sm: CGFloat = 8
    static let md: CGFloat = 12
    static let lg: CGFloat = 16
    static let xl: CGFloat = 24
}

enum AppRadius {
    static let sm: CGFloat = 8
    static let md: CGFloat = 12
    static let lg: CGFloat = 16
}
