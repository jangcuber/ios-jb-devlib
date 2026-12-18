import Foundation

struct Snippet: Identifiable, Codable, Hashable {
    var id = UUID()
    var title: String
    var body: String
    var tag: String
    var favorite = false
    var modified = Date()
}

enum SidebarItem: Hashable, Identifiable {
    case all, favorites, tag(String)
    var id: String {
        switch self {
        case .all: return "all"
        case .favorites: return "favorites"
        case .tag(let t): return "tag:\(t)"
        }
    }
    var title: String {
        switch self {
        case .all: return "All"
        case .favorites: return "Favorites"
        case .tag(let t): return t
        }
    }
    var systemImage: String {
        switch self {
        case .all: return "tray.full"
        case .favorites: return "star"
        case .tag: return "number"
        }
    }
}

/// One store shared by every window (scene). Persisted as JSON in Documents.
@MainActor
final class SnippetLibrary: ObservableObject {
    @Published private(set) var snippets: [Snippet] = []
    @Published var lastError: String?

    private let url: URL = {
        let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
            ?? URL(fileURLWithPath: NSTemporaryDirectory())
        return dir.appendingPathComponent("__LOWER__-library.json")
    }()

    init() {
        load()
        if snippets.isEmpty {
            snippets = [
                Snippet(title: "Hello iPad", body: "Open me in a new window: right-click / long-press → Open in New Window.", tag: "demo"),
                Snippet(title: "Keyboard", body: "⌘N new · ⌘D favorite · ⌘⌫ delete · ⌥⌘N open in new window · ⌘F search", tag: "demo"),
            ]
        }
    }

    var tags: [String] { Array(Set(snippets.map(\.tag))).filter { !$0.isEmpty }.sorted() }

    func items(for sidebar: SidebarItem?, search: String) -> [Snippet] {
        let base: [Snippet]
        switch sidebar ?? .all {
        case .all: base = snippets
        case .favorites: base = snippets.filter(\.favorite)
        case .tag(let t): base = snippets.filter { $0.tag == t }
        }
        let q = search.trimmingCharacters(in: .whitespaces)
        let filtered = q.isEmpty ? base : base.filter {
            $0.title.localizedCaseInsensitiveContains(q) || $0.body.localizedCaseInsensitiveContains(q)
        }
        return filtered.sorted { $0.modified > $1.modified }
    }

    func snippet(_ id: Snippet.ID?) -> Snippet? { snippets.first { $0.id == id } }

    @discardableResult
    func add(tag: String = "") -> Snippet {
        let s = Snippet(title: "Untitled", body: "", tag: tag)
        snippets.append(s)
        save()
        return s
    }

    func update(_ s: Snippet) {
        guard let i = snippets.firstIndex(where: { $0.id == s.id }) else { return }
        var s = s
        s.modified = Date()
        snippets[i] = s
        save()
    }

    func toggleFavorite(_ id: Snippet.ID) {
        guard var s = snippet(id) else { return }
        s.favorite.toggle()
        update(s)
    }

    func delete(_ id: Snippet.ID) {
        snippets.removeAll { $0.id == id }
        save()
    }

    private func load() {
        guard FileManager.default.fileExists(atPath: url.path) else { return }
        let r = Result<[Snippet], Error>.catching("library.load") {
            let dec = JSONDecoder(); dec.dateDecodingStrategy = .iso8601
            return try dec.decode([Snippet].self, from: Data(contentsOf: url))
        }
        switch r {
        case .success(let s): snippets = s
        case .failure(let e): lastError = "load: \(e.localizedDescription)"
        }
    }

    private func save() {
        let r = Result<Void, Error>.catching("library.save") {
            let enc = JSONEncoder()
            enc.outputFormatting = [.prettyPrinted, .sortedKeys]
            enc.dateEncodingStrategy = .iso8601
            try enc.encode(snippets).write(to: url, options: .atomic)
        }
        if case .failure(let e) = r { lastError = "save: \(e.localizedDescription)" }
    }
}
