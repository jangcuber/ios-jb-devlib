// __NAME__ — gesture-triggered actions in SpringBoard (devlib template: tweak-gesture)
//
// Adds a two-finger double-tap recognizer to the home-screen view and runs a pluggable
// action block chosen by the `action` pref ("log" | "flash" | "notify").
// Add your own: __NAME__RegisterAction(@"name", ^(UIGestureRecognizer *g) { ... });
#import <UIKit/UIKit.h>
#import <objc/runtime.h>
#import "DLSafeMode.h"
#import "DLLog.h"
#import "DLVersion.h"

#define kBundleID @"__BUNDLE_ID__"
#define kGestureNotification "__BUNDLE_ID__/gesture"

typedef void (^__NAME__Action)(UIGestureRecognizer *gesture);
static NSMutableDictionary<NSString *, __NAME__Action> *gActions;
static NSString *gActionName = @"flash";

static void __NAME__RegisterAction(NSString *name, __NAME__Action block) {
    if (!gActions) gActions = [NSMutableDictionary new];
    gActions[name] = [block copy];
}

static void RegisterBuiltinActions(void) {
    __NAME__RegisterAction(@"log", ^(UIGestureRecognizer *g) {
        DLLog(@"gesture fired at %@", NSStringFromCGPoint([g locationInView:g.view]));
    });
    __NAME__RegisterAction(@"notify", ^(UIGestureRecognizer *g) {
        // Any process (or `notifyutil -p` over ssh) can observe this.
        CFNotificationCenterPostNotification(CFNotificationCenterGetDarwinNotifyCenter(),
                                             CFSTR(kGestureNotification), NULL, NULL, true);
    });
    __NAME__RegisterAction(@"flash", ^(UIGestureRecognizer *g) {
        UIView *host = g.view;
        UIView *flash = [[UIView alloc] initWithFrame:host.bounds];
        flash.backgroundColor = [UIColor colorWithWhite:1 alpha:0.6];
        flash.userInteractionEnabled = NO;
        [host addSubview:flash];
        [UIView animateWithDuration:0.25 animations:^{ flash.alpha = 0; }
                         completion:^(BOOL done) { [flash removeFromSuperview]; }];
    });
}

static void LoadPrefs(void) {
    CFPreferencesAppSynchronize((__bridge CFStringRef)kBundleID);
    id v = CFBridgingRelease(CFPreferencesCopyAppValue(CFSTR("action"), (__bridge CFStringRef)kBundleID));
    gActionName = [v isKindOfClass:[NSString class]] ? v : @"flash";
}

static void PrefsChanged(CFNotificationCenterRef c, void *o, CFStringRef n, const void *obj, CFDictionaryRef u) {
    LoadPrefs();
}

@interface __NAME__GestureHandler : NSObject <UIGestureRecognizerDelegate>
+ (instancetype)shared;
@end

@implementation __NAME__GestureHandler
+ (instancetype)shared {
    static __NAME__GestureHandler *s;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ s = [self new]; });
    return s;
}
- (void)handle:(UITapGestureRecognizer *)g {
    if (g.state != UIGestureRecognizerStateRecognized) return;
    __NAME__Action action = gActions[gActionName] ?: gActions[@"log"];
    @try { action(g); }                          // a broken action must not take SpringBoard down
    @catch (NSException *e) { DLLogError(@"action %@ threw %@", gActionName, e); }
}
// Ignore touches that start on icons / folders / widgets so normal taps keep working.
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)g shouldReceiveTouch:(UITouch *)touch {
    Class iconView = objc_getClass("SBIconView");
    for (UIView *v = touch.view; v && v != g.view; v = v.superview) {
        if (iconView && [v isKindOfClass:iconView]) return NO;
    }
    return YES;
}
// Coexist with SpringBoard's own recognizers (scroll view pan, long-press for jiggle mode).
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)g
    shouldRecognizeSimultaneouslyWithGestureRecognizer:(UIGestureRecognizer *)other {
    return YES;
}
@end

static const void *kInstalledKey = &kInstalledKey;

static void InstallGesture(UIView *view) {
    if (!view || objc_getAssociatedObject(view, kInstalledKey)) return;   // once per view
    __NAME__GestureHandler *h = [__NAME__GestureHandler shared];
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:h action:@selector(handle:)];
    tap.numberOfTapsRequired = 2;
    tap.numberOfTouchesRequired = 2;     // 2 fingers: avoids clashing with 1-finger UI
    tap.cancelsTouchesInView = NO;       // never swallow touches meant for SpringBoard
    tap.delaysTouchesEnded = NO;
    tap.delegate = h;
    [view addGestureRecognizer:tap];
    objc_setAssociatedObject(view, kInstalledKey, tap, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    DLLog(@"gesture installed on %@", NSStringFromClass([view class]));
}

// iOS 13+: SBHomeScreenViewController ; iOS 12: SBIconController (bound in %ctor)
%group HomeScreen
%hook HomeVC
- (void)viewDidAppear:(BOOL)animated {
    %orig;
    InstallGesture(((UIViewController *)self).view);
}
%end
%end

%ctor {
    if (!DLSafeModeShouldLoad(kBundleID, @"enabled")) return;
    DLLogSetup(kBundleID, @"__NAME__", 256 * 1024);
    RegisterBuiltinActions();
    LoadPrefs();
    CFNotificationCenterAddObserver(CFNotificationCenterGetDarwinNotifyCenter(), NULL, PrefsChanged,
        CFSTR("__BUNDLE_ID__/prefs-changed"), NULL, CFNotificationSuspensionBehaviorCoalesce);

    Class home = DLClass("SBHomeScreenViewController") ?: DLClass("SBIconController");
    if (home && DL_CLASS_RESPONDS(home, @selector(viewDidAppear:))) %init(HomeScreen, HomeVC = home);
    else DLLogError(@"no home-screen controller on iOS %@; gesture not installed", DLIOSVersionString());
}
