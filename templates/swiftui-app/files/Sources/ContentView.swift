import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var store: NoteStore
    @State private var env = EnvironmentInfo.current()
    @State private var demo: [(String, String)] = []
    @State private var draft = ""

    var body: some View {
        NavigationView {
            List {
                Section("Notes") {
                    HStack {
                        TextField("New note", text: $draft)
                            .onSubmit(add)
                        Button(action: add) { Image(systemName: "plus.circle.fill") }
                            .disabled(draft.trimmingCharacters(in: .whitespaces).isEmpty)
                    }
                    ForEach(store.notes) { note in
                        VStack(alignment: .leading) {
                            Text(note.title)
                            Text(note.created, style: .date).font(.caption).foregroundColor(.secondary)
                        }
                    }
                    .onDelete(perform: store.remove)
                    if let err = store.lastError {
                        Text(err).font(.caption).foregroundColor(.red)
                    }
                }
                Section("Environment") { rows(env.rows) }
                Section("error-handling demo") { rows(demo) }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("__NAME__")
            .toolbar { EditButton() }
            .refreshable { refresh() }
            .onAppear { if demo.isEmpty { refresh() } }
        }
        .navigationViewStyle(.stack)
    }

    @ViewBuilder
    private func rows(_ items: [(String, String)]) -> some View {
        ForEach(Array(items.enumerated()), id: \.offset) { _, row in
            VStack(alignment: .leading, spacing: 2) {
                Text(row.0)
                Text(row.1).font(.caption).foregroundColor(.secondary).textSelection(.enabled)
            }
        }
    }

    private func add() {
        let t = draft.trimmingCharacters(in: .whitespaces)
        guard !t.isEmpty else { return }
        store.add(t)
        draft = ""
    }

    private func refresh() {
        env = EnvironmentInfo.current()
        demo = ErrorHandlingDemo.run()
    }
}
