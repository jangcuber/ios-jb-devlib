// DLAppProfileListController.m - see header. Part of devlib (MIT).
// Idea of reading "applicationIdentifier" and reloading the parent row on pop follows AltList's
// ATLApplicationListSubcontroller (opa334/AltList, MIT) - re-implemented, no subclassing, so
// this bundle does not need to link AltList.
#import "DLAppProfileListController.h"
#import "DLAppProfiles.h"
#import "DLPreferences.h"
#import <Preferences/PSSpecifier.h>
#import <notify.h>

@implementation DLAppProfileListController

- (NSString *)applicationID {
    return [self.specifier propertyForKey:@"applicationIdentifier"];
}

- (NSString *)profilePlistName {
    return @"AppProfile";
}

- (NSArray *)specifiers {
    if (!_specifiers) {
        _specifiers = [self loadSpecifiersFromPlistName:[self profilePlistName] target:self];
        self.title = self.specifier.name;
    }
    return _specifiers;
}

- (NSDictionary *)profilesInDomain:(NSString *)domain {
    DLPreferences *prefs = [DLPreferences preferencesForDomain:domain];
    [prefs reload];
    return [prefs dictionaryForKey:DLAppProfilesKey] ?: @{};
}

- (id)readPreferenceValue:(PSSpecifier *)specifier {
    NSString *domain = [specifier propertyForKey:@"defaults"];
    NSString *key = [specifier propertyForKey:@"key"];
    NSString *app = self.applicationID;
    if (!domain.length || !key.length || !app.length) return [specifier propertyForKey:@"default"];
    NSDictionary *profile = [self profilesInDomain:domain][app];
    id v = [profile isKindOfClass:[NSDictionary class]] ? profile[key] : nil;
    return v ?: [specifier propertyForKey:@"default"];
}

- (void)setPreferenceValue:(id)value specifier:(PSSpecifier *)specifier {
    NSString *domain = [specifier propertyForKey:@"defaults"];
    NSString *key = [specifier propertyForKey:@"key"];
    NSString *app = self.applicationID;
    if (!domain.length || !key.length || !app.length) return;
    NSMutableDictionary *all = [[self profilesInDomain:domain] mutableCopy];
    NSMutableDictionary *profile = [all[app] isKindOfClass:[NSDictionary class]] ? [all[app] mutableCopy] : [NSMutableDictionary dictionary];
    if (value) profile[key] = value; else [profile removeObjectForKey:key];
    all[app] = profile;
    [[DLPreferences preferencesForDomain:domain] setObject:all forKey:DLAppProfilesKey];   // posts <domain>/ReloadPrefs
    NSString *extra = [specifier propertyForKey:@"PostNotification"];
    if ([extra isKindOfClass:[NSString class]] && extra.length) notify_post(extra.UTF8String);
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    // Refresh the "Custom" preview string on the app list we came from.
    PSListController *top = (PSListController *)self.navigationController.topViewController;
    if (top != self && [top respondsToSelector:@selector(reloadSpecifier:)]) [top reloadSpecifier:self.specifier];
}

@end
