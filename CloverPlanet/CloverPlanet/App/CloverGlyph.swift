import SwiftUI

struct CloverGlyph: View {
    var kind: CloverKind
    var showsGlow: Bool = false

    var body: some View {
        ZStack {
            if showsGlow {
                Circle()
                    .fill(Color(red: 0.91, green: 0.96, blue: 0.66).opacity(kind == .four ? 0.35 : 0.12))
                    .scaleEffect(1.25)
                    .blur(radius: 8)
            }
            Capsule()
                .fill(Color(red: 0.27, green: 0.43, blue: 0.25))
                .frame(width: 7, height: 46)
                .offset(y: 34)
            ForEach(0..<kind.leafCount, id: \.self) { index in
                leaflet
                    .offset(y: -26)
                    .rotationEffect(.degrees(Double(index) / Double(kind.leafCount) * 360))
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityHidden(true)
    }

    private var leaflet: some View {
        ZStack {
            Ellipse()
                .fill(leafColor)
                .frame(width: 42, height: 58)
            Ellipse()
                .fill(Color.white.opacity(0.18))
                .frame(width: 16, height: 22)
                .offset(x: -6, y: -8)
        }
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
