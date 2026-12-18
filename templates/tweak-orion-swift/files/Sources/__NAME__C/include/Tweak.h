// Exposed to Swift through module __NAME__C (module.modulemap).
#import <Foundation/Foundation.h>

/// Version-gate helper callable from Swift (Swift can also use #available / ProcessInfo).
static inline BOOL __NAME__IOSAtLeast(NSInteger major, NSInteger minor) {
    NSOperatingSystemVersion v = {major, minor, 0};
    return [[NSProcessInfo processInfo] isOperatingSystemAtLeastVersion:v];
}
