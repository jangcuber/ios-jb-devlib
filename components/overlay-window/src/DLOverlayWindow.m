// DLOverlayWindow.m - see header. Part of devlib (MIT).
#import "DLOverlayWindow.h"

@interface DLOverlayRootViewController : UIViewController
@end
@implementation DLOverlayRootViewController
- (void)loadView {
    self.view = [[UIView alloc] initWithFrame:UIScreen.mainScreen.bounds];
    self.view.backgroundColor = UIColor.clearColor;
}
// Do not take over status bar style / rotation from the app or SpringBoard underneath.
- (BOOL)prefersStatusBarHidden { return NO; }
- (BOOL)shouldAutorotate { return NO; }
@end

@implementation DLOverlayWindow

+ (UIWindowScene *)activeWindowScene {
    UIWindowScene *fallback = nil;
    for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
        if (![scene isKindOfClass:[UIWindowScene class]]) continue;
        if (scene.activationState == UISceneActivationStateForegroundActive) return (UIWindowScene *)scene;
        if (!fallback) fallback = (UIWindowScene *)scene;
    }
    return fallback;
}

+ (instancetype)overlayWindow {
    UIWindowScene *scene = [self activeWindowScene];
    // On iOS 13+ a window without a scene is never shown; SpringBoard has scenes once it finished launching.
    DLOverlayWindow *w = scene ? [[self alloc] initWithWindowScene:scene] : nil;
    return w;
}

- (instancetype)initWithWindowScene:(UIWindowScene *)windowScene {
    if ((self = [super initWithWindowScene:windowScene])) [self dl_setup];
    return self;
}

- (instancetype)initWithFrame:(CGRect)frame {
    if ((self = [super initWithFrame:frame])) [self dl_setup];
    return self;
}

- (void)dl_setup {
    _passesThroughTouches = YES;
    self.windowLevel = UIWindowLevelAlert - 1;
    self.backgroundColor = UIColor.clearColor;
    self.rootViewController = [DLOverlayRootViewController new];
}

- (void)addOverlayView:(UIView *)view {
    [self.rootViewController.view addSubview:view];
}

- (UIView *)hitTest:(CGPoint)point withEvent:(UIEvent *)event {
    UIView *hit = [super hitTest:point withEvent:event];
    if (!self.passesThroughTouches) return hit;
    // Background (window or root view) -> nil so the touch goes to the window below.
    if (hit == self || hit == self.rootViewController.view) return nil;
    return hit;
}

// Private UIKit hook point (see header). Only effective if UIKit asks this window.
- (BOOL)_isSecure {
    return self.showsOnLockScreen;
}

// Never become key: keyboard focus and status bar stay with the app below.
- (BOOL)canBecomeKeyWindow {
    return NO;
}

@end

#pragma mark - Floating button

@implementation DLFloatingButton

+ (instancetype)buttonWithTitle:(NSString *)title handler:(dispatch_block_t)handler {
    DLFloatingButton *b = [self buttonWithType:UIButtonTypeSystem];
    b.frame = CGRectMake(20, 120, 52, 52);
    b.layer.cornerRadius = 26;
    b.backgroundColor = [UIColor colorWithWhite:0 alpha:0.55];
    b.tintColor = UIColor.whiteColor;
    [b setTitle:title forState:UIControlStateNormal];
    b.titleLabel.font = [UIFont boldSystemFontOfSize:20];
    b.handler = handler;
    [b addTarget:b action:@selector(dl_tapped) forControlEvents:UIControlEventTouchUpInside];
    UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:b action:@selector(dl_pan:)];
    [b addGestureRecognizer:pan];
    return b;
}

- (void)setPositionDefaultsKey:(NSString *)key {
    _positionDefaultsKey = [key copy];
    NSString *saved = key ? [[NSUserDefaults standardUserDefaults] stringForKey:key] : nil;
    if (saved) self.center = CGPointFromString(saved);
}

- (void)dl_tapped {
    if (self.handler) self.handler();
}

- (void)dl_pan:(UIPanGestureRecognizer *)pan {
    UIView *container = self.superview;
    if (!container) return;
    CGPoint t = [pan translationInView:container];
    self.center = CGPointMake(self.center.x + t.x, self.center.y + t.y);
    [pan setTranslation:CGPointZero inView:container];
    if (pan.state != UIGestureRecognizerStateEnded && pan.state != UIGestureRecognizerStateCancelled) return;
    // Snap to the closest side, keep inside the safe area.
    UIEdgeInsets safe = container.safeAreaInsets;
    CGRect bounds = container.bounds;
    CGFloat half = self.bounds.size.width / 2 + 8;
    CGFloat x = self.center.x < CGRectGetMidX(bounds) ? safe.left + half : CGRectGetMaxX(bounds) - safe.right - half;
    CGFloat y = MIN(MAX(self.center.y, safe.top + half), CGRectGetMaxY(bounds) - safe.bottom - half);
    [UIView animateWithDuration:0.25 animations:^{ self.center = CGPointMake(x, y); } completion:^(BOOL finished) {
        if (self.positionDefaultsKey) [[NSUserDefaults standardUserDefaults] setObject:NSStringFromCGPoint(self.center) forKey:self.positionDefaultsKey];
    }];
}

@end
