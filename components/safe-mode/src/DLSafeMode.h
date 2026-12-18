// DLSafeMode.h - kill switch + crash-loop guard for tweaks. Part of devlib (MIT).
// Depends on: jb-paths (DLPaths.h).
//
// In %ctor (or __attribute__((constructor))), BEFORE %init / any hook:
//
//   if (!DLSafeModeShouldLoad(@"com.me.mytweak", @"enabled")) return;   // nothing hooked
//   %init;
//
// DLSafeModeShouldLoad returns NO when any of these is true:
//   (a) prefs key `enabledKey` in domain `bundleID` is explicitly NO (missing key => enabled)
//   (b) disable file exists:  /var/mobile/Library/Preferences/<bundleID>.disabled
//       (roothide: inside jbroot; rootless: /var/jb/var/mobile/... is also checked)
//   (c) crash-loop guard: this process started >= maxEarlyCrashes times in a row without
//       surviving `stableAfter` seconds -> the disable file is created automatically.
// Re-enable: delete the .disabled file (and respring / restart the process).
#ifndef DEVLIB_DLSAFEMODE_H
#define DEVLIB_DLSAFEMODE_H

#import <Foundation/Foundation.h>

#ifndef DL_SAFEMODE_STABLE_AFTER
#define DL_SAFEMODE_STABLE_AFTER 20.0   // seconds of runtime that count as "did not crash"
#endif
#ifndef DL_SAFEMODE_MAX_EARLY_CRASHES
#define DL_SAFEMODE_MAX_EARLY_CRASHES 3
#endif

#ifdef __cplusplus
extern "C" {
#endif
/// Full check (a)+(b)+(c) with the defaults above. Call exactly once per process.
BOOL DLSafeModeShouldLoad(NSString *bundleID, NSString *enabledKey);
/// Same, with explicit crash-guard parameters (maxEarlyCrashes <= 0 disables the guard).
BOOL DLSafeModeShouldLoadEx(NSString *bundleID, NSString *enabledKey,
                            NSTimeInterval stableAfter, NSInteger maxEarlyCrashes);
/// (a) only. Reads CFPreferences, falls back to the plist file. Missing => defaultValue.
BOOL DLSafeModePrefBool(NSString *bundleID, NSString *key, BOOL defaultValue);
/// (b) only.
BOOL DLSafeModeDisableFileExists(NSString *bundleID);
/// Creates the disable file (manual kill switch, e.g. from a prefs button). reason may be nil.
BOOL DLSafeModeDisable(NSString *bundleID, NSString *reason);
/// Path of the disable file for this scheme.
NSString *DLSafeModeDisableFilePath(NSString *bundleID);
#ifdef __cplusplus
}
#endif

#endif /* DEVLIB_DLSAFEMODE_H */
