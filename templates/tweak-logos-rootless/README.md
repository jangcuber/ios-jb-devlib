# tweak-logos-rootless — rootless Logos 트윅

Dopamine / palera1n(rootless) 등 iOS 15+ rootless 탈옥용 기본 Logos 트윅. 파일은 `/var/jb` 아래 설치되며 패키지 arch 는 `iphoneos-arm64`.
Theos NIC `iphone/tweak` 기반 + devlib 컴포넌트 4종(`devlib/` 에 복사됨).

## 사용
```sh
python3 -I tools/new_project.py tweak-logos-rootless ~/dev/MyTweak --name MyTweak --bundle-id com.me.mytweak --author Me
cd ~/dev/MyTweak && make package FINALPACKAGE=1     # THEOS=~/theos
```

## 구성
- `Makefile`: `TARGET := iphone:clang:16.5:15.0`, `ARCHS = arm64 arm64e`, `THEOS_PACKAGE_SCHEME = rootless`. `devlib/*/*.m` 자동 컴파일, `-Idevlib/<id>` 자동 추가.
- `Tweak.x`: `%ctor` 에서 safe-mode 검사 → 로깅 설정 → `%init`. `SpringBoard -applicationDidFinishLaunching:` 훅 예제.
- `__NAME__.plist`: 주입 대상 필터 (기본 `com.apple.springboard`). 앱에 주입하려면 해당 번들 ID 로 변경 (샌드박스 주의: 파일 로그/카운터 쓰기 실패 시 자동으로 생략됨).
- 컴포넌트: jb-paths(`DLPaths.h`), safe-mode(`DLSafeMode.h`), local-log(`DLLog.h`), version-compat(`DLVersion.h`). 각 `components/<id>/README.md` 참고.

## 빌드 확인
Theos 13c2237 + iPhoneOS16.5.sdk + Xcode 27.3 에서 `make package FINALPACKAGE=1` 성공 (4개 컴포넌트 포함, arm64+arm64e). 기기 실행은 미검증.

## 안전한 비활성화/제거
1. **임시 비활성 (킬 스위치)**: 기기 터미널/SSH 에서 `touch /var/mobile/Library/Preferences/<bundle-id>.disabled` 후 리스프링(`killall -9 SpringBoard` 또는 `sbreload`). 재활성: 파일 삭제 + 리스프링. prefs 의 `enabled` 키를 `false` 로 해도 동일.
2. **크래시 루프 자동 차단**: 같은 프로세스가 20초 안에 3회 연속 종료되면 safe-mode 가 위 `.disabled` 파일을 자동 생성. 원인 수정 후 파일 삭제.
3. **패키지 제거**: `dpkg -r <bundle-id>` (또는 Sileo/Zebra 에서 제거) → 리스프링. 남는 사용자 데이터: `<bundle-id>.plist`, `.disabled`, `*.crashcount`, `/var/mobile/Library/Logs/<Name>/`.
4. **리스프링 루프/부팅 불가 시**: ElleKit/Substitute 의 Safe Mode(크래시 후 자동 진입, 트윅 미로드) 상태에서 1~3 수행. 그래도 안 되면 Dopamine/palera1n 앱에서 "Tweak Injection" 끄고 재탈옥, 또는 재부팅(rootless 는 재부팅 시 탈옥 해제 = 트윅 미로드) 후 다시 탈옥 전에 SSH 로 파일 삭제.
