// __NAME__ - SpringBoard tweak with live-reloading settings (devlib template tweak-with-prefs).
// Settings domain: __BUNDLE_ID__  (written by the __NAME__Prefs bundle, Settings > __NAME__)
#import <UIKit/UIKit.h>
#import <os/log.h>
#import "DLPreferences.h"
#import "DLSafeMode.h"

#define PREFS_DOMAIN @"__BUNDLE_ID__"

// Keep identical to the "default" values in prefs/Resources/Root.plist.
static NSDictionary *DefaultPrefs(void) {
    return @{@"enabled": @YES, @"showGreeting": @NO, @"greeting": @"Hello from __NAME__",
             @"delay": @1.0, @"style": @0};
}

static DLPreferences *gPrefs;
static BOOL gEnabled;

static void LoadPrefs(void) {
    gEnabled = [gPrefs boolForKey:@"enabled" default:YES];
    os_log(OS_LOG_DEFAULT, "[__NAME__] prefs loaded (source=%ld) enabled=%d delay=%.2f",
           (long)gPrefs.lastSource, gEnabled, [gPrefs doubleForKey:@"delay" default:1.0]);
}

static void ShowGreeting(void) {
    if (!gEnabled || ![gPrefs boolForKey:@"showGreeting" default:NO]) return;
    UIWindowScene *scene = nil;
    for (UIScene *s in UIApplication.sharedApplication.connectedScenes)
        if ([s isKindOfClass:[UIWindowScene class]]) { scene = (UIWindowScene *)s; break; }
    if (!scene) return;
    static UIWindow *window;
    window = [[UIWindow alloc] initWithWindowScene:scene];
    window.windowLevel = UIWindowLevelAlert + 1;
    window.rootViewController = [UIViewController new];
    window.hidden = NO;
    UIAlertControllerStyle style = [gPrefs integerForKey:@"style" default:0] == 1 ? UIAlertControllerStyleActionSheet : UIAlertControllerStyleAlert;
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"__NAME__"
        message:[gPrefs stringForKey:@"greeting" default:@""] preferredStyle:style];
    [alert addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:^(UIAlertAction *a) {
        window.hidden = YES; window = nil;
    }]];
    [window.rootViewController presentViewController:alert animated:YES completion:nil];
}

@interface SpringBoard : UIApplication
@end

%hook SpringBoard
- (void)applicationDidFinishLaunching:(id)application {
    %orig;
    double delay = [gPrefs doubleForKey:@"delay" default:1.0];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delay * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{ ShowGreeting(); });
}
%end

%ctor {
    // Kill switch + crash-loop guard (devlib safe-mode): no hooks at all when
    //  - "enabled" is NO at SpringBoard start, or
    //  - /var/mobile/Library/Preferences/__BUNDLE_ID__.disabled exists, or
    //  - SpringBoard died early 3 times in a row with this tweak loaded.
    if (!DLSafeModeShouldLoad(PREFS_DOMAIN, @"enabled")) return;
    gPrefs = [DLPreferences preferencesForDomain:PREFS_DOMAIN];
    gPrefs.defaults = DefaultPrefs();
    LoadPrefs();
    // Live reload: the prefs bundle posts "__BUNDLE_ID__/ReloadPrefs" after every change.
    [gPrefs addChangeObserver:^{ LoadPrefs(); }];
    // While running, the master switch gates behaviour live; turning it on after a start with
    // it off needs a respring (hooks were never installed). See README "안전한 비활성화/제거".
    %init;
}
