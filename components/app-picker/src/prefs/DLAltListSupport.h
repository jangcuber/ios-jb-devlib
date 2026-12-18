// DLAltListSupport.h - use AltList (opa334/AltList, MIT) WITHOUT linking it.
// Part of devlib (MIT). Preference-bundle side only (needs Preferences.framework).
//
// Why: AltList is not shipped with Theos (no AltList.framework in $THEOS/vendor/lib), so
// `_EXTRA_FRAMEWORKS = AltList` fails unless you run its install_to_theos.sh. Instead we
//   1. declare `Depends: com.opa334.altlist` in control (the user's device has the framework),
//   2. dlopen() it at runtime BEFORE Root.plist is parsed, so the "detail" class names
//      (ATLApplicationListMultiSelectionController, ...) resolve via NSClassFromString,
//   3. turn ATL rows into an explanatory static row if AltList is missing (no crash).
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// dlopen AltList once. Tries @rpath (Theos rootless adds /var/jb/Library/Frameworks and
/// @loader_path/.jbroot/Library/Frameworks), then the jbroot path, then rootful /Library/Frameworks.
/// Returns YES when ATLApplicationListControllerBase is available.
FOUNDATION_EXPORT BOOL DLAltListLoad(void);

/// For every specifier with property requiresAltList=YES whose detail class could not be
/// resolved: change it into a disabled static row saying AltList is missing.
FOUNDATION_EXPORT void DLAltListSanitizeSpecifiers(NSArray *specifiers);

/// Creates (once) "DLAppProfileAppListController", a runtime subclass of
/// ATLApplicationListSubcontrollerController whose preview string shows "Custom" for apps that
/// have useCustomProfile=YES in appProfiles of the specifier's "defaults" domain.
/// Returns Nil when AltList is unavailable. Call after DLAltListLoad(), before loading Root.plist.
FOUNDATION_EXPORT Class _Nullable DLAltListRegisterProfileListController(void);

NS_ASSUME_NONNULL_END
