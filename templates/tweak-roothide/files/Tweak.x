// __NAME__ — roothide Logos tweak (devlib template: tweak-roothide)
#import <UIKit/UIKit.h>
#import "DLPaths.h"     // devlib/jb-paths
#import "DLSafeMode.h"  // devlib/safe-mode
#import "DLLog.h"       // devlib/local-log
#import "DLVersion.h"   // devlib/version-compat

#define kBundleID @"__BUNDLE_ID__"

@interface SpringBoard : UIApplication
@end

%hook SpringBoard
- (void)applicationDidFinishLaunching:(id)application {
    %orig;
    DLLog(@"SpringBoard ready (iOS %@, scheme %s, jbroot '%@')",
          DLIOSVersionString(), DLPackageScheme(), DLJBRootPrefix());
}
%end

%ctor {
    // 1) kill switch / crash-loop guard first: if it says no, install nothing.
    if (!DLSafeModeShouldLoad(kBundleID, @"enabled")) return;
    // 2) logging: os_log + jbroot(/var/mobile/Library/Logs/__NAME__)/__NAME__.log
    DLLogSetup(kBundleID, @"__NAME__", 256 * 1024);
    DLLog(@"loaded into %@", [NSProcessInfo processInfo].processName);
    %init;
}
