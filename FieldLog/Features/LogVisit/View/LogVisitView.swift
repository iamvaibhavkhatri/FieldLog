import SwiftUI

struct LogVisitView: View {
    @State private var model: LogVisitViewModel
    @Environment(\.dismiss) private var dismiss
    let onSaved: () -> Void

    init(repository: any VisitRepository, onSaved: @escaping () -> Void) {
        _model = State(initialValue: LogVisitViewModel(repository: repository))
        self.onSaved = onSaved
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Shop name") {
                    TextField("Enter shop name", text: $model.draft.shopName)
                        .textInputAutocapitalization(.words)
                        .autocorrectionDisabled()
                }
                Section("Outcome") {
                    ForEach(VisitOutcome.allCases, id: \.self) { outcome in
                        let selected = model.draft.outcome == outcome
                        Button {
                            model.draft.outcome = outcome
                        } label: {
                            HStack {
                                Text(outcome.rawValue).foregroundStyle(.primary)
                                Spacer()
                                Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                                    .foregroundStyle(selected ? Color.accentColor : .secondary)
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(selected ? .isSelected : [])
                    }
                }
                Section {
                    TextField("Add a note (optional)", text: $model.draft.note, axis: .vertical)
                        .lineLimit(3...8)
                } header: {
                    Text("Note")
                } footer: {
                    Label("Saved on this device, even when offline.", systemImage: "iphone")
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle("Log visit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        model.save()
                        if model.saved { onSaved() }
                    }
                    .disabled(!model.draft.isValid || model.saved)
                }
            }
            .alert("Visit wasn’t saved", isPresented: $model.saveFailed) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Your entries are still here. Check available space and try saving again.")
            }
        }
    }
}
