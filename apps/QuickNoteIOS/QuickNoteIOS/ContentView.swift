import SwiftUI

struct ContentView: View {
    @ObservedObject var viewModel: QuickNoteViewModel

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: AppSpacing.md) {
                ZStack(alignment: .topLeading) {
                    TextEditor(text: $viewModel.text)
                        .font(.appBody)
                        .scrollContentBackground(.hidden)
                        .padding(AppSpacing.sm)
                        .accessibilityLabel("Notizfeld")
                        .onChange(of: viewModel.text) { _, newValue in
                            viewModel.save(text: newValue)
                        }

                    if viewModel.text.isEmpty {
                        Text("Tippe hier deine Notiz …")
                            .font(.appBody)
                            .foregroundStyle(.appTextSecondary)
                            .padding(.horizontal, AppSpacing.md)
                            .padding(.vertical, AppSpacing.lg)
                            .allowsHitTesting(false)
                    }
                }
                .background(
                    RoundedRectangle(cornerRadius: AppRadius.md)
                        .fill(Color.appSecondaryBackground)
                        .overlay(
                            RoundedRectangle(cornerRadius: AppRadius.md)
                                .stroke(Color.appBorder, lineWidth: 1)
                        )
                )

                Spacer(minLength: 0)
            }
            .padding(AppSpacing.lg)
            .background(Color.appBackground)
            .navigationTitle("QuickNote")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Text("\(viewModel.characterCount)")
                        .font(.appMono)
                        .foregroundStyle(.appTextSecondary)
                        .accessibilityLabel("\(viewModel.characterCount) Zeichen")
                }
                ToolbarItem(placement: .topBarLeading) {
                    Button(role: .destructive) {
                        viewModel.clear()
                    } label: {
                        Label("Löschen", systemImage: "trash")
                    }
                    .disabled(viewModel.text.isEmpty)
                    .accessibilityLabel("Notiz löschen")
                }
            }
        }
    }
}

#Preview {
    ContentView(viewModel: QuickNoteViewModel())
}
