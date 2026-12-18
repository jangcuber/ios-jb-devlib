// DLDarwinEvents.h - Darwin (notifyd) notifications: observe, post, read state.
// Part of devlib (MIT). Works in every process, including sandboxed apps (Darwin notifications
// are system-wide and carry no payload, only an optional 64-bit state).
//
//   id t = DLDarwinObserve(DLNotifyLockState, ^(NSString *name, uint64_t state) { ... });
//   DLDarwinCancel(t);
//   DLDarwinPost(@"com.me.mytweak/DoThing");
//
// Evidence for each system name: see ../notifications.json (component folder) and README.
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

#pragma mark - Known system notification names (see notifications.json for evidence levels)

/// state: 0 = unlocked, non-zero = locked. source_analysis (triggr, pulloverpro, TrollSpeed).
#define DLNotifyLockState        "com.apple.springboard.lockstate"
/// state: 1 = screen blanked (off), 0 = on. source_analysis (triggr).
#define DLNotifyHasBlankedScreen "com.apple.springboard.hasBlankedScreen"
/// Posted when the device finished locking. NOT found in analysed repos -> unverified.
#define DLNotifyLockComplete     "com.apple.springboard.lockcomplete"
/// Battery percentage changed (kIOPSNotifyPercentChange). source_analysis (triggr).
#define DLNotifyBatteryPercent   "com.apple.system.powersources.percent"
/// Power source attached/detached (kIOPSNotifyAttach). Apple IOKit IOPowerSources.h constant (macOS SDK; not in the iOS SDK).
#define DLNotifyPowerAttach      "com.apple.system.powersources.attach"
/// Low battery warning (kIOPSNotifyLowBattery). Apple IOKit IOPowerSources.h constant (macOS SDK; not in the iOS SDK).
#define DLNotifyLowBattery       "com.apple.system.powersources.lowbattery"
/// Ringer switch state. NOT found in analysed repos -> unverified (triggr hooks
/// -[SpringBoard _ringerChanged:] instead).
#define DLNotifyRingerState      "com.apple.springboard.ringerstate"
/// Backlight changed (state = level). source_analysis (sohsatoh/ReProvision-Reborn, AGPL - name only).
#define DLNotifyBacklightChanged "com.apple.backboardd.backlight.changed"
/// SpringBoard finished launching. source_analysis (sohsatoh/ReProvision-Reborn - name only).
#define DLNotifySpringBoardDidLaunch "SBSpringBoardDidLaunchNotification"
/// Installed apps changed. source_analysis (Lessica/TrollSpeed, MIT).
#define DLNotifyApplicationsChanged "com.apple.LaunchServices.ApplicationsChanged"

typedef void (^DLDarwinHandler)(NSString *name, uint64_t state);

/// notify_register_dispatch on `queue` (main queue if NULL). The handler receives the current
/// state (notify_get_state) of the name. Returns an opaque token (nil on failure).
FOUNDATION_EXPORT id _Nullable DLDarwinObserve(const char *name, DLDarwinHandler handler);
FOUNDATION_EXPORT id _Nullable DLDarwinObserveOnQueue(const char *name, dispatch_queue_t _Nullable queue, DLDarwinHandler handler);
FOUNDATION_EXPORT void DLDarwinCancel(id _Nullable token);

/// notify_post. With a state: sets the state first (notify_set_state) so observers can read it.
FOUNDATION_EXPORT void DLDarwinPost(const char *name);
FOUNDATION_EXPORT void DLDarwinPostState(const char *name, uint64_t state);
/// Current state of a name without observing it (0 if unknown).
FOUNDATION_EXPORT uint64_t DLDarwinGetState(const char *name);

/// Convenience: YES while the device is locked (lockstate != 0).
FOUNDATION_EXPORT BOOL DLDeviceIsLocked(void);

#pragma mark - CFNotificationCenter (Darwin center) variant

/// Same as DLDarwinObserve but via CFNotificationCenterGetDarwinNotifyCenter (no state;
/// state is passed as 0). Delivered on the main run loop. Useful where code already uses CF names.
FOUNDATION_EXPORT id DLCFDarwinObserve(NSString *name, void (^handler)(NSString *name));
FOUNDATION_EXPORT void DLCFDarwinCancel(id _Nullable token);
FOUNDATION_EXPORT void DLCFDarwinPost(NSString *name);

#pragma mark - Settings change helper

/// Calls `handler` on the main queue whenever "<domain>/ReloadPrefs" is posted (prefs-manager
/// convention), coalescing bursts (a slider posts many times) into one call after `delay` seconds.
FOUNDATION_EXPORT id _Nullable DLObserveSettingsChanges(NSString *domain, NSTimeInterval delay, dispatch_block_t handler);

NS_ASSUME_NONNULL_END
