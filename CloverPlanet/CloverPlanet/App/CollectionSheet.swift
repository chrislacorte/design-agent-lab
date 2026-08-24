import SwiftUI

struct CollectionSheet: View {
    @Bindable var session: GameSession
    @Environment(\.dismiss) private var dismiss

    private let cream = Color(red: 0.95, green: 0.90, blue: 0.82)
    private let ink = Color(red: 0.14, green: 0.18, blue: 0.12)

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    if session.totalCollected == 0 {
                        Text("The pouch is quiet. Hold the lens, choose a clover, and keep it.")
                            .font(.system(size: 16, design: .rounded))
                            .fixedSize(horizontal: false, vertical: true)
                    } else {
                        HStack(spacing: 16) {
                            countCard(kind: .four, count: session.fourLeafCount)
                            countCard(kind: .three, count: session.threeLeafCount)
                        }
                        if !session.recentKinds.isEmpty {
                            Text("Recent")
                                .font(.system(size: 15, weight: .semibold, design: .rounded))
                            HStack(spacing: 10) {
                                ForEach(Array(session.recentKinds.prefix(8).enumerated()), id: \.offset) { _, kind in
                                    CloverGlyph(kind: kind, showsGlow: kind == .four)
                                        .frame(width: 44, height: 44)
                                }
                            }
                        }
                    }

                    Text(PrivacyCopy.collectionLine)
                        .font(.system(size: 15, design: .rounded))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .foregroundStyle(ink)
                .padding(24)
            }
            .background(Color(red: 0.93, green: 0.90, blue: 0.80))
            .navigationTitle("Pouch")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .font(.system(size: 17, weight: .semibold, design: .rounded))
                        .foregroundStyle(cream)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(Capsule().fill(Color(red: 0.12, green: 0.18, blue: 0.12)))
                }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }

    private func countCard(kind: CloverKind, count: Int) -> some View {
        VStack(spacing: 10) {
            CloverGlyph(kind: kind, showsGlow: kind == .four)
                .frame(height: 88)
            Text(kind.title)
                .font(.system(size: 15, weight: .semibold, design: .rounded))
            Text("\(count)")
                .font(.system(size: 28, weight: .semibold, design: .rounded))
                .monospacedDigit()
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 18)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(Color(red: 0.12, green: 0.18, blue: 0.12).opacity(0.08))
        )
    }
}

struct SpecimenOverlay: View {
    let moment: SpecimenMoment

    @State private var zoom: CGFloat = 0.28
    @State private var fade: Double = 0

    var body: some View {
        ZStack {
            Color(red: 0.08, green: 0.12, blue: 0.08).opacity(0.42)
                .ignoresSafeArea()
            VStack(spacing: 18) {
                CloverGlyph(kind: moment.kind, showsGlow: true)
                    .frame(width: 220, height: 220)
                    .scaleEffect(zoom)
                    .opacity(fade)
                Text(moment.caption)
                    .font(.system(size: 18, weight: .medium, design: .rounded))
                    .foregroundStyle(Color(red: 0.95, green: 0.90, blue: 0.82))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 28)
                    .opacity(fade)
            }
        }
        .allowsHitTesting(false)
        .onAppear {
            withAnimation(.easeOut(duration: 0.48)) {
                zoom = 1.14
                fade = 1
            }
            withAnimation(.easeInOut(duration: 0.32).delay(0.48)) {
                zoom = 1.0
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(moment.caption)
    }
}
