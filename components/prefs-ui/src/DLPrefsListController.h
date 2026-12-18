// DLPrefsListController.h - base PSListController for a tweak's preference bundle.
// Part of devlib (MIT). Requires: prefs-manager (DLPreferences), Preferences.framework.
//
// Subclass it (or use it directly as NSPrincipalClass) and put specifiers in Root.plist.
// Built-in button actions you can reference from Root.plist with  <key>action</key>:
//   respring         - asks for confirmation, then restarts SpringBoard (DLRespring)
//   resetToDefaults  - asks for confirmation, removes every stored key of "defaults" domain
//   openURL:         - opens specifier property "url" (Safari / Sileo / Zebra links)
//
// Every value written by a cell goes through DLPreferences (cfprefsd, user "mobile") and posts
//   "<defaults>/ReloadPrefs"  and, if present, the specifier's "PostNotification".
#import <Preferences/PSListController.h>
#import <Preferences/PSSpecifier.h>

NS_ASSUME_NONNULL_BEGIN

@interface DLPrefsListController : PSListController
/// Plist (without extension) loaded from this bundle. Default @"Root".
@property (nonatomic, copy, readonly) NSString *plistName;
/// Prefs domain used by resetToDefaults. Default: the first "defaults" value found in the specifiers.
@property (nonatomic, copy, readonly, nullable) NSString *preferencesDomain;

- (void)respring:(nullable PSSpecifier *)specifier;
- (void)resetToDefaults:(nullable PSSpecifier *)specifier;
- (void)openURL:(nullable PSSpecifier *)specifier;

/// Shows a destructive confirmation alert; `handler` runs only on confirm.
- (void)dl_confirmWithTitle:(NSString *)title message:(nullable NSString *)message
               confirmTitle:(NSString *)confirmTitle handler:(void (^)(void))handler;
@end

NS_ASSUME_NONNULL_END
