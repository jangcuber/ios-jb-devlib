# tweak-gesture — 제스처 트리거 트윅

SpringBoard 홈 화면에 **두 손가락 더블탭** 인식기를 붙이고, 인식되면 교체 가능한 액션 블록을 실행 (rootless 기본).

## 사용
```sh
python3 -I tools/new_project.py tweak-gesture ~/dev/MyTweak --name MyTweak --bundle-id com.me.mytweak --author Me
cd ~/dev/MyTweak && make package FINALPACKAGE=1     # THEOS=~/theos
```

## 구성 (`Tweak.x`)
- 액션 레지스트리: `__NAME__RegisterAction(@"name", ^(UIGestureRecognizer *g){...})`. 기본 제공 `log`, `flash`(화면 깜빡임), `notify`(Darwin 알림 `<bundle-id>/gesture` 발송 → 다른 프로세스/스크립트가 반응 가능). 설정 키 `action` 으로 선택 (기본 `flash`).
- 설치 위치: `SBHomeScreenViewController`(iOS 13+) / `SBIconController`(iOS 12) 의 `viewDidAppear:` 에서 view 당 1회 (associated object 로 중복 방지).
- 액션은 `@try/@catch` 로 감싸 SpringBoard 크래시 방지.

## 제스처 충돌 노트
- `cancelsTouchesInView = NO`, `delaysTouchesEnded = NO`: SpringBoard 의 원래 터치를 삼키지 않음.
- `gestureRecognizer:shouldReceiveTouch:` 에서 `SBIconView` 위 터치는 무시 → 아이콘 탭/길게 누르기 유지.
- `shouldRecognizeSimultaneouslyWithGestureRecognizer:` = YES: 홈 화면 스크롤 pan, 편집 모드 long-press 와 공존.
- 한 손가락 더블탭으로 바꾸면 단일 탭 인식기와 경쟁 → 단일 탭 쪽에 `[single requireGestureRecognizerToFail:double]` 필요 (단일 탭 반응이 더블탭 대기 시간만큼 지연됨).
- **화면 가장자리 스와이프**(`UIScreenEdgePanGestureRecognizer`)는 제어 센터/알림 센터/홈 인디케이터 등 **시스템 제스처**(`SBSystemGestureManager` 가 관리) 와 겹침. 일반 view 에 붙이면 시스템 제스처가 우선하거나 반대로 시스템 동작을 막을 수 있음 → 가능하면 시스템 가장자리 대신 홈 화면 내부 제스처 사용. 꼭 필요하면 `SBSystemGestureManager` 에 등록하는 방식을 버전별로 조사 (`kb.py sym SBSystemGestureManager`).
- 상태바 더블탭: iOS 13+ 상태바는 장면(scene)별로 생성되어 위치가 버전마다 다름 → 별도 조사 필요 (이 템플릿 범위 밖).

## 빌드 확인
Theos 13c2237 + iPhoneOS16.5.sdk 에서 rootless `make package FINALPACKAGE=1` 성공. 기기 실행 미검증.

## 안전한 비활성화/제거
1. **임시 비활성 (킬 스위치)**: 기기 터미널/SSH 에서 `touch /var/mobile/Library/Preferences/<bundle-id>.disabled` 후 리스프링(`killall -9 SpringBoard` 또는 `sbreload`). 재활성: 파일 삭제 + 리스프링. prefs 의 `enabled` 키를 `false` 로 해도 동일.
2. **크래시 루프 자동 차단**: 같은 프로세스가 20초 안에 3회 연속 종료되면 safe-mode 가 위 `.disabled` 파일을 자동 생성. 원인 수정 후 파일 삭제.
3. **패키지 제거**: `dpkg -r <bundle-id>` (또는 Sileo/Zebra 에서 제거) → 리스프링. 남는 사용자 데이터: `<bundle-id>.plist`, `.disabled`, `*.crashcount`, `/var/mobile/Library/Logs/<Name>/`.
4. **리스프링 루프/부팅 불가 시**: ElleKit/Substitute 의 Safe Mode(크래시 후 자동 진입, 트윅 미로드) 상태에서 1~3 수행. 그래도 안 되면 Dopamine/palera1n 앱에서 "Tweak Injection" 끄고 재탈옥, 또는 재부팅(rootless 는 재부팅 시 탈옥 해제 = 트윅 미로드) 후 다시 탈옥 전에 SSH 로 파일 삭제.
