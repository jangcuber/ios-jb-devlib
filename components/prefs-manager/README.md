# prefs-manager — 트윅 설정 관리 (DLPreferences)

`src/DLPreferences.h/.m` · MIT · ARC 필요 · jb-paths 있으면 roothide 경로 자동 사용(`__has_include`).

```objc
DLPreferences *p = [DLPreferences preferencesForDomain:@"com.me.mytweak"];
p.defaults = @{@"enabled": @YES, @"speed": @1.0};          // Root.plist 의 default 와 동일하게
BOOL on = [p boolForKey:@"enabled" default:YES];
double s = [p doubleForKey:@"speed" default:1.0];
[p addChangeObserver:^{ /* 메인 큐, 설정 변경 직후 */ }];
[p setObject:@NO forKey:@"enabled"];                       // cfprefsd 저장 + "<domain>/ReloadPrefs" 알림
```

## 저장 위치 / 읽기 순서
| 순서 | 방법 | 동작하는 곳 |
|---|---|---|
| 1 | `CFPreferencesCopyMultiple(domain, user "mobile", AnyHost)` (컨테이너 앱이면 `_CFPreferences*WithContainer(..., "kCFPreferencesNoContainer")`) | SpringBoard, Preferences.app, 데몬(root 포함), 비샌드박스 프로세스. 샌드박스 앱은 cfprefsd 허용 시에만 |
| 2 | `/var/mobile/Library/Preferences/<domain>.plist` 직접 읽기 (`DLPrefsPlistPath`) | 1 이 비었을 때. 샌드박스 앱에서는 보통 파일 읽기 거부 |
| 3 | `fallbackPlistPaths` (직접 지정한 미러 경로) | 직접 만든 미러가 있을 때 |

- 파일 경로는 rootful/rootless 모두 `/var/mobile/Library/Preferences` (jbroot 아님). roothide 는 jbroot 내부로 리다이렉트 → jb-paths `DLPrefsPlistPath()`.
- user 를 `"mobile"` 로 명시: root 데몬이 `/var/root/Library/Preferences` 를 읽는 실수 방지. `kCFPreferencesAnyUser` 는 `/Library/Preferences`(시스템 전역) 라서 PSListController 가 쓰는 파일과 다름.
- 리로드 알림 이름 `"<domain>/ReloadPrefs"` = Cephei HBPreferences 와 같은 규칙(hbang/libcephei `main/HBPreferencesCore.m:63`).

## sandbox — 앱 안에서 왜 못 읽나
1. 앱 프로세스의 `kCFPreferencesCurrentUser` / `"mobile"` 은 **앱 컨테이너**(`.../Data/Application/<UUID>/Library/Preferences`) 로 해석된다. 그래서 CF SPI `_CFPreferences*WithContainer` + `kCFPreferencesNoContainer` 로 홈 디렉터리를 강제한다 (Cephei `main/HBPreferences.m:56-72` 와 같은 메커니즘, 재구현).
2. 그래도 cfprefsd 가 샌드박스 클라이언트의 `user-preference-read` 를 검사해 거부할 수 있다. Cephei 는 cfprefsd 에 `sandbox_check_by_audit_token` 훅(`cfprefsd/Tweak.x`)을 넣어 `com.apple.*` 가 아닌 도메인을 허용한다. 주석상 Dopamine 도 `BaseBin/rootlesshooks/cfprefsd.x` 에 같은 로직이 있다 (미검증, Dopamine 미클론).
3. 컨테이너 샌드박스 프로필은 `/var/mobile/Library/Preferences/*.plist` 직접 파일 읽기도 보통 막는다 (기기 미검증).

→ 선택지: (a) Cephei 설치(`ws.hbang.common`, CepheiCfprefsd 포함) 또는 이런 훅을 가진 탈옥 사용 → DLPreferences 가 그대로 동작, (b) Cephei `HBPreferences` 직접 사용(`_EXTRA_FRAMEWORKS = Cephei`, Theos vendor 에 포함), (c) SpringBoard 쪽 트윅이 IPC/Darwin state 로 값을 전달, (d) 앱이 읽을 수 있는 경로에 미러 파일 + `fallbackPlistPaths`.
`lastSource == DLPreferencesSourceNone` 이면 기본값만 쓰는 중이다 — 로그로 확인할 것.

대안 참고: `-[NSUserDefaults _initWithSuiteName:@"/var/mobile/Library/Preferences/x.plist" container:nil]` (owngoal-dev/ArtworkSpinner, MIT) — 시스템 프로세스용.

## English
Typed, cached access to a tweak's preference domain (user `mobile`), live reload via the Darwin
notification `<domain>/ReloadPrefs`, writes through cfprefsd. In containerized apps it forces the
home-directory store via CF SPI; cfprefsd may still deny sandboxed reads unless a cfprefsd hook
(Cephei / jailbreak) is installed — then you get defaults (`lastSource == None`).
Build: compiled with -Werror in tweak-with-prefs, tweak-per-app, cc-module, common-library (not device-tested).
