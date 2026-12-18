# tweak-roothide — roothide Logos 트윅

Dopamine-roothide / roothide Bootstrap 용. jbroot 가 기기마다 무작위 경로(`/var/containers/Bundle/Application/.jbroot-XXXX`)이므로 경로를 하드코딩하면 안 되고 `jbroot()` (= `DLJBPath`/`DLMobilePath`) 로 변환해야 함. 패키지 arch 는 `iphoneos-arm64e`.

## 사용
```sh
python3 -I tools/new_project.py tweak-roothide ~/dev/MyTweak --name MyTweak --bundle-id com.me.mytweak --author Me
cd ~/dev/MyTweak && make package FINALPACKAGE=1     # THEOS=~/theos
```

## 필요 조건 (현재 빌드 실패 상태)
- **roothide 용 Theos 포크** (`github.com/roothide/theos`) 가 필요 — 이 머신에는 `~/theos-roothide` 에 설치됨(2026-12-18, 빌드 확인). 빌드: `THEOS=~/theos-roothide make package`.
- 원래 메모: `roothide` 패키지 스킴, `<roothide.h>`, `libroothide` 를 제공.
- 이 라이브러리의 기본 Theos(13c2237) 로 빌드하면 다음 오류로 중단됨 (template.json `build_log`):
  `makefiles/common.mk:132: *** 'roothide' package scheme does not exist.  Stop.`
- 정책상 포크를 설치하지 않음. 부분 검증만 함: devlib 소스(DLPaths.h, DLSafeMode.m, DLLog.m)를 `jbroot()` 선언만 있는 임시 스텁 헤더로 `clang -fsyntax-only` 통과. Logos `Tweak.x` 와 실제 `<roothide.h>` 조합은 미검증. 포크 설치 후 `THEOS=<roothide-theos> make package` 로 재확인하고 template.json 을 갱신할 것.
- `Makefile` 이 `-DDL_SCHEME_ROOTHIDE=1` 을 넘김 → `DLPaths.h` 가 `jbroot()` 사용. `<roothide.h>` 가 없으면 `#error` 로 즉시 알려줌.
- 같은 소스를 rootless 로 빌드하려면 `THEOS_PACKAGE_SCHEME = rootless` 로 바꾸고 `-DDL_SCHEME_ROOTHIDE=1` 제거 (tweak-logos-rootless 와 동일해짐).

## roothide 주의점
- 프로세스가 보는 `/var/mobile/...` 사용자 데이터(prefs 등)도 jbroot 안으로 리다이렉트되는 것이 roothide 규약 → `DLMobilePath` 가 `jbroot()` 로 감쌈.
- 다른 패키지/툴 경로(`/usr/bin/...`, `/Library/...`) 도 반드시 `jbroot()` 경유.

## 안전한 비활성화/제거
1. **임시 비활성 (킬 스위치)**: 기기 터미널/SSH 에서 jbroot 안의 `/var/mobile/Library/Preferences/<bundle-id>.disabled` 를 생성 (jbroot 실제 경로는 기기마다 무작위: `ls -d /var/containers/Bundle/Application/.jbroot-*` 로 확인) 후 리스프링(`killall -9 SpringBoard` 또는 `sbreload`). 재활성: 파일 삭제 + 리스프링. prefs 의 `enabled` 키를 `false` 로 해도 동일.
2. **크래시 루프 자동 차단**: 같은 프로세스가 20초 안에 3회 연속 종료되면 safe-mode 가 위 `.disabled` 파일을 자동 생성. 원인 수정 후 파일 삭제.
3. **패키지 제거**: `dpkg -r <bundle-id>` (또는 Sileo/Zebra 에서 제거) → 리스프링. 남는 사용자 데이터: `<bundle-id>.plist`, `.disabled`, `*.crashcount`, `/var/mobile/Library/Logs/<Name>/` (모두 jbroot 안).
4. **리스프링 루프/부팅 불가 시**: ElleKit/Substitute 의 Safe Mode(크래시 후 자동 진입, 트윅 미로드) 상태에서 1~3 수행. 그래도 안 되면 Dopamine-roothide/Bootstrap 앱에서 "Tweak Injection" 끄고 재탈옥, 또는 재부팅(rootless 는 재부팅 시 탈옥 해제 = 트윅 미로드) 후 다시 탈옥 전에 SSH 로 파일 삭제.
