// DLGestureStatusBar.x - status bar double/triple tap. Part of devlib (MIT). Original code.
// Hook point (UIStatusBar_Base -didMoveToWindow covers UIStatusBar_Modern and, per triggr's notes,
// STUIStatusBar_Wrapper on iOS 17) learned from Jond-ie/triggr Tweak/Tweak.x:1940-1962 (GPL-3.0, not copied).
// Class existence: nst/iOS-Runtime-Headers UIKitCore.framework/UIStatusBar_Base.h.
#import <UIKit/UIKit.h>
#import <objc/runtime.h>
#import "DLGestureKit.h"

@interface UIStatusBar_Base : UIView
@end

static void (^sStatusBarHandler)(NSUInteger, UIView *);
static const void *DLStatusBarTapsKey = &DLStatusBarTapsKey;

%group DLStatusBar
%hook UIStatusBar_Base
- (void)didMoveToWindow {
    %orig;
    UIView *bar = (UIView *)self;
    if (!bar.window || objc_getAssociatedObject(bar, DLStatusBarTapsKey)) return;
    __weak UIView *weakBar = bar;
    NSArray *taps = [DLGestureKit addTapsOnView:bar counts:@[@2, @3] touches:1 handler:^(NSUInteger n) {
        UIView *b = weakBar;
        if (b && sStatusBarHandler) sStatusBarHandler(n, b);
    }];
    objc_setAssociatedObject(bar, DLStatusBarTapsKey, taps, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}
%end
%end

BOOL DLGestureKitInstallStatusBarTaps(void (^handler)(NSUInteger taps, UIView *statusBar)) {
    sStatusBarHandler = [handler copy];
    Class cls = objc_getClass("UIStatusBar_Base");
    if (!cls || !class_getInstanceMethod(cls, @selector(didMoveToWindow))) return NO;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ %init(DLStatusBar); });
    return YES;
}
