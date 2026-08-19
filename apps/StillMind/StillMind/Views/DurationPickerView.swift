import SwiftUI

struct DurationPickerView: View {
    @Binding var selectedMinutes: Int
    let isDisabled: Bool

    private let options = [3, 5, 10, 15]

    var body: some View {
        HStack(spacing: AppSpacing.sm) {
            ForEach(options, id: \.self) { minutes in
                Button {
                    selectedMinutes = minutes
                } label: {
                    Text("\(minutes) Min.")
                        .font(.appCaption)
                        .fontWeight(selectedMinutes == minutes ? .semibold : .regular)
                        .foregroundStyle(selectedMinutes == minutes ? Color.white : Color.appTextSecondary)
                        .padding(.horizontal, AppSpacing.md)
                        .padding(.vertical, AppSpacing.sm)
                        .background(
                            Capsule()
                                .fill(selectedMinutes == minutes ? Color.appAccent : Color.appSecondaryBackground)
                        )
                }
                .disabled(isDisabled)
                .accessibilityLabel("\(minutes) Minuten")
                .accessibilityAddTraits(selectedMinutes == minutes ? .isSelected : [])
            }
        }
    }
}

#Preview {
    DurationPickerView(selectedMinutes: .constant(5), isDisabled: false)
        .padding()
}
