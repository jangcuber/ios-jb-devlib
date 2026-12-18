// DLActions.h - tiny action registry (string id -> block) + built-in SpringBoard actions.
// Part of devlib (MIT). Built-ins are re-implemented from mechanisms observed in
// Jond-ie/triggr (GPL-3.0, studied only) - see README for the evidence table.
// Link: FRAMEWORKS += UIKit AVFoundation
//
//   DLActionsRegisterBuiltins();                       // once, in SpringBoard
//   DLActionPerform(@"app.open", @{@"bundleID": @"com.apple.mobilesafari"});
//   DLActionRegister(@"my.thing", @"Do my thing", ^BOOL(NSDictionary *p) { ...; return YES; });
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

typedef BOOL (^DLActionBlock)(NSDictionary *params);   // return NO when not possible / failed

/// Built-in identifiers (all need to run inside SpringBoard unless noted).
FOUNDATION_EXPORT NSString *const DLActionOpenApp;        // "app.open"       params: bundleID
FOUNDATION_EXPORT NSString *const DLActionOpenURL;        // "url.open"       params: url   (any UIKit process)
FOUNDATION_EXPORT NSString *const DLActionToggleTorch;    // "torch.toggle"   params: on (optional BOOL)
FOUNDATION_EXPORT NSString *const DLActionLock;           // "device.lock"
FOUNDATION_EXPORT NSString *const DLActionScreenshot;     // "screenshot"
FOUNDATION_EXPORT NSString *const DLActionRespring;       // "respring"       params: confirmed (BOOL) - asks first if not

/// Registers or replaces an action. Thread-safe.
FOUNDATION_EXPORT void DLActionRegister(NSString *identifier, NSString *title, DLActionBlock block);
FOUNDATION_EXPORT void DLActionUnregister(NSString *identifier);
/// Runs on the main thread (dispatches synchronously if needed). NO if unknown or failed.
FOUNDATION_EXPORT BOOL DLActionPerform(NSString *identifier, NSDictionary *_Nullable params);
FOUNDATION_EXPORT NSArray<NSString *> *DLActionIdentifiers(void);
FOUNDATION_EXPORT NSString *_Nullable DLActionTitle(NSString *identifier);

/// Registers the built-ins above. Safe to call more than once.
FOUNDATION_EXPORT void DLActionsRegisterBuiltins(void);

/// Present a confirm/cancel alert from SpringBoard (own temporary window). `confirmed` runs on confirm.
FOUNDATION_EXPORT void DLActionsConfirm(NSString *title, NSString *_Nullable message, NSString *confirmTitle, dispatch_block_t confirmed);

NS_ASSUME_NONNULL_END
