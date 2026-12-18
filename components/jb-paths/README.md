# jb-paths — 탈옥 경로 처리 (rootful / rootless / roothide)

`src/DLPaths.h` (header-only). 템플릿 Makefile 이 `-Idevlib/jb-paths` 를 추가하므로 `#import "DLPaths.h"` 로 사용.

## 스킴 차이 (Scheme differences)

| scheme | 패키지 arch | 탈옥 파일 위치 | 예: 트윅 dylib |
|---|---|---|---|
| rootful | `iphoneos-arm` | `/` (시스템 파티션에 직접) | `/Library/MobileSubstrate/DynamicLibraries/X.dylib` |
| rootless | `iphoneos-arm64` | `/var/jb` (고정 prefix, Dopamine/palera1n) | `/var/jb/Library/MobileSubstrate/DynamicLibraries/X.dylib` |
| roothide | `iphoneos-arm64e` | 무작위 경로 `/var/containers/Bundle/Application/.jbroot-XXXX` | `jbroot("/Library/...")` 로만 알 수 있음 |

- **rootless**: Theos 가 `-DTHEOS_PACKAGE_INSTALL_PREFIX="/var/jb"` 를 넘기므로 컴파일 타임에 결정. 실제 `/var/mobile` 은 jbroot 밖이지만 쓰기 가능하고 cfprefsd 가 그대로 사용 → prefs/로그/Application Support 는 실제 `/var/mobile/...` 를 사용 (`DLMobilePath`).
- **roothide**: 경로가 기기마다 다르므로 하드코딩 금지. roothide/theos 로 빌드해야 `<roothide.h>` 의 `jbroot()` 사용 가능. `/var/mobile` 하위 사용자 데이터도 jbroot 안으로 리다이렉트됨 → `DLMobilePath` 가 `jbroot()` 로 감쌈. 빌드 시 `-DDL_SCHEME_ROOTHIDE=1` 필요 (tweak-roothide 템플릿이 설정).
- **rootful**: prefix 없음 (`@""`).
- Theos 밖에서 빌드하면 런타임에 `/var/jb` 존재 여부로 판단.
- 샌드박스 프로세스(App Store 앱)는 `/var/mobile/Library/Preferences` 등에 접근 못 할 수 있음 → 쓰기 실패를 정상 경로로 처리할 것.

## API (English)
`DLPackageScheme()`, `DLJBRootPrefix()`, `DLJBPath(@"/Library/...")`, `DLJBPathC(path, buf, len)`,
`DLMobilePath(@"/var/mobile/...")`, `DLPrefsPlistPath(bundleID)`, `DLAppSupportPath(name)`, `DLLogsPath(name)`, `DLEnsureDirectory(dir)`.
Use `DLJBPath` for files your package installs; `DLMobilePath` for user data. Theos' own `<rootless.h>` (`ROOT_PATH_NS`) / libroot (`JBROOT_PATH_NSSTRING`) are alternatives; this header avoids hard-wiring either.
