#import "DLPrefsListController.h"
#import "DLAppProfileListController.h"
#import "DLAltListSupport.h"

// Root page. Loads AltList at runtime before Root.plist is parsed so the ATL* "detail" classes resolve.
@interface __NAME__RootListController : DLPrefsListController
@end

@implementation __NAME__RootListController

- (NSArray *)specifiers {
    if (!_specifiers) {
        DLAltListLoad();                              // dlopen AltList (Depends: com.opa334.altlist)
        DLAltListRegisterProfileListController();     // "DLAppProfileAppListController" (shows "Custom")
        _specifiers = [self loadSpecifiersFromPlistName:self.plistName target:self];
        DLAltListSanitizeSpecifiers(_specifiers);     // AltList missing -> rows become a notice, no crash
    }
    return _specifiers;
}

@end

// Per-app page (subcontrollerClass in Root.plist). Unique, project-prefixed name so two tweaks
// using devlib never register the same class in Preferences.app.
@interface __NAME__AppProfileController : DLAppProfileListController
@end

@implementation __NAME__AppProfileController
@end
