import SwiftUI

@main
struct __NAME__App: App {
    @StateObject private var library = SnippetLibrary()

    init() { DLErrorLog.tag = "__NAME__" }

    var body: some Scene {
        // Main window. On iPad every "New Window" (⌘⌥N in the app switcher / Dock, or the
        // system's + in Stage Manager) creates another instance of this scene.
        WindowGroup {
            RootView()
                .environmentObject(library)
        }
        .commands { LibraryCommands(library: library) }

        // Secondary window type: one snippet per window (openWindow(id:value:)).
        WindowGroup("Snippet", id: "snippet", for: Snippet.ID.self) { $id in
            SnippetWindow(id: id)
                .environmentObject(library)
        }
    }
}

/// Values the focused window publishes so menu commands can act on its selection.
struct SelectedSnippetKey: FocusedValueKey { typealias Value = Snippet.ID }
struct SidebarSelectionKey: FocusedValueKey { typealias Value = SidebarItem }

extension FocusedValues {
    var selectedSnippet: Snippet.ID? {
        get { self[SelectedSnippetKey.self] }
        set { self[SelectedSnippetKey.self] = newValue }
    }
    var sidebarSelection: SidebarItem? {
        get { self[SidebarSelectionKey.self] }
        set { self[SidebarSelectionKey.self] = newValue }
    }
}

/// Hardware-keyboard menu (hold ⌘ on iPad to see it; menu bar on iPadOS 26+).
struct LibraryCommands: Commands {
    @ObservedObject var library: SnippetLibrary
    @FocusedValue(\.selectedSnippet) private var selected
    @Environment(\.openWindow) private var openWindow

    var body: some Commands {
        CommandGroup(after: .newItem) {
            Button("New Snippet") { library.add() }
                .keyboardShortcut("n", modifiers: .command)
            Button("Open Snippet in New Window") {
                if let id = selected { openWindow(id: "snippet", value: id) }
            }
            .keyboardShortcut("n", modifiers: [.command, .option])
            .disabled(selected == nil)
        }
        CommandMenu("Snippet") {
            Button("Toggle Favorite") { if let id = selected { library.toggleFavorite(id) } }
                .keyboardShortcut("d", modifiers: .command)
                .disabled(selected == nil)
            Button("Delete", role: .destructive) { if let id = selected { library.delete(id) } }
                .keyboardShortcut(.delete, modifiers: .command)
                .disabled(selected == nil)
        }
    }
}
