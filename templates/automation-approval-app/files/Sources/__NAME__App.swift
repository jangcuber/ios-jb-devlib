import SwiftUI

@main
struct __NAME__App: App {
    @StateObject private var center = ApprovalCenter.shared

    init() { DLErrorLog.tag = "__NAME__" }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(center)
                .environmentObject(center.rules)
                .environmentObject(center.log)
                // __LOWER__://run?rule=Name  -> queued, shown in the approval sheet
                .onOpenURL { center.handleIncomingURL($0) }
        }
    }
}
