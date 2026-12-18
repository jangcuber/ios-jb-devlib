# gesture-kit — 제스처 인식 헬퍼

`src/DLGestureKit.h/.m` (UIKit), `src/DLGestureStatusBar.x` (Logos 훅, 호출 시에만 설치) · MIT

```objc
UIWindow *home = [DLGestureKit springBoardHomeScreenWindow];
[DLGestureKit addTapsOnView:home counts:@[@2, @3] touches:2 handler:^(NSUInteger taps) { }];   // 두 손가락 2/3회 탭
[DLGestureKit addEdgePanOnView:overlayView edge:UIRectEdgeLeft minimumDistance:60 handler:^(UIRectEdge e) { }];
[DLGestureKit addLongPressOnView:v duration:0.6 handler:^{ }];
DLGestureKitInstallStatusBarTaps(^(NSUInteger taps, UIView *bar) { /* 상태바 2/3회 탭 */ });  // %ctor 에서
```

## 충돌 회피 (공용 delegate `DLGestureKitDelegate`)
- `cancelsTouchesInView = NO`, `delaysTouchesEnded = NO` → 원래 앱/SpringBoard 터치 유지
- 다른 인식기와 동시 인식 (`recognizesSimultaneously`, 기본 YES)
- UIControl(버튼·슬라이더·스위치) 에서 시작한 터치 무시
- 여러 탭 수는 `requireGestureRecognizerToFail:` 체인 → 3회 탭이 2회 탭을 같이 발생시키지 않음 (대신 낮은 횟수는 시스템 멀티탭 간격만큼 지연)
- 상태바 단일 탭은 건드리지 않음 (스크롤-투-탑 유지)

## SpringBoard 화면 가장자리
홈/제어센터/알림센터 가장자리는 SpringBoard 시스템 제스처 매니저가 소유 → 일반 창에 붙인 `UIScreenEdgePanGestureRecognizer` 는 터치를 못 받을 수 있다. triggr 는 `+[SBSystemGestureManager mainDisplayManager] -addGestureRecognizer:withType:` 와 private `-initWithTarget:action:type:options:` 로 시스템 엣지 제스처를 등록 (Tweak.x:2221-2300, iOS 17 초기화 순서 주의 주석). GPL 이고 버전 의존이 커서 여기서는 **문서로만** 남김.

## 근거
- `UIStatusBar_Base -didMoveToWindow`: triggr Tweak.x:1944-1962 (주석: iOS 15/16 UIStatusBar_Modern, iOS 17 STUIStatusBar_Wrapper 모두 포함), 클래스 존재: nst/iOS-Runtime-Headers UIKitCore, owngoal-dev/SingleMute(MIT) 선언.
- `SBHomeScreenWindow` 클래스명 조회는 unverified → 없으면 foreground scene 의 key window.

## English
Block-based tap/edge-pan/long-press helpers with built-in conflict avoidance, optional status-bar
double/triple tap hook. System edge gestures via SBSystemGestureManager are documented, not implemented.
Build-verified in common-library (not device-tested).
