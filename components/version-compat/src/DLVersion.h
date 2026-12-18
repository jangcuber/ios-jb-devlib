// DLVersion.h - iOS version / runtime-availability helpers (header-only). Part of devlib (MIT).
//
//   if (DL_IOS_AT_LEAST(16, 0)) { ... }
//   if (DL_IOS_BELOW(15, 0))    { ... }
//   Class c = DLClass("SBIconView");                 // nil if missing on this iOS
//   if (DL_RESPONDS(obj, @selector(foo))) [obj foo];
//
// Logos pattern (pick ONE group per iOS range; hooking a missing class is a no-op in
// Logos, but a missing *method* is silently ignored too, so gate on what you call):
//
//   %group iOS16Up   %hook SBFoo ... %end   %end
//   %group iOS15     %hook SBBar ... %end   %end
//   %ctor {
//       if (DL_IOS_AT_LEAST(16, 0)) %init(iOS16Up);
//       else                         %init(iOS15);
//       %init; // ungrouped hooks
//   }
//
// kCFCoreFoundationVersionNumber (alternative, works before UIKit/Foundation is fully up):
//   iOS 12.0 = 1556.00   iOS 13.0 = 1665.15   iOS 14.0 = 1751.108
//   iOS 15.0 = 1854      iOS 16.0 = 1946.102
//   (from $THEOS/vendor/include/version.h; it also defines IS_IOS_OR_NEWER(iOS_15_0)).
//   iOS 17+ is not in that table — use NSProcessInfo, which is exact and readable.
#ifndef DEVLIB_DLVERSION_H
#define DEVLIB_DLVERSION_H

#import <Foundation/Foundation.h>
#include <objc/runtime.h>

static inline BOOL DLIOSAtLeast(NSInteger major, NSInteger minor, NSInteger patch) {
    NSOperatingSystemVersion v = {major, minor, patch};
    return [[NSProcessInfo processInfo] isOperatingSystemAtLeastVersion:v];
}

#define DL_IOS_AT_LEAST(major, minor) DLIOSAtLeast((major), (minor), 0)
#define DL_IOS_BELOW(major, minor)    (!DLIOSAtLeast((major), (minor), 0))
#define DL_IOS_BETWEEN(fromMajor, fromMinor, toMajor, toMinor) \
    (DL_IOS_AT_LEAST(fromMajor, fromMinor) && DL_IOS_BELOW(toMajor, toMinor))

/// "16.5.1" style string, for logs / bug reports.
static inline NSString *DLIOSVersionString(void) {
    NSOperatingSystemVersion v = [NSProcessInfo processInfo].operatingSystemVersion;
    return [NSString stringWithFormat:@"%ld.%ld.%ld", (long)v.majorVersion, (long)v.minorVersion,
            (long)v.patchVersion];
}

/// objc_getClass wrapper: nil when the (private) class does not exist on this iOS.
static inline Class DLClass(const char *name) { return (Class)objc_getClass(name); }

#define DL_RESPONDS(obj, sel)           ((obj) && [(id)(obj) respondsToSelector:(sel)])
#define DL_CLASS_RESPONDS(cls, sel)     ((cls) && class_getInstanceMethod((cls), (sel)) != NULL)
#define DL_CLASS_HAS_CLASS_METHOD(cls, sel) ((cls) && class_getClassMethod((cls), (sel)) != NULL)

/// Safe KVC read of a private ivar/property: returns nil instead of throwing.
static inline id DLValueForKey(id obj, NSString *key) {
    @try { return [obj valueForKey:key]; } @catch (__unused NSException *e) { return nil; }
}

#endif /* DEVLIB_DLVERSION_H */
