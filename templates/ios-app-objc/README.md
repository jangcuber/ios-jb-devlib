# ios-app-objc — 일반 iOS 앱 (Objective-C / UIKit / Theos / rootless .deb)

Theos 공식 NIC 템플릿 `iphone/application_modern`(CC0)을 기반으로 다시 작성한 UIKit 앱 템플릿.
탈옥 기기(본인 소유)에 `.deb`로 설치되는 **시스템 앱**(`/var/jb/Applications/<Name>.app`)을 만든다.

## 생성

```sh
python3 -I tools/new_project.py ios-app-objc ~/dev/MyApp --name MyApp --bundle-id com.me.myapp --author Me
cd ~/dev/MyApp
THEOS=~/theos make package FINALPACKAGE=1
# -> packages/com.me.myapp_0.0.1_iphoneos-arm64.deb
```

## 구조

| 파일 | 설명 |
|---|---|
| `Makefile` | `TARGET := iphone:clang:16.5:15.0`, `ARCHS = arm64`, `THEOS_PACKAGE_SCHEME = rootless` |
| `main.m`, `<Name>AppDelegate.*` | 클래식 단일 윈도우 라이프사이클(UIScene 매니페스트 없음) |
| `<Name>RootViewController.*` | 환경 정보(iOS 버전, 기기, 설치 위치 판별), error-handling 데모, `NSUserDefaults`에 저장되는 항목 목록 |
| `Resources/Info.plist` | `MinimumOSVersion 15.0`, iPhone+iPad, `UILaunchScreen` |
| `Resources/AppIcon*.png` | devlib에서 생성한 단색 그라데이션 아이콘(교체 권장) |
| `<Name>.entitlements` | 최소 예시. 기본은 사용 안 함(Makefile 주석 참고) |
| `packaging/postinst.sh`, `prerm.sh` | 설치 후 `uicache -p`, 제거 전 `uicache -u` (Makefile이 `DEBIAN/`에 넣음) |
| `packaging/make_tipa.sh` | TrollStore용 `.tipa` 만들기(문서용 헬퍼, 설치하지 않음) |
| `devlib/error-handling/` | devlib 컴포넌트 (`DLInvoke`, `DLTry`, `DL_GUARD` …) |

## 설치 위치와 스킴

| 스킴 | 앱 경로 | Makefile |
|---|---|---|
| rootless (Dopamine, palera1n rootless 등) | `/var/jb/Applications/<Name>.app` | `THEOS_PACKAGE_SCHEME = rootless` (기본) |
| roothide | `<jbroot>/Applications/<Name>.app` | `THEOS_PACKAGE_SCHEME = roothide` (roothide Theos 필요, 미검증) |
| rootful (iOS 14 이하 등) | `/Applications/<Name>.app` | 해당 줄 삭제, `Architecture: iphoneos-arm`로 변경 |

- Theos는 앱 패키지에 `uicache`를 자동으로 실행하지 않는다. 그래서 `postinst`가 `uicache -p`로 홈 화면 아이콘을
  등록한다. 패키지 관리자(Sileo/Zebra)가 이미 처리하더라도 중복 실행은 무해하다.
- `/var/jb/Applications`의 앱은 App Store 앱과 달리 **컨테이너/샌드박스 없이** 실행될 수 있다(탈옥 환경과
  엔트리먼트에 따라 다름). 홈 디렉터리 경로는 화면의 "Home" 항목으로 확인할 것.
- 디버그 빌드: `make package` (FINALPACKAGE 없이) → 버전에 `+debug` 접미사, 심볼 유지.
- 설치(직접): `make package install THEOS_DEVICE_IP=...` 또는 `.deb`를 기기로 복사 후 `dpkg -i`. 이 템플릿 작성
  중에는 어떤 기기에도 설치하지 않았다.

## 엔트리먼트

평범한 UI 앱이면 필요 없다. 필요할 때만 `<Name>.entitlements`에 최소한으로 추가하고 Makefile의
`<Name>_CODESIGN_FLAGS = -S<Name>.entitlements` 주석을 해제한다(Theos가 `ldid -S`로 서명).
`platform-application`, `com.apple.private.*` 같은 권한은 앱이 할 수 있는 일을 크게 넓히므로 이유를 문서화할 것.

## TrollStore `.tipa` 패키징 (문서만 — 검증 안 함)

TrollStore는 `.deb`가 아닌 `.ipa`/`.tipa`(zip 안에 `Payload/<Name>.app`)를 설치하고, 설치 시 CoreTrust 우회
서명을 직접 적용한다. 같은 바이너리를 다음처럼 재포장할 수 있다.

```sh
THEOS=~/theos make package FINALPACKAGE=1   # 또는 make stage
sh packaging/make_tipa.sh                    # -> packages/<Name>.tipa
```

주의 사항:
- TrollStore 앱은 **앱 컨테이너**에 설치된다(`/var/containers/Bundle/Application/...`). `/var/jb` 경로를 하드코딩하지
  말 것 — 화면의 "Install" 항목이 설치 종류를 경로로 판별하는 예시다.
- 엔트리먼트는 TrollStore가 바이너리에 **이미 포함된 것**을 사용한다. 필요하면 패키징 전에
  `ldid -S<Name>.entitlements Payload/<Name>.app/<Name>`.
- TrollStore 지원 iOS 범위는 TrollStore 프로젝트 문서를 따른다(여기서는 확인하지 않음: `null`).
- `.tipa`를 만드는 것까지만 확인했다(zip 구조). 실제 TrollStore 설치는 테스트하지 않았다.

## Xcode로 빌드하고 싶다면

`swiftui-app` README의 "Xcode 27로 빌드" 절 참고(동일한 `xcodebuild -sdk iphoneos CODE_SIGNING_ALLOWED=NO` + `ldid` 절차).

## 빌드 검증

`template.json`의 `build_status`, `toolchain`, `build_log` 참고. 확인된 조합: Theos + `iPhoneOS16.5.sdk` +
Xcode 27.3 clang, arm64, rootless → `.deb` 생성. 기기 테스트는 하지 않았다(`device_test` 아님).

## 출처 / 라이선스

- 템플릿 코드: devlib 원본, MIT.
- Makefile 레이아웃 참고: Theos `vendor/templates/ios/application_modern` (CC0-1.0). NIC 아이콘 파일은 빈(0바이트)
  플레이스홀더라 사용하지 않고 직접 생성했다.
