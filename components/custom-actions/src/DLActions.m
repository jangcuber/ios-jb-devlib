// DLActions.m - see header. Part of devlib (MIT).
// Every private call is resolved at runtime and guarded with respondsToSelector:, so a missing
// selector on a new iOS version makes the action return NO instead of crashing SpringBoard.
#import "DLActions.h"
#import <UIKit/UIKit.h>
#import <AVFoundation/AVFoundation.h>
#import <objc/message.h>
#import <objc/runtime.h>

NSString *const DLActionOpenApp = @"app.open";
NSString *const DLActionOpenURL = @"url.open";
NSString *const DLActionToggleTorch = @"torch.toggle";
NSString *const DLActionLock = @"device.lock";
NSString *const DLActionScreenshot = @"screenshot";
NSString *const DLActionRespring = @"respring";

#pragma mark - Registry

static NSMutableDictionary<NSString *, NSDictionary *> *DLRegistry(void) {
    static NSMutableDictionary *reg;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ reg = [NSMutableDictionary dictionary]; });
    return reg;
}

void DLActionRegister(NSString *identifier, NSString *title, DLActionBlock block) {
    if (!identifier.length || !block) return;
    @synchronized (DLRegistry()) { DLRegistry()[identifier] = @{@"title": title ?: identifier, @"block": [block copy]}; }
}

void DLActionUnregister(NSString *identifier) {
    @synchronized (DLRegistry()) { [DLRegistry() removeObjectForKey:identifier]; }
}

NSArray<NSString *> *DLActionIdentifiers(void) {
    @synchronized (DLRegistry()) { return [DLRegistry().allKeys sortedArrayUsingSelector:@selector(compare:)]; }
}

NSString *DLActionTitle(NSString *identifier) {
    @synchronized (DLRegistry()) { return DLRegistry()[identifier][@"title"]; }
}

BOOL DLActionPerform(NSString *identifier, NSDictionary *params) {
    DLActionBlock block;
    @synchronized (DLRegistry()) { block = DLRegistry()[identifier][@"block"]; }
    if (!block) return NO;
    __block BOOL ok = NO;
    if ([NSThread isMainThread]) ok = block(params ?: @{});
    else dispatch_sync(dispatch_get_main_queue(), ^{ ok = block(params ?: @{}); });
    return ok;
}

#pragma mark - Private helpers

static id DLShared(NSString *className) {
    Class cls = NSClassFromString(className);
    return [cls respondsToSelector:@selector(sharedInstance)] ? ((id (*)(id, SEL))objc_msgSend)(cls, @selector(sharedInstance)) : nil;
}

static BOOL DLCallVoid(id target, NSString *selName) {
    SEL sel = NSSelectorFromString(selName);
    if (![target respondsToSelector:sel]) return NO;
    ((void (*)(id, SEL))objc_msgSend)(target, sel);
    return YES;
}

static UIWindowScene *DLActiveScene(void) API_AVAILABLE(ios(13.0)) {
    UIWindowScene *fallback = nil;
    for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
        if (![scene isKindOfClass:[UIWindowScene class]]) continue;
        if (scene.activationState == UISceneActivationStateForegroundActive) return (UIWindowScene *)scene;
        if (!fallback) fallback = (UIWindowScene *)scene;
    }
    return fallback;
}

#pragma mark - Built-ins

// Open app. Two private routes (compared in README):
//  A) -[SpringBoard launchApplicationWithIdentifier:suspended:]  in-process, no IPC round trip.
//  B) -[LSApplicationWorkspace openApplicationWithBundleID:]       works outside SpringBoard too, but
//     LaunchServices calls back into SpringBoard -> never call it synchronously on SpringBoard's main thread.
static BOOL DLOpenApp(NSString *bundleID) {
    if (!bundleID.length) return NO;
    id sb = [UIApplication sharedApplication];
    SEL launch = NSSelectorFromString(@"launchApplicationWithIdentifier:suspended:");
    if ([sb respondsToSelector:launch]) {
        ((BOOL (*)(id, SEL, id, BOOL))objc_msgSend)(sb, launch, bundleID, NO);
        return YES;
    }
    Class wsClass = NSClassFromString(@"LSApplicationWorkspace");
    id ws = [wsClass respondsToSelector:@selector(defaultWorkspace)] ? ((id (*)(id, SEL))objc_msgSend)(wsClass, @selector(defaultWorkspace)) : nil;
    SEL open = NSSelectorFromString(@"openApplicationWithBundleID:");
    if (![ws respondsToSelector:open]) return NO;
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
        ((BOOL (*)(id, SEL, id))objc_msgSend)(ws, open, bundleID);
    });
    return YES;
}

// Torch. SBUIFlashlightController (Control Center's controller, private) first: triggr notes that on
// iOS 17 SpringBoard can no longer drive the torch via AVCaptureDevice. AVCaptureDevice (public) fallback.
static BOOL DLSetTorch(NSNumber *wanted) {
    id fl = DLShared(@"SBUIFlashlightController");
    if ([fl respondsToSelector:NSSelectorFromString(@"setLevel:")] && [fl respondsToSelector:NSSelectorFromString(@"level")]) {
        BOOL isOn = [[fl valueForKey:@"level"] doubleValue] > 0;   // KVC: level's type differs between versions
        BOOL on = wanted ? wanted.boolValue : !isOn;
        if (on) DLCallVoid(fl, @"warmUp");
        [fl setValue:@(on ? 1.0 : 0.0) forKey:@"level"];
        if (!on) DLCallVoid(fl, @"coolDown");
        return YES;
    }
    AVCaptureDevice *device = [AVCaptureDevice defaultDeviceWithMediaType:AVMediaTypeVideo];
    if (!device.hasTorch) return NO;
    BOOL on = wanted ? wanted.boolValue : device.torchMode != AVCaptureTorchModeOn;
    if (![device lockForConfiguration:NULL]) return NO;
    device.torchMode = on ? AVCaptureTorchModeOn : AVCaptureTorchModeOff;
    [device unlockForConfiguration];
    return YES;
}

static BOOL DLRelaunchSpringBoard(void) {
    id service = DLShared(@"FBSystemService");   // FrontBoard (private), inside SpringBoard
    SEL sel = NSSelectorFromString(@"exitAndRelaunch:");
    if (![service respondsToSelector:sel]) return NO;
    ((void (*)(id, SEL, BOOL))objc_msgSend)(service, sel, YES);
    return YES;
}

void DLActionsConfirm(NSString *title, NSString *message, NSString *confirmTitle, dispatch_block_t confirmed) {
    dispatch_async(dispatch_get_main_queue(), ^{
        static UIWindow *window;   // kept alive while the alert is up
        if (@available(iOS 13.0, *)) {
            UIWindowScene *scene = DLActiveScene();
            window = scene ? [[UIWindow alloc] initWithWindowScene:scene] : [[UIWindow alloc] initWithFrame:UIScreen.mainScreen.bounds];
        } else {
            window = [[UIWindow alloc] initWithFrame:UIScreen.mainScreen.bounds];
        }
        window.windowLevel = UIWindowLevelAlert + 1;
        window.backgroundColor = UIColor.clearColor;
        window.rootViewController = [UIViewController new];
        window.hidden = NO;
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:title message:message preferredStyle:UIAlertControllerStyleAlert];
        [alert addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:^(UIAlertAction *a) {
            window.hidden = YES; window = nil;
        }]];
        [alert addAction:[UIAlertAction actionWithTitle:confirmTitle style:UIAlertActionStyleDestructive handler:^(UIAlertAction *a) {
            window.hidden = YES; window = nil;
            confirmed();
        }]];
        [window.rootViewController presentViewController:alert animated:YES completion:nil];
    });
}

void DLActionsRegisterBuiltins(void) {
    DLActionRegister(DLActionOpenApp, @"Open app", ^BOOL(NSDictionary *p) {
        return DLOpenApp(p[@"bundleID"]);
    });
    DLActionRegister(DLActionOpenURL, @"Open URL", ^BOOL(NSDictionary *p) {
        NSURL *url = [p[@"url"] isKindOfClass:[NSURL class]] ? p[@"url"] : [NSURL URLWithString:p[@"url"] ?: @""];
        if (!url.scheme) return NO;
        [[UIApplication sharedApplication] openURL:url options:@{} completionHandler:nil];   // public
        return YES;
    });
    DLActionRegister(DLActionToggleTorch, @"Flashlight", ^BOOL(NSDictionary *p) {
        id on = p[@"on"];
        return DLSetTorch([on respondsToSelector:@selector(boolValue)] ? @([on boolValue]) : nil);
    });
    DLActionRegister(DLActionLock, @"Lock device", ^BOOL(NSDictionary *p) {
        return DLCallVoid([UIApplication sharedApplication], @"_simulateLockButtonPress");   // SpringBoard, private
    });
    DLActionRegister(DLActionScreenshot, @"Screenshot", ^BOOL(NSDictionary *p) {
        return DLCallVoid([UIApplication sharedApplication], @"takeScreenshot");             // SpringBoard, private
    });
    DLActionRegister(DLActionRespring, @"Respring", ^BOOL(NSDictionary *p) {
        if (![DLShared(@"FBSystemService") respondsToSelector:NSSelectorFromString(@"exitAndRelaunch:")]) return NO;
        if ([p[@"confirmed"] boolValue]) return DLRelaunchSpringBoard();
        DLActionsConfirm(@"Respring?", @"SpringBoard will restart.", @"Respring", ^{ DLRelaunchSpringBoard(); });
        return YES;
    });
}
