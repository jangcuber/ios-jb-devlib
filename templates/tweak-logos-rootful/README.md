# tweak-logos-rootful — rootful Logos 트윅

checkra1n / unc0ver / Taurine / palera1n(rootful) 등 rootful 탈옥용. 파일이 `/` 에 직접 설치되며 패키지 arch 는 `iphoneos-arm`.
Theos NIC `iphone/tweak` 기반 + devlib 컴포넌트 4종.

## 사용
```sh
python3 -I tools/new_project.py tweak-logos-rootful ~/dev/MyTweak --name MyTweak --bundle-id com.me.mytweak --author Me
cd ~/dev/MyTweak && make package FINALPACKAGE=1     # THEOS=~/theos
```

## 구성
- `Makefile`: `TARGET := iphone:clang:14.5:12.0`, `ARCHS = arm64 arm64e`, `THEOS_PACKAGE_SCHEME` 없음(rootful).
- `Tweak.x` / 컴포넌트는 rootless 템플릿과 동일 (jb-paths 가 prefix `""` 로 동작).

## arm64e ABI 주의 (iOS 14 미만)
- Xcode 12 이상의 clang 은 **새 arm64e ABI** 만 생성하며 이는 iOS 14+ 에서만 로드됨. Theos 는 이를 감지해 경고를 출력하고 arm64e 슬라이스의 최소 버전을 14.0 으로 올림 (실제 빌드 결과: arm64 minos 12.0, arm64e minos 14.0).
- 결과: A12 이상(arm64e) 기기의 iOS 12~13 에서는 SpringBoard 등 arm64e 프로세스에 트윅이 **로드되지 않음**. A11 이하(arm64) 기기는 문제 없음.
- 해결: iOS 12~13 arm64e 지원이 필요하면 구 ABI 툴체인(Xcode 11.x) 으로 arm64e 를 따로 빌드 (Theos 문서 "arm64e deployment" 참고). 필요 없으면 최소 버전을 14.0 으로 올리는 편이 명확함.

## 빌드 확인
Theos 13c2237 + iPhoneOS14.5.sdk + Xcode 27.3 에서 `make package FINALPACKAGE=1` 성공 (위 arm64e 경고 1건). 기기 실행은 미검증.

## 안전한 비활성화/제거
1. **임시 비활성 (킬 스위치)**: 기기 터미널/SSH 에서 `touch /var/mobile/Library/Preferences/<bundle-id>.disabled` 후 리스프링(`killall -9 SpringBoard` 또는 `sbreload`). 재활성: 파일 삭제 + 리스프링. prefs 의 `enabled` 키를 `false` 로 해도 동일.
2. **크래시 루프 자동 차단**: 같은 프로세스가 20초 안에 3회 연속 종료되면 safe-mode 가 위 `.disabled` 파일을 자동 생성. 원인 수정 후 파일 삭제.
3. **패키지 제거**: `dpkg -r <bundle-id>` (또는 Sileo/Zebra 에서 제거) → 리스프링. 남는 사용자 데이터: `<bundle-id>.plist`, `.disabled`, `*.crashcount`, `/var/mobile/Library/Logs/<Name>/`.
4. **리스프링 루프/부팅 불가 시**: Substrate/Substitute/libhooker 의 Safe Mode 에서 1~3 수행. 부팅 루프면 볼륨업 버튼을 누른 채 부팅(Substrate: 트윅 미로드) 하거나, 재부팅 후 탈옥 전(semi-untethered 는 재부팅 = 탈옥 해제) SSH/필요시 복구 모드. rootful 은 시스템 파티션을 직접 수정하므로 `dpkg -r` 로 깨끗이 지우는 것이 중요.
