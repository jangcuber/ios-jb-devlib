// __NAME__ — Orion (Swift) tweak (devlib template: tweak-orion-swift)
import Orion
import __NAME__C
import UIKit
import os.log

private let log = OSLog(subsystem: "__BUNDLE_ID__", category: "tweak")

// Hook groups let you activate hooks per iOS version (like Logos %group).
struct Modern: HookGroup {}

// Entry point. Default-group hooks are activated automatically.
struct __NAME__Tweak: Tweak {
    init() {
        if __NAME__IOSAtLeast(16, 0) {
            Modern().activate()
        }
    }
}

// Hooks -[SpringBoard applicationDidFinishLaunching:]. `targetName` selects a class
// that has no public Swift type; the generic parameter is just its known superclass.
class SpringBoardHook: ClassHook<UIApplication> {
    static let targetName = "SpringBoard"

    func applicationDidFinishLaunching(_ application: AnyObject) {
        orig.applicationDidFinishLaunching(application)
        os_log("SpringBoard finished launching (Orion)", log: log, type: .default)
    }
}

// Only active on iOS 16+ (see __NAME__Tweak.init).
class ModernWindowHook: ClassHook<UIWindow> {
    typealias Group = Modern

    func makeKeyAndVisible() {
        orig.makeKeyAndVisible()
        os_log("makeKeyAndVisible: %{public}@", log: log, type: .debug, String(describing: type(of: target)))
    }
}
