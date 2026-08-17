import SwiftUI

struct ContentView: View {
    @ObservedObject var viewModel: QuickNoteViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            HStack {
                Text("QuickNote")
                    .font(.appTitle)
                Spacer()
                Text("\(viewModel.characterCount)")
                    .font(.appMono)
                    .foregroundStyle(.appTextSecondary)
            }

            TextEditor(text: $viewModel.text)
                .font(.appBody)
                .frame(minWidth: 280, minHeight: 120)
                .scrollContentBackground(.hidden)
                .padding(AppSpacing.sm)
                .background(
                    RoundedRectangle(cornerRadius: AppRadius.md)
                        .fill(Color.appBackground)
                        .overlay(
                            RoundedRectangle(cornerRadius: AppRadius.md)
                                .stroke(Color.appBorder, lineWidth: 1)
                        )
                )
                .onChange(of: viewModel.text) { _, newValue in
                    viewModel.save(text: newValue)
                }

            HStack {
                Spacer()
                Button(role: .destructive) {
                    viewModel.clear()
                } label: {
                    Label("Löschen", systemImage: "trash")
                }
                .disabled(viewModel.text.isEmpty)
            }
        }
        .padding(AppSpacing.lg)
        .frame(width: 320)
    }
}

#Preview {
    ContentView(viewModel: QuickNoteViewModel())
}
