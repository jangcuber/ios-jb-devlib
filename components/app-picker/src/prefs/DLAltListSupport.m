// DLAltListSupport.m - see header. Part of devlib (MIT).
#import "DLAltListSupport.h"
#import "DLAppProfiles.h"
#import "DLPreferences.h"
#import <Preferences/PSSpecifier.h>
#import <dlfcn.h>
#import <objc/runtime.h>

#if __has_include("DLPaths.h")
#  import "DLPaths.h"
#  define DL_JB(path) DLJBPath(path)
#else
#  define DL_JB(path) ([@"/var/jb" stringByAppendingString:(path)])
#endif

BOOL DLAltListLoad(void) {
    static BOOL loaded;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        if (NSClassFromString(@"ATLApplicationListControllerBase")) { loaded = YES; return; }
        NSArray<NSString *> *candidates = @[
            @"@rpath/AltList.framework/AltList",
            DL_JB(@"/Library/Frameworks/AltList.framework/AltList"),
            @"/Library/Frameworks/AltList.framework/AltList",
        ];
        for (NSString *path in candidates) {
            if (dlopen(path.fileSystemRepresentation, RTLD_NOW | RTLD_GLOBAL)) break;
        }
        loaded = NSClassFromString(@"ATLApplicationListControllerBase") != Nil;
    });
    return loaded;
}

void DLAltListSanitizeSpecifiers(NSArray *specifiers) {
    for (PSSpecifier *s in specifiers) {
        if (![[s propertyForKey:@"requiresAltList"] boolValue]) continue;
        if (s.detailControllerClass) continue;
        s.detailControllerClass = Nil;
        s.cellType = PSStaticTextCell;
        s.name = [NSString stringWithFormat:@"%@ (AltList not installed)", s.name ?: @"App list"];
        [s setProperty:@NO forKey:@"enabled"];
    }
}

static NSString *DLProfilePreview(id self, SEL _cmd, NSString *applicationID) {
    PSSpecifier *spec = [self respondsToSelector:@selector(specifier)] ? [self performSelector:@selector(specifier)] : nil;
    NSString *domain = [spec propertyForKey:@"defaults"];
    if (!domain.length || !applicationID.length) return nil;
    NSDictionary *all = [[DLPreferences preferencesForDomain:domain] dictionaryForKey:DLAppProfilesKey];
    NSDictionary *app = [all[applicationID] isKindOfClass:[NSDictionary class]] ? all[applicationID] : nil;
    return [app[DLAppProfileOverrideKey] boolValue] ? @"Custom" : nil;
}

Class DLAltListRegisterProfileListController(void) {
    static Class cls;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        Class base = NSClassFromString(@"ATLApplicationListSubcontrollerController");
        if (!base) return;
        cls = objc_allocateClassPair(base, "DLAppProfileAppListController", 0);
        if (!cls) { cls = NSClassFromString(@"DLAppProfileAppListController"); return; }   // already registered
        class_addMethod(cls, NSSelectorFromString(@"previewStringForApplicationWithIdentifier:"),
                        (IMP)DLProfilePreview, "@@:@");
        objc_registerClassPair(cls);
    });
    return cls;
}
