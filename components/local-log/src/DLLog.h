// DLLog.h - tiny logger: os_log (subsystem = bundle id) + optional size-capped file log.
// Part of devlib (MIT). Depends on: jb-paths (DLPaths.h).
//
//   DLLogSetup(@"com.me.mytweak", @"MyTweak", 256 * 1024);   // in %ctor; nil name = os_log only
//   DLLog(@"hooked %@", NSStringFromClass(self.class));
//   DLLogError(@"failed: %@", err);
//   DLLogDebug(@"only in DEBUG builds");
//
// File log: /var/mobile/Library/Logs/<name>/<name>.log (roothide: inside jbroot),
// rotated to <name>.1.log when it exceeds maxBytes (one backup kept => <= 2*maxBytes on disk).
// View os_log: `log stream --predicate 'subsystem == "com.me.mytweak"'` (macOS Console / idevicesyslog).
#ifndef DEVLIB_DLLOG_H
#define DEVLIB_DLLOG_H

#import <Foundation/Foundation.h>

typedef NS_ENUM(NSInteger, DLLogLevel) { DLLogLevelDebug = 0, DLLogLevelInfo, DLLogLevelError };

#ifdef __cplusplus
extern "C" {
#endif
/// subsystem: usually your bundle id. fileLogName: nil disables the file log. maxBytes: 0 => 256 KiB.
void DLLogSetup(NSString *subsystem, NSString *fileLogName, unsigned long long maxBytes);
void DLLogWrite(DLLogLevel level, NSString *format, ...) NS_FORMAT_FUNCTION(2, 3);
/// Path of the current file log (nil if disabled).
NSString *DLLogFilePath(void);
#ifdef __cplusplus
}
#endif

#define DLLog(fmt, ...)      DLLogWrite(DLLogLevelInfo, fmt, ##__VA_ARGS__)
#define DLLogError(fmt, ...) DLLogWrite(DLLogLevelError, fmt, ##__VA_ARGS__)
#if defined(DEBUG) && DEBUG
#  define DLLogDebug(fmt, ...) DLLogWrite(DLLogLevelDebug, fmt, ##__VA_ARGS__)
#else
#  define DLLogDebug(fmt, ...) do {} while (0)
#endif

#endif /* DEVLIB_DLLOG_H */
