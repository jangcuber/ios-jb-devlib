# tweak-objc-runtime — Logos 없는 Objective-C 트윅

Logos 전처리 없이 순수 `.m` 으로 작성. `%hook`/`%orig`/`%ctor` 가 실제로 무엇으로 바뀌는지 보여주는 학습/디버깅용 템플릿 (rootless 기본).

## 사용
```sh
python3 -I tools/new_project.py tweak-objc-runtime ~/dev/MyTweak --name MyTweak --bundle-id com.me.mytweak --author Me
cd ~/dev/MyTweak && make package FINALPACKAGE=1     # THEOS=~/theos
```

## 구성 (`Tweak.m`)
- **A) `MSHookMessageEx`**: `-[SpringBoard applicationDidFinishLaunching:]` 훅. Logos(MobileSubstrate 생성기) 가 `%hook` 을 변환한 결과와 동일한 형태. 기기에서는 ElleKit/libhooker/Substitute 가 같은 API 를 제공. `Makefile` 의 `_LIBRARIES = substrate`.
- **B) 런타임 swizzling**: `class_addMethod` → 실패 시 `method_setImplementation`. 상속받은 메서드면 서브클래스에만 추가하므로 슈퍼클래스 전체가 바뀌지 않음.
- **`__attribute__((constructor))`** = `%ctor`. 첫 줄에서 safe-mode 검사.
- 훅 전 `objc_getClass` / `class_getInstanceMethod` 로 존재 확인 → 없으면 로그만 남기고 건너뜀.
- 원본 IMP 호출 시 정확한 함수 포인터 타입으로 캐스팅할 것 (arm64 에서 가변 인자 불일치는 크래시 원인).

## 빌드 확인
Theos 13c2237 + iPhoneOS16.5.sdk 에서 rootless `make package FINALPACKAGE=1` 성공. 기기 실행 미검증.

## 안전한 비활성화/제거
1. **임시 비활성 (킬 스위치)**: 기기 터미널/SSH 에서 `touch /var/mobile/Library/Preferences/<bundle-id>.disabled` 후 리스프링(`killall -9 SpringBoard` 또는 `sbreload`). 재활성: 파일 삭제 + 리스프링. prefs 의 `enabled` 키를 `false` 로 해도 동일.
2. **크래시 루프 자동 차단**: 같은 프로세스가 20초 안에 3회 연속 종료되면 safe-mode 가 위 `.disabled` 파일을 자동 생성. 원인 수정 후 파일 삭제.
3. **패키지 제거**: `dpkg -r <bundle-id>` (또는 Sileo/Zebra 에서 제거) → 리스프링. 남는 사용자 데이터: `<bundle-id>.plist`, `.disabled`, `*.crashcount`, `/var/mobile/Library/Logs/<Name>/`.
4. **리스프링 루프/부팅 불가 시**: ElleKit/Substitute 의 Safe Mode(크래시 후 자동 진입, 트윅 미로드) 상태에서 1~3 수행. 그래도 안 되면 Dopamine/palera1n 앱에서 "Tweak Injection" 끄고 재탈옥, 또는 재부팅(rootless 는 재부팅 시 탈옥 해제 = 트윅 미로드) 후 다시 탈옥 전에 SSH 로 파일 삭제.
