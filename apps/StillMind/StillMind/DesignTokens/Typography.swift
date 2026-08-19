import SwiftUI

enum AppTypography {
    static let timer = Font.system(size: 48, weight: .light, design: .rounded)
    static let title = Font.system(.title3, design: .rounded, weight: .semibold)
    static let body = Font.system(.body, design: .default)
    static let caption = Font.system(.caption, design: .default)
}

extension Font {
    static let appTimer = AppTypography.timer
    static let appTitle = AppTypography.title
    static let appBody = AppTypography.body
    static let appCaption = AppTypography.caption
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
