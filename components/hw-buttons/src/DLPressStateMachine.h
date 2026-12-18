// DLPressStateMachine.h - debounce / single / double / triple / long-press detection for ONE button.
// Part of devlib (MIT). Pure Foundation + GCD: unit-testable on macOS (see ../tests/).
//
//   down/up timestamps in seconds (CACurrentMediaTime() or event.timestamp).
//   Long press fires while the button is still held (after longPressDuration).
//   A press series is reported once no further press starts within multiPressInterval.
//   Bounces (down within debounceInterval of the previous up) are ignored.
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, DLPressGesture) {
    DLPressGestureSingle = 1,
    DLPressGestureDouble = 2,
    DLPressGestureTriple = 3,        // 3 or more presses are reported as Triple
    DLPressGestureLongBegan = 10,
    DLPressGestureLongEnded = 11,
};

@interface DLPressStateMachine : NSObject
@property (nonatomic) NSTimeInterval longPressDuration;   // default 0.5
@property (nonatomic) NSTimeInterval multiPressInterval;  // default 0.3 (window after an up for the next down)
@property (nonatomic) NSTimeInterval debounceInterval;    // default 0.03
/// NO -> single presses are reported immediately on up (no wait for double/triple). Default YES.
@property (nonatomic) BOOL detectsMultiPress;
@property (nonatomic, copy, nullable) void (^handler)(DLPressGesture gesture);
/// Queue for timers and handler calls. Default main queue. Feed events on the same queue.
@property (nonatomic, strong) dispatch_queue_t queue;
@property (nonatomic, readonly, getter=isDown) BOOL down;

- (void)buttonDownAt:(NSTimeInterval)timestamp;
- (void)buttonUpAt:(NSTimeInterval)timestamp;
/// Drop any pending series (e.g. screen turned off).
- (void)reset;
@end

NS_ASSUME_NONNULL_END
