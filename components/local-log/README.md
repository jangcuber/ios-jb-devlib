# local-log — 작은 로깅 유틸

`src/DLLog.h/.m` (jb-paths 필요). os_log(subsystem = 번들 ID) + 선택적 파일 로그.

```objc
DLLogSetup(@"com.me.mytweak", @"MyTweak", 256 * 1024); // %ctor 에서. 파일 로그 끄려면 name=nil
DLLog(@"loaded in %@", NSProcessInfo.processInfo.processName);
DLLogError(@"oops %@", err);
DLLogDebug(@"DEBUG 빌드에서만");
```

- 파일 위치: `/var/mobile/Library/Logs/<name>/<name>.log` (roothide 는 jbroot 안). `maxBytes` 초과 시 `<name>.1.log` 로 회전 (백업 1개 → 최대 약 2×maxBytes).
- 기록은 직렬 dispatch 큐에서 비동기 처리 (훅 경로를 막지 않음). 샌드박스 프로세스에서는 디렉터리 생성 실패 → os_log 만 사용.
- 확인: macOS 에서 `log stream --predicate 'subsystem == "com.me.mytweak"'` (기기 연결 시 Console.app), 또는 기기에서 `tail -f`.
- 개인정보/토큰은 로그에 남기지 말 것. `%{public}@` 로 기록하므로 os_log 에 그대로 보임.

English: `DLLogSetup(subsystem, fileLogName, maxBytes)`, `DLLog`, `DLLogError`, `DLLogDebug` (no-op unless `DEBUG`), `DLLogFilePath()`.
