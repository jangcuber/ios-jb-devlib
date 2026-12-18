// DLGestureKit.m - see header. Part of devlib (MIT).
#import "DLGestureKit.h"
#import <objc/runtime.h>

static const void *DLGestureTargetKey = &DLGestureTargetKey;

@implementation DLGestureKitDelegate

+ (instancetype)shared {
    static DLGestureKitDelegate *d;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        d = [self new];
        d.recognizesSimultaneously = YES;
        d.ignoresControls = YES;
    });
    return d;
}

- (BOOL)gestureRecognizer:(UIGestureRecognizer *)g shouldRecognizeSimultaneouslyWithGestureRecognizer:(UIGestureRecognizer *)other {
    return self.recognizesSimultaneously;
}

- (BOOL)gestureRecognizer:(UIGestureRecognizer *)g shouldReceiveTouch:(UITouch *)touch {
    if (self.ignoresControls && [touch.view isKindOfClass:[UIControl class]]) return NO;
    return YES;
}

@end

// Block target, retained by the recognizer through an associated object.
@interface DLGestureTarget : NSObject
@property (nonatomic, copy) void (^action)(UIGestureRecognizer *g);
@end
@implementation DLGestureTarget
- (void)fire:(UIGestureRecognizer *)g { if (self.action) self.action(g); }
@end

static void DLAttach(UIGestureRecognizer *g, void (^action)(UIGestureRecognizer *)) {
    DLGestureTarget *t = [DLGestureTarget new];
    t.action = action;
    [g addTarget:t action:@selector(fire:)];
    objc_setAssociatedObject(g, DLGestureTargetKey, t, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    g.delegate = [DLGestureKitDelegate shared];
    g.cancelsTouchesInView = NO;
    g.delaysTouchesEnded = NO;
}

@implementation DLGestureKit

+ (NSArray<UITapGestureRecognizer *> *)addTapsOnView:(UIView *)view counts:(NSArray<NSNumber *> *)counts
                                             touches:(NSUInteger)touches handler:(void (^)(NSUInteger))handler {
    NSArray *sorted = [counts sortedArrayUsingSelector:@selector(compare:)];
    NSMutableArray *made = [NSMutableArray array];
    void (^h)(NSUInteger) = [handler copy];
    for (NSNumber *n in sorted.reverseObjectEnumerator) {   // highest count first
        UITapGestureRecognizer *tap = [UITapGestureRecognizer new];
        tap.numberOfTapsRequired = n.unsignedIntegerValue;
        tap.numberOfTouchesRequired = MAX(touches, (NSUInteger)1);
        NSUInteger taps = n.unsignedIntegerValue;
        DLAttach(tap, ^(UIGestureRecognizer *g) { if (g.state == UIGestureRecognizerStateEnded) h(taps); });
        for (UITapGestureRecognizer *higher in made) [tap requireGestureRecognizerToFail:higher];
        [view addGestureRecognizer:tap];
        [made addObject:tap];
    }
    return made;
}

+ (UIScreenEdgePanGestureRecognizer *)addEdgePanOnView:(UIView *)view edge:(UIRectEdge)edge
                                       minimumDistance:(CGFloat)distance handler:(void (^)(UIRectEdge))handler {
    UIScreenEdgePanGestureRecognizer *pan = [UIScreenEdgePanGestureRecognizer new];
    pan.edges = edge;
    __block BOOL fired = NO;
    void (^h)(UIRectEdge) = [handler copy];
    DLAttach(pan, ^(UIGestureRecognizer *g) {
        UIScreenEdgePanGestureRecognizer *p = (UIScreenEdgePanGestureRecognizer *)g;
        if (p.state == UIGestureRecognizerStateBegan) fired = NO;
        if (fired || (p.state != UIGestureRecognizerStateChanged && p.state != UIGestureRecognizerStateEnded)) return;
        CGPoint t = [p translationInView:p.view];
        CGFloat along = edge == UIRectEdgeLeft ? t.x : edge == UIRectEdgeRight ? -t.x : edge == UIRectEdgeTop ? t.y : -t.y;
        CGFloat across = (edge == UIRectEdgeLeft || edge == UIRectEdgeRight) ? fabs(t.y) : fabs(t.x);
        if (along < distance || across > along) return;   // far enough and mostly perpendicular to the edge
        fired = YES;
        h(edge);
    });
    [view addGestureRecognizer:pan];
    return pan;
}

+ (UILongPressGestureRecognizer *)addLongPressOnView:(UIView *)view duration:(NSTimeInterval)duration handler:(void (^)(void))handler {
    UILongPressGestureRecognizer *lp = [UILongPressGestureRecognizer new];
    lp.minimumPressDuration = duration;
    void (^h)(void) = [handler copy];
    DLAttach(lp, ^(UIGestureRecognizer *g) { if (g.state == UIGestureRecognizerStateBegan) h(); });
    [view addGestureRecognizer:lp];
    return lp;
}

+ (void)removeRecognizers:(NSArray<UIGestureRecognizer *> *)recognizers {
    for (UIGestureRecognizer *g in recognizers) [g.view removeGestureRecognizer:g];
}

+ (UIWindow *)springBoardHomeScreenWindow {
    Class homeClass = NSClassFromString(@"SBHomeScreenWindow");
    UIWindow *key = nil;
    for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
        if (![scene isKindOfClass:[UIWindowScene class]]) continue;
        for (UIWindow *w in ((UIWindowScene *)scene).windows) {
            if (homeClass && [w isKindOfClass:homeClass] && !w.hidden) return w;
            if (w.isKeyWindow && scene.activationState == UISceneActivationStateForegroundActive) key = w;
        }
    }
    return key;
}

@end
