// DLLog.m - see DLLog.h. Part of devlib (MIT).
#import "DLLog.h"
#import "DLPaths.h"
#import <os/log.h>

static os_log_t sLog;
static NSString *sFilePath;
static unsigned long long sMaxBytes = 256 * 1024;
static dispatch_queue_t sQueue;

void DLLogSetup(NSString *subsystem, NSString *fileLogName, unsigned long long maxBytes) {
    sLog = os_log_create((subsystem ?: @"devlib").UTF8String, "tweak");
    if (maxBytes) sMaxBytes = maxBytes;
    if (!sQueue) sQueue = dispatch_queue_create("devlib.log", DISPATCH_QUEUE_SERIAL);
    if (fileLogName.length) {
        NSString *dir = DLLogsPath(fileLogName);
        // Sandboxed processes (App Store apps) usually cannot write here: fall back to os_log only.
        sFilePath = DLEnsureDirectory(dir) ? [dir stringByAppendingPathComponent:
                                              [fileLogName stringByAppendingPathExtension:@"log"]] : nil;
    } else {
        sFilePath = nil;
    }
}

NSString *DLLogFilePath(void) { return sFilePath; }

static void DLLogAppendToFile(NSString *line) {
    NSString *path = sFilePath;
    if (!path) return;
    dispatch_async(sQueue, ^{
        NSFileManager *fm = [NSFileManager defaultManager];
        unsigned long long size = [[fm attributesOfItemAtPath:path error:NULL] fileSize];
        if (size > sMaxBytes) {
            NSString *old = [[path stringByDeletingPathExtension] stringByAppendingString:@".1.log"];
            [fm removeItemAtPath:old error:NULL];
            [fm moveItemAtPath:path toPath:old error:NULL];
        }
        if (![fm fileExistsAtPath:path]) [fm createFileAtPath:path contents:nil attributes:nil];
        NSFileHandle *fh = [NSFileHandle fileHandleForWritingAtPath:path];
        if (!fh) return;
        [fh seekToEndOfFile];
        [fh writeData:[line dataUsingEncoding:NSUTF8StringEncoding]];
        [fh closeFile];
    });
}

void DLLogWrite(DLLogLevel level, NSString *format, ...) {
    if (!sLog) DLLogSetup([NSBundle mainBundle].bundleIdentifier, nil, 0);
    va_list ap;
    va_start(ap, format);
    NSString *msg = [[NSString alloc] initWithFormat:format arguments:ap];
    va_end(ap);
    os_log_type_t type = level == DLLogLevelError ? OS_LOG_TYPE_ERROR
                       : level == DLLogLevelDebug ? OS_LOG_TYPE_DEBUG : OS_LOG_TYPE_DEFAULT;
    os_log_with_type(sLog, type, "%{public}@", msg);
    if (sFilePath) {
        static const char *tags[] = {"D", "I", "E"};
        NSString *line = [NSString stringWithFormat:@"%@ [%s] %@[%d] %@\n",
                          [NSDate date], tags[level], [NSProcessInfo processInfo].processName,
                          getpid(), msg];
        DLLogAppendToFile(line);
    }
}
