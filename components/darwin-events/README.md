# darwin-events — 시스템 이벤트 처리 + 설정 변경 감지

`src/DLDarwinEvents.h/.m` · MIT · 의존성 없음. Darwin 알림은 시스템 전역이라 샌드박스 앱에서도 관찰 가능 (payload 없음, 64-bit state 만).

```objc
id t = DLDarwinObserve(DLNotifyLockState, ^(NSString *name, uint64_t state) { BOOL locked = state != 0; });
DLDarwinCancel(t);
DLDarwinPostState("com.me.x/toggled", 1);          // state 설정 후 post
BOOL locked = DLDeviceIsLocked();
DLObserveSettingsChanges(@"com.me.x", 0.3, ^{ /* 슬라이더 연타를 0.3초로 합침 */ });
id cf = DLCFDarwinObserve(@"com.me.x/cmd", ^(NSString *n) {});   // CFNotificationCenter 버전
```

## 알려진 이름과 근거 (상세: `notifications.json`)
| 이름 | state | 근거 |
|---|---|---|
| `com.apple.springboard.lockstate` | 0=잠금해제, ≠0=잠김 | source_analysis — Jond-ie/triggr Tweak.x:2828, Jond-ie/pulloverpro Tweak.xm:30/236, Lessica/TrollSpeed HUDRootViewController.mm:37 |
| `com.apple.springboard.hasBlankedScreen` | ≠0=화면 꺼짐 | source_analysis — triggr Tweak.x:2465/2844 |
| `com.apple.springboard.lockcomplete` | ? | **unverified** (클론한 저장소에서 사용 예 없음) |
| `com.apple.springboard.ringerstate` | ? | **unverified**. triggr 는 대신 `-[SpringBoard _ringerChanged:]` 훅 |
| `com.apple.system.powersources.percent` | – | source_analysis — triggr Tweak.x:2636 (값은 IOPSCopyPowerSourcesInfo) |
| `com.apple.system.powersources.attach` / `.lowbattery` | – | static_analysis — IOKit IOPowerSources.h 사본 (KpwnZ/Def1nit3lyN0tAJa1lbr3akTool) |
| `com.apple.backboardd.backlight.changed` | 밝기 | source_analysis — sohsatoh/ReProvision-Reborn (AGPL, 이름만) |
| `SBSpringBoardDidLaunchNotification` | – | source_analysis — ReProvision-Reborn RPVDaemonListener.m:636 |
| `com.apple.LaunchServices.ApplicationsChanged` | – | source_analysis — TrollSpeed |
| `<domain>/ReloadPrefs` | – | Cephei 규칙, prefs-manager 사용 |

배터리/충전은 UIKit 프로세스라면 공개 API `UIDeviceBatteryStateDidChangeNotification` 이 우선.

## English
Block wrappers for notify(3) and the Darwin CFNotificationCenter, lock-state helper, debounced settings
observer and an evidence-tagged list of system notification names. Build-verified in cc-module and common-library (not device-tested).
