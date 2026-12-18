// DLResult+ObjC.swift — devlib component "error-handling" (MIT, original code)
//
// Requires DLErrorHandling.m in the target AND `#import "DLErrorHandling.h"` in the
// Swift bridging header (Theos: <Target>-Bridging-Header.h or <Target>_SWIFT_BRIDGING_HEADER).
// Bridges the ObjC @try/@catch boundary into Swift Result.

import Foundation

/// Runs `body` inside an Objective-C @try/@catch. NSExceptions become `.failure(DLError.objcException)`.
/// Swift errors thrown by `body` are also returned as `.failure`. The ObjC circuit breaker
/// (DLCircuit*) applies to `label`.
public func dlTryObjC<T>(_ label: String, _ body: () throws -> T) -> Result<T, Error> {
    var value: T?
    var swiftError: Error?
    var nsError: NSError?
    let ok = DLTry(label, {
        do { value = try body() } catch { swiftError = error }
    }, &nsError)
    if let e = swiftError { DLErrorLog.log(label, e); return .failure(e) }
    if ok, let v = value { return .success(v) }
    if let e = nsError {
        if e.code == DLErrorCode.circuitOpen.rawValue { return .failure(DLError.circuitOpen(label)) }
        return .failure(DLError.objcException(name: e.userInfo[DLErrorExceptionNameKey] as? String ?? "?",
                                              reason: e.userInfo[DLErrorExceptionReasonKey] as? String ?? ""))
    }
    return .failure(DLError.failed("\(label): no value"))
}

/// Result-returning wrapper over DLInvoke (signature-checked dynamic call).
public func dlInvoke(_ target: AnyObject?, _ selector: String, _ args: [Any] = []) -> Result<Any?, Error> {
    var err: NSError?
    let r = DLInvoke(target, selector, args, &err)
    if let err = err { return .failure(err) }
    return .success(r is NSNull ? nil : r)
}
