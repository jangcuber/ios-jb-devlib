// DLPressStateMachine.m - see header. Part of devlib (MIT). Original implementation.
//
// States: Idle -> Down -> (long timer fires: LongHeld) -> Up
//   Up after a short press: count++, start series timer (multiPressInterval). A new down before it
//   fires continues the series; when it fires, report Single/Double/Triple by count.
//   Up after a long press: report LongEnded, series is discarded.
// Timers are invalidated by a generation counter (no NSTimer, no retain cycles).
#import "DLPressStateMachine.h"

@implementation DLPressStateMachine {
    NSUInteger _count;          // presses in the current series
    NSUInteger _generation;     // bumps on every transition that must cancel pending timers
    NSTimeInterval _lastUp;
    BOOL _longFired;
}

- (instancetype)init {
    if ((self = [super init])) {
        _longPressDuration = 0.5;
        _multiPressInterval = 0.3;
        _debounceInterval = 0.03;
        _detectsMultiPress = YES;
        _queue = dispatch_get_main_queue();
        _lastUp = -1;
    }
    return self;
}

- (void)emit:(DLPressGesture)g {
    if (self.handler) self.handler(g);
}

- (void)after:(NSTimeInterval)delay generation:(NSUInteger)gen do:(void (^)(void))block {
    __weak typeof(self) weakSelf = self;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delay * NSEC_PER_SEC)), self.queue, ^{
        typeof(self) s = weakSelf;
        if (s && s->_generation == gen) block();
    });
}

- (void)buttonDownAt:(NSTimeInterval)t {
    if (_down) return;                                            // duplicate down
    if (_lastUp >= 0 && t - _lastUp < self.debounceInterval) return;   // contact bounce
    _down = YES;
    _longFired = NO;
    NSUInteger gen = ++_generation;                               // cancels a pending series report
    __weak typeof(self) weakSelf = self;
    [self after:self.longPressDuration generation:gen do:^{
        typeof(self) s = weakSelf;
        if (!s || !s->_down) return;
        s->_longFired = YES;
        s->_count = 0;                                            // a long press ends any series
        [s emit:DLPressGestureLongBegan];
    }];
}

- (void)buttonUpAt:(NSTimeInterval)t {
    if (!_down) return;
    _down = NO;
    _lastUp = t;
    NSUInteger gen = ++_generation;                               // cancels the long-press timer
    if (_longFired) {
        _longFired = NO;
        _count = 0;
        [self emit:DLPressGestureLongEnded];
        return;
    }
    _count++;
    if (!self.detectsMultiPress) {
        _count = 0;
        [self emit:DLPressGestureSingle];
        return;
    }
    __weak typeof(self) weakSelf = self;
    [self after:self.multiPressInterval generation:gen do:^{
        typeof(self) s = weakSelf;
        if (!s) return;
        NSUInteger n = s->_count;
        s->_count = 0;
        [s emit:n >= 3 ? DLPressGestureTriple : (n == 2 ? DLPressGestureDouble : DLPressGestureSingle)];
    }];
}

- (void)reset {
    _generation++;
    _count = 0;
    _down = NO;
    _longFired = NO;
}

@end
