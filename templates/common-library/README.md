# common-library — devlib 런타임 공유 프레임워크

여러 트윅이 같은 코드를 공유하도록 devlib 런타임 컴포넌트를 하나의 Theos **framework** 로 묶는다.
기반: Theos NIC `iphone/framework` (CC0).

포함: jb-paths, prefs-manager, darwin-events, custom-actions, overlay-window, hw-buttons, gesture-kit, app-picker(`DLAppProfiles` 만).
제외: prefs-ui, app-picker/prefs — Preferences.framework 가 필요하므로 SpringBoard/앱에 로드되는 프레임워크에 넣지 않음. 설정 번들에 직접 컴파일할 것 (tweak-with-prefs / tweak-per-app 처럼).

```bash
python3 -I tools/new_project.py common-library ~/work/MyKit --name MyKit --bundle-id com.me.mykit
cd ~/work/MyKit && make package FINALPACKAGE=1
```
결과: `/var/jb/Library/Frameworks/MyKit.framework` (install_name `@rpath/MyKit.framework/MyKit`, CydiaSubstrate 링크), `Headers/` 에 공개 헤더 + 우산 헤더 `MyKit.h`.

## Theos 를 수정하지 않음
Theos `framework.mk` 는 빌드한 프레임워크를 `$THEOS/lib/...` 로 복사한다. 이 템플릿은 `THEOS_LIBRARY_PATH := $(CURDIR)/.theos/sdk` 로 덮어써서 **프로젝트 안** `.theos/sdk/iphone/rootless/MyKit.framework` 에만 둔다 (빌드 전후 `~/theos/lib` 변화 없음 확인).

## 사용하는 쪽 트윅
```make
DEVLIB_SDK = /path/to/MyKit/.theos/sdk/iphone/rootless
MyTweak_CFLAGS += -F$(DEVLIB_SDK)
MyTweak_LDFLAGS += -F$(DEVLIB_SDK)
MyTweak_EXTRA_FRAMEWORKS = MyKit
```
```objc
#import <MyKit/MyKit.h>
%ctor { DLActionsRegisterBuiltins(); DLHWButtonsInstall(^(DLHWButton b, NSInteger g) { ... }); }
```
`control`: `Depends: com.me.mykit`. (2026-12-18 소비자 트윅을 위 설정으로 빌드, `otool -L` 에 `@rpath/MyKit.framework/MyKit` 확인.)

주의
- 훅(hw-buttons, gesture-kit 상태바)은 `DLHWButtonsInstall` / `DLGestureKitInstallStatusBarTaps` 를 **호출해야만** 설치된다. 프레임워크 로드만으로는 아무 훅도 없음.
- 같은 devlib 클래스를 정적으로 포함한 트윅과 이 프레임워크를 같은 프로세스에 함께 쓰면 ObjC 클래스 중복 경고 — 템플릿의 `DL_RENAME` 접두사를 쓰거나 한쪽으로 통일.
- 프레임워크 버전을 올릴 때 헤더/ABI 를 바꾸면 의존 트윅도 다시 빌드.

## 안전한 비활성화/제거
- 프레임워크 자체는 아무 동작도 하지 않는다 (함수 호출 시에만 동작). 문제가 생기면 **사용하는 트윅**을 끄거나 제거.
- 제거: `dpkg -r <bundle-id>` — 의존 트윅이 있으면 apt/dpkg 가 막거나 같이 제거함. 의존 트윅을 먼저 제거 후 리스프링.
- 의존 트윅이 남은 상태로 프레임워크만 강제로 지우면 그 트윅이 dyld 로드 실패 → 트윅만 로드 안 됨(크래시 가능성 있으니 피할 것).

빌드 검증: 2026-12-18, Theos 13c2237, iPhoneOS16.5 SDK, Xcode 27.3, arm64+arm64e, rootless — `.deb` 생성 확인 (기기 미검증).
