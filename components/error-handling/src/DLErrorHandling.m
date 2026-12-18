// DLErrorHandling.m — devlib component "error-handling" (MIT, original code)
// Compile with -fobjc-arc.

#import "DLErrorHandling.h"
#import <objc/runtime.h>
#import <os/lock.h>

#if !__has_feature(objc_arc)
#error "DLErrorHandling.m must be compiled with -fobjc-arc"
#endif

NSErrorDomain const DLErrorDomain = @"devlib.error-handling";
NSString * const DLErrorExceptionNameKey = @"DLExceptionName";
NSString * const DLErrorExceptionReasonKey = @"DLExceptionReason";
NSString * const DLErrorLabelKey = @"DLLabel";

#pragma mark - Logging

static NSString *gLogTag = @"devlib";
static void (^gLogSink)(NSString *) = nil;

void DLErrorHandlingSetLogTag(NSString *tag) { if (tag.length) gLogTag = [tag copy]; }
void DLErrorHandlingSetLogSink(void (^sink)(NSString *)) { gLogSink = [sink copy]; }

static void DLEmit(NSString *line) {
    NSLog(@"[%@] %@", gLogTag, line);
    void (^sink)(NSString *) = gLogSink;
    if (sink) {
        @try { sink(line); } @catch (__unused NSException *e) { /* never let logging throw */ }
    }
}

void DLLogError(NSString *label, NSError *error) {
    DLEmit([NSString stringWithFormat:@"%@: error %@ #%ld %@", label, error.domain, (long)error.code,
            error.localizedDescription]);
}

void DLLogException(NSString *label, NSException *exception) {
    NSArray<NSString *> *stack = exception.callStackSymbols;
    NSUInteger n = MIN(stack.count, (NSUInteger)8);
    DLEmit([NSString stringWithFormat:@"%@: caught %@: %@\n%@", label, exception.name, exception.reason,
            n ? [[stack subarrayWithRange:NSMakeRange(0, n)] componentsJoinedByString:@"\n"] : @"(no stack)"]);
}

static NSError *DLMakeError(DLErrorCode code, NSString *msg, NSDictionary *extra) {
    NSMutableDictionary *info = [NSMutableDictionary dictionaryWithObject:msg forKey:NSLocalizedDescriptionKey];
    if (extra) [info addEntriesFromDictionary:extra];
    return [NSError errorWithDomain:DLErrorDomain code:code userInfo:info];
}

static NSError *DLErrorFromException(NSString *label, NSException *e) {
    return DLMakeError(DLErrorExceptionCaught,
                       [NSString stringWithFormat:@"%@ raised %@: %@", label, e.name, e.reason ?: @""],
                       @{DLErrorExceptionNameKey: e.name ?: @"", DLErrorExceptionReasonKey: e.reason ?: @"",
                         DLErrorLabelKey: label ?: @""});
}

#define DL_SET_ERR(errp, value) do { if (errp) { *(errp) = (value); } } while (0)

#pragma mark - Circuit breaker

static os_unfair_lock gCircuitLock = OS_UNFAIR_LOCK_INIT;
static NSMutableDictionary<NSString *, NSNumber *> *gFailures;
static NSUInteger gThreshold = 3;
static BOOL gGlobalDisabled = NO;

void DLCircuitSetThreshold(NSUInteger threshold) {
    os_unfair_lock_lock(&gCircuitLock); gThreshold = threshold; os_unfair_lock_unlock(&gCircuitLock);
}

void DLCircuitSetGlobalDisabled(BOOL disabled) {
    os_unfair_lock_lock(&gCircuitLock); gGlobalDisabled = disabled; os_unfair_lock_unlock(&gCircuitLock);
}

BOOL DLCircuitIsClosed(NSString *label) {
    BOOL closed;
    os_unfair_lock_lock(&gCircuitLock);
    if (gGlobalDisabled) closed = NO;
    else if (gThreshold == 0 || !label) closed = YES;
    else closed = gFailures[label].unsignedIntegerValue < gThreshold;
    os_unfair_lock_unlock(&gCircuitLock);
    return closed;
}

void DLCircuitRecordFailure(NSString *label) {
    if (!label) return;
    NSUInteger count, threshold;
    os_unfair_lock_lock(&gCircuitLock);
    if (!gFailures) gFailures = [NSMutableDictionary dictionary];
    count = gFailures[label].unsignedIntegerValue + 1;
    gFailures[label] = @(count);
    threshold = gThreshold;
    os_unfair_lock_unlock(&gCircuitLock);
    if (threshold && count == threshold) {
        DLEmit([NSString stringWithFormat:@"%@: circuit OPEN after %lu failures - code path disabled until restart",
                label, (unsigned long)count]);
    }
}

void DLCircuitReset(NSString *label) {
    os_unfair_lock_lock(&gCircuitLock);
    if (label) [gFailures removeObjectForKey:label]; else [gFailures removeAllObjects];
    os_unfair_lock_unlock(&gCircuitLock);
}

#pragma mark - Exception boundary

BOOL DLTry(NSString *label, NS_NOESCAPE void (^block)(void), NSError **error) {
    if (!block) { DL_SET_ERR(error, DLMakeError(DLErrorInvalidArgument, @"nil block", nil)); return NO; }
    if (!DLCircuitIsClosed(label)) {
        DL_SET_ERR(error, DLMakeError(DLErrorCircuitOpen, [NSString stringWithFormat:@"%@ disabled (circuit open)", label],
                                      @{DLErrorLabelKey: label ?: @""}));
        return NO;
    }
    @try {
        block();
        return YES;
    } @catch (NSException *e) {
        DLLogException(label, e);
        DLCircuitRecordFailure(label);
        DL_SET_ERR(error, DLErrorFromException(label, e));
        return NO;
    }
}

#pragma mark - Dynamic lookup

Class DLClassNamed(NSString *className, NSError **error) {
    if (className.length == 0) {
        DL_SET_ERR(error, DLMakeError(DLErrorInvalidArgument, @"empty class name", nil));
        return Nil;
    }
    Class cls = NSClassFromString(className);
    if (!cls) {
        DL_SET_ERR(error, DLMakeError(DLErrorClassNotFound,
                                      [NSString stringWithFormat:@"class %@ not found in this process / iOS version", className], nil));
    }
    return cls;
}

BOOL DLResponds(id target, SEL selector) {
    return target != nil && selector != NULL && [target respondsToSelector:selector];
}

SEL DLSelectorOn(id target, NSString *selectorName, NSError **error) {
    if (!target || selectorName.length == 0) {
        DL_SET_ERR(error, DLMakeError(DLErrorInvalidArgument, @"nil target or empty selector", nil));
        return NULL;
    }
    SEL sel = NSSelectorFromString(selectorName);
    if (![target respondsToSelector:sel]) {
        DL_SET_ERR(error, DLMakeError(DLErrorSelectorNotFound,
                                      [NSString stringWithFormat:@"%@ does not respond to %@",
                                       object_isClass(target) ? NSStringFromClass(target) : NSStringFromClass([target class]),
                                       selectorName], nil));
        return NULL;
    }
    return sel;
}

static const char *DLSkipQualifiers(const char *t) {
    // r=const n=in N=inout o=out O=bycopy R=byref V=oneway
    while (t && *t && strchr("rnNoORV", *t)) t++;
    return t;
}

static id DLBoxReturn(NSInvocation *inv, NSMethodSignature *sig, BOOL *ok) {
    const char *t = DLSkipQualifiers(sig.methodReturnType);
    *ok = YES;
    switch (t[0]) {
        case 'v': return [NSNull null];
        case '@': case '#': {
            __unsafe_unretained id obj = nil;
            [inv getReturnValue:&obj];
            return obj ?: [NSNull null];
        }
#define DL_BOX(code, type) case code: { type v = 0; [inv getReturnValue:&v]; return @(v); }
        DL_BOX('c', char) DL_BOX('C', unsigned char) DL_BOX('B', bool)
        DL_BOX('s', short) DL_BOX('S', unsigned short)
        DL_BOX('i', int) DL_BOX('I', unsigned int)
        DL_BOX('l', long) DL_BOX('L', unsigned long)
        DL_BOX('q', long long) DL_BOX('Q', unsigned long long)
        DL_BOX('f', float) DL_BOX('d', double)
#undef DL_BOX
        default: *ok = NO; return nil;
    }
}

static BOOL DLIsOwnershipFamily(NSString *name) {
    // Methods returning +1 objects would leak / double-release through NSInvocation boxing.
    for (NSString *p in @[@"alloc", @"new", @"copy", @"mutableCopy", @"init"]) {
        if ([name hasPrefix:p]) {
            if (name.length == p.length) return YES;
            unichar c = [name characterAtIndex:p.length];
            if (!(c >= 'a' && c <= 'z')) return YES;
        }
    }
    return NO;
}

id DLInvoke(id target, NSString *selectorName, NSArray *args, NSError **error) {
    if (DLIsOwnershipFamily(selectorName)) {
        DL_SET_ERR(error, DLMakeError(DLErrorBadSignature,
                                      [NSString stringWithFormat:@"%@: alloc/new/copy/init families are not supported", selectorName], nil));
        return nil;
    }
    SEL sel = DLSelectorOn(target, selectorName, error);
    if (!sel) return nil;

    NSMethodSignature *sig = [target methodSignatureForSelector:sel];
    if (!sig) {
        DL_SET_ERR(error, DLMakeError(DLErrorBadSignature, [NSString stringWithFormat:@"no signature for %@", selectorName], nil));
        return nil;
    }
    NSUInteger expected = sig.numberOfArguments - 2; // self, _cmd
    if (args.count != expected) {
        DL_SET_ERR(error, DLMakeError(DLErrorBadSignature,
                                      [NSString stringWithFormat:@"%@ expects %lu args, got %lu", selectorName,
                                       (unsigned long)expected, (unsigned long)args.count], nil));
        return nil;
    }
    for (NSUInteger i = 0; i < expected; i++) {
        const char *t = DLSkipQualifiers([sig getArgumentTypeAtIndex:i + 2]);
        if (t[0] != '@' && t[0] != '#') {
            DL_SET_ERR(error, DLMakeError(DLErrorBadSignature,
                                          [NSString stringWithFormat:@"%@ arg %lu has non-object type '%s' (unsupported)",
                                           selectorName, (unsigned long)i, t], nil));
            return nil;
        }
    }
    const char *rt = DLSkipQualifiers(sig.methodReturnType);
    if (!strchr("v@#cCBsSiIlLqQfd", rt[0])) {
        DL_SET_ERR(error, DLMakeError(DLErrorBadSignature,
                                      [NSString stringWithFormat:@"%@ returns unsupported type '%s'", selectorName, rt], nil));
        return nil;
    }

    NSInvocation *inv = [NSInvocation invocationWithMethodSignature:sig];
    inv.target = target;
    inv.selector = sel;
    // Keep arguments alive for the duration of the call.
    __attribute__((objc_precise_lifetime)) NSMutableArray *keep = [NSMutableArray arrayWithCapacity:expected];
    for (NSUInteger i = 0; i < expected; i++) {
        id a = args[i];
        if (a == [NSNull null]) a = nil;
        if (a) [keep addObject:a];
        __unsafe_unretained id ua = a;
        [inv setArgument:&ua atIndex:(NSInteger)i + 2];
    }

    NSString *label = [NSString stringWithFormat:@"DLInvoke %@", selectorName];
    @try {
        [inv invoke];
    } @catch (NSException *e) {
        DLLogException(label, e);
        DL_SET_ERR(error, DLErrorFromException(label, e));
        return nil;
    }
    (void)keep;
    BOOL ok = NO;
    id result = DLBoxReturn(inv, sig, &ok);
    if (!ok) {
        DL_SET_ERR(error, DLMakeError(DLErrorBadSignature, @"unsupported return type", nil));
        return nil;
    }
    return result;
}

id DLInvokeClass(NSString *className, NSString *selectorName, NSArray *args, NSError **error) {
    Class cls = DLClassNamed(className, error);
    if (!cls) return nil;
    return DLInvoke(cls, selectorName, args, error);
}

id DLValueForKey(id target, NSString *key, NSError **error) {
    if (!target || key.length == 0) {
        DL_SET_ERR(error, DLMakeError(DLErrorInvalidArgument, @"nil target or empty key", nil));
        return nil;
    }
    @try {
        return [target valueForKey:key];
    } @catch (NSException *e) {
        NSString *label = [NSString stringWithFormat:@"DLValueForKey %@", key];
        DL_SET_ERR(error, DLErrorFromException(label, e));
        return nil;
    }
}
