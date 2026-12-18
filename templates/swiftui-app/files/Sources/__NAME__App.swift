import SwiftUI

@main
struct __NAME__App: App {
    @StateObject private var store = NoteStore()

    init() {
        DLErrorHandlingSetLogTag("__NAME__")
        DLErrorLog.tag = "__NAME__"
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
        }
    }
}
