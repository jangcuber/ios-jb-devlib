import UIKit

/// The only place where automations are executed.
///
/// Invariants (do not weaken these when extending the template):
///  1. Nothing runs without `approve(_:)`, which is only called from the approval sheet's
///     "Run" button (an explicit user tap). URL-scheme and App Intent requests only *queue*.
///  2. The global kill switch is checked when a request is queued AND again right before running.
///  3. Every request, approval, denial, block and step result is appended to the audit log.
///  4. No timers, background tasks or notifications trigger anything.
@MainActor
final class ApprovalCenter: ObservableObject {
    static let shared = ApprovalCenter()

    let rules = RuleStore()
    let log = AuditLog()

    @Published private(set) var pending: [RunRequest] = []
    @Published private(set) var isRunning = false
    @Published var lastMessage: String?

    /// Global kill switch. false = every request is blocked and logged.
    @Published var automationsEnabled: Bool {
        didSet {
            UserDefaults.standard.set(automationsEnabled, forKey: Self.enabledKey)
            log.record("(kill switch)", .manual, .succeeded, automationsEnabled ? "automations ENABLED" : "automations DISABLED")
            if !automationsEnabled { denyAll(reason: "kill switch turned off") }
        }
    }

    static let enabledKey = "automationsEnabled"
    static let maxPending = 5

    private init() {
        let d = UserDefaults.standard
        automationsEnabled = d.object(forKey: Self.enabledKey) as? Bool ?? true
    }

    var current: RunRequest? { pending.first }

    // MARK: Requests (never execute here)

    @discardableResult
    func request(_ rule: Rule, source: RequestSource) -> Bool {
        guard automationsEnabled else {
            log.record(rule.name, source, .blocked, "kill switch is off"); lastMessage = "Automations are turned off"
            return false
        }
        guard rule.enabled else { log.record(rule.name, source, .blocked, "rule disabled"); return false }
        let problems = rule.problems
        guard problems.isEmpty else {
            log.record(rule.name, source, .blocked, "invalid: " + problems.joined(separator: "; ")); return false
        }
        guard !pending.contains(where: { $0.rule.id == rule.id }) else {
            log.record(rule.name, source, .blocked, "already waiting for approval"); return false
        }
        guard pending.count < Self.maxPending else {
            log.record(rule.name, source, .blocked, "too many pending requests"); return false
        }
        pending.append(RunRequest(rule: rule, source: source))
        log.record(rule.name, source, .requested, "\(rule.steps.count) step(s) waiting for approval")
        return true
    }

    /// Entry point for __LOWER__://run?rule=<name>
    func handleIncomingURL(_ url: URL) {
        guard url.scheme?.lowercased() == "__LOWER__" else { return }
        let c = URLComponents(url: url, resolvingAgainstBaseURL: false)
        guard url.host == "run", let name = c?.queryItems?.first(where: { $0.name == "rule" })?.value else {
            log.record("(unknown)", .urlScheme, .blocked, "unrecognised URL: \(url.absoluteString.prefix(200))")
            return
        }
        guard let rule = rules.rule(named: name) else {
            log.record(name, .urlScheme, .blocked, "no rule with that name"); return
        }
        request(rule, source: .urlScheme)
    }

    // MARK: Decisions (called only from the approval UI)

    func deny(_ req: RunRequest) {
        pending.removeAll { $0.id == req.id }
        log.record(req.rule.name, req.source, .denied, "user cancelled")
    }

    private func denyAll(reason: String) {
        for r in pending { log.record(r.rule.name, r.source, .denied, reason) }
        pending.removeAll()
    }

    func approve(_ req: RunRequest) {
        pending.removeAll { $0.id == req.id }
        // Re-check everything at execution time (state may have changed while the sheet was up).
        guard automationsEnabled else { log.record(req.rule.name, req.source, .blocked, "kill switch is off"); return }
        // Use the stored rule if it was edited meanwhile? No: run exactly what the user saw.
        let rule = req.rule
        guard rule.problems.isEmpty else { log.record(rule.name, req.source, .blocked, "invalid at run time"); return }
        log.record(rule.name, req.source, .approved, rule.steps.map(\.plainDescription).joined(separator: " → "))
        isRunning = true
        run(rule.steps[...], rule: rule, source: req.source)
    }

    private func run(_ steps: ArraySlice<Step>, rule: Rule, source: RequestSource) {
        guard let step = steps.first else {
            isRunning = false
            lastMessage = "“\(rule.name)” finished"
            return
        }
        let rest = steps.dropFirst()
        let label = "step.\(step.kindTitle)"
        switch step {
        case .setFlag(let k, let v):
            let r = dlRun(label) { AppFlags.set(k, v) }
            finish(step, r.map { _ in "" }, rule, source); run(rest, rule: rule, source: source)
        case .copyText(let t):
            let r = dlRun(label) { UIPasteboard.general.string = t }
            finish(step, r.map { _ in "" }, rule, source); run(rest, rule: rule, source: source)
        case .openURL, .runShortcut:
            guard let url = step.resolvedURL, URLPolicy.check(url).ok else {
                finish(step, .failure(DLError.invalidArgument("URL rejected by policy")), rule, source)
                isRunning = false
                return
            }
            UIApplication.shared.open(url, options: [:]) { [weak self] ok in
                Task { @MainActor in
                    guard let self = self else { return }
                    self.finish(step, ok ? .success(url.absoluteString) : .failure(DLError.failed("no app handled \(url.scheme ?? "")://")),
                                rule, source)
                    self.run(rest, rule: rule, source: source)   // always empty: leaving step must be last
                }
            }
        }
    }

    private func finish(_ step: Step, _ r: Result<String, Error>, _ rule: Rule, _ source: RequestSource) {
        switch r {
        case .success(let d): log.record(rule.name, source, .succeeded, step.plainDescription + (d.isEmpty ? "" : " [\(d)]"))
        case .failure(let e): log.record(rule.name, source, .failed, "\(step.plainDescription): \(e)")
        }
    }
}
