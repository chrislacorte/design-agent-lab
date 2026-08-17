import SwiftUI

/// Glass-inspired styling. Uses native materials for broad SDK compatibility.
/// When building with Xcode 26+ / macOS Tahoe SDK, upgrade to `.glassEffect()` APIs.
enum GlassStyles {
    @ViewBuilder
    static func glassPanel<S: Shape>(in shape: S = RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous)) -> some View {
        shape.fill(.ultraThinMaterial)
    }

    @ViewBuilder
    static func interactiveGlassCircle() -> some View {
        Circle().fill(.ultraThinMaterial)
    }

    @ViewBuilder
    static func glassContainer<Content: View>(spacing: CGFloat = 16, @ViewBuilder content: () -> Content) -> some View {
        content()
    }
}

struct GlassButtonStyle: ButtonStyle {
    var prominent: Bool = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.horizontal, AppSpacing.lg)
            .padding(.vertical, AppSpacing.sm)
            .background(
                prominent
                    ? AnyShapeStyle(Color.accentColor.opacity(configuration.isPressed ? 0.85 : 1))
                    : AnyShapeStyle(.ultraThinMaterial),
                in: Capsule()
            )
            .foregroundStyle(prominent ? Color.white : Color.primary)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
    }
}

extension View {
    func glassPanel(cornerRadius: CGFloat = AppRadius.lg) -> some View {
        background {
            GlassStyles.glassPanel(in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        }
    }
}
