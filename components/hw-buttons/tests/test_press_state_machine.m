// Host (macOS) test for DLPressStateMachine. Build & run (outside ROOT):
//   clang -fobjc-arc -framework Foundation -I../src ../src/DLPressStateMachine.m test_press_state_machine.m -o /tmp/t && /tmp/t
// Drives real timers on the main queue; takes ~3 s.
#import <Foundation/Foundation.h>
#import "DLPressStateMachine.h"

static NSMutableArray<NSNumber *> *events;
static int failures;

static void step(NSTimeInterval delay, dispatch_block_t b) {
    [[NSRunLoop mainRunLoop] runUntilDate:[NSDate dateWithTimeIntervalSinceNow:delay]];
    if (b) b();
}

static void expect(NSString *name, NSArray *want) {
    step(0.5, nil);   // let series/long timers fire
    BOOL ok = [events isEqualToArray:want];
    printf("%s %s got=%s\n", ok ? "PASS" : "FAIL", name.UTF8String, events.description.UTF8String);
    if (!ok) failures++;
    [events removeAllObjects];
}

int main(void) {
    @autoreleasepool {
        events = [NSMutableArray array];
        DLPressStateMachine *m = [DLPressStateMachine new];
        m.handler = ^(DLPressGesture g) { [events addObject:@(g)]; };
        // real timestamps (like CACurrentMediaTime) so debounce sees true gaps
        void (^down)(void) = ^{ [m buttonDownAt:NSProcessInfo.processInfo.systemUptime]; };
        void (^up)(void) = ^{ [m buttonUpAt:NSProcessInfo.processInfo.systemUptime]; };

        step(0, down); step(0.05, up);
        expect(@"single", @[@(DLPressGestureSingle)]);

        step(0, down); step(0.05, up); step(0.1, down); step(0.05, up);
        expect(@"double", @[@(DLPressGestureDouble)]);

        step(0, down); step(0.05, up); step(0.1, down); step(0.05, up); step(0.1, down); step(0.05, up);
        expect(@"triple", @[@(DLPressGestureTriple)]);

        step(0, down); step(0.7, up);
        expect(@"long", @[@(DLPressGestureLongBegan), @(DLPressGestureLongEnded)]);

        // bounce: second down 5 ms after up (timestamps) is ignored
        step(0, down); step(0.05, ^{ NSTimeInterval t = NSProcessInfo.processInfo.systemUptime; [m buttonUpAt:t]; [m buttonDownAt:t + 0.005]; [m buttonUpAt:t + 0.01]; });
        expect(@"debounce", @[@(DLPressGestureSingle)]);

        m.detectsMultiPress = NO;
        step(0, down); step(0.05, up);
        [events count] == 1 ? printf("PASS immediate-single\n") : (printf("FAIL immediate-single\n"), failures++);
        [events removeAllObjects];
    }
    printf("%d failure(s)\n", failures);
    return failures ? 1 : 0;
}
