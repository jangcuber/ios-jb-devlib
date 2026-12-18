// DLPreferences.m - see DLPreferences.h. Part of devlib (MIT).
#import "DLPreferences.h"
#import <notify.h>
#import <dlfcn.h>
#import <unistd.h>

#if __has_include("DLPaths.h")
#  import "DLPaths.h"   // devlib jb-paths (roothide-aware prefs path)
#  define DL_PREFS_PLIST_PATH(domain) DLPrefsPlistPath(domain)
#else
#  define DL_PREFS_PLIST_PATH(domain) [NSString stringWithFormat:@"/var/mobile/Library/Preferences/%@.plist", (domain)]
#endif

#if !__has_feature(objc_arc)
#  error "DLPreferences requires ARC (-fobjc-arc)"
#endif

// PSListController writes with CFPreferencesSetAppValue() inside Preferences.app, which runs as
// "mobile": that is (domain, kCFPreferencesCurrentUser == mobile, kCFPreferencesAnyHost).
// We name the user explicitly so a root daemon reads the same file instead of /var/root/...
// kCFPreferencesAnyUser would map to /Library/Preferences (system-wide, root-owned) - wrong file.
#define DL_PREFS_USER CFSTR("mobile")

NSString *DLPrefsReloadNotificationName(NSString *domain) {
    return [domain stringByAppendingString:@"/ReloadPrefs"];
}

void DLPrefsPostReload(NSString *domain) {
    if (domain.length) notify_post(DLPrefsReloadNotificationName(domain).UTF8String);
}

@implementation DLPreferences {
    NSDictionary *_stored;
    NSMutableDictionary<NSUUID *, DLPreferencesChangeBlock> *_observers;
    int _notifyToken;
    BOOL _registered;
}

+ (instancetype)preferencesForDomain:(NSString *)domain {
    static NSMutableDictionary<NSString *, DLPreferences *> *instances;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ instances = [NSMutableDictionary dictionary]; });
    @synchronized (instances) {
        DLPreferences *p = instances[domain];
        if (!p) {
            p = [[self alloc] initWithDomain:domain];
            instances[domain] = p;
        }
        return p;
    }
}

- (instancetype)initWithDomain:(NSString *)domain {
    NSParameterAssert(domain.length);
    if ((self = [super init])) {
        _domain = [domain copy];
        _defaults = @{};
        _stored = @{};
        _fallbackPlistPaths = @[];
        _observers = [NSMutableDictionary dictionary];
        _notifyToken = NOTIFY_TOKEN_INVALID;
        [self reload];
    }
    return self;
}

- (void)dealloc {
    if (_registered) notify_cancel(_notifyToken);
}

#pragma mark - Reading

// --- container handling -------------------------------------------------------------------
// In a containerized (sandboxed) app, kCFPreferencesCurrentUser/"mobile" resolve to the APP's
// container (…/Data/Application/<UUID>/Library/Preferences), not /var/mobile/Library/Preferences.
// CoreFoundation's SPI _CFPreferences*WithContainer(…, "kCFPreferencesNoContainer") forces the
// user's home directory. Mechanism documented by Cephei (hbang/libcephei main/HBPreferences.m,
// Apache-2.0) - re-implemented here. cfprefsd may still refuse the read for a sandboxed client
// unless a cfprefsd hook allows it (CepheiCfprefsd, or the jailbreak's own) - see README.
typedef CFArrayRef (*DLCopyKeyListWC)(CFStringRef, CFStringRef, CFStringRef, CFStringRef);
typedef CFDictionaryRef (*DLCopyMultipleWC)(CFArrayRef, CFStringRef, CFStringRef, CFStringRef, CFStringRef);
typedef void (*DLSetValueWC)(CFStringRef, CFPropertyListRef, CFStringRef, CFStringRef, CFStringRef, CFStringRef);
typedef Boolean (*DLSynchronizeWC)(CFStringRef, CFStringRef, CFStringRef, CFStringRef);
static DLCopyKeyListWC sCopyKeyListWC;
static DLCopyMultipleWC sCopyMultipleWC;
static DLSetValueWC sSetValueWC;
static DLSynchronizeWC sSynchronizeWC;
#define DL_NO_CONTAINER CFSTR("kCFPreferencesNoContainer")

/// YES when we must bypass the app container: not root, and the domain is not the app's own.
static BOOL DLNeedsNoContainer(NSString *domain) {
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        sCopyKeyListWC  = (DLCopyKeyListWC)dlsym(RTLD_DEFAULT, "_CFPreferencesCopyKeyListWithContainer");
        sCopyMultipleWC = (DLCopyMultipleWC)dlsym(RTLD_DEFAULT, "_CFPreferencesCopyMultipleWithContainer");
        sSetValueWC     = (DLSetValueWC)dlsym(RTLD_DEFAULT, "_CFPreferencesSetValueWithContainer");
        sSynchronizeWC  = (DLSynchronizeWC)dlsym(RTLD_DEFAULT, "_CFPreferencesSynchronizeWithContainer");
    });
    if (getuid() == 0 || !sCopyKeyListWC || !sCopyMultipleWC || !sSetValueWC || !sSynchronizeWC) return NO;
    NSString *home = NSHomeDirectory();
    if (![home containsString:@"/Containers/"] && ![home containsString:@"/Application/"]) return NO;   // not containerized
    NSString *bid = [NSBundle mainBundle].bundleIdentifier;
    return !(bid && [[domain stringByAppendingString:@"."] hasPrefix:[bid stringByAppendingString:@"."]]);
}

static void DLSync(CFStringRef d, BOOL noContainer) {
    if (noContainer) sSynchronizeWC(d, DL_PREFS_USER, kCFPreferencesAnyHost, DL_NO_CONTAINER);
    else CFPreferencesSynchronize(d, DL_PREFS_USER, kCFPreferencesAnyHost);
}

static CFArrayRef DLCopyKeys(CFStringRef d, BOOL noContainer) {
    return noContainer ? sCopyKeyListWC(d, DL_PREFS_USER, kCFPreferencesAnyHost, DL_NO_CONTAINER)
                       : CFPreferencesCopyKeyList(d, DL_PREFS_USER, kCFPreferencesAnyHost);
}

static void DLSetValue(CFStringRef key, CFPropertyListRef value, CFStringRef d, BOOL noContainer) {
    if (noContainer) sSetValueWC(key, value, d, DL_PREFS_USER, kCFPreferencesAnyHost, DL_NO_CONTAINER);
    else CFPreferencesSetValue(key, value, d, DL_PREFS_USER, kCFPreferencesAnyHost);
}

static NSDictionary *DLReadCFPreferences(NSString *domain) {
    CFStringRef d = (__bridge CFStringRef)domain;
    BOOL nc = DLNeedsNoContainer(domain);
    // Drop this process' cached copy so we see what another process (Preferences.app) wrote.
    DLSync(d, nc);
    CFArrayRef keys = DLCopyKeys(d, nc);
    if (!keys) return nil;   // empty domain OR sandbox denial (cfprefsd returns nothing either way)
    CFDictionaryRef dict = nc ? sCopyMultipleWC(keys, d, DL_PREFS_USER, kCFPreferencesAnyHost, DL_NO_CONTAINER)
                              : CFPreferencesCopyMultiple(keys, d, DL_PREFS_USER, kCFPreferencesAnyHost);
    CFRelease(keys);
    return dict ? (NSDictionary *)CFBridgingRelease(dict) : nil;
}

static NSDictionary *DLReadPlist(NSString *path) {
    if (!path.length) return nil;
    NSData *data = [NSData dataWithContentsOfFile:path options:0 error:NULL];   // fails quietly in a sandbox
    if (!data) return nil;
    id obj = [NSPropertyListSerialization propertyListWithData:data options:NSPropertyListImmutable format:NULL error:NULL];
    return [obj isKindOfClass:[NSDictionary class]] ? obj : nil;
}

- (void)reload {
    DLPreferencesSource source = DLPreferencesSourceNone;
    NSDictionary *values = DLReadCFPreferences(_domain);
    if (values.count) {
        source = DLPreferencesSourceCFPreferences;
    } else {
        NSMutableArray *paths = [NSMutableArray arrayWithObject:DL_PREFS_PLIST_PATH(_domain)];
        [paths addObjectsFromArray:self.fallbackPlistPaths ?: @[]];
        for (NSString *path in paths) {
            values = DLReadPlist(path);
            if (values) { source = DLPreferencesSourcePlistFile; break; }
        }
    }
    @synchronized (self) {
        _stored = [values copy] ?: @{};
        _lastSource = source;
    }
}

- (NSDictionary *)storedValues {
    @synchronized (self) { return _stored; }
}

- (NSDictionary *)dictionaryRepresentation {
    NSMutableDictionary *d = [self.defaults mutableCopy] ?: [NSMutableDictionary dictionary];
    [d addEntriesFromDictionary:self.storedValues];
    return d;
}

- (id)objectForKey:(NSString *)key {
    id v = self.storedValues[key];
    return v ?: self.defaults[key];
}

- (BOOL)boolForKey:(NSString *)key {
    return [self boolForKey:key default:NO];
}

- (BOOL)boolForKey:(NSString *)key default:(BOOL)fallback {
    id v = [self objectForKey:key];
    return [v respondsToSelector:@selector(boolValue)] ? [v boolValue] : fallback;
}

- (NSInteger)integerForKey:(NSString *)key default:(NSInteger)fallback {
    id v = [self objectForKey:key];
    return [v respondsToSelector:@selector(integerValue)] ? [v integerValue] : fallback;
}

- (double)doubleForKey:(NSString *)key default:(double)fallback {
    id v = [self objectForKey:key];
    return [v respondsToSelector:@selector(doubleValue)] ? [v doubleValue] : fallback;
}

- (NSString *)stringForKey:(NSString *)key default:(NSString *)fallback {
    id v = [self objectForKey:key];
    if ([v isKindOfClass:[NSString class]]) return v;
    if ([v isKindOfClass:[NSNumber class]]) return [v stringValue];
    return fallback;
}

- (NSArray *)arrayForKey:(NSString *)key {
    id v = [self objectForKey:key];
    return [v isKindOfClass:[NSArray class]] ? v : nil;
}

- (NSDictionary *)dictionaryForKey:(NSString *)key {
    id v = [self objectForKey:key];
    return [v isKindOfClass:[NSDictionary class]] ? v : nil;
}

#pragma mark - Writing

- (BOOL)setObject:(id)value forKey:(NSString *)key {
    CFStringRef d = (__bridge CFStringRef)_domain;
    BOOL nc = DLNeedsNoContainer(_domain);
    DLSetValue((__bridge CFStringRef)key, (__bridge CFPropertyListRef)value, d, nc);
    BOOL ok = nc ? sSynchronizeWC(d, DL_PREFS_USER, kCFPreferencesAnyHost, DL_NO_CONTAINER)
                 : CFPreferencesSynchronize(d, DL_PREFS_USER, kCFPreferencesAnyHost);
    [self reload];
    DLPrefsPostReload(_domain);
    return ok;
}

- (BOOL)removeAllValues {
    CFStringRef d = (__bridge CFStringRef)_domain;
    BOOL nc = DLNeedsNoContainer(_domain);
    CFArrayRef keys = DLCopyKeys(d, nc);
    if (keys) {
        for (CFIndex i = 0; i < CFArrayGetCount(keys); i++) DLSetValue(CFArrayGetValueAtIndex(keys, i), NULL, d, nc);
        CFRelease(keys);
    }
    BOOL ok = nc ? sSynchronizeWC(d, DL_PREFS_USER, kCFPreferencesAnyHost, DL_NO_CONTAINER)
                 : CFPreferencesSynchronize(d, DL_PREFS_USER, kCFPreferencesAnyHost);
    [self reload];
    DLPrefsPostReload(_domain);
    return ok;
}

#pragma mark - Change observation

- (void)registerIfNeeded {
    if (_registered) return;
    __weak typeof(self) weakSelf = self;
    uint32_t status = notify_register_dispatch(DLPrefsReloadNotificationName(_domain).UTF8String, &_notifyToken,
                                               dispatch_get_main_queue(), ^(int token) {
        [weakSelf handleReloadNotification];
    });
    _registered = (status == NOTIFY_STATUS_OK);
}

- (void)handleReloadNotification {
    [self reload];
    NSArray *blocks;
    @synchronized (self) { blocks = _observers.allValues; }
    for (DLPreferencesChangeBlock block in blocks) block();
}

- (id)addChangeObserver:(DLPreferencesChangeBlock)block {
    NSUUID *token = [NSUUID UUID];
    @synchronized (self) { _observers[token] = [block copy]; }
    dispatch_async(dispatch_get_main_queue(), ^{ [self registerIfNeeded]; });
    return token;
}

- (void)removeChangeObserver:(id)token {
    if (!token) return;
    @synchronized (self) { [_observers removeObjectForKey:token]; }
}

@end
