# tweak-orion-swift — Orion (Swift) 트윅

Swift 로 훅을 작성하는 Orion 트윅 (rootless 기본). Theos NIC `iphone/tweak_swift` 기반 (`Package.swift` 는 NIC 원본 그대로, CC0).

## 사용
```sh
python3 -I tools/new_project.py tweak-orion-swift ~/dev/MyTweak --name MyTweak --bundle-id com.me.mytweak
cd ~/dev/MyTweak && make package FINALPACKAGE=1     # THEOS=~/theos
make spm   # (선택) Xcode/SourceKit-LSP 용 .theos/spm_config 생성 → Package.swift 열기
```

## 구성
- `Sources/__NAME__/Tweak.x.swift`: Orion 훅.
  - `SpringBoardHook: ClassHook<UIApplication>` + `static let targetName = "SpringBoard"` — Swift 타입이 없는 비공개 클래스 지정 방법.
  - `struct Modern: HookGroup` + `typealias Group = Modern` — Logos `%group` 대응. `__NAME__Tweak.init()` 에서 iOS 16+ 일 때만 `Modern().activate()`.
  - 로깅: `os_log` (subsystem = bundle id).
- `Sources/__NAME__C/Tweak.m`: `__attribute__((constructor))` 에서 **safe-mode 검사 후** `orion_init()` (킬 스위치가 걸리면 Orion 훅 0개).
- `Sources/__NAME__C/include/Tweak.h`: Swift 에 노출할 C/ObjC 헬퍼 (모듈 `__NAME__C`).
- 컴포넌트: jb-paths, safe-mode (`devlib/`).

## 주의
- 기기에 **Orion 런타임 패키지** 필요: 빌드된 control 의 `Depends: dev.theos.orion (>= 1.0.0)` (Theos 가 `${ORION}` 을 치환). Chariz 등 저장소의 "Orion Runtime" 설치.
- 이 머신에서의 첫 Orion 빌드는 Orion 전처리기를 빌드하느라 약 11분 소요 (SwiftPM 이 swift-syntax 를 한 번 받음). 결과는 `~/theos/vendor/orion/.theos_build` 에 캐시됨.
- Swift 훅 메서드 이름 → ObjC 셀렉터 변환 규칙을 지켜야 함 (`func foo(_ a: X, bar b: Y)` → `foo:bar:`). 틀리면 훅이 조용히 실패.

## 빌드 확인
Theos 13c2237 + iPhoneOS16.5.sdk + Xcode 27.3 에서 rootless `make package FINALPACKAGE=1` 성공 (arm64+arm64e). 기기 실행 미검증.

## 안전한 비활성화/제거
1. **임시 비활성 (킬 스위치)**: 기기 터미널/SSH 에서 `touch /var/mobile/Library/Preferences/<bundle-id>.disabled` 후 리스프링(`killall -9 SpringBoard` 또는 `sbreload`). 재활성: 파일 삭제 + 리스프링. prefs 의 `enabled` 키를 `false` 로 해도 동일.
2. **크래시 루프 자동 차단**: 같은 프로세스가 20초 안에 3회 연속 종료되면 safe-mode 가 위 `.disabled` 파일을 자동 생성. 원인 수정 후 파일 삭제.
3. **패키지 제거**: `dpkg -r <bundle-id>` (또는 Sileo/Zebra 에서 제거) → 리스프링. 남는 사용자 데이터: `<bundle-id>.plist`, `.disabled`, `*.crashcount`. Orion 런타임(`dev.theos.orion`)은 다른 트윅이 쓰지 않으면 함께 제거 가능.
4. **리스프링 루프/부팅 불가 시**: ElleKit/Substitute 의 Safe Mode(크래시 후 자동 진입, 트윅 미로드) 상태에서 1~3 수행. 그래도 안 되면 Dopamine/palera1n 앱에서 "Tweak Injection" 끄고 재탈옥, 또는 재부팅(rootless 는 재부팅 시 탈옥 해제 = 트윅 미로드) 후 다시 탈옥 전에 SSH 로 파일 삭제.
