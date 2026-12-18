# custom-actions — 사용자 정의 액션 레지스트리

`src/DLActions.h/.m` · MIT · `FRAMEWORKS += UIKit AVFoundation` · 내장 액션은 **SpringBoard 안에서** 실행.

```objc
DLActionsRegisterBuiltins();
DLActionPerform(DLActionOpenApp, @{@"bundleID": @"com.apple.mobilesafari"});
DLActionPerform(DLActionToggleTorch, nil);
DLActionPerform(DLActionRespring, nil);                    // 확인 알림 후 실행 (@{@"confirmed": @YES} 이면 즉시)
DLActionRegister(@"my.thing", @"내 액션", ^BOOL(NSDictionary *p) { return YES; });
```
모든 private 호출은 `respondsToSelector:` 로 막혀 있어 셀렉터가 없으면 NO 반환(크래시 대신).

## 내장 액션과 근거 (모두 triggr(GPL-3.0) 를 읽고 메커니즘만 재구현)
| id | 1순위 | 대안 | private | 근거 |
|---|---|---|---|---|
| `app.open` | `-[SpringBoard launchApplicationWithIdentifier:suspended:]` | `-[LSApplicationWorkspace openApplicationWithBundleID:]` (백그라운드 큐) | 둘 다 | triggr Tweak.x:956 / 961-968 |
| `url.open` | `-[UIApplication openURL:options:completionHandler:]` | – | 공개 | triggr Tweak.x:244-249 (SpringBoard 에서 사용) |
| `torch.toggle` | `SBUIFlashlightController` `level`/`warmUp`/`coolDown` | `AVCaptureDevice` torch (공개) | 1순위 private | triggr Tweak.x:393-418 — 주석: iOS 17 은 SpringBoard 에서 AVCaptureDevice 로 토치 제어 불가 |
| `device.lock` | `-[SpringBoard _simulateLockButtonPress]` | – | private | triggr Tweak.x:647/662 — 주석: iOS 16.7 확인 |
| `screenshot` | `-[SpringBoard takeScreenshot]` | – | private | triggr Tweak.x:812 |
| `respring` | `+[FBSystemService sharedInstance] -exitAndRelaunch:YES` | 설정 번들에서는 prefs-ui `DLRespring()` | private | triggr Tweak.x:798-818 |

앱 열기 비교: SpringBoard 내부 호출은 IPC 왕복이 없고 즉시. `LSApplicationWorkspace` 는 SpringBoard 밖에서도 쓰이지만 LaunchServices 가 SpringBoard 로 콜백하므로 **SpringBoard 메인 스레드에서 동기 호출 금지** (triggr 주석, Tweak.x:950-953). `-[SpringBoard _openURL:]` 은 클론된 저장소에서 근거를 못 찾아 사용하지 않음(unverified).
iOS 버전: triggr 1.x 는 iOS 15–18 대상(README/CHANGELOG, developer_claim). 여기서는 빌드만 검증, 기기 미검증.

## English
String-id → block registry plus guarded SpringBoard built-ins (open app, open URL, torch, lock,
screenshot, confirmed respring). Private APIs and their evidence are listed above and in component.json.
Build-verified in common-library.
