import Foundation

struct Note: Identifiable, Codable, Equatable {
    var id = UUID()
    var title: String
    var created = Date()
}

/// Tiny JSON-file store in the app's Documents directory (portable format).
final class NoteStore: ObservableObject {
    @Published private(set) var notes: [Note] = []
    @Published var lastError: String?

    private let url: URL = {
        let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
            ?? URL(fileURLWithPath: NSTemporaryDirectory())
        return dir.appendingPathComponent("__LOWER__-notes.json")
    }()

    init() { load() }

    func add(_ title: String) {
        notes.insert(Note(title: title), at: 0)
        save()
    }

    func remove(at offsets: IndexSet) {
        notes.remove(atOffsets: offsets)
        save()
    }

    private func load() {
        guard FileManager.default.fileExists(atPath: url.path) else { return }
        switch Result<[Note], Error>.catching("notes.load", {
            try JSONDecoder().decode([Note].self, from: Data(contentsOf: url))
        }) {
        case .success(let n): notes = n
        case .failure(let e): lastError = "load: \(e.localizedDescription)"
        }
    }

    private func save() {
        let r = Result<Void, Error>.catching("notes.save") {
            let enc = JSONEncoder()
            enc.outputFormatting = [.prettyPrinted, .sortedKeys]
            enc.dateEncodingStrategy = .iso8601
            try enc.encode(notes).write(to: url, options: .atomic)
        }
        if case .failure(let e) = r { lastError = "save: \(e.localizedDescription)" }
    }
}
