// DLPaths.h - rootful / rootless / roothide path helpers (header-only).
// Part of devlib (MIT). See README.md for the scheme differences.
//
//   DLJBRootPrefix()              @""  | @"/var/jb" | jbroot(@"/")
//   DLJBPath(@"/Library/Foo")     jailbreak-owned file (installed by our .deb)
//   DLMobilePath(@"/var/mobile/...")  user data path (prefs, logs, app support)
//   DLPrefsPlistPath(@"com.me.x") /var/mobile/Library/Preferences/com.me.x.plist (roothide: inside jbroot)
//   DLAppSupportPath(@"MyTweak")  /var/mobile/Library/Application Support/MyTweak
//   DLLogsPath(@"MyTweak")        /var/mobile/Library/Logs/MyTweak
//
// Scheme selection (compile time, first match wins):
//   1. DL_SCHEME_ROOTHIDE=1 (or THEOS_PACKAGE_SCHEME_ROOTHIDE) and <roothide.h> available -> jbroot()
//   2. THEOS_PACKAGE_INSTALL_PREFIX (Theos always passes it: "" rootful, "/var/jb" rootless)
//   3. runtime fallback: "/var/jb" if it exists, else "" (non-Theos builds)
#ifndef DEVLIB_DLPATHS_H
#define DEVLIB_DLPATHS_H

#import <Foundation/Foundation.h>
#include <limits.h>
#include <string.h>
#include <unistd.h>

#if (defined(DL_SCHEME_ROOTHIDE) || defined(THEOS_PACKAGE_SCHEME_ROOTHIDE)) && __has_include(<roothide.h>)
#  include <roothide.h>
#  define DL_PATHS_ROOTHIDE 1
#elif defined(DL_SCHEME_ROOTHIDE)
#  error "DL_SCHEME_ROOTHIDE is set but <roothide.h> was not found (build with roothide/theos)"
#else
#  define DL_PATHS_ROOTHIDE 0
#endif

/// "rootful" | "rootless" | "roothide" — the scheme this binary was built for.
static inline const char *DLPackageScheme(void) {
#if DL_PATHS_ROOTHIDE
    return "roothide";
#elif defined(THEOS_PACKAGE_INSTALL_PREFIX)
    return sizeof(THEOS_PACKAGE_INSTALL_PREFIX) > 1 ? "rootless" : "rootful";
#else
    return access("/var/jb", F_OK) == 0 ? "rootless" : "rootful";
#endif
}

/// Prefix where the jailbreak (and our package) lives. Never ends with "/".
static inline NSString *DLJBRootPrefix(void) {
#if DL_PATHS_ROOTHIDE
    NSString *p = jbroot(@"/");
    return [p hasSuffix:@"/"] ? [p substringToIndex:p.length - 1] : p;
#elif defined(THEOS_PACKAGE_INSTALL_PREFIX)
    return @THEOS_PACKAGE_INSTALL_PREFIX;
#else
    return access("/var/jb", F_OK) == 0 ? @"/var/jb" : @"";
#endif
}

/// Absolute path of a jailbreak-owned file. `path` must start with "/".
/// e.g. DLJBPath(@"/Library/PreferenceBundles/X.bundle")
static inline NSString *DLJBPath(NSString *path) {
#if DL_PATHS_ROOTHIDE
    return jbroot(path);
#else
    return [DLJBRootPrefix() stringByAppendingString:path];
#endif
}

/// C-string variant. Writes into `buf` (PATH_MAX recommended) and returns it.
static inline const char *DLJBPathC(const char *path, char *buf, size_t len) {
#if DL_PATHS_ROOTHIDE
    strlcpy(buf, jbroot(path), len);
#else
    strlcpy(buf, DLJBRootPrefix().fileSystemRepresentation, len);
    strlcat(buf, path, len);
#endif
    return buf;
}

/// User-data path under /var/mobile. rootful/rootless: the real /var/mobile
/// (that is where cfprefsd writes and it is writable on both).
/// roothide: redirected into jbroot, like roothide's own cfprefsd redirection.
static inline NSString *DLMobilePath(NSString *path) {
#if DL_PATHS_ROOTHIDE
    return jbroot(path);
#else
    return path;
#endif
}

static inline NSString *DLPrefsPlistPath(NSString *bundleID) {
    return DLMobilePath([NSString stringWithFormat:@"/var/mobile/Library/Preferences/%@.plist", bundleID]);
}

static inline NSString *DLAppSupportPath(NSString *name) {
    return DLMobilePath([@"/var/mobile/Library/Application Support" stringByAppendingPathComponent:name]);
}

static inline NSString *DLLogsPath(NSString *name) {
    return DLMobilePath([@"/var/mobile/Library/Logs" stringByAppendingPathComponent:name]);
}

/// Creates the directory (with intermediates) if missing. Returns YES if it exists afterwards.
static inline BOOL DLEnsureDirectory(NSString *dir) {
    BOOL isDir = NO;
    if ([[NSFileManager defaultManager] fileExistsAtPath:dir isDirectory:&isDir]) return isDir;
    return [[NSFileManager defaultManager] createDirectoryAtPath:dir withIntermediateDirectories:YES
                                                      attributes:nil error:NULL];
}

#endif /* DEVLIB_DLPATHS_H */
