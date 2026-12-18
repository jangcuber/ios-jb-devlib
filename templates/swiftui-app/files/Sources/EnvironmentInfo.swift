import UIKit

/// Read-only facts about where/how the app runs. Public API + path checks only.
struct EnvironmentInfo {
    let rows: [(String, String)]

    static func current() -> EnvironmentInfo {
        let b = Bundle.main
        let d = UIDevice.current
        return EnvironmentInfo(rows: [
            ("iOS", "\(d.systemName) \(d.systemVersion)"),
            ("Device", machine()),
            ("Bundle ID", b.bundleIdentifier ?? "?"),
            ("Version", b.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "?"),
            ("Install", installKind(b.bundlePath)),
            ("Bundle path", b.bundlePath),
            ("Home", NSHomeDirectory()),
        ])
    }

    static func installKind(_ path: String) -> String {
        if path.hasPrefix("/var/jb/") || path.hasPrefix("/private/var/jb/") { return "rootless jailbreak (/var/jb)" }
        if path.contains("/.jbroot-") { return "roothide jailbreak (jbroot)" }
        if path.hasPrefix("/Applications/") { return "rootful jailbreak (/Applications)" }
        if path.contains("/Containers/Bundle/Application/") { return "app container (App Store / TrollStore / sideload)" }
        return "unknown"
    }

    static func machine() -> String {
        var u = utsname()
        uname(&u)
        return withUnsafeBytes(of: &u.machine) { raw in
            String(decoding: raw.prefix(while: { $0 != 0 }), as: UTF8.self)
        }
    }
}

/// Demonstrates the error-handling component: failures become values, not crashes.
enum ErrorHandlingDemo {
    static func run() -> [(String, String)] {
        var out: [(String, String)] = []
        let model = dlInvoke(dlClassObject("UIDevice"), "currentDevice")
            .flatMap { dlInvoke($0 as AnyObject, "model") }
        out.append(("UIDevice.currentDevice.model", describe(model)))
        out.append(("missing class", describe(dlClass(named: "DLDoesNotExist").map { "\($0)" as Any? }.mapError { $0 as Error })))
        out.append(("missing selector", describe(dlInvoke(UIDevice.current, "definitelyNotASelector"))))
        let caught = dlTryObjC("demo.outOfBounds") { () -> Any? in
            (NSArray() as NSArray).object(at: 3)   // raises NSRangeException in ObjC
        }
        out.append(("NSArray objectAtIndex:3", describe(caught)))
        return out
    }

    private static func dlClassObject(_ name: String) -> AnyObject? {
        (try? dlClass(named: name).get()).map { $0 as AnyObject }
    }

    private static func describe(_ r: Result<Any?, Error>) -> String {
        switch r {
        case .success(let v): return v.map { "\($0)" } ?? "nil"
        case .failure(let e): return "error: \(e)"
        }
    }
}
