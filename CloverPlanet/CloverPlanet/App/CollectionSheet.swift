import SwiftUI

struct CollectionSheet: View {
    @Bindable var session: GameSession
    @Environment(\.dismiss) private var dismiss

    private let cream = Color(red: 0.95, green: 0.90, blue: 0.82)
    private let ink = Color(red: 0.14, green: 0.18, blue: 0.12)
    private let slotCount = 12

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    HStack(spacing: 14) {
                        SackGlyph()
                            .frame(width: 36, height: 36)
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Rucksack")
                                .font(.system(size: 20, weight: .semibold, design: .rounded))
                            Text(session.totalCollected == 0
                                 ? PrivacyCopy.sackEmpty
                                 : "\(session.fourLeafCount) four-leaf · \(session.threeLeafCount) three-leaf")
                                .font(.system(size: 15, design: .rounded))
                        }
                    }

                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 4), spacing: 10) {
                        ForEach(0..<slotCount, id: \.self) { index in
                            slot(at: index)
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
            .navigationTitle("Rucksack")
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

    private func slot(at index: Int) -> some View {
        let kind = session.recentKinds.indices.contains(index) ? session.recentKinds[index] : nil
        return ZStack {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color(red: 0.12, green: 0.18, blue: 0.12).opacity(kind == nil ? 0.06 : 0.12))
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Color(red: 0.12, green: 0.18, blue: 0.12).opacity(0.12), lineWidth: 1)
            if let kind {
                CloverGlyph(kind: kind, showsGlow: kind == .four)
                    .padding(8)
            }
        }
        .frame(height: 72)
        .accessibilityLabel(kind?.title ?? "Empty pocket")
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
