// DLErrorHandling.h — devlib component "error-handling" (MIT, original code)
//
// Small, dependency-free helpers for code that runs inside other processes
// (SpringBoard / app hooks) or that touches private / optional API:
//   * safe dynamic class + selector lookup that returns NSError instead of crashing
//   * NSInvocation-based call with signature validation (object args only)
//   * @try/@catch boundary (DLTry / DL_GUARD) with logging
//   * in-memory circuit breaker: after N exceptions a guarded site disables itself
//     ("fail closed" = keep original behaviour, stop running our code).
//
// IMPORTANT: @catch only catches Objective-C exceptions (NSException).
// It does NOT catch EXC_BAD_ACCESS / SIGSEGV / Swift traps. For crash-loop
// protection across launches use a persistent safe-mode sentinel (see README).

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

FOUNDATION_EXPORT NSErrorDomain const DLErrorDomain;

// Plain NS_ENUM (not NS_ERROR_ENUM) so Swift sees `DLErrorCode` and the Swift `DLError` enum does not clash.
typedef NS_ENUM(NSInteger, DLErrorCode) {
    DLErrorClassNotFound      = 1,
    DLErrorSelectorNotFound   = 2,
    DLErrorBadSignature       = 3,
    DLErrorExceptionCaught    = 4,
    DLErrorInvalidArgument    = 5,
    DLErrorCircuitOpen        = 6,
};

/// userInfo keys
FOUNDATION_EXPORT NSString * const DLErrorExceptionNameKey;    // NSString
FOUNDATION_EXPORT NSString * const DLErrorExceptionReasonKey;  // NSString
FOUNDATION_EXPORT NSString * const DLErrorLabelKey;            // NSString (guard label)

#pragma mark - Logging

/// Log tag used by every helper (default "devlib"). Set once at load time.
FOUNDATION_EXPORT void DLErrorHandlingSetLogTag(NSString *tag);
/// Optional sink (e.g. a file logger). Called on the calling thread. nil = NSLog only.
FOUNDATION_EXPORT void DLErrorHandlingSetLogSink(void (^ _Nullable sink)(NSString *line));
FOUNDATION_EXPORT void DLLogError(NSString *label, NSError *error);
FOUNDATION_EXPORT void DLLogException(NSString *label, NSException *exception);

#pragma mark - Dynamic lookup

/// NSClassFromString with an NSError on failure.
FOUNDATION_EXPORT Class _Nullable DLClassNamed(NSString *className, NSError * _Nullable * _Nullable error);

/// YES if `target` responds to `selector` (instances) — nil-safe.
FOUNDATION_EXPORT BOOL DLResponds(id _Nullable target, SEL selector);

/// Looks up `selectorName` on `target` (instance or Class). Returns NULL + error if missing.
FOUNDATION_EXPORT SEL _Nullable DLSelectorOn(id _Nullable target, NSString *selectorName, NSError * _Nullable * _Nullable error);

/// Invokes `selectorName` on `target` with object arguments only.
/// * alloc/new/copy/mutableCopy/init method families are refused (ownership).
/// * Every argument in the method signature must be an object ('@' or '#'); NSNull in
///   `args` is passed as nil.
/// * Return value: objects are returned as-is; common scalars (BOOL, char, ints,
///   floats, doubles) are boxed in NSNumber; void returns NSNull.
/// * Any NSException thrown inside is caught and turned into DLErrorExceptionCaught.
/// Returns nil and sets *error on any failure.
FOUNDATION_EXPORT id _Nullable DLInvoke(id _Nullable target, NSString *selectorName, NSArray * _Nullable args,
                                        NSError * _Nullable * _Nullable error);

/// Convenience: DLClassNamed + DLInvoke on the class object (class methods).
FOUNDATION_EXPORT id _Nullable DLInvokeClass(NSString *className, NSString *selectorName, NSArray * _Nullable args,
                                             NSError * _Nullable * _Nullable error);

/// Safe KVC read: returns nil + error instead of throwing NSUndefinedKeyException.
FOUNDATION_EXPORT id _Nullable DLValueForKey(id _Nullable target, NSString *key, NSError * _Nullable * _Nullable error);

#pragma mark - Exception boundary

/// Runs `block` inside @try/@catch. Returns YES if it completed, NO (and logs + error)
/// if an NSException was thrown. Respects the circuit breaker for `label`.
FOUNDATION_EXPORT BOOL DLTry(NSString *label, NS_NOESCAPE void (^block)(void), NSError * _Nullable * _Nullable error);

#pragma mark - Circuit breaker (in-memory, per process)

/// Max exceptions per label before the label is disabled (default 3). 0 = never trip.
FOUNDATION_EXPORT void DLCircuitSetThreshold(NSUInteger threshold);
/// NO once `label` has tripped. Hook bodies should call %orig / return early when NO.
FOUNDATION_EXPORT BOOL DLCircuitIsClosed(NSString *label);
FOUNDATION_EXPORT void DLCircuitRecordFailure(NSString *label);
FOUNDATION_EXPORT void DLCircuitReset(NSString * _Nullable label); // nil = reset all
/// Global kill switch (e.g. bound to a preference). When YES every DLCircuitIsClosed() returns NO.
FOUNDATION_EXPORT void DLCircuitSetGlobalDisabled(BOOL disabled);

NS_ASSUME_NONNULL_END

#pragma mark - Hook-body guard macros
//
// Usage inside a Logos hook (fail closed = fall back to original behaviour):
//
//   - (void)layoutSubviews {
//       %orig;
//       DL_GUARD("SBIconView.layoutSubviews", return) {
//           ... your code ...
//       } DL_GUARD_END("SBIconView.layoutSubviews", return)
//   }
//
//   - (BOOL)someFlag {
//       BOOL orig = %orig;
//       DL_GUARD("X.someFlag", return orig) {
//           return computeMine(orig);
//       } DL_GUARD_END("X.someFlag", return orig)
//       return orig;
//   }
//
// `fallback` runs if the circuit for `label` is open (before the body runs) or after
// an exception was caught (which also counts toward tripping the circuit).
// `label` must be a C string literal.

#define DL_GUARD(label, fallback)                                             \
    if (!DLCircuitIsClosed(@label)) { fallback; }                             \
    @try

#define DL_GUARD_END(label, fallback)                                         \
    @catch (NSException *__dl_ex) {                                           \
        DLLogException(@label, __dl_ex);                                      \
        DLCircuitRecordFailure(@label);                                       \
        fallback;                                                             \
    }
