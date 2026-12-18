import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var center: ApprovalCenter

    var body: some View {
        TabView {
            NavigationStack { RulesView() }
                .tabItem { Label("Rules", systemImage: "list.bullet.rectangle") }
            NavigationStack { AuditLogView() }
                .tabItem { Label("Audit Log", systemImage: "clock.arrow.circlepath") }
            NavigationStack { SettingsView() }
                .tabItem { Label("Settings", systemImage: "gearshape") }
        }
        // One approval sheet at a time, for the oldest pending request.
        .sheet(item: Binding(get: { center.current }, set: { _ in })) { req in
            ApprovalSheet(request: req)
                .interactiveDismissDisabled()   // must choose Run or Cancel explicitly
        }
    }
}

struct RulesView: View {
    @EnvironmentObject private var center: ApprovalCenter
    @EnvironmentObject private var store: RuleStore
    @State private var editing: Rule?

    var body: some View {
        List {
            if !center.automationsEnabled {
                Label("Automations are OFF (kill switch). Requests are blocked and logged.",
                      systemImage: "exclamationmark.octagon.fill")
                    .foregroundColor(.red)
            }
            ForEach($store.rules) { $rule in
                HStack {
                    Button { editing = rule } label: {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(rule.name).font(.headline)
                            Text(rule.steps.map(\.kindTitle).joined(separator: " → "))
                                .font(.caption).foregroundColor(.secondary)
                            if !rule.problems.isEmpty {
                                Text(rule.problems.joined(separator: " · ")).font(.caption2).foregroundColor(.orange)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    Button("Run…") { center.request(rule, source: .manual) }
                        .buttonStyle(.bordered)
                        .disabled(!center.automationsEnabled || !rule.enabled || !rule.problems.isEmpty)
                }
                .swipeActions(edge: .leading) {
                    Button(rule.enabled ? "Disable" : "Enable") { rule.enabled.toggle() }.tint(.gray)
                }
                .opacity(rule.enabled ? 1 : 0.5)
            }
            .onDelete { store.rules.remove(atOffsets: $0) }
        }
        .navigationTitle("Rules")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button { editing = Rule(name: "New rule") } label: { Image(systemName: "plus") }
            }
            ToolbarItem(placement: .navigationBarLeading) {
                Toggle(isOn: $center.automationsEnabled) {
                    Image(systemName: center.automationsEnabled ? "power.circle.fill" : "power.circle")
                }
                .toggleStyle(.button)
                .tint(center.automationsEnabled ? .green : .red)
                .accessibilityLabel("Kill switch")
            }
        }
        .sheet(item: $editing) { r in
            NavigationStack {
                RuleEditor(rule: r) { saved in
                    if let i = store.rules.firstIndex(where: { $0.id == saved.id }) { store.rules[i] = saved }
                    else { store.rules.append(saved) }
                }
            }
        }
        .overlay(alignment: .bottom) {
            if let m = center.lastMessage {
                Text(m).font(.footnote).padding(8).background(.thinMaterial, in: Capsule()).padding()
                    .onTapGesture { center.lastMessage = nil }
            }
        }
    }
}

struct ApprovalSheet: View {
    @EnvironmentObject private var center: ApprovalCenter
    let request: RunRequest

    var body: some View {
        NavigationStack {
            List {
                Section {
                    LabeledContent("Rule", value: request.rule.name)
                    LabeledContent("Requested by", value: request.source.rawValue)
                    LabeledContent("At", value: request.requestedAt.formatted(date: .omitted, time: .standard))
                }
                Section("Exactly what will happen, in order") {
                    ForEach(Array(request.rule.steps.enumerated()), id: \.offset) { i, step in
                        VStack(alignment: .leading, spacing: 4) {
                            Text("\(i + 1). \(step.plainDescription)")
                            if let url = step.resolvedURL {
                                Text(url.absoluteString).font(.caption.monospaced()).foregroundColor(.secondary)
                                    .textSelection(.enabled)
                            }
                        }
                    }
                }
                if !request.rule.warnings.isEmpty || request.rule.steps.contains(where: \.leavesApp) {
                    Section("Warnings") {
                        ForEach(request.rule.warnings, id: \.self) { Label($0, systemImage: "exclamationmark.triangle.fill").foregroundColor(.orange) }
                        if request.rule.steps.contains(where: \.leavesApp) {
                            Label("The last step opens another app.", systemImage: "arrow.up.forward.app")
                        }
                    }
                }
                if request.source != .manual {
                    Section {
                        Text("This request came from outside the app. If you did not trigger it, tap Cancel and consider turning the kill switch off.")
                            .font(.footnote)
                    }
                }
            }
            .navigationTitle("Approve automation?")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", role: .cancel) { center.deny(request) }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Run") { center.approve(request) }
                        .disabled(!center.automationsEnabled)
                }
            }
        }
    }
}

struct AuditLogView: View {
    @EnvironmentObject private var log: AuditLog
    @State private var confirmClear = false

    var body: some View {
        List(log.entries) { e in
            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    Text(e.outcome.rawValue.uppercased()).font(.caption.bold()).foregroundColor(color(e.outcome))
                    Text(e.rule).font(.subheadline)
                    Spacer()
                    Text(e.ts.formatted(date: .numeric, time: .standard)).font(.caption2).foregroundColor(.secondary)
                }
                if !e.detail.isEmpty { Text(e.detail).font(.caption).foregroundColor(.secondary) }
                Text(e.source.rawValue).font(.caption2).foregroundColor(.secondary)
            }
        }
        .overlay { if log.entries.isEmpty { Text("No entries").foregroundColor(.secondary) } }
        .navigationTitle("Audit Log")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                ShareLink(item: log.fileURL) { Image(systemName: "square.and.arrow.up") }   // JSONL export
            }
            ToolbarItem(placement: .navigationBarLeading) {
                Button("Clear", role: .destructive) { confirmClear = true }
            }
        }
        .confirmationDialog("Clear the audit log?", isPresented: $confirmClear, titleVisibility: .visible) {
            Button("Clear log", role: .destructive) { log.clear() }
        } message: { Text("The clearing itself is recorded as the first new entry.") }
    }

    private func color(_ o: AuditEntry.Outcome) -> Color {
        switch o {
        case .succeeded, .approved: return .green
        case .failed, .blocked: return .red
        case .denied: return .orange
        case .requested: return .blue
        }
    }
}

struct SettingsView: View {
    @EnvironmentObject private var center: ApprovalCenter
    @State private var flags = AppFlags.all()

    var body: some View {
        Form {
            Section {
                Toggle("Automations enabled", isOn: $center.automationsEnabled)
            } header: { Text("Kill switch") } footer: {
                Text("When off, every request (in-app, URL scheme, Shortcuts) is blocked and logged, and pending requests are cancelled.")
            }
            Section("Pending requests") {
                if center.pending.isEmpty { Text("None").foregroundColor(.secondary) }
                ForEach(center.pending) { r in LabeledContent(r.rule.name, value: r.source.rawValue) }
            }
            Section {
                ForEach(flags, id: \.0) { k, v in LabeledContent(k, value: v ? "ON" : "OFF") }
                if flags.isEmpty { Text("No flags set yet").foregroundColor(.secondary) }
            } header: { Text("App flags (changed by “Set app flag” steps)") }
            Section {
                Text("Shortcuts → Open URLs → __LOWER__://run?rule=<Rule Name>").font(.caption.monospaced())
                Text("The app opens and shows the approval sheet. Nothing runs until you tap Run.").font(.footnote)
            } header: { Text("Request from Shortcuts") }
            Section("Privacy") {
                Text("No background execution, no network calls of its own, no contacts/photos/location/pasteboard reading. The audit log stays in this app's Documents folder.")
                    .font(.footnote)
            }
        }
        .navigationTitle("Settings")
        .onAppear { flags = AppFlags.all() }
    }
}
