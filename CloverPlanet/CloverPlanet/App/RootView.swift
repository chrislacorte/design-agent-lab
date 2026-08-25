import SwiftUI

struct RootView: View {
    @Bindable var session: GameSession

    var body: some View {
        ZStack {
            PlayView(session: session)
            if !session.hasSeenIntro {
                IntroOverlay {
                    session.completeIntro()
                }
            }
        }
    }
}

private struct IntroOverlay: View {
    var onBegin: () -> Void

    var body: some View {
        ZStack {
            Color(red: 0.10, green: 0.16, blue: 0.10).opacity(0.55)
                .ignoresSafeArea()
            VStack(spacing: 22) {
                Text(PrivacyCopy.introTitle)
                    .font(.system(size: 34, weight: .semibold, design: .rounded))
                Text(PrivacyCopy.introBody)
                    .font(.system(size: 17, weight: .regular, design: .rounded))
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: 320)
                Button(action: onBegin) {
                    Text(PrivacyCopy.introBegin)
                        .font(.system(size: 18, weight: .semibold, design: .rounded))
                        .foregroundStyle(Color(red: 0.95, green: 0.90, blue: 0.82))
                        .frame(minWidth: 160, minHeight: 52)
                        .background(
                            Capsule().fill(Color(red: 0.12, green: 0.18, blue: 0.12).opacity(0.88))
                        )
                }
                .buttonStyle(.plain)
            }
            .foregroundStyle(Color(red: 0.95, green: 0.90, blue: 0.82))
            .padding(28)
            .background(
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .fill(Color(red: 0.12, green: 0.18, blue: 0.12).opacity(0.82))
            )
            .padding(28)
        }
        .accessibilityElement(children: .contain)
    }
}
