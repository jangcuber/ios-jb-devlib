import AppIntents

// App Intents stub (iOS 16+).
//
// It compiles with Theos, but Theos does NOT run Xcode's `appintentsmetadataprocessor`, so the
// app bundle has no Metadata.appintents and the intent will NOT appear in the Shortcuts app
// when built with Theos. Build with Xcode (see README) to get it listed. Until then, use the
// URL scheme from Shortcuts: "Open URLs" → __LOWER__://run?rule=<Rule Name>.
//
// Even through the intent, the rule is only QUEUED: the app opens and the user must tap
// "Run" in the approval sheet.

struct RequestRuleIntent: AppIntent {
    static var title: LocalizedStringResource = "Request Automation"
    static var description = IntentDescription("Asks __NAME__ to run a rule. Nothing happens until you approve it in the app.")
    static var openAppWhenRun: Bool = true

    @Parameter(title: "Rule name")
    var ruleName: String

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let center = ApprovalCenter.shared
        guard let rule = center.rules.rule(named: ruleName) else {
            center.log.record(ruleName, .appIntent, .blocked, "no rule with that name")
            return .result(dialog: "No rule named \(ruleName).")
        }
        let queued = center.request(rule, source: .appIntent)
        return .result(dialog: queued ? "Waiting for your approval in __NAME__." : "Request was blocked. See the audit log.")
    }
}
