import SwiftUI

struct SettingsSheet: View {
    @Bindable var session: GameSession
    @Environment(\.dismiss) private var dismiss

    private let cream = Color(red: 0.95, green: 0.90, blue: 0.82)
    private let ink = Color(red: 0.14, green: 0.18, blue: 0.12)

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Music")
                            .font(.system(size: 20, weight: .semibold, design: .rounded))
                        Toggle("Play pad", isOn: musicBinding)
                            .font(.system(size: 17, design: .rounded))
                            .tint(Color(red: 0.37, green: 0.56, blue: 0.33))
                            .frame(minHeight: 44)
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Volume")
                                .font(.system(size: 15, design: .rounded))
                            Slider(value: volumeBinding, in: 0...1)
                                .tint(Color(red: 0.37, green: 0.56, blue: 0.33))
                                .frame(minHeight: 44)
                        }
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Walking")
                            .font(.system(size: 20, weight: .semibold, design: .rounded))
                        Picker("Control", selection: modeBinding) {
                            ForEach(ControlMode.allCases) { mode in
                                Text(mode.title).tag(mode)
                            }
                        }
                        .pickerStyle(.segmented)
                        .frame(minHeight: 44)

                        VStack(alignment: .leading, spacing: 8) {
                            Text("Walk sensitivity")
                                .font(.system(size: 15, design: .rounded))
                            Slider(value: sensitivityBinding, in: 0.5...2)
                                .tint(Color(red: 0.37, green: 0.56, blue: 0.33))
                                .frame(minHeight: 44)
                        }

                        if session.motionDenied {
                            Text(PrivacyCopy.motionDenied)
                                .font(.system(size: 15, design: .rounded))
                                .fixedSize(horizontal: false, vertical: true)
                        } else if !session.walkHardwareAvailable {
                            Text(PrivacyCopy.motionUnavailable)
                                .font(.system(size: 15, design: .rounded))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }

                    Text(PrivacyCopy.settingsLine)
                        .font(.system(size: 15, design: .rounded))
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 8)

                    if session.totalCollected > 0 {
                        Text("Rucksack: \(session.fourLeafCount) four-leaf, \(session.threeLeafCount) three-leaf. Local only.")
                            .font(.system(size: 15, design: .rounded))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .foregroundStyle(ink)
                .padding(24)
            }
            .background(Color(red: 0.93, green: 0.90, blue: 0.80))
            .navigationTitle("Settings")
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

    private var musicBinding: Binding<Bool> {
        Binding(get: { session.musicEnabled }, set: { session.setMusicEnabled($0) })
    }

    private var volumeBinding: Binding<Float> {
        Binding(get: { session.musicVolume }, set: { session.setMusicVolume($0) })
    }

    private var modeBinding: Binding<ControlMode> {
        Binding(get: { session.controlMode }, set: { session.setControlMode($0) })
    }

    private var sensitivityBinding: Binding<Float> {
        Binding(get: { session.walkSensitivity }, set: { session.setWalkSensitivity($0) })
    }
}
