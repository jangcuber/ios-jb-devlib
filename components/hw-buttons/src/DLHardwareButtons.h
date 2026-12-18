// DLHardwareButtons.h - volume / side (lock) button gestures in SpringBoard.
// Part of devlib (MIT). Original implementation; mechanisms observed in Jond-ie/triggr (GPL-3.0,
// studied only, not copied). Needs CydiaSubstrate/ElleKit (Logos %hook). SpringBoard only.
//
//   DLHWButtonsInstall(^(DLHWButton b, DLPressGesture g) { ... });
//   DLHWButtonsSetVolumeConsumer(^BOOL(DLHWButton b) { return locked; });   // optional
//
// Event sources (chosen at runtime):
//   raw:    -[SpringBoard _handlePhysicalButtonEvent:] UIPressesEvent, UIPress.type 102 = volume up,
//           103 = volume down, 104 = side button. Observe-only (always calls %orig).
//   volume: -[SBVolumeHardwareButton volumeIncreasePress:/volumeDecreasePress:] - used to CONSUME
//           volume presses (skip %orig) when the consumer block says so, and as fallback source.
// The side button is observe-only: suppressing lock/Siri/SOS needs version-specific hooks
// (SBLockHardwareButton / SBLockHardwareButtonActions) - deliberately not provided (see README).
#import <Foundation/Foundation.h>
#import "DLPressStateMachine.h"

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, DLHWButton) {
    DLHWButtonVolumeUp = 0,
    DLHWButtonVolumeDown = 1,
    DLHWButtonSide = 2,
};

/// Extra gestures besides DLPressGesture values.
typedef NS_ENUM(NSInteger, DLHWCombo) {
    DLHWComboVolumeBoth = 100,       // both volume buttons down together
    DLHWComboSideVolumeUp = 101,     // side + volume up (iOS screenshot chord on Face ID devices!)
    DLHWComboSideVolumeDown = 102,   // side + volume down (power-off / SOS chord when held!)
};

/// gesture is a DLPressGesture or a DLHWCombo value.
typedef void (^DLHWButtonHandler)(DLHWButton button, NSInteger gesture);

/// Installs hooks once (only the groups whose classes exist) and sets the handler. SpringBoard only.
FOUNDATION_EXPORT void DLHWButtonsInstall(DLHWButtonHandler handler);
/// Returning YES swallows that volume press (no volume change / HUD). nil = never consume (default).
FOUNDATION_EXPORT void DLHWButtonsSetVolumeConsumer(BOOL (^_Nullable consumer)(DLHWButton button));
/// Per-button state machine (tune longPressDuration etc.). Valid after DLHWButtonsInstall.
FOUNDATION_EXPORT DLPressStateMachine *_Nullable DLHWButtonsMachine(DLHWButton button);
/// Which source is feeding events: "raw", "volume-hooks" or "none".
FOUNDATION_EXPORT NSString *DLHWButtonsActiveSource(void);

NS_ASSUME_NONNULL_END
