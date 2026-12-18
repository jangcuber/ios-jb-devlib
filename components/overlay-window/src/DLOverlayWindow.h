// DLOverlayWindow.h - pass-through overlay window for SpringBoard (or any UIKit process).
// Part of devlib (MIT). Original code; patterns compared in README (FLEX, triggr, pulloverpro).
//
//   DLOverlayWindow *w = [DLOverlayWindow overlayWindow];          // finds the active UIWindowScene
//   DLFloatingButton *b = [DLFloatingButton buttonWithTitle:@"*" handler:^{ ... }];
//   [w addOverlayView:b];   w.hidden = NO;
//
// Touches that land on the window's own background (or the root view controller's view) fall
// through to whatever is below - only your subviews receive touches.
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface DLOverlayWindow : UIWindow
/// Uses the foreground-active UIWindowScene (iOS 13+), falling back to the first window scene.
+ (nullable instancetype)overlayWindow;
+ (nullable UIWindowScene *)activeWindowScene;
/// Default UIWindowLevelAlert - 1 (stays below system alerts, above apps/home screen; FLEX uses the same).
@property (nonatomic) BOOL passesThroughTouches;          // default YES
/// YES -> overrides private -_isSecure so the window also shows on the lock screen
/// (UIWindow+Private.h in theos/headers declares _isSecure; SBSecureWindow returns YES).
/// Private API, unverified across versions - default NO.
@property (nonatomic) BOOL showsOnLockScreen;
- (void)addOverlayView:(UIView *)view;
@end

/// Draggable round button that snaps to the nearest horizontal edge.
@interface DLFloatingButton : UIButton
+ (instancetype)buttonWithTitle:(NSString *)title handler:(dispatch_block_t)handler;
@property (nonatomic, copy, nullable) dispatch_block_t handler;
/// Optional: persist the position (NSUserDefaults of the host process) under this key.
@property (nonatomic, copy, nullable) NSString *positionDefaultsKey;
@end

NS_ASSUME_NONNULL_END
