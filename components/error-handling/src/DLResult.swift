// DLResult.swift — devlib component "error-handling" (MIT, original code)
//
// Pure-Swift helpers (no bridging header needed):
//   * DLError: one error type for dynamic lookup / validation failures
//   * dlClass(named:), dlSelector(_:on:)  — NSClassFromString / responds(to:) guards → Result
//   * Result helpers: catching, logging, value(or:), fail-closed `dlRun`
//
// Swift `do/catch` does NOT catch Objective-C NSExceptions. If you need that, compile
// DLErrorHandling.m too and import DLErrorHandling.h in your bridging header, then use
// `dlTryObjC(_:_:)` from DLResult+ObjC.swift (only add that file when the header is bridged).

import Foundation

public enum DLError: Error, CustomStringConvertible, Equatable {
    case classNotFound(String)
    case selectorNotFound(type: String, selector: String)
    case invalidArgument(String)
    case circuitOpen(String)
    case objcException(name: String, reason: String)
    case failed(String)

    public var description: String {
        switch self {
        case .classNotFound(let c): return "class \(c) not found"
        case .selectorNotFound(let t, let s): return "\(t) does not respond to \(s)"
        case .invalidArgument(let m): return "invalid argument: \(m)"
        case .circuitOpen(let l): return "\(l) disabled (circuit open)"
        case .objcException(let n, let r): return "ObjC exception \(n): \(r)"
        case .failed(let m): return m
        }
    }
}

/// Logging hook shared by the helpers. Replace to route into a file logger.
public enum DLErrorLog {
    public static var tag = "devlib"
    public static var sink: ((String) -> Void)? = nil
    public static func log(_ label: String, _ error: Error) {
        let line = "\(label): \(error)"
        NSLog("[%@] %@", tag, line)
        sink?(line)
    }
}

// MARK: - Dynamic lookup

public func dlClass(named name: String) -> Result<AnyClass, DLError> {
    guard !name.isEmpty else { return .failure(.invalidArgument("empty class name")) }
    guard let cls = NSClassFromString(name) else { return .failure(.classNotFound(name)) }
    return .success(cls)
}

/// Returns the selector if `target` responds to it (works for instances and class objects).
public func dlSelector(_ name: String, on target: AnyObject?) -> Result<Selector, DLError> {
    guard let target = target, !name.isEmpty else { return .failure(.invalidArgument("nil target or empty selector")) }
    let sel = NSSelectorFromString(name)
    guard target.responds(to: sel) else {
        return .failure(.selectorNotFound(type: String(describing: type(of: target)), selector: name))
    }
    return .success(sel)
}

/// Calls an object-returning, 0- or 1-object-argument selector after checking it exists.
/// Only use for selectors whose return type is an object (or void) — the runtime cannot
/// verify scalar returns here. For anything richer compile DLErrorHandling.m and use DLInvoke.
public func dlPerform(_ name: String, on target: NSObject?, with arg: Any? = nil) -> Result<Any?, DLError> {
    dlSelector(name, on: target).map { sel in
        let unmanaged = arg == nil ? target!.perform(sel) : target!.perform(sel, with: arg)
        return unmanaged?.takeUnretainedValue()
    }
}

// MARK: - Result helpers

public extension Result {
    /// The success value, or `fallback` (logging the error under `label`).
    func value(or fallback: @autoclosure () -> Success, label: String = "Result") -> Success {
        switch self {
        case .success(let v): return v
        case .failure(let e): DLErrorLog.log(label, e); return fallback()
        }
    }

    /// Logs failures, returns self unchanged (for chaining).
    @discardableResult
    func logged(_ label: String) -> Result {
        if case .failure(let e) = self { DLErrorLog.log(label, e) }
        return self
    }
}

public extension Result where Failure == Error {
    /// `Result { try something() }` with a label for logging.
    static func catching(_ label: String, _ body: () throws -> Success) -> Result<Success, Error> {
        do { return .success(try body()) } catch { DLErrorLog.log(label, error); return .failure(error) }
    }
}

/// In-memory fail-closed breaker for Swift code paths (mirrors DLCircuit* in ObjC).
public final class DLBreaker {
    public static let shared = DLBreaker()
    public var threshold = 3
    public var globallyDisabled = false
    private var failures: [String: Int] = [:]
    private let lock = NSLock()

    public func isClosed(_ label: String) -> Bool {
        lock.lock(); defer { lock.unlock() }
        if globallyDisabled { return false }
        return threshold == 0 || failures[label, default: 0] < threshold
    }
    public func recordFailure(_ label: String) {
        lock.lock(); failures[label, default: 0] += 1; let n = failures[label]!; lock.unlock()
        if threshold > 0 && n == threshold { NSLog("[%@] %@: circuit OPEN after %ld failures", DLErrorLog.tag, label, n) }
    }
    public func reset() { lock.lock(); failures.removeAll(); lock.unlock() }
}

/// Runs `body` unless the breaker for `label` is open. Thrown Swift errors are logged,
/// counted, and returned as `.failure` — the caller then keeps the original behaviour.
@discardableResult
public func dlRun<T>(_ label: String, breaker: DLBreaker = .shared, _ body: () throws -> T) -> Result<T, Error> {
    guard breaker.isClosed(label) else { return .failure(DLError.circuitOpen(label)) }
    do { return .success(try body()) } catch {
        DLErrorLog.log(label, error)
        breaker.recordFailure(label)
        return .failure(error)
    }
}
