import SwiftUI

struct CircularTimerView: View {
    let remainingText: String
    let progress: Double
    let isCompleted: Bool

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.appTimerTrack, lineWidth: 12)

            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    Color.appAccent,
                    style: StrokeStyle(lineWidth: 12, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(.linear(duration: 0.3), value: progress)

            VStack(spacing: AppSpacing.sm) {
                if isCompleted {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 44))
                        .foregroundStyle(Color.appAccent)
                        .accessibilityHidden(true)
                    Text("Geschafft")
                        .font(.appTitle)
                        .foregroundStyle(.appTextPrimary)
                } else {
                    Text(remainingText)
                        .font(.appTimer)
                        .foregroundStyle(.appTextPrimary)
                        .monospacedDigit()
                        .accessibilityLabel("Verbleibende Zeit \(remainingText)")
                }
            }
        }
        .frame(width: 240, height: 240)
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    CircularTimerView(remainingText: "04:32", progress: 0.35, isCompleted: false)
        .padding()
        .background(Color.appBackground)
}
