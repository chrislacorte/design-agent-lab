import simd
import SwiftUI

struct VirtualJoystick: View {
    var onChange: (SIMD2<Float>) -> Void

    private let well: CGFloat = 108
    private let knob: CGFloat = 46

    @State private var offset: CGSize = .zero
    @State private var dragging = false

    var body: some View {
        ZStack {
            Circle()
                .fill(Color(red: 0.12, green: 0.18, blue: 0.12).opacity(dragging ? 0.38 : 0.16))
                .overlay(
                    Circle()
                        .stroke(Color(red: 0.95, green: 0.90, blue: 0.82).opacity(dragging ? 0.35 : 0.18), lineWidth: 1.5)
                )
            Circle()
                .fill(Color(red: 0.95, green: 0.90, blue: 0.82).opacity(dragging ? 0.92 : 0.55))
                .frame(width: knob, height: knob)
                .offset(offset)
        }
        .frame(width: well, height: well)
        .contentShape(Circle())
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { value in
                    dragging = true
                    let limit = (well - knob) * 0.5
                    var x = value.translation.width
                    var y = value.translation.height
                    let length = sqrt(x * x + y * y)
                    if length > limit {
                        x *= limit / length
                        y *= limit / length
                    }
                    offset = CGSize(width: x, height: y)
                    let nx = Float(x / limit)
                    let ny = Float(y / limit)
                    onChange(SIMD2(nx, ny))
                }
                .onEnded { _ in
                    dragging = false
                    offset = .zero
                    onChange(.zero)
                }
        )
        .accessibilityLabel("Move")
    }
}
