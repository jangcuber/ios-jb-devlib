// DLAppProfiles.m - see header. Part of devlib (MIT).
#import "DLAppProfiles.h"

NSString *const DLAppProfilesKey = @"appProfiles";
NSString *const DLAppProfileOverrideKey = @"useCustomProfile";
NSString *const DLSelectedAppsKey = @"selectedApps";

@implementation DLAppProfileStore {
    NSDictionary *_prefs;
    NSDictionary *_defaults;
}

- (instancetype)initWithPreferences:(NSDictionary *)prefs defaults:(NSDictionary *)defaults {
    if ((self = [super init])) {
        _prefs = [prefs copy] ?: @{};
        _defaults = [defaults copy] ?: @{};
    }
    return self;
}

+ (NSString *)currentBundleIdentifier {
    return [NSBundle mainBundle].bundleIdentifier;
}

- (NSDictionary *)appOverridesFor:(NSString *)bundleID {
    if (!bundleID.length) return nil;
    NSDictionary *all = _prefs[DLAppProfilesKey];
    if (![all isKindOfClass:[NSDictionary class]]) return nil;
    NSDictionary *app = all[bundleID];
    if (![app isKindOfClass:[NSDictionary class]]) return nil;
    return [app[DLAppProfileOverrideKey] boolValue] ? app : nil;
}

- (NSDictionary *)profileForBundleIdentifier:(NSString *)bundleID {
    NSMutableDictionary *p = [_defaults mutableCopy];
    [p addEntriesFromDictionary:_prefs];
    [p removeObjectForKey:DLAppProfilesKey];
    NSDictionary *app = [self appOverridesFor:bundleID];
    if (app) {
        [p addEntriesFromDictionary:app];
        [p removeObjectForKey:DLAppProfileOverrideKey];
    }
    return p;
}

- (id)objectForKey:(NSString *)key bundleIdentifier:(NSString *)bundleID {
    id v = [self appOverridesFor:bundleID][key];
    if (!v) v = _prefs[key];
    if (!v) v = _defaults[key];
    return v;
}

- (BOOL)boolForKey:(NSString *)key bundleIdentifier:(NSString *)bundleID default:(BOOL)fallback {
    id v = [self objectForKey:key bundleIdentifier:bundleID];
    return [v respondsToSelector:@selector(boolValue)] ? [v boolValue] : fallback;
}

- (double)doubleForKey:(NSString *)key bundleIdentifier:(NSString *)bundleID default:(double)fallback {
    id v = [self objectForKey:key bundleIdentifier:bundleID];
    return [v respondsToSelector:@selector(doubleValue)] ? [v doubleValue] : fallback;
}

- (BOOL)isAppSelected:(NSString *)bundleID listKey:(NSString *)listKey defaultSwitchValue:(BOOL)defaultSwitchValue {
    if (!bundleID.length) return NO;
    NSArray *list = _prefs[listKey];
    BOOL listed = [list isKindOfClass:[NSArray class]] && [list containsObject:bundleID];
    return defaultSwitchValue ? !listed : listed;
}

@end
