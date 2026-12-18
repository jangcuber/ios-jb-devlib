// __NAME__ - per-app tweak for UIKit apps (devlib template tweak-per-app).
// Settings domain __BUNDLE_ID__:
//   enabled (BOOL), selectedApps ([bundleID], AltList multi-selection, allow-list),
//   tint (int), slowAnimations (BOOL)  = global profile,
//   appProfiles[bundleID] = per-app profile (used when its useCustomProfile is on).
#import <UIKit/UIKit.h>
#import <os/log.h>
#import "DLPreferences.h"
#import "DLAppProfiles.h"
#import "DLSafeMode.h"

#define PREFS_DOMAIN @"__BUNDLE_ID__"

static NSString *gBundleID;
static DLPreferences *gPrefs;
static BOOL gActive;          // tweak enabled AND this app selected
static NSInteger gTint;       // 0 none, 1 red, 2 green, 3 blue
static BOOL gSlow;

static NSDictionary *DefaultPrefs(void) {
    return @{@"enabled": @YES, @"tint": @0, @"slowAnimations": @NO};
}

static UIColor *TintColor(NSInteger i) {
    switch (i) {
        case 1: return UIColor.systemRedColor;
        case 2: return UIColor.systemGreenColor;
        case 3: return UIColor.systemBlueColor;
        default: return nil;
    }
}

static void ApplyToWindow(UIWindow *w) {
    // Restore system behaviour when inactive: that is what makes the master switch safe.
    w.tintColor = gActive ? TintColor(gTint) : nil;
    w.layer.speed = (gActive && gSlow) ? 0.5f : 1.0f;
}

static void ApplyToAllWindows(void) {
    for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
        if (![scene isKindOfClass:[UIWindowScene class]]) continue;
        for (UIWindow *w in ((UIWindowScene *)scene).windows) ApplyToWindow(w);
    }
}

static void LoadPrefs(void) {
    DLAppProfileStore *store = [[DLAppProfileStore alloc] initWithPreferences:gPrefs.storedValues defaults:DefaultPrefs()];
    BOOL enabled = [store boolForKey:@"enabled" bundleIdentifier:nil default:YES];
    BOOL selected = [store isAppSelected:gBundleID listKey:DLSelectedAppsKey defaultSwitchValue:NO];
    gActive = enabled && selected;
    gTint = [[store objectForKey:@"tint" bundleIdentifier:gBundleID] integerValue];
    gSlow = [store boolForKey:@"slowAnimations" bundleIdentifier:gBundleID default:NO];
    os_log(OS_LOG_DEFAULT, "[__NAME__] %{public}@ active=%d tint=%ld slow=%d prefsSource=%ld",
           gBundleID, gActive, (long)gTint, gSlow, (long)gPrefs.lastSource);
}

%hook UIWindow
- (void)becomeKeyWindow {
    %orig;
    ApplyToWindow(self);
}
%end

%ctor {
    // Filter com.apple.UIKit also matches SpringBoard, extensions and UIKit daemons: keep only apps.
    NSBundle *main = NSBundle.mainBundle;
    gBundleID = main.bundleIdentifier;
    if (!gBundleID || ![main.bundlePath hasSuffix:@".app"] || [gBundleID isEqualToString:@"com.apple.springboard"]) return;
    // devlib safe-mode: "enabled" NO at app launch, or <domain>.disabled file -> no hooks in this app.
    // (Its crash counter cannot be written inside an app sandbox, so the loop guard is inactive there.)
    if (!DLSafeModeShouldLoad(PREFS_DOMAIN, @"enabled")) return;

    gPrefs = [DLPreferences preferencesForDomain:PREFS_DOMAIN];
    gPrefs.defaults = DefaultPrefs();
    LoadPrefs();
    if (gPrefs.lastSource == DLPreferencesSourceNone)
        os_log(OS_LOG_DEFAULT, "[__NAME__] could not read %{public}@ in this sandbox - defaults only (see README)", PREFS_DOMAIN);
    [gPrefs addChangeObserver:^{ LoadPrefs(); ApplyToAllWindows(); }];   // live reload
    %init;
}
