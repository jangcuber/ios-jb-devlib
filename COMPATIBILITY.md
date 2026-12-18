# iOS 탈옥 트윅 호환성 DB 개요

이 문서는 `compatibility/ios/*.json`에 있는 호환성 레코드를 사람이 읽기 쉽게 정리한 안내서다.
원본 데이터는 JSON 파일이며, 검색은 `python3 -I tools/kb.py search "<질문>"`으로 한다 (인덱스 재생성: `kb.py index`).
레코드 형식은 [docs/DATA_FORMAT.md](docs/DATA_FORMAT.md)를 따른다.

## 파일 목록

| 파일 | 주제 | 레코드 수 | 내용 |
|---|---|---:|---|
| [springboard_classes.json](compatibility/ios/springboard_classes.json) | class_change / api_change | 56 | SpringBoard·UIKit 클래스와 메서드의 iOS 버전별 변경 (상태바, 잠금화면, 알림, 제어센터, 홈 화면, 독, 앱 전환기, 볼륨, Dynamic Island 등) |
| [packaging.json](compatibility/ios/packaging.json) | packaging | 16 | rootful / rootless / roothide 패키지 방식, Theos 설정, libroot, 경로, Architecture 값, 변환 도구 |
| [abi_toolchain.json](compatibility/ios/abi_toolchain.json) | abi / toolchain | 13 | arm64e 구·신 ABI, oldabi, 빌드 호스트, 기본 ARCHS, CF 버전 표, 서명, Swift/Orion, 후킹 라이브러리 |
| [frameworks.json](compatibility/ios/frameworks.json) | framework | 15 | 비공개 프레임워크의 등장/이동 (UIKitCore, SpringBoardHome, CoverSheet, SystemStatusUI, PaperBoardUI 등) |
| [dependencies.json](compatibility/ios/dependencies.json) | dependency | 12 | Cephei, AltList, AppList, Activator, CCSupport, PreferenceLoader, libroot, mobilesubstrate, firmware 가상 패키지 |
| [porting_cases.json](compatibility/ios/porting_cases.json) | porting_case | 15 | 실제 포팅 사례 (Cylinder Reborn, PullOver Pro, SixLS, Cephei 2.0, Triggr, MacStatusBarAndDock 등) |
| [jailbreak_envs.json](compatibility/ios/jailbreak_envs.json) | jailbreak_env | 18 | 탈옥 도구별 지원 iOS 범위, 패키지 방식, 후킹 라이브러리 |
| **합계** | | **145** | |

## 근거 수준 (evidence)

레코드마다 근거 수준이 하나씩 붙어 있으며 서로 섞지 않는다. 모르는 값은 `null`로 둔다.

| 값 | 의미 | 이 DB에서 |
|---|---|---:|
| `source_analysis` | 공개 소스·헤더 덤프를 직접 읽고 확인 (`owner/repo@commit:path:line`) | 109 |
| `developer_claim` | 개발자 README·문서·주석의 주장 (직접 검증 안 함) | 30 |
| `community_report` | 언론·커뮤니티 보고, 또는 출처끼리 엇갈리는 내용 | 6 |
| `static_analysis` | 바이너리 정적 분석 | 0 |
| `build_verified` | 이 라이브러리에서 실제 빌드 성공 | 0 |
| `device_test` | 이 라이브러리 사용자가 기기에서 직접 확인 | 0 |

주의: `source_analysis`는 "코드가 이 버전을 이렇게 다룬다"는 뜻이지 기기에서 확인했다는 뜻이 아니다.
`versions.from`은 대부분 "이 버전부터 쓰는 코드가 있다"는 근거이고, 정확한 도입 버전은 `details`에 따로 적었다.

## iOS 버전별 주요 호환성 변경

| iOS | 변경 | 레코드 |
|---|---|---|
| 11 | 모듈식 제어센터 (ControlCenterUIKit, CCUI*) 도입 | IOS-CLASS-CC-001, IOS-FW-CC-006 |
| 12 | UIKit 구현이 UIKitCore.framework로 이동 | IOS-FW-UIKITCORE-001 |
| 12.2 | Swift 런타임 내장 (이전 버전은 org.swift.libswift 필요) | IOS-TOOLCHAIN-SWIFT-009 |
| 13 | 잠금화면 SBDashBoard* → CS* (CoverSheet), `lockScreenViewController` → `coverSheetViewController` | IOS-CLASS-LOCK-001 ~ 011, IOS-FW-COVERSHEET-003 |
| 13 | 홈 화면 코드가 SpringBoardHome.framework로 이동, `maxIcons` → `maximumIconCount`, `generateIconImageWithInfo:` | IOS-FW-SBHOME-002, IOS-API-ICON-002/003 |
| 13 | 알림 목록 NCNotificationStructuredListViewController, VolumeControl → SBVolumeControl, 볼륨 HUD 교체 | IOS-CLASS-NOTIF-001, IOS-CLASS-VOLUME-001/002 |
| 14 | arm64e ABI 변경 (Xcode 12 / clang 12). 새 툴체인 arm64e는 iOS 12·13에서 로드 안 됨 | IOS-ABI-ARM64E-001 |
| 14 | App Library, 홈 화면 위젯, 앱 전환기 삭제 API 변경 | IOS-CLASS-ICON-006, IOS-API-ICON-007, IOS-API-SWITCHER-003 |
| 14.5 | 구 ABI arm64e 트윅 로드가 깨짐 (탈옥 쪽 oldabi 보정 필요) | IOS-ABI-OLDABI-002 |
| 15 | rootless 시대: `/var/jb`, Architecture `iphoneos-arm64`, ElleKit, Cephei 2.0은 rootless 전용 | IOS-PKG-ROOTLESS-002, IOS-DEP-CEPHEI-001, IOS-JB-DOPAMINE1-009 |
| 15 | roothide 등장 (무작위 jbroot, `iphoneos-arm64e`) | IOS-PKG-ROOTHIDE-006, IOS-JB-ROOTHIDE-013 |
| 15 | 저전력 모드 `_PMLowPowerMode`, `_returnToHomescreenWithCompletion:` 제거 | IOS-FW-LOWPOWER-013, IOS-API-SB-001 |
| 16 | 배경화면 SBF* → PBUI* (PaperBoardUI), 잠금화면 꾸미기 (PosterKit), 날짜 부제 CSProminentSubtitleDateView | IOS-CLASS-WALLPAPER-001, IOS-FW-PAPERBOARD-005, IOS-CLASS-LOCK-011 |
| 16 | 알림 아래쪽부터 배치, Dynamic Island (SBSystemAperture*), 오버레이 창에 windowScene 필요, `prefs:` URL 불가 | IOS-API-NOTIF-003, IOS-CLASS-APERTURE-001, IOS-API-SCENE-006, IOS-API-SB-003 |
| 16 / 17 | 앱 전환기 모델 SBMainSwitcherControllerCoordinator (출처마다 16 또는 17로 다름) | IOS-CLASS-SWITCHER-002, IOS-PORT-TRIGGR-009 |
| 17 | SpringBoard 상태바가 SystemStatusUI.framework (STUIStatusBar*)로 이동 | IOS-CLASS-STATUSBAR-002/004, IOS-FW-SYSSTATUSUI-004 |
| 17 | `iconImageWithInfo:`, SBRingerControl 메서드 변경 | IOS-API-ICON-003, IOS-API-RINGER-001 |
| 18 | 알림 아이콘 뷰 구조 변경, SpringBoard가 탈옥 sh 실행을 거부할 수 있음 | IOS-API-NOTIF-004, IOS-API-SB-004 |
| 26 | Orion 런타임 orion14 패키지 상한이 `firmware (<< 26.0)` | IOS-TOOLCHAIN-SWIFT-009 |

## 포팅 체크리스트 (rootful → rootless/roothide)

1. `THEOS_PACKAGE_SCHEME=rootless` (roothide는 roothide/theos + `=roothide`), `TARGET iphone:clang:16.5:15.0`. 스킴 바꿀 때 `make clean` — IOS-PKG-ROOTLESS-002, IOS-PORT-PALETTE-011
2. 하드코딩된 탈옥 경로를 `ROOT_PATH_NS()` / `JBROOT_PATH_NSSTRING()` / `jbroot()`로 감싸기 — IOS-PKG-ROOTLESS-004, IOS-PKG-LIBROOT-005
3. 신 ABI로 다시 빌드 (oldabi 의존 없애기) — IOS-ABI-ARM64E-001, IOS-PORT-RECOMPILE-007
4. 의존성 교체: Cephei 2.0, AppList → AltList — IOS-DEP-CEPHEI-001, IOS-DEP-ALTLIST-003
5. 없는 클래스는 `objc_getClass` 확인 후 `%init` — IOS-TOOLCHAIN-RUNTIME-007
6. 소스가 없으면 변환 도구 (rootless-patcher 등), 단 완전하지 않음 — IOS-PKG-CONVERT-012/013

## 아직 확인하지 못한 것 (요약)

- SBDashBoard 도입 버전 (iOS 10?), SBFluidSwitcher 도입 (iOS 11?), SBHIconManager 도입 버전, SpringBoard.framework 분리 시점
- Dynamic Island 클래스가 16.0부터인지 16.1부터인지, 액션 버튼 관련 클래스
- CCSupport의 iOS 17/18 지원, Activator의 rootless 지원, rootless PreferenceLoader 제작자와 버전
- XinaA15 부트스트랩/후킹 라이브러리, roothide 환경의 후킹 라이브러리
- theapplewiki.com은 자동 접근 차단(403)으로 참조하지 못함

빌드 또는 기기에서 확인되면 해당 레코드의 근거 수준을 새 레코드로 추가하거나 `build_verified` / `device_test` 근거를 별도 출처로 남긴다 (근거 수준을 합치지 않는다).
