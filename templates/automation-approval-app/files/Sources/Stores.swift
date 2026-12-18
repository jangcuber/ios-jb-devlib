import Foundation

private func documentsURL(_ name: String) -> URL {
    let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
        ?? URL(fileURLWithPath: NSTemporaryDirectory())
    return dir.appendingPathComponent(name)
}

private let iso: (JSONEncoder, JSONDecoder) = {
    let e = JSONEncoder(); e.dateEncodingStrategy = .iso8601; e.outputFormatting = [.sortedKeys]
    let d = JSONDecoder(); d.dateDecodingStrategy = .iso8601
    return (e, d)
}()

/// Rules, persisted as one JSON array.
@MainActor
final class RuleStore: ObservableObject {
    @Published var rules: [Rule] = [] { didSet { save() } }
    private let url = documentsURL("__LOWER__-rules.json")

    init() {
        if let data = try? Data(contentsOf: url), let r = try? iso.1.decode([Rule].self, from: data) {
            rules = r
        } else {
            rules = [
                Rule(name: "Open Apple Developer", note: "example: open a web page",
                     steps: [.openURL("https://developer.apple.com")]),
                Rule(name: "Focus mode on", note: "example: set a flag, then run a Shortcut",
                     steps: [.setFlag(key: "focus", value: true), .runShortcut(name: "My Focus", input: nil)]),
            ]
        }
    }

    func rule(named name: String) -> Rule? {
        rules.first { $0.name.caseInsensitiveCompare(name) == .orderedSame }
    }

    private func save() {
        let r = Result<Void, Error>.catching("rules.save") {
            try iso.0.encode(rules).write(to: url, options: .atomic)
        }
        _ = r
    }
}

/// Append-only audit log in Documents/<lower>-audit.jsonl. Never uploaded anywhere.
@MainActor
final class AuditLog: ObservableObject {
    @Published private(set) var entries: [AuditEntry] = []
    let fileURL = documentsURL("__LOWER__-audit.jsonl")

    init() {
        guard let text = try? String(contentsOf: fileURL, encoding: .utf8) else { return }
        entries = text.split(separator: "\n").compactMap { try? iso.1.decode(AuditEntry.self, from: Data($0.utf8)) }
            .reversed()
    }

    func record(_ rule: String, _ source: RequestSource, _ outcome: AuditEntry.Outcome, _ detail: String = "") {
        let e = AuditEntry(rule: rule, source: source, outcome: outcome, detail: detail)
        entries.insert(e, at: 0)
        _ = Result<Void, Error>.catching("audit.append") {
            var line = try iso.0.encode(e)
            line.append(0x0A)
            if let h = try? FileHandle(forWritingTo: fileURL) {
                defer { try? h.close() }
                try h.seekToEnd()
                try h.write(contentsOf: line)
            } else {
                try line.write(to: fileURL, options: .atomic)
            }
        }
    }

    /// Clearing is itself logged as the first line of the new file.
    func clear() {
        try? FileManager.default.removeItem(at: fileURL)
        entries = []
        record("(audit log)", .manual, .succeeded, "log cleared by user")
    }
}

/// This app's own settings that `.setFlag` steps may change.
enum AppFlags {
    static let prefix = "flag."
    static func set(_ key: String, _ value: Bool) { UserDefaults.standard.set(value, forKey: prefix + key) }
    static func get(_ key: String) -> Bool { UserDefaults.standard.bool(forKey: prefix + key) }
    static func all() -> [(String, Bool)] {
        UserDefaults.standard.dictionaryRepresentation()
            .compactMap { k, v in k.hasPrefix(prefix) ? (String(k.dropFirst(prefix.count)), (v as? Bool) ?? false) : nil }
            .sorted { $0.0 < $1.0 }
    }
}
