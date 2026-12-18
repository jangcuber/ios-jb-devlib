// DLRespring.h - restart SpringBoard from a preference bundle (or any unsandboxed process).
// Part of devlib (MIT). Mechanism (re-implemented, not copied): Cephei HBRespringController
// (hbang/libcephei main/HBRespringController.m, Apache-2.0) sends SBSRelaunchAction through
// FBSSystemService. Private API: FrontBoardServices + SpringBoardServices.
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// 1) FBSSystemService + SBSRelaunchAction (fade to black, like Cephei)
/// 2) fallback: spawn <jbroot>/usr/bin/sbreload, then killall -9 SpringBoard
/// Returns NO if no method could be started. Never call from inside SpringBoard's
/// startup path; ask the user first (see DLPrefsListController -respring:).
FOUNDATION_EXPORT BOOL DLRespring(void);

NS_ASSUME_NONNULL_END
