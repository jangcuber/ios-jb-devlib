// DLHardwareButtons.x - see header. Part of devlib (MIT). Original implementation.
// Hook points (class/selector names) were identified by reading Jond-ie/triggr Tweak/Tweak.x
// (GPL-3.0): SBVolumeHardwareButton -volumeIncreasePress:/-volumeDecreasePress: (l.1529-1545),
// -[SpringBoard _handlePhysicalButtonEvent:] with UIPress.type 102/103/104 (l.1379-1433, 2520).
// No code was copied; the state machine and combo logic here are independent.
#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>
#import <objc/runtime.h>
#import "DLHardwareButtons.h"

@interface SpringBoard : UIApplication
- (BOOL)_handlePhysicalButtonEvent:(UIPressesEvent *)event;
@end

@interface SBVolumeHardwareButton : NSObject
- (void)volumeIncreasePress:(id)recognizer;
- (void)volumeDecreasePress:(id)recognizer;
@end

// Private UIPressType values seen in SpringBoard's raw button events (triggr, see top).
static const NSInteger DLPressTypeVolumeUp = 102;
static const NSInteger DLPressTypeVolumeDown = 103;
static const NSInteger DLPressTypeSide = 104;

static DLHWButtonHandler sHandler;
static BOOL (^sVolumeConsumer)(DLHWButton);
static DLPressStateMachine *sMachines[3];
static BOOL sRawActive, sVolumeHooksActive;
static BOOL sDown[3];          // raw state per button
static BOOL sComboFired;       // one combo report per chord
static BOOL sConsumingPress[2];

static void DLHWEmit(DLHWButton button, NSInteger gesture) {
    if (sHandler) sHandler(button, gesture);
}

static void DLHWFeed(DLHWButton button, BOOL down, NSTimeInterval t) {
    DLPressStateMachine *m = sMachines[button];
    if (down) [m buttonDownAt:t]; else [m buttonUpAt:t];
}

static void DLHWCheckCombo(void) {
    NSInteger combo = 0;
    if (sDown[DLHWButtonSide] && sDown[DLHWButtonVolumeUp]) combo = DLHWComboSideVolumeUp;
    else if (sDown[DLHWButtonSide] && sDown[DLHWButtonVolumeDown]) combo = DLHWComboSideVolumeDown;
    else if (sDown[DLHWButtonVolumeUp] && sDown[DLHWButtonVolumeDown]) combo = DLHWComboVolumeBoth;
    if (!combo) {
        if (!sDown[0] && !sDown[1] && !sDown[2]) sComboFired = NO;   // chord fully released
        return;
    }
    if (sComboFired) return;
    sComboFired = YES;
    for (int i = 0; i < 3; i++) [sMachines[i] reset];   // the chord is not a single press of each
    DLHWEmit(combo == DLHWComboVolumeBoth ? DLHWButtonVolumeUp : DLHWButtonSide, combo);
}

static void DLHWHandleRawEvent(UIPressesEvent *event) {
    if (![event isKindOfClass:[UIPressesEvent class]]) return;
    BOOL now[3] = {NO, NO, NO};
    for (UIPress *press in event.allPresses) {
        if (press.phase > UIPressPhaseStationary) continue;   // ended / cancelled
        NSInteger type = press.type;
        if (type == DLPressTypeVolumeUp) now[DLHWButtonVolumeUp] = YES;
        else if (type == DLPressTypeVolumeDown) now[DLHWButtonVolumeDown] = YES;
        else if (type == DLPressTypeSide) now[DLHWButtonSide] = YES;
    }
    NSTimeInterval t = CACurrentMediaTime();
    for (int i = 0; i < 3; i++) {
        if (now[i] == sDown[i]) continue;
        sDown[i] = now[i];
        if (!sComboFired) DLHWFeed((DLHWButton)i, now[i], t);
    }
    DLHWCheckCombo();
}

// YES -> swallow (do not call %orig).
static BOOL DLHWVolumePress(DLHWButton button, UIGestureRecognizer *recognizer) {
    UIGestureRecognizerState state = [recognizer respondsToSelector:@selector(state)] ? recognizer.state : UIGestureRecognizerStatePossible;
    BOOL began = state == UIGestureRecognizerStateBegan;
    BOOL ended = state == UIGestureRecognizerStateEnded || state == UIGestureRecognizerStateCancelled;
    if (began) sConsumingPress[button] = sVolumeConsumer ? sVolumeConsumer(button) : NO;
    if (!sRawActive && (began || ended)) DLHWFeed(button, began, CACurrentMediaTime());   // fallback source
    BOOL consume = sConsumingPress[button];
    if (ended) sConsumingPress[button] = NO;
    return consume;
}

%group DLHWRaw
%hook SpringBoard
- (BOOL)_handlePhysicalButtonEvent:(UIPressesEvent *)event {
    DLHWHandleRawEvent(event);
    return %orig;
}
%end
%end

%group DLHWVolume
%hook SBVolumeHardwareButton
- (void)volumeIncreasePress:(id)recognizer {
    if (DLHWVolumePress(DLHWButtonVolumeUp, recognizer)) return;
    %orig;
}
- (void)volumeDecreasePress:(id)recognizer {
    if (DLHWVolumePress(DLHWButtonVolumeDown, recognizer)) return;
    %orig;
}
%end
%end

void DLHWButtonsInstall(DLHWButtonHandler handler) {
    sHandler = [handler copy];
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        for (int i = 0; i < 3; i++) {
            DLPressStateMachine *m = [DLPressStateMachine new];
            DLHWButton b = (DLHWButton)i;
            m.handler = ^(DLPressGesture g) { DLHWEmit(b, g); };
            sMachines[i] = m;
        }
        Class sb = objc_getClass("SpringBoard");
        if (sb && class_getInstanceMethod(sb, @selector(_handlePhysicalButtonEvent:))) {
            %init(DLHWRaw);
            sRawActive = YES;
        }
        Class vol = objc_getClass("SBVolumeHardwareButton");
        if (vol && class_getInstanceMethod(vol, @selector(volumeIncreasePress:)) && class_getInstanceMethod(vol, @selector(volumeDecreasePress:))) {
            %init(DLHWVolume);
            sVolumeHooksActive = YES;
        }
    });
}

void DLHWButtonsSetVolumeConsumer(BOOL (^consumer)(DLHWButton)) {
    sVolumeConsumer = [consumer copy];
}

DLPressStateMachine *DLHWButtonsMachine(DLHWButton button) {
    return (button >= 0 && button < 3) ? sMachines[button] : nil;
}

NSString *DLHWButtonsActiveSource(void) {
    return sRawActive ? @"raw" : (sVolumeHooksActive ? @"volume-hooks" : @"none");
}
