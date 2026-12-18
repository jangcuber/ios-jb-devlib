# safe-mode — 킬 스위치 + 크래시 루프 가드

`src/DLSafeMode.h/.m` (jb-paths 필요). `%ctor` 첫 줄에서:

```objc
%ctor {
    if (!DLSafeModeShouldLoad(@"com.me.mytweak", @"enabled")) return; // 아무 훅도 설치 안 함
    %init;
}
```

로드 안 하는 조건:
1. prefs 도메인 `com.me.mytweak` 의 `enabled` 키가 명시적으로 NO (키 없으면 활성)
2. 비활성 파일 존재: `/var/mobile/Library/Preferences/com.me.mytweak.disabled` (roothide 는 jbroot 안, rootless 는 `/var/jb/var/mobile/...` 도 함께 검사)
3. 크래시 루프 가드: 프로세스별 카운터 `<id>.<process>.crashcount` 를 `%ctor` 에서 +1, `DL_SAFEMODE_STABLE_AFTER`(기본 20초) 생존 시 삭제. 연속 `DL_SAFEMODE_MAX_EARLY_CRASHES`(기본 3) 회 조기 종료면 비활성 파일 자동 생성.
   - 주의: 20초 안에 사용자가 리스프링/앱 종료해도 "조기 종료"로 셈 (오탐 가능 → 값 조정 가능, `-DDL_SAFEMODE_STABLE_AFTER=10`).
   - 샌드박스 앱처럼 카운터 파일을 못 쓰는 곳에서는 가드가 자동으로 꺼짐.

## 안전한 비활성화/제거 (Safe disable / removal)
- 임시 비활성: `touch /var/mobile/Library/Preferences/<bundle>.disabled` 후 리스프링 (`killall -9 SpringBoard` 또는 `sbreload`). 재활성: 파일 삭제 + 리스프링.
- 패키지 제거: `dpkg -r <bundle>` (또는 Sileo/Zebra 에서 제거) 후 리스프링. 남는 파일: `<bundle>.plist`, `.disabled`, `.crashcount`, `Logs/<name>/`.
- 부팅 루프/리스프링 루프 시: 트윅 인젝션 없이 부팅 — ElleKit/Substitute 의 Safe Mode(크래시 시 자동 진입하는 "Safe Mode" 배너), Dopamine 앱의 "Tweak Injection" 끄고 재탈옥, 또는 재부팅(rootless 는 재부팅 = 탈옥 해제) 후 SSH 로 파일 삭제.

English: `DLSafeModeShouldLoad(bundleID, key)`, `DLSafeModeShouldLoadEx(..., stableAfter, maxEarlyCrashes)`, `DLSafeModeDisable(bundleID, reason)`, `DLSafeModeDisableFileExists`, `DLSafeModePrefBool`.
