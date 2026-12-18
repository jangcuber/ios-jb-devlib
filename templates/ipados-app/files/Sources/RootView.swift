import SwiftUI

/// Three-column NavigationSplitView: sidebar (filters) → list → detail.
/// On iPhone (compact width) it collapses into a navigation stack automatically.
struct RootView: View {
    @EnvironmentObject private var library: SnippetLibrary
    @Environment(\.openWindow) private var openWindow
    @Environment(\.supportsMultipleWindows) private var supportsMultipleWindows
    @Environment(\.horizontalSizeClass) private var hSize

    @State private var sidebar: SidebarItem? = .all
    @State private var selection: Snippet.ID?
    @State private var search = ""
    @State private var columns: NavigationSplitViewVisibility = .all

    var body: some View {
        NavigationSplitView(columnVisibility: $columns) {
            List(selection: $sidebar) {
                Section {
                    ForEach([SidebarItem.all, .favorites]) { item in
                        Label(item.title, systemImage: item.systemImage).tag(item)
                    }
                }
                if !library.tags.isEmpty {
                    Section("Tags") {
                        ForEach(library.tags.map(SidebarItem.tag)) { item in
                            Label(item.title, systemImage: item.systemImage).tag(item)
                        }
                    }
                }
            }
            .navigationTitle("__NAME__")
        } content: {
            let items = library.items(for: sidebar, search: search)
            List(selection: $selection) {
                ForEach(items) { s in
                    SnippetRow(snippet: s)
                        .tag(s.id)
                        .hoverEffect(.highlight)          // pointer hover on iPad trackpad/mouse
                        .contextMenu { rowMenu(s) }        // right-click / long-press
                }
            }
            .overlay { if items.isEmpty { Text("No snippets").foregroundColor(.secondary) } }
            .searchable(text: $search)
            .navigationTitle(sidebar?.title ?? "All")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        var tag = ""
                        if case .tag(let t) = sidebar { tag = t }
                        selection = library.add(tag: tag).id
                    } label: { Label("New", systemImage: "square.and.pencil") }
                    .hoverEffect()
                }
            }
        } detail: {
            if let id = selection, library.snippet(id) != nil {
                SnippetEditor(id: id)
            } else {
                VStack(spacing: 8) {
                    Image(systemName: "doc.text").font(.largeTitle)
                    Text(hSize == .compact ? "Select a snippet" : "Select a snippet, or press ⌘N")
                }
                .foregroundColor(.secondary)
            }
        }
        .focusedSceneValue(\.selectedSnippet, selection)
        .focusedSceneValue(\.sidebarSelection, sidebar)
    }

    @ViewBuilder
    private func rowMenu(_ s: Snippet) -> some View {
        if supportsMultipleWindows {
            Button { openWindow(id: "snippet", value: s.id) } label: {
                Label("Open in New Window", systemImage: "macwindow.badge.plus")
            }
        }
        Button { library.toggleFavorite(s.id) } label: {
            Label(s.favorite ? "Unfavorite" : "Favorite", systemImage: s.favorite ? "star.slash" : "star")
        }
        Button(role: .destructive) {
            if selection == s.id { selection = nil }
            library.delete(s.id)
        } label: { Label("Delete", systemImage: "trash") }
    }
}

struct SnippetRow: View {
    let snippet: Snippet
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(snippet.title).font(.headline).lineLimit(1)
                Text(snippet.body.isEmpty ? " " : snippet.body)
                    .font(.subheadline).foregroundColor(.secondary).lineLimit(2)
            }
            Spacer(minLength: 0)
            if snippet.favorite { Image(systemName: "star.fill").foregroundColor(.yellow) }
        }
        .padding(.vertical, 2)
    }
}

/// Editor that adapts to any window size (Stage Manager resizes freely): no fixed frames,
/// ViewThatFits picks a side-by-side or stacked layout from the available width.
struct SnippetEditor: View {
    @EnvironmentObject private var library: SnippetLibrary
    let id: Snippet.ID
    @State private var draft: Snippet?

    var body: some View {
        Group {
            if let binding = Binding($draft) {
                Form {
                    Section("Title") { TextField("Title", text: binding.title) }
                    Section("Tag") { TextField("tag", text: binding.tag).textInputAutocapitalization(.never) }
                    Section("Body") {
                        TextEditor(text: binding.body)
                            .font(.system(.body, design: .monospaced))
                            .frame(minHeight: 160)
                    }
                    Section {
                        ViewThatFits(in: .horizontal) {
                            HStack { stats }
                            VStack(alignment: .leading) { stats }
                        }
                    }
                }
                .navigationTitle(binding.wrappedValue.title)
                .toolbar {
                    Button { library.toggleFavorite(id); draft = library.snippet(id) } label: {
                        Image(systemName: binding.wrappedValue.favorite ? "star.fill" : "star")
                    }
                    .keyboardShortcut("d", modifiers: .command)
                    .hoverEffect()
                }
            } else {
                Text("Deleted").foregroundColor(.secondary)
            }
        }
        .onAppear { draft = library.snippet(id) }
        .onChange(of: id) { newID in draft = library.snippet(newID) }
        .onChange(of: draft) { new in if let new = new, new != library.snippet(id) { library.update(new) } }
    }

    @ViewBuilder private var stats: some View {
        let s = draft
        Label("\(s?.body.count ?? 0) chars", systemImage: "character.cursor.ibeam")
        Spacer(minLength: 12)
        Label((s?.modified ?? Date()).formatted(date: .abbreviated, time: .shortened), systemImage: "clock")
    }
}

/// Content of the secondary "snippet" window type.
struct SnippetWindow: View {
    @EnvironmentObject private var library: SnippetLibrary
    let id: Snippet.ID?

    var body: some View {
        NavigationStack {
            if let id = id, library.snippet(id) != nil {
                SnippetEditor(id: id)
            } else {
                Text("This snippet no longer exists.").foregroundColor(.secondary)
            }
        }
    }
}
