#import <ControlCenterUIKit/CCUIToggleModule.h>

// Toggle module: state = bool "enabled" in domain __BUNDLE_ID__ (user mobile).
// Flipping it writes the pref (posts "__BUNDLE_ID__/ReloadPrefs") and posts
// "__BUNDLE_ID__/toggled" with notify state 1 (on) / 0 (off).
@interface __NAME__ : CCUIToggleModule
@end
