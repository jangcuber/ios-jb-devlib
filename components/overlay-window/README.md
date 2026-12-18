# overlay-window — 오버레이 UI (패스스루 창 + 플로팅 버튼)

`src/DLOverlayWindow.h/.m` · MIT · UIKit.

```objc
// SpringBoard: 실행 완료 후 (예: -[SpringBoard applicationDidFinishLaunching:] 훅 이후)
static DLOverlayWindow *w;
w = [DLOverlayWindow overlayWindow];                       // 활성 UIWindowScene 에 생성 (iOS 13+)
DLFloatingButton *b = [DLFloatingButton buttonWithTitle:@"★" handler:^{ /* 액션 */ }];
b.positionDefaultsKey = @"com.me.x.buttonPos";            // 위치 저장 (호스트 프로세스 NSUserDefaults)
[w addOverlayView:b];
w.hidden = NO;                                             // 강한 참조 유지 필수
```

## 설계
- **scene**: iOS 13+ 에서 scene 없는 UIWindow 는 표시되지 않음 → `connectedScenes` 중 foreground-active `UIWindowScene` (없으면 첫 번째). FLEX(`FLEXUtility`), triggr, pulloverpro 가 같은 방식.
- **windowLevel**: `UIWindowLevelAlert - 1` — 앱/홈 위, 시스템 알림 아래 (FLEX `FLEXWindow.m` 과 동일한 선택).
- **패스스루**: `hitTest:` 결과가 창 자신이나 루트 뷰면 nil → 터치가 아래 창으로. 버튼 등 서브뷰만 터치 받음.
- **키 윈도우 안 됨**: `canBecomeKeyWindow = NO` → 키보드/상태바 제어를 아래 앱이 유지. (텍스트 입력이 필요하면 바꿀 것)
- **잠금화면 표시**: `showsOnLockScreen = YES` 는 private `-_isSecure` 를 YES 로 반환 (선언 근거: theos/headers `UIWindow+Private.h:17`, `SBSecureWindow +_isSecure`). 실제 동작 **미검증**.

## English
Scene-aware pass-through overlay window (alert-1 level, never key, optional private `_isSecure`)
and a draggable edge-snapping floating button. Build-verified in common-library (not device-tested).
