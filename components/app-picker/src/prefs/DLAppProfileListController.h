// DLAppProfileListController.h - one settings page per app (AltList subcontroller).
// Part of devlib (MIT). Preference-bundle side only.
//
// Root.plist:
//   cell=PSLinkListCell  detail=DLAppProfileAppListController (or ATLApplicationListSubcontrollerController)
//   subcontrollerClass=DLAppProfileListController  defaults=<domain>  requiresAltList=YES
// AltList sets property "applicationIdentifier" on the specifier it pushes us with.
// Values are stored in <domain> -> appProfiles -> <bundleID> -> <key> (see DLAppProfiles.h).
// Our specifiers come from AppProfile.plist in the same bundle; each needs "defaults" + "key".
#import <Preferences/PSListController.h>

NS_ASSUME_NONNULL_BEGIN

@interface DLAppProfileListController : PSListController
@property (nonatomic, copy, readonly, nullable) NSString *applicationID;
/// Default @"AppProfile".
- (NSString *)profilePlistName;
@end

NS_ASSUME_NONNULL_END
