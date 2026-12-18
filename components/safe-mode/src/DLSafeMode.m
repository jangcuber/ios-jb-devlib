// DLSafeMode.m - see DLSafeMode.h. Part of devlib (MIT).
#import "DLSafeMode.h"
#import "DLPaths.h"

static NSString *DLPrefsDir(void) { return DLMobilePath(@"/var/mobile/Library/Preferences"); }

NSString *DLSafeModeDisableFilePath(NSString *bundleID) {
    return [DLPrefsDir() stringByAppendingPathComponent:[bundleID stringByAppendingString:@".disabled"]];
}

BOOL DLSafeModeDisableFileExists(NSString *bundleID) {
    NSFileManager *fm = [NSFileManager defaultManager];
    NSString *name = [bundleID stringByAppendingString:@".disabled"];
    NSString *rel = [@"/var/mobile/Library/Preferences" stringByAppendingPathComponent:name];
    // Check both the user-data location and the jbroot-prefixed one, so `touch` works
    // whichever path the user (or a rescue script) picks.
    return [fm fileExistsAtPath:DLMobilePath(rel)] || [fm fileExistsAtPath:DLJBPath(rel)];
}

BOOL DLSafeModeDisable(NSString *bundleID, NSString *reason) {
    NSString *text = [NSString stringWithFormat:@"%@ disabled at %@ by %@[%d]: %@\n"
                      "Delete this file and respring to re-enable.\n",
                      bundleID, [NSDate date], [NSProcessInfo processInfo].processName, getpid(),
                      reason ?: @"manual"];
    return [text writeToFile:DLSafeModeDisableFilePath(bundleID) atomically:YES
                    encoding:NSUTF8StringEncoding error:NULL];
}

BOOL DLSafeModePrefBool(NSString *bundleID, NSString *key, BOOL defaultValue) {
    if (!key.length) return defaultValue;
    id value = CFBridgingRelease(CFPreferencesCopyAppValue((__bridge CFStringRef)key,
                                                           (__bridge CFStringRef)bundleID));
    if (!value) {
        // cfprefsd may refuse other domains in some processes; read the file directly.
        value = [NSDictionary dictionaryWithContentsOfFile:DLPrefsPlistPath(bundleID)][key];
    }
    return [value respondsToSelector:@selector(boolValue)] ? [value boolValue] : defaultValue;
}

static NSString *DLCrashCounterPath(NSString *bundleID) {
    // Per process, so a crash in one app does not count against SpringBoard etc.
    NSString *name = [NSString stringWithFormat:@"%@.%@.crashcount", bundleID,
                      [NSProcessInfo processInfo].processName];
    return [DLPrefsDir() stringByAppendingPathComponent:name];
}

BOOL DLSafeModeShouldLoadEx(NSString *bundleID, NSString *enabledKey,
                            NSTimeInterval stableAfter, NSInteger maxEarlyCrashes) {
    if (DLSafeModeDisableFileExists(bundleID)) {
        NSLog(@"[%@] safe-mode: disable file present, not loading", bundleID);
        return NO;
    }
    if (!DLSafeModePrefBool(bundleID, enabledKey, YES)) return NO;
    if (maxEarlyCrashes <= 0) return YES;

    NSString *counterPath = DLCrashCounterPath(bundleID);
    NSInteger count = [[NSString stringWithContentsOfFile:counterPath encoding:NSUTF8StringEncoding
                                                    error:NULL] integerValue];
    if (count >= maxEarlyCrashes) {
        [[NSFileManager defaultManager] removeItemAtPath:counterPath error:NULL];
        NSString *reason = [NSString stringWithFormat:@"crash-loop guard: %ld early exits of %@",
                            (long)count, [NSProcessInfo processInfo].processName];
        DLSafeModeDisable(bundleID, reason);
        NSLog(@"[%@] safe-mode: %@ -> auto-disabled", bundleID, reason);
        return NO;
    }
    NSString *next = [NSString stringWithFormat:@"%ld", (long)count + 1];
    if (![next writeToFile:counterPath atomically:YES encoding:NSUTF8StringEncoding error:NULL]) {
        return YES; // sandboxed / read-only: guard unavailable, load normally
    }
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(stableAfter * NSEC_PER_SEC)),
                   dispatch_get_main_queue(), ^{
        [[NSFileManager defaultManager] removeItemAtPath:counterPath error:NULL];
    });
    return YES;
}

BOOL DLSafeModeShouldLoad(NSString *bundleID, NSString *enabledKey) {
    return DLSafeModeShouldLoadEx(bundleID, enabledKey, DL_SAFEMODE_STABLE_AFTER,
                                  DL_SAFEMODE_MAX_EARLY_CRASHES);
}
