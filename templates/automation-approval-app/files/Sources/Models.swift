import Foundation

/// One step of an automation. Deliberately small and shell-free:
/// no scripts, no private API, no reading of user data.
enum Step: Codable, Hashable, Identifiable {
    /// Open any URL / app URL scheme (leaves the app if another app handles it).
    case openURL(String)
    /// Run an Apple Shortcut by name via shortcuts://run-shortcut (leaves the app).
    case runShortcut(name: String, input: String?)
    /// Set one of THIS app's own settings (UserDefaults key under "flag.").
    case setFlag(key: String, value: Bool)
    /// Put text on the pasteboard (write only — the app never reads the pasteboard).
    case copyText(String)

    var id: String { "\(self)" }

    var kindTitle: String {
        switch self {
        case .openURL: return "Open URL"
        case .runShortcut: return "Run Shortcut"
        case .setFlag: return "Set app flag"
        case .copyText: return "Copy text"
        }
    }

    /// The exact effect, shown verbatim in the approval dialog.
    var plainDescription: String {
        switch self {
        case .openURL(let s): return "Open \(s)"
        case .runShortcut(let n, let i):
            return "Run the Shortcut “\(n)”" + (i.map { " with text input “\($0)”" } ?? "") + " (opens the Shortcuts app)"
        case .setFlag(let k, let v): return "Set this app's setting “\(k)” to \(v ? "ON" : "OFF")"
        case .copyText(let t): return "Copy “\(t.prefix(80))\(t.count > 80 ? "…" : "")” to the clipboard"
        }
    }

    /// The concrete URL that will be opened, if any.
    var resolvedURL: URL? {
        switch self {
        case .openURL(let s): return URL(string: s)
        case .runShortcut(let name, let input):
            var c = URLComponents()
            c.scheme = "shortcuts"
            c.host = "run-shortcut"
            var q = [URLQueryItem(name: "name", value: name)]
            if let input = input, !input.isEmpty {
                q.append(URLQueryItem(name: "input", value: "text"))
                q.append(URLQueryItem(name: "text", value: input))
            }
            c.queryItems = q
            return c.url
        default: return nil
        }
    }

    var leavesApp: Bool { resolvedURL != nil }
}

enum URLPolicy {
    /// Never allowed.
    static let blockedSchemes: Set<String> = ["file", "javascript", "data", "about"]
    /// Allowed, but flagged loudly in the approval dialog (can call, message, pay, change settings, install).
    static let sensitiveSchemes: Set<String> = ["tel", "telprompt", "sms", "facetime", "facetime-audio", "mailto",
                                                "itms-services", "prefs", "app-prefs", "wallet", "shoebox"]

    static func check(_ url: URL?) -> (ok: Bool, warning: String?) {
        guard let url = url, let scheme = url.scheme?.lowercased(), !scheme.isEmpty else {
            return (false, "Not a valid URL")
        }
        if blockedSchemes.contains(scheme) { return (false, "Scheme “\(scheme):” is not allowed") }
        if sensitiveSchemes.contains(scheme) {
            return (true, "“\(scheme):” can place calls, send messages, install apps or change settings")
        }
        return (true, nil)
    }
}

struct Rule: Codable, Hashable, Identifiable {
    var id = UUID()
    var name: String
    var note: String = ""
    var enabled = true
    var steps: [Step] = []

    /// Validation shown in the editor and enforced again right before execution.
    /// Rule: at most one step may leave the app, and it must be the last one — otherwise
    /// later steps would run while the app is in the background.
    var problems: [String] {
        var p: [String] = []
        if name.trimmingCharacters(in: .whitespaces).isEmpty { p.append("Name is empty") }
        if steps.isEmpty { p.append("No steps") }
        let leaving = steps.indices.filter { steps[$0].leavesApp }
        if leaving.count > 1 { p.append("Only one step may open a URL / Shortcut") }
        if let i = leaving.first, i != steps.count - 1 { p.append("The URL / Shortcut step must be last") }
        for s in steps {
            if s.leavesApp {
                let c = URLPolicy.check(s.resolvedURL)
                if !c.ok { p.append(c.warning ?? "Invalid URL") }
            }
            if case .setFlag(let k, _) = s, k.trimmingCharacters(in: .whitespaces).isEmpty { p.append("Flag key is empty") }
            if case .runShortcut(let n, _) = s, n.trimmingCharacters(in: .whitespaces).isEmpty { p.append("Shortcut name is empty") }
        }
        return p
    }

    var warnings: [String] { steps.compactMap { $0.leavesApp ? URLPolicy.check($0.resolvedURL).warning : nil } }
}

/// Where a run request came from (shown to the user and stored in the audit log).
enum RequestSource: String, Codable {
    case manual = "in-app tap"
    case urlScheme = "URL scheme request"
    case appIntent = "Shortcuts / App Intent request"
}

struct RunRequest: Identifiable, Equatable {
    let id = UUID()
    let rule: Rule
    let source: RequestSource
    let requestedAt = Date()
}

/// One line of the append-only audit log (JSON Lines).
struct AuditEntry: Codable, Identifiable, Hashable {
    enum Outcome: String, Codable {
        case approved, denied, blocked, succeeded, failed, requested
    }
    var id = UUID()
    var ts = Date()
    var rule: String
    var source: RequestSource
    var outcome: Outcome
    var detail: String
}
