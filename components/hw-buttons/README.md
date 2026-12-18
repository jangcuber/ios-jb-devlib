# hw-buttons — 물리 버튼 이벤트 처리

| 파일 | 내용 |
|---|---|
| `src/DLPressStateMachine.h/.m` | 버튼 하나의 상태 기계: 디바운스, 1/2/3회 누름, 길게 누름 시작/끝 (Foundation+GCD, 호스트 테스트 가능) |
| `src/DLHardwareButtons.h/.x` | SpringBoard 훅 (Logos `%group`, `DLHWButtonsInstall()` 호출 시에만 설치) |
| `tests/test_press_state_machine.m` | macOS 호스트 테스트 — 2026-12-18 6/6 PASS |

```objc
// SpringBoard 트윅 %ctor
DLHWButtonsInstall(^(DLHWButton b, NSInteger g) {
    if (b == DLHWButtonVolumeUp && g == DLPressGestureLongBegan) { /* 볼륨업 길게 */ }
    if (g == DLHWComboVolumeBoth) { /* 볼륨 두 개 동시 */ }
});
DLHWButtonsMachine(DLHWButtonVolumeDown).longPressDuration = 0.8;
DLHWButtonsSetVolumeConsumer(^BOOL(DLHWButton b) { return DLDeviceIsLocked(); }); // YES = 볼륨 변화 막음
```

## 이벤트 소스 (런타임 선택)
| 소스 | 훅 | 역할 | 근거 / 버전 |
|---|---|---|---|
| raw | `-[SpringBoard _handlePhysicalButtonEvent:]` (`UIPressesEvent`, `UIPress.type` 102=볼륨업, 103=볼륨다운, 104=측면) | 관찰 전용(항상 `%orig`), 조합 감지 | source_analysis: Jond-ie/triggr Tweak.x:1383-1433, 2520. triggr 1.x 대상 iOS 15–18 (developer_claim). iOS 14 이하 null |
| volume | `SBVolumeHardwareButton -volumeIncreasePress:/-volumeDecreasePress:` (UIGestureRecognizer) | 볼륨 입력 **소비**(옵션), raw 없을 때 대체 소스 | source_analysis: triggr Tweak.x:1529-1545. iOS 15–18 (developer_claim) |
| 측면 버튼 억제 | `SBLockHardwareButton -buttonDown:/-singlePress:`, `SBLockHardwareButtonActions` | **제공 안 함** | triggr Tweak.x:1607-1700: Face ID 기기, iOS 16.7/18 동작 차이, SOS/Siri/Wallet 과 얽혀 위험 |

주의: 측면+볼륨업은 Face ID 기기의 스크린샷, 측면+볼륨다운 길게는 전원 끄기/SOS. 조합은 관찰만 하고 시스템 동작은 막지 않는다.
버튼 누름 시간은 `CACurrentMediaTime()` 기준. 기기 테스트 전까지 `DLHWButtonsActiveSource()` 를 로그로 확인할 것.

## English
Debounce/multi-press/long-press state machine (host-tested) plus on-demand SpringBoard hooks: raw
physical-button events (observe-only, chords) and SBVolumeHardwareButton (optional consumption).
Lock-button suppression intentionally not provided. Hook sites learned from GPL triggr; code is original.
Build-verified in common-library (not device-tested).
