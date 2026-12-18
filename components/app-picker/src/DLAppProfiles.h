// DLAppProfiles.h - per-app profiles with fallback to the global profile.
// Part of devlib (MIT). Foundation only: safe to use inside a tweak injected into apps.
//
// Storage layout inside ONE prefs domain (com.me.mytweak):
//   enabled        BOOL                    global master switch
//   <key>          any                     global profile value (e.g. "speed")
//   selectedApps   [bundleID]              written by AltList ATLApplicationListMultiSelectionController
//   appProfiles    { bundleID: {           written by DLAppProfileListController (prefs side)
//                       useCustomProfile: BOOL,   NO -> this app uses the global profile
//                       <key>: any } }
//
// Lookup order for a key in app X:
//   appProfiles[X][key] (only if appProfiles[X].useCustomProfile) -> global <key> -> defaults[key]
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

FOUNDATION_EXPORT NSString *const DLAppProfilesKey;          // @"appProfiles"
FOUNDATION_EXPORT NSString *const DLAppProfileOverrideKey;   // @"useCustomProfile"
FOUNDATION_EXPORT NSString *const DLSelectedAppsKey;         // @"selectedApps"

@interface DLAppProfileStore : NSObject

/// `prefs` is the full domain dictionary (e.g. DLPreferences.storedValues).
- (instancetype)initWithPreferences:(NSDictionary *)prefs defaults:(nullable NSDictionary *)defaults;

/// Bundle id of the process we are injected into (NSBundle.mainBundle), or nil (daemons).
+ (nullable NSString *)currentBundleIdentifier;

/// Effective profile for an app: defaults <- global keys <- app overrides (if enabled).
- (NSDictionary *)profileForBundleIdentifier:(nullable NSString *)bundleID;
- (nullable id)objectForKey:(NSString *)key bundleIdentifier:(nullable NSString *)bundleID;
- (BOOL)boolForKey:(NSString *)key bundleIdentifier:(nullable NSString *)bundleID default:(BOOL)fallback;
- (double)doubleForKey:(NSString *)key bundleIdentifier:(nullable NSString *)bundleID default:(double)fallback;

/// AltList multi-selection semantics: the array lists apps whose switch differs from
/// `defaultSwitchValue` (= "defaultApplicationSwitchValue" in Root.plist, default NO).
/// So with defaultSwitchValue NO the array is the allow-list; with YES it is the deny-list.
- (BOOL)isAppSelected:(nullable NSString *)bundleID listKey:(NSString *)listKey defaultSwitchValue:(BOOL)defaultSwitchValue;

@end

NS_ASSUME_NONNULL_END
