import SwiftUI

struct CloverGlyph: View {
    var kind: CloverKind
    var showsGlow: Bool = false

    var body: some View {
        ZStack {
            if showsGlow {
                Circle()
                    .fill(Color(red: 0.91, green: 0.96, blue: 0.66).opacity(kind == .four ? 0.4 : 0.14))
                    .scaleEffect(1.28)
                    .blur(radius: 10)
            }
            Capsule()
                .fill(Color(red: 0.27, green: 0.43, blue: 0.25))
                .frame(width: 6, height: 48)
                .offset(y: 36)
            ForEach(0..<kind.leafCount, id: \.self) { index in
                HeartLeaflet()
                    .fill(leafColor)
                    .frame(width: 44, height: 52)
                    .offset(y: -24)
                    .rotationEffect(.degrees(Double(index) / Double(kind.leafCount) * 360))
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityHidden(true)
    }

    private var leafColor: Color {
        switch kind {
        case .three:
            return Color(red: 0.35, green: 0.57, blue: 0.33)
        case .four:
            return Color(red: 0.24, green: 0.56, blue: 0.29)
        }
    }
}

private struct HeartLeaflet: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.move(to: CGPoint(x: w * 0.5, y: h * 0.92))
        path.addCurve(
            to: CGPoint(x: w * 0.08, y: h * 0.32),
            control1: CGPoint(x: w * 0.5, y: h * 0.72),
            control2: CGPoint(x: w * 0.02, y: h * 0.58)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.5, y: h * 0.18),
            control1: CGPoint(x: w * 0.12, y: h * 0.04),
            control2: CGPoint(x: w * 0.42, y: h * 0.08)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.92, y: h * 0.32),
            control1: CGPoint(x: w * 0.58, y: h * 0.08),
            control2: CGPoint(x: w * 0.88, y: h * 0.04)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.5, y: h * 0.92),
            control1: CGPoint(x: w * 0.98, y: h * 0.58),
            control2: CGPoint(x: w * 0.5, y: h * 0.72)
        )
        path.closeSubpath()
        return path
    }
}

struct MagnifierLensView: View {
    var kind: CloverKind?

    var body: some View {
        ZStack {
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color(red: 0.95, green: 0.93, blue: 0.78).opacity(0.18),
                            Color(red: 0.08, green: 0.12, blue: 0.08).opacity(0.55)
                        ],
                        center: .center,
                        startRadius: 40,
                        endRadius: 118
                    )
                )
            Circle()
                .stroke(Color(red: 0.95, green: 0.90, blue: 0.82).opacity(0.7), lineWidth: 3)
            Circle()
                .stroke(Color(red: 0.42, green: 0.32, blue: 0.18).opacity(0.45), lineWidth: 8)
                .padding(3)
            if let kind {
                CloverGlyph(kind: kind, showsGlow: kind == .four)
                    .padding(28)
                    .scaleEffect(1.08)
            } else {
                Text("Look at the grass")
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundStyle(Color(red: 0.95, green: 0.90, blue: 0.82).opacity(0.8))
                    .multilineTextAlignment(.center)
                    .padding(24)
            }
        }
        .frame(width: 196, height: 196)
        .shadow(color: .black.opacity(0.25), radius: 12, y: 6)
        .allowsHitTesting(false)
        .accessibilityLabel(kind?.title ?? "Magnifier")
    }
}

struct SackGlyph: View {
    var body: some View {
        ZStack {
            Capsule()
                .fill(Color(red: 0.42, green: 0.31, blue: 0.2))
                .frame(width: 22, height: 8)
                .offset(y: -12)
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(Color(red: 0.48, green: 0.36, blue: 0.22))
                .frame(width: 26, height: 22)
                .offset(y: 2)
            Capsule()
                .fill(Color(red: 0.62, green: 0.42, blue: 0.24))
                .frame(width: 10, height: 4)
                .offset(y: 4)
        }
        .accessibilityHidden(true)
    }
}
