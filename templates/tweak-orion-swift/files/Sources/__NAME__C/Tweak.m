#import <Orion/Orion.h>
#import "DLSafeMode.h"   // devlib/safe-mode (+ jb-paths)

__attribute__((constructor)) static void init() {
    // Kill switch / crash-loop guard BEFORE Orion installs any hook.
    if (!DLSafeModeShouldLoad(@"__BUNDLE_ID__", @"enabled")) return;
    // Initialize Orion - do not remove this line.
    orion_init();
}
