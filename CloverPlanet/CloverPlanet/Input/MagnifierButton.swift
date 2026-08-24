import SwiftUI

struct MagnifierButton: View {
    var isActive: Bool
    var onHold: (Bool) -> Void

    var body: some View {
        Image(systemName: "plus.magnifyingglass")
            .font(.system(size: 22, weight: .semibold, design: .rounded))
            .foregroundStyle(Color(red: 0.95, green: 0.90, blue: 0.82))
            .frame(width: 64, height: 64)
            .background(
                Circle()
                    .fill(Color(red: 0.12, green: 0.18, blue: 0.12).opacity(isActive ? 0.82 : 0.62))
            )
            .overlay(
                Circle()
                    .stroke(Color(red: 0.95, green: 0.90, blue: 0.82).opacity(isActive ? 0.55 : 0.22), lineWidth: 1.5)
            )
            .scaleEffect(isActive ? 0.96 : 1)
            .contentShape(Circle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { _ in
                        if !isActive { onHold(true) }
                    }
                    .onEnded { _ in
                        onHold(false)
                    }
            )
            .accessibilityLabel("Inspect")
            .accessibilityAddTraits(.isButton)
    }
}
