import SwiftUI

struct RuleEditor: View {
    @Environment(\.dismiss) private var dismiss
    @State var rule: Rule
    let onSave: (Rule) -> Void

    @State private var newKind = 0
    @State private var text1 = ""
    @State private var text2 = ""
    @State private var flagValue = true

    var body: some View {
        Form {
            Section("Rule") {
                TextField("Name (used by URL / Shortcuts requests)", text: $rule.name)
                TextField("Note", text: $rule.note)
                Toggle("Enabled", isOn: $rule.enabled)
            }
            Section("Steps (run in this order after approval)") {
                ForEach(Array(rule.steps.enumerated()), id: \.offset) { i, s in
                    Text("\(i + 1). \(s.plainDescription)").font(.callout)
                }
                .onDelete { rule.steps.remove(atOffsets: $0) }
                .onMove { rule.steps.move(fromOffsets: $0, toOffset: $1) }
            }
            Section("Add step") {
                Picker("Kind", selection: $newKind) {
                    Text("Open URL").tag(0); Text("Run Shortcut").tag(1)
                    Text("Set app flag").tag(2); Text("Copy text").tag(3)
                }
                switch newKind {
                case 0: TextField("https://… or app-scheme://…", text: $text1).keyboardType(.URL).textInputAutocapitalization(.never)
                case 1:
                    TextField("Shortcut name", text: $text1)
                    TextField("Text input (optional)", text: $text2)
                case 2:
                    TextField("flag key", text: $text1).textInputAutocapitalization(.never)
                    Toggle("Value", isOn: $flagValue)
                default: TextField("Text", text: $text1)
                }
                Button("Add") { addStep() }.disabled(text1.trimmingCharacters(in: .whitespaces).isEmpty)
            }
            if !rule.problems.isEmpty {
                Section("Problems") { ForEach(rule.problems, id: \.self) { Text($0).foregroundColor(.orange) } }
            }
            if !rule.warnings.isEmpty {
                Section("Warnings") { ForEach(rule.warnings, id: \.self) { Text($0).foregroundColor(.orange) } }
            }
        }
        .navigationTitle(rule.name.isEmpty ? "Rule" : rule.name)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") { onSave(rule); dismiss() }
                    .disabled(rule.name.trimmingCharacters(in: .whitespaces).isEmpty)
            }
            ToolbarItem(placement: .navigationBarLeading) { EditButton() }
        }
    }

    private func addStep() {
        let t1 = text1.trimmingCharacters(in: .whitespacesAndNewlines)
        let t2 = text2.trimmingCharacters(in: .whitespacesAndNewlines)
        switch newKind {
        case 0: rule.steps.append(.openURL(t1))
        case 1: rule.steps.append(.runShortcut(name: t1, input: t2.isEmpty ? nil : t2))
        case 2: rule.steps.append(.setFlag(key: t1, value: flagValue))
        default: rule.steps.append(.copyText(t1))
        }
        text1 = ""; text2 = ""
    }
}
