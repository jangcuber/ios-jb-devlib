// DLGestureKit.h - gesture recognizer helpers for tweaks (SpringBoard or apps).
// Part of devlib (MIT). Original code.
//
//   [DLGestureKit addTapsOnView:v counts:@[@2, @3] touches:1 handler:^(NSUInteger taps) { ... }];
//   [DLGestureKit addEdgePanOnView:v edge:UIRectEdgeLeft minimumDistance:60 handler:^(UIRectEdge e) { ... }];
//   DLGestureKitInstallStatusBarTaps(^(NSUInteger taps, UIView *bar) { ... });   // hooks UIStatusBar_Base
//
// Conflict avoidance built in (DLGestureKitDelegate):
//   * cancelsTouchesInView = NO, delaysTouchesEnded = NO -> the system / app still gets its touches
//   * recognizes simultaneously with others (configurable)
//   * ignores touches that start on a UIControl (buttons, sliders, switches)
//   * multi-tap sets are chained with requireGestureRecognizerToFail: so a triple tap
//     does not also report a double tap
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface DLGestureKitDelegate : NSObject <UIGestureRecognizerDelegate>
+ (instancetype)shared;
@property (nonatomic) BOOL recognizesSimultaneously;   // default YES
@property (nonatomic) BOOL ignoresControls;            // default YES
@end

@interface DLGestureKit : NSObject

/// One tap recognizer per count (e.g. @[@2, @3]); lower counts wait for higher ones to fail.
/// Note: waiting for failure delays the lower count by the system's multi-tap interval.
+ (NSArray<UITapGestureRecognizer *> *)addTapsOnView:(UIView *)view counts:(NSArray<NSNumber *> *)counts
                                             touches:(NSUInteger)touches handler:(void (^)(NSUInteger taps))handler;

/// Public UIScreenEdgePanGestureRecognizer; fires once per pan after `distance` points away from the edge.
/// In SpringBoard the system gesture manager owns the screen edges (home/CC/NC): a recognizer on a
/// normal window may never see edge touches there - see README (SBSystemGestureManager route).
+ (UIScreenEdgePanGestureRecognizer *)addEdgePanOnView:(UIView *)view edge:(UIRectEdge)edge
                                       minimumDistance:(CGFloat)distance handler:(void (^)(UIRectEdge edge))handler;

+ (UILongPressGestureRecognizer *)addLongPressOnView:(UIView *)view duration:(NSTimeInterval)duration
                                             handler:(void (^)(void))handler;

+ (void)removeRecognizers:(NSArray<UIGestureRecognizer *> *)recognizers;

/// Best-effort SpringBoard home screen window: a visible window of class SBHomeScreenWindow if
/// present, else the key window of the foreground scene. nil outside SpringBoard / before launch.
+ (nullable UIWindow *)springBoardHomeScreenWindow;

@end

/// Hooks -[UIStatusBar_Base didMoveToWindow] (private class, iOS 13+ per runtime headers) and adds
/// double + triple tap recognizers to every status bar of this process. Single tap is left alone
/// (scroll-to-top). Call once (e.g. in %ctor). Returns NO if the class does not exist.
FOUNDATION_EXPORT BOOL DLGestureKitInstallStatusBarTaps(void (^handler)(NSUInteger taps, UIView *statusBar));

NS_ASSUME_NONNULL_END
