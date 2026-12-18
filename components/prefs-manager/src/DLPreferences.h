// DLPreferences.h - tweak settings: typed getters with defaults + live reload.
// Part of devlib (MIT). Original code; mechanism notes in README.md.
//
//   DLPreferences *p = [DLPreferences preferencesForDomain:@"com.me.mytweak"];
//   p.defaults = @{@"enabled": @YES, @"speed": @1.0};
//   BOOL on = [p boolForKey:@"enabled"];
//   [p addChangeObserver:^{ /* re-read values, runs on main queue */ }];
//
// Storage: the same place PSListController / PreferenceLoader write to,
//   /var/mobile/Library/Preferences/<domain>.plist  (user "mobile", any host)
// That path is the same on rootful AND rootless (it lives in /var, not in /var/jb).
// roothide redirects it inside jbroot; jb-paths' DLPrefsPlistPath() handles that.
//
// Reload notification: "<domain>/ReloadPrefs" (Darwin). Same naming convention as
// Cephei's HBPreferences so either side can post it.
//
// Sandboxed apps: reads automatically bypass the app container (CF SPI
// _CFPreferences*WithContainer + "kCFPreferencesNoContainer"). cfprefsd then still has to
// allow the sandboxed read - true when a cfprefsd hook is installed (CepheiCfprefsd from
// Cephei, or the jailbreak's own). Otherwise lastSource == DLPreferencesSourceNone and you get
// defaults only. Details + alternatives: README.md "sandbox".
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

typedef void (^DLPreferencesChangeBlock)(void);

/// "<domain>/ReloadPrefs"
FOUNDATION_EXPORT NSString *DLPrefsReloadNotificationName(NSString *domain);
/// notify_post("<domain>/ReloadPrefs") — call after writing prefs from another process.
FOUNDATION_EXPORT void DLPrefsPostReload(NSString *domain);

/// Where the last reload() got its data from.
typedef NS_ENUM(NSInteger, DLPreferencesSource) {
    DLPreferencesSourceNone = 0,     // nothing readable (sandboxed app without a helper) -> defaults only
    DLPreferencesSourceCFPreferences, // cfprefsd (SpringBoard, Preferences.app, daemons, unsandboxed)
    DLPreferencesSourcePlistFile,     // direct plist read (fallback when cfprefsd returned nothing)
};

@interface DLPreferences : NSObject

/// Shared instance per domain (one Darwin registration per domain per process).
+ (instancetype)preferencesForDomain:(NSString *)domain;

@property (nonatomic, copy, readonly) NSString *domain;
/// Values used when a key is missing. Keep these identical to the "default" keys in Root.plist.
@property (nonatomic, copy) NSDictionary<NSString *, id> *defaults;
/// Stored values merged over defaults (snapshot of the last reload).
@property (nonatomic, readonly) NSDictionary<NSString *, id> *dictionaryRepresentation;
/// Only the values actually stored (without defaults).
@property (nonatomic, readonly) NSDictionary<NSString *, id> *storedValues;
@property (nonatomic, readonly) DLPreferencesSource lastSource;
/// Optional extra plist paths tried (in order) when cfprefsd and the standard plist are unreadable,
/// e.g. a world-readable mirror your SpringBoard tweak writes. See README "sandbox".
@property (nonatomic, copy) NSArray<NSString *> *fallbackPlistPaths;

/// Re-read from disk/cfprefsd. Called automatically when the reload notification arrives.
- (void)reload;

- (nullable id)objectForKey:(NSString *)key;
- (BOOL)boolForKey:(NSString *)key;
- (BOOL)boolForKey:(NSString *)key default:(BOOL)fallback;
- (NSInteger)integerForKey:(NSString *)key default:(NSInteger)fallback;
- (double)doubleForKey:(NSString *)key default:(double)fallback;
- (nullable NSString *)stringForKey:(NSString *)key default:(nullable NSString *)fallback;
- (nullable NSArray *)arrayForKey:(NSString *)key;
- (nullable NSDictionary *)dictionaryForKey:(NSString *)key;

/// Writes through cfprefsd as user "mobile", synchronizes and posts the reload notification.
/// Returns NO when cfprefsd refused (e.g. sandboxed process). nil removes the key.
- (BOOL)setObject:(nullable id)value forKey:(NSString *)key;
/// Removes every stored key ("reset to defaults"). Posts the reload notification.
- (BOOL)removeAllValues;

/// Block runs on the main queue after every reload triggered by the Darwin notification.
/// Returns a token for removeChangeObserver:. Registers the Darwin observer on first use.
- (id)addChangeObserver:(DLPreferencesChangeBlock)block;
- (void)removeChangeObserver:(id)token;

@end

NS_ASSUME_NONNULL_END
