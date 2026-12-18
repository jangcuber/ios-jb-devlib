// DLPrefsListController.m - see header. Part of devlib (MIT).
#import "DLPrefsListController.h"
#import "DLPreferences.h"
#import "DLRespring.h"
#import <notify.h>

@implementation DLPrefsListController

- (NSString *)plistName {
    return @"Root";
}

- (NSArray *)specifiers {
    if (!_specifiers) {
        _specifiers = [self loadSpecifiersFromPlistName:self.plistName target:self];
    }
    return _specifiers;
}

- (NSString *)preferencesDomain {
    for (PSSpecifier *s in self.specifiers) {
        NSString *d = [s propertyForKey:@"defaults"];
        if ([d isKindOfClass:[NSString class]] && d.length) return d;
    }
    return nil;
}

#pragma mark - Value storage

- (id)readPreferenceValue:(PSSpecifier *)specifier {
    NSString *domain = [specifier propertyForKey:@"defaults"];
    NSString *key = [specifier propertyForKey:@"key"];
    if (!domain.length || !key.length) return [super readPreferenceValue:specifier];
    DLPreferences *prefs = [DLPreferences preferencesForDomain:domain];
    [prefs reload];
    return prefs.storedValues[key] ?: [specifier propertyForKey:@"default"];
}

- (void)setPreferenceValue:(id)value specifier:(PSSpecifier *)specifier {
    NSString *domain = [specifier propertyForKey:@"defaults"];
    NSString *key = [specifier propertyForKey:@"key"];
    if (!domain.length || !key.length) {
        [super setPreferenceValue:value specifier:specifier];
        return;
    }
    [[DLPreferences preferencesForDomain:domain] setObject:value forKey:key];   // also posts <domain>/ReloadPrefs
    NSString *extra = [specifier propertyForKey:@"PostNotification"];
    if ([extra isKindOfClass:[NSString class]] && extra.length && ![extra isEqualToString:DLPrefsReloadNotificationName(domain)]) {
        notify_post(extra.UTF8String);
    }
}

#pragma mark - Actions

- (void)dl_confirmWithTitle:(NSString *)title message:(NSString *)message
               confirmTitle:(NSString *)confirmTitle handler:(void (^)(void))handler {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:title message:message
                                                            preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    [alert addAction:[UIAlertAction actionWithTitle:confirmTitle style:UIAlertActionStyleDestructive
                                            handler:^(UIAlertAction *a) { handler(); }]];
    [self presentViewController:alert animated:YES completion:nil];
}

- (void)respring:(PSSpecifier *)specifier {
    [self.view endEditing:YES];   // commit a PSEditTextCell that is still focused
    [self dl_confirmWithTitle:@"Respring?" message:@"SpringBoard will restart to apply the changes."
                 confirmTitle:@"Respring" handler:^{ DLRespring(); }];
}

- (void)resetToDefaults:(PSSpecifier *)specifier {
    NSString *domain = [specifier propertyForKey:@"defaults"] ?: self.preferencesDomain;
    if (!domain.length) return;
    __weak typeof(self) weakSelf = self;
    [self dl_confirmWithTitle:@"Reset settings?" message:@"All values go back to their defaults. This cannot be undone."
                 confirmTitle:@"Reset" handler:^{
        [[DLPreferences preferencesForDomain:domain] removeAllValues];
        [weakSelf reloadSpecifiers];
    }];
}

- (void)openURL:(PSSpecifier *)specifier {
    NSString *s = [specifier propertyForKey:@"url"];
    NSURL *url = s.length ? [NSURL URLWithString:s] : nil;
    if (url) [[UIApplication sharedApplication] openURL:url options:@{} completionHandler:nil];
}

// Root.plist "action" must name the selector exactly; accept both spellings.
- (void)respring { [self respring:nil]; }
- (void)resetToDefaults { [self resetToDefaults:nil]; }

@end
