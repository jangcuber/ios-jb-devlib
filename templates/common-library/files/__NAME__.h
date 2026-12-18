// __NAME__.h - umbrella header of the devlib runtime framework (devlib template common-library).
//   #import <__NAME__/__NAME__.h>      consumer Makefile: X_EXTRA_FRAMEWORKS = __NAME__
#import <Foundation/Foundation.h>

#if __has_include(<__NAME__/DLPaths.h>)   // consumer: installed framework headers
#  import <__NAME__/DLPaths.h>  // jb-paths      rootful / rootless / roothide paths
#  import <__NAME__/DLPreferences.h>  // prefs-manager typed prefs + live reload
#  import <__NAME__/DLDarwinEvents.h>  // darwin-events notify / CFNotificationCenter helpers
#  import <__NAME__/DLActions.h>  // custom-actions action registry + SpringBoard built-ins
#  import <__NAME__/DLOverlayWindow.h>  // overlay-window pass-through window + floating button
#  import <__NAME__/DLPressStateMachine.h>  // hw-buttons     press state machine
#  import <__NAME__/DLHardwareButtons.h>  // hw-buttons     volume / side button hooks (SpringBoard)
#  import <__NAME__/DLGestureKit.h>  // gesture-kit    recognizer helpers + status bar taps
#  import <__NAME__/DLAppProfiles.h>  // app-picker     per-app profile lookup
#else                                      // building the framework itself
#  import "DLPaths.h"
#  import "DLPreferences.h"
#  import "DLDarwinEvents.h"
#  import "DLActions.h"
#  import "DLOverlayWindow.h"
#  import "DLPressStateMachine.h"
#  import "DLHardwareButtons.h"
#  import "DLGestureKit.h"
#  import "DLAppProfiles.h"
#endif


/// Version of the devlib snapshot compiled into this framework.
FOUNDATION_EXPORT NSString *const __NAME__DevlibVersion;
