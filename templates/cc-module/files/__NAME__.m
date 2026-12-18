// __NAME__ - Control Center toggle (devlib template cc-module).
// Based on the Theos NIC template iphone/control_center_module-11up (CC0). Non-CAML glyph.
// Icon sizing/CCSupport keys: https://github.com/opa334/CCSupport/wiki
#import "__NAME__.h"
#import "DLPreferences.h"
#import "DLDarwinEvents.h"

#define PREFS_DOMAIN @"__BUNDLE_ID__"
#define PREFS_KEY @"enabled"
#define TOGGLED_NOTIFICATION "__BUNDLE_ID__/toggled"

@implementation __NAME__ {
    id _observer;
}

- (instancetype)init {
    if ((self = [super init])) {
        DLPreferences *prefs = [DLPreferences preferencesForDomain:PREFS_DOMAIN];
        prefs.defaults = @{PREFS_KEY: @NO};
        // Someone else changed the value (settings page, another device action): redraw.
        __weak typeof(self) weakSelf = self;
        _observer = [prefs addChangeObserver:^{ [weakSelf refreshState]; }];
    }
    return self;
}

- (void)dealloc {
    [[DLPreferences preferencesForDomain:PREFS_DOMAIN] removeChangeObserver:_observer];
}

- (UIImage *)iconGlyph {
    return [UIImage imageNamed:@"icon" inBundle:[NSBundle bundleForClass:[self class]] compatibleWithTraitCollection:nil];
}

- (UIColor *)selectedColor {
    return [UIColor systemOrangeColor];
}

- (BOOL)isSelected {
    return [[DLPreferences preferencesForDomain:PREFS_DOMAIN] boolForKey:PREFS_KEY default:NO];
}

- (void)setSelected:(BOOL)selected {
    [[DLPreferences preferencesForDomain:PREFS_DOMAIN] setObject:@(selected) forKey:PREFS_KEY];
    DLDarwinPostState(TOGGLED_NOTIFICATION, selected ? 1 : 0);
    [super refreshState];
}

@end
