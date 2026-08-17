import SwiftUI
import SwiftData

struct CircularTimerView: View {
    @Bindable var controller: FocusTimerController
    let isInteractive: Bool

    private let size: CGFloat = 260
    private let lineWidth: CGFloat = 18

    var body: some View {
        ZStack {
            GlassStyles.interactiveGlassCircle()
                .frame(width: size, height: size)

            Circle()
                .stroke(Color.appBorder.opacity(0.35), lineWidth: lineWidth)
                .frame(width: size - 24, height: size - 24)

            Circle()
                .trim(from: 0, to: controller.progress)
                .stroke(
                    AngularGradient(
                        colors: [.appAccent, .green, .appAccent],
                        center: .center
                    ),
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .frame(width: size - 24, height: size - 24)
                .animation(.easeInOut(duration: 0.2), value: controller.progress)

            VStack(spacing: AppSpacing.sm) {
                Text(TimeFormatting.formatCountdown(seconds: controller.remainingSeconds))
                    .font(.appMono)
                Text("\(controller.minutes) Min")
                    .font(.appCaption)
                    .foregroundStyle(.appTextSecondary)
            }
        }
        .frame(width: size, height: size)
        .overlay {
            if isInteractive {
                Color.clear
                    .contentShape(Circle())
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { value in
                                updateMinutes(from: value.location)
                            }
                    )
            }
        }
    }

    private func updateMinutes(from location: CGPoint) {
        let center = CGPoint(x: size / 2, y: size / 2)
        let vector = CGVector(dx: location.x - center.x, dy: location.y - center.y)
        let angle = atan2(vector.dy, vector.dx) + .pi / 2
        var normalized = angle < 0 ? angle + 2 * .pi : angle
        if normalized > 2 * .pi { normalized -= 2 * .pi }
        let ratio = normalized / (2 * .pi)
        let minuteRange = controller.maxMinutes - controller.minMinutes
        let raw = controller.minMinutes + Int(round(ratio * Double(minuteRange)))
        controller.setMinutes(raw)
    }
}

#Preview {
    CircularTimerView(controller: FocusTimerController(), isInteractive: true)
        .padding()
}
