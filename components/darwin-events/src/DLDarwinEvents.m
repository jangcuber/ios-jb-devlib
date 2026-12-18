// DLDarwinEvents.m - see header. Part of devlib (MIT).
#import "DLDarwinEvents.h"
#import <notify.h>

@interface DLDarwinToken : NSObject
@property (nonatomic) int token;
@property (nonatomic, copy) NSString *name;
@property (nonatomic, copy) void (^cfHandler)(NSString *name);
@end
@implementation DLDarwinToken
@end

static NSMutableSet<DLDarwinToken *> *DLLiveTokens(void) {
    static NSMutableSet *set;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ set = [NSMutableSet set]; });
    return set;
}

id DLDarwinObserveOnQueue(const char *name, dispatch_queue_t queue, DLDarwinHandler handler) {
    if (!name || !handler) return nil;
    NSString *nsName = @(name);
    DLDarwinHandler block = [handler copy];
    int token = NOTIFY_TOKEN_INVALID;
    uint32_t status = notify_register_dispatch(name, &token, queue ?: dispatch_get_main_queue(), ^(int t) {
        uint64_t state = 0;
        notify_get_state(t, &state);
        block(nsName, state);
    });
    if (status != NOTIFY_STATUS_OK) return nil;
    DLDarwinToken *obj = [DLDarwinToken new];
    obj.token = token;
    obj.name = nsName;
    @synchronized (DLLiveTokens()) { [DLLiveTokens() addObject:obj]; }
    return obj;
}

id DLDarwinObserve(const char *name, DLDarwinHandler handler) {
    return DLDarwinObserveOnQueue(name, NULL, handler);
}

void DLDarwinCancel(id token) {
    if (![token isKindOfClass:[DLDarwinToken class]]) return;
    DLDarwinToken *t = token;
    if (notify_is_valid_token(t.token)) notify_cancel(t.token);
    t.token = NOTIFY_TOKEN_INVALID;
    @synchronized (DLLiveTokens()) { [DLLiveTokens() removeObject:t]; }
}

void DLDarwinPost(const char *name) {
    if (name) notify_post(name);
}

void DLDarwinPostState(const char *name, uint64_t state) {
    if (!name) return;
    int token = NOTIFY_TOKEN_INVALID;
    if (notify_register_check(name, &token) == NOTIFY_STATUS_OK) {
        notify_set_state(token, state);
        notify_cancel(token);
    }
    notify_post(name);
}

uint64_t DLDarwinGetState(const char *name) {
    uint64_t state = 0;
    int token = NOTIFY_TOKEN_INVALID;
    if (name && notify_register_check(name, &token) == NOTIFY_STATUS_OK) {
        notify_get_state(token, &state);
        notify_cancel(token);
    }
    return state;
}

BOOL DLDeviceIsLocked(void) {
    return DLDarwinGetState(DLNotifyLockState) != 0;
}

#pragma mark - CFNotificationCenter

static void DLCFCallback(CFNotificationCenterRef center, void *observer, CFNotificationName name,
                         const void *object, CFDictionaryRef userInfo) {
    DLDarwinToken *t = (__bridge DLDarwinToken *)observer;
    if (t.cfHandler) t.cfHandler((__bridge NSString *)name);
}

id DLCFDarwinObserve(NSString *name, void (^handler)(NSString *name)) {
    DLDarwinToken *t = [DLDarwinToken new];
    t.name = name;
    t.cfHandler = handler;
    @synchronized (DLLiveTokens()) { [DLLiveTokens() addObject:t]; }   // keeps `observer` alive
    CFNotificationCenterAddObserver(CFNotificationCenterGetDarwinNotifyCenter(), (__bridge const void *)t, DLCFCallback,
                                    (__bridge CFStringRef)name, NULL, CFNotificationSuspensionBehaviorDeliverImmediately);
    return t;
}

void DLCFDarwinCancel(id token) {
    if (![token isKindOfClass:[DLDarwinToken class]]) return;
    DLDarwinToken *t = token;
    CFNotificationCenterRemoveObserver(CFNotificationCenterGetDarwinNotifyCenter(), (__bridge const void *)t,
                                       (__bridge CFStringRef)t.name, NULL);
    t.cfHandler = nil;
    @synchronized (DLLiveTokens()) { [DLLiveTokens() removeObject:t]; }
}

void DLCFDarwinPost(NSString *name) {
    CFNotificationCenterPostNotification(CFNotificationCenterGetDarwinNotifyCenter(), (__bridge CFStringRef)name, NULL, NULL, true);
}

#pragma mark - Settings

id DLObserveSettingsChanges(NSString *domain, NSTimeInterval delay, dispatch_block_t handler) {
    if (!domain.length || !handler) return nil;
    dispatch_block_t block = [handler copy];
    __block NSUInteger generation = 0;   // main-queue only
    NSString *name = [domain stringByAppendingString:@"/ReloadPrefs"];
    return DLDarwinObserve(name.UTF8String, ^(NSString *n, uint64_t state) {
        NSUInteger mine = ++generation;
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(MAX(delay, 0) * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            if (mine == generation) block();
        });
    });
}
