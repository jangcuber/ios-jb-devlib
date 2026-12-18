// __NAME__ — tweak without Logos (devlib template: tweak-objc-runtime)
// Shows the two hooking styles Logos generates for you:
//   A) MSHookMessageEx  (what %hook compiles to with the MobileSubstrate generator)
//   B) plain ObjC runtime swizzling (method_setImplementation) — no substrate needed
#import <UIKit/UIKit.h>
#import <objc/runtime.h>
#import <substrate.h>
#import "DLSafeMode.h"
#import "DLLog.h"
#import "DLVersion.h"

#define kBundleID @"__BUNDLE_ID__"

#pragma mark - A) MSHookMessageEx: -[SpringBoard applicationDidFinishLaunching:]

static void (*orig_SB_applicationDidFinishLaunching)(id self, SEL _cmd, id app);
static void hook_SB_applicationDidFinishLaunching(id self, SEL _cmd, id app) {
    orig_SB_applicationDidFinishLaunching(self, _cmd, app);   // == %orig
    DLLog(@"[A] SpringBoard finished launching on iOS %@", DLIOSVersionString());
}

#pragma mark - B) runtime swizzle: -[UIWindow makeKeyAndVisible]

static IMP orig_UIWindow_makeKeyAndVisible;
static void hook_UIWindow_makeKeyAndVisible(UIWindow *self, SEL _cmd) {
    ((void (*)(id, SEL))orig_UIWindow_makeKeyAndVisible)(self, _cmd);
    DLLogDebug(@"[B] makeKeyAndVisible: %@", NSStringFromClass([self class]));
}

/// Replaces `sel` on `cls` itself. If the method is only inherited, it is added to `cls`
/// first so the superclass is not changed for every other subclass.
static BOOL DLSwizzle(Class cls, SEL sel, IMP replacement, IMP *outOrig) {
    Method m = cls ? class_getInstanceMethod(cls, sel) : NULL;
    if (!m) return NO;
    IMP superIMP = method_getImplementation(m);
    if (class_addMethod(cls, sel, replacement, method_getTypeEncoding(m))) {
        *outOrig = superIMP;                    // method was inherited; ours now overrides it
    } else {
        *outOrig = method_setImplementation(m, replacement);
    }
    return YES;
}

__attribute__((constructor)) static void __NAME__Init(void) {   // == %ctor
    @autoreleasepool {
        if (!DLSafeModeShouldLoad(kBundleID, @"enabled")) return;
        DLLogSetup(kBundleID, @"__NAME__", 256 * 1024);

        Class sb = objc_getClass("SpringBoard");
        if (sb && DL_CLASS_RESPONDS(sb, @selector(applicationDidFinishLaunching:))) {
            MSHookMessageEx(sb, @selector(applicationDidFinishLaunching:),
                            (IMP)hook_SB_applicationDidFinishLaunching,
                            (IMP *)&orig_SB_applicationDidFinishLaunching);
        } else {
            DLLogError(@"SpringBoard class/selector missing; hook A skipped");
        }

        if (!DLSwizzle([UIWindow class], @selector(makeKeyAndVisible),
                       (IMP)hook_UIWindow_makeKeyAndVisible, &orig_UIWindow_makeKeyAndVisible)) {
            DLLogError(@"UIWindow -makeKeyAndVisible missing; hook B skipped");
        }
    }
}
