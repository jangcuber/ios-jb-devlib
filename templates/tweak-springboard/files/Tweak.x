// __NAME__ — SpringBoard customization starter (devlib template: tweak-springboard)
//
// Respring-safe rules used here:
//  * safe-mode check before any %init (kill switch + crash-loop guard)
//  * every private class / selector is checked at runtime; missing => skip + log, never crash
//  * per-iOS %group selection; class names that moved between versions are bound in %init
//  * settings reload live via a Darwin notification (no respring needed)
#import <UIKit/UIKit.h>
#import "DLPaths.h"
#import "DLSafeMode.h"
#import "DLLog.h"
#import "DLVersion.h"

#define kBundleID @"__BUNDLE_ID__"
#define kPrefsChanged "__BUNDLE_ID__/prefs-changed"

// Minimal private interfaces (only what we call). Full headers: theos/headers, kb.py sym <Class>.
@interface SBIconView : UIView
@property (nonatomic, assign) BOOL labelHidden;   // iOS 13+ (checked with respondsToSelector)
@end

static BOOL gHideLabels = NO;
static CGFloat gHomeAlpha = 1.0;

static void LoadPrefs(void) {
    CFPreferencesAppSynchronize((__bridge CFStringRef)kBundleID);   // drop cfprefsd cache
    gHideLabels = DLSafeModePrefBool(kBundleID, @"hideLabels", NO);
    id a = CFBridgingRelease(CFPreferencesCopyAppValue(CFSTR("homeAlpha"), (__bridge CFStringRef)kBundleID));
    // clamp: a bad value must never make the home screen invisible
    gHomeAlpha = [a respondsToSelector:@selector(doubleValue)] ? MAX(0.2, MIN(1.0, [a doubleValue])) : 1.0;
}

static void PrefsChanged(CFNotificationCenterRef center, void *observer, CFStringRef name,
                         const void *object, CFDictionaryRef userInfo) {
    LoadPrefs();
}

static void ApplyIconView(SBIconView *v) {
    if (DL_RESPONDS(v, @selector(setLabelHidden:))) v.labelHidden = gHideLabels;
}

// ---- always: icon views (SBIconView exists on all supported versions) ----
%group Icons
%hook SBIconView
- (void)didMoveToWindow {
    %orig;
    if (self.window) ApplyIconView(self);
}
%end
%end

// ---- home screen controller: class name differs by iOS, bound in %ctor ----
// iOS 13+: SBHomeScreenViewController ; iOS 12: SBIconController
%group HomeScreen
%hook HomeVC
- (void)viewDidAppear:(BOOL)animated {
    %orig;
    UIViewController *vc = (UIViewController *)self;
    vc.view.alpha = gHomeAlpha;
    DLLogDebug(@"home screen appeared (%@)", NSStringFromClass([vc class]));
}
%end
%end

// ---- version-specific example: replace the bodies with what really differs ----
%group iOS16Up
%hook SpringBoard
- (void)applicationDidFinishLaunching:(id)app {
    %orig;
    DLLog(@"iOS16Up group active (iOS %@)", DLIOSVersionString());
}
%end
%end

%group iOS15
%hook SpringBoard
- (void)applicationDidFinishLaunching:(id)app {
    %orig;
    DLLog(@"iOS15 group active (iOS %@)", DLIOSVersionString());
}
%end
%end

%ctor {
    if (!DLSafeModeShouldLoad(kBundleID, @"enabled")) return;
    DLLogSetup(kBundleID, @"__NAME__", 256 * 1024);
    LoadPrefs();
    CFNotificationCenterAddObserver(CFNotificationCenterGetDarwinNotifyCenter(), NULL,
        PrefsChanged, CFSTR(kPrefsChanged), NULL,
        CFNotificationSuspensionBehaviorCoalesce);

    if (DLClass("SBIconView")) %init(Icons);
    else DLLogError(@"SBIconView missing on iOS %@", DLIOSVersionString());

    Class home = DLClass("SBHomeScreenViewController") ?: DLClass("SBIconController");
    if (home && DL_CLASS_RESPONDS(home, @selector(viewDidAppear:))) %init(HomeScreen, HomeVC = home);

    if (DL_IOS_AT_LEAST(16, 0)) %init(iOS16Up);
    else                         %init(iOS15);
}
