// DLRespring.m - see header. Part of devlib (MIT).
#import "DLRespring.h"
#import <objc/message.h>
#import <spawn.h>
#import <sys/wait.h>

#if __has_include("DLPaths.h")
#  import "DLPaths.h"
#  define DL_JB(path) DLJBPath(path)
#else
#  define DL_JB(path) ([[NSFileManager defaultManager] fileExistsAtPath:@"/var/jb"] ? [@"/var/jb" stringByAppendingString:(path)] : (path))
#endif

extern char **environ;

// Private (FrontBoardServices / SpringBoardServices). Declared here, resolved at runtime.
// Option bits as in theos/headers SpringBoardServices/SBSRelaunchAction.h:
//   RestartRenderServer = 1<<0, SnapshotTransition = 1<<1, FadeToBlackTransition = 1<<2
static const NSUInteger DLRelaunchFadeToBlack = 1 << 2;

static BOOL DLRespringViaFrontBoard(void) {
    [[NSBundle bundleWithPath:@"/System/Library/PrivateFrameworks/FrontBoardServices.framework"] load];
    [[NSBundle bundleWithPath:@"/System/Library/PrivateFrameworks/SpringBoardServices.framework"] load];
    Class serviceClass = NSClassFromString(@"FBSSystemService");
    Class actionClass = NSClassFromString(@"SBSRelaunchAction");
    SEL make = NSSelectorFromString(@"actionWithReason:options:targetURL:");
    SEL send = NSSelectorFromString(@"sendActions:withResult:");
    if (![serviceClass respondsToSelector:@selector(sharedService)] || ![actionClass respondsToSelector:make]) return NO;
    id service = ((id (*)(id, SEL))objc_msgSend)(serviceClass, @selector(sharedService));
    if (![service respondsToSelector:send]) return NO;
    id action = ((id (*)(id, SEL, id, NSUInteger, id))objc_msgSend)(actionClass, make, @"RestartRenderServer", DLRelaunchFadeToBlack, nil);
    if (!action) return NO;
    ((void (*)(id, SEL, id, id))objc_msgSend)(service, send, [NSSet setWithObject:action], nil);
    return YES;
}

static BOOL DLSpawn(NSString *path, NSArray<NSString *> *args) {
    if (![[NSFileManager defaultManager] isExecutableFileAtPath:path]) return NO;
    NSMutableArray *all = [NSMutableArray arrayWithObject:path];
    [all addObjectsFromArray:args];
    char **argv = calloc(all.count + 1, sizeof(char *));
    for (NSUInteger i = 0; i < all.count; i++) argv[i] = (char *)[all[i] UTF8String];
    pid_t pid = 0;
    int rc = posix_spawn(&pid, path.fileSystemRepresentation, NULL, NULL, argv, environ);
    free(argv);
    if (rc != 0) return NO;
    int status = 0;
    waitpid(pid, &status, 0);
    return WIFEXITED(status) && WEXITSTATUS(status) == 0;
}

BOOL DLRespring(void) {
    if (DLRespringViaFrontBoard()) return YES;
    if (DLSpawn(DL_JB(@"/usr/bin/sbreload"), @[])) return YES;
    return DLSpawn(DL_JB(@"/usr/bin/killall"), @[@"-9", @"SpringBoard"]);
}
