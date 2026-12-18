# prefs-ui — 설정 화면 생성 (PSListController + Root.plist 패턴)

`src/DLPrefsListController.h/.m`, `src/DLRespring.h/.m` · MIT · 필요: prefs-manager, Preferences.framework(private), (선택) jb-paths.
**환경설정 번들 전용** — SpringBoard/앱 트윅에 넣지 말 것 (Preferences.framework 를 끌어옴).

```objc
@interface MyRootListController : DLPrefsListController @end   // Info.plist NSPrincipalClass
@implementation MyRootListController @end                      // Root.plist 자동 로드
```

## 제공 기능
- `readPreferenceValue:` / `setPreferenceValue:specifier:` → DLPreferences(cfprefsd, user mobile). 저장 시 `"<defaults>/ReloadPrefs"` 자동 post, 스펙의 `PostNotification` 이 있으면 추가 post.
- 버튼 액션 (Root.plist `action`): `respring:` (확인 알림 후 리스프링), `resetToDefaults:` (확인 후 도메인의 모든 키 삭제 → reloadSpecifiers), `openURL:` (스펙 `url`). 콜론 없는 `respring`/`resetToDefaults` 도 받음.
- `DLRespring()`: ① `FBSSystemService -sendActions:` + `SBSRelaunchAction("RestartRenderServer", FadeToBlack)` (Cephei `HBRespringController.m` 메커니즘 재구현, private) ② `<jbroot>/usr/bin/sbreload` ③ `killall -9 SpringBoard`.

## Root.plist 패턴 (templates/tweak-with-prefs/files/prefs/Resources/Root.plist 에 전부 있음)
| 패턴 | cell | 핵심 키 |
|---|---|---|
| 그룹 + 하단 설명 | PSGroupCell | `label`, `footerText` |
| 스위치 | PSSwitchCell | `defaults`, `key`, `default` |
| 슬라이더 | PSSliderCell | `min`, `max`, `default`, `showValue` |
| 목록 선택 | PSLinkListCell + `detail` PSListItemsController | `validTitles`, `validValues` |
| 텍스트 입력 | PSEditTextCell | `placeholder`, `autoCaps`, `noAutoCorrect` |
| 리스프링 | PSButtonCell | `action` = `respring:` |
| 초기화 | PSButtonCell | `action` = `resetToDefaults:`, `defaults` |

주의: 여러 트윅이 devlib 를 각각 정적 포함하면 Preferences.app 안에 같은 ObjC 클래스가 중복 등록된다. 템플릿 Makefile 은 `-DDLPrefsListController=<Name>DLPrefsListController` 로 프로젝트별 접두사를 붙인다.

## English
PSListController base: Root.plist loading, cfprefsd-backed get/set with automatic reload
notification, confirmed respring (FBSSystemService/SBSRelaunchAction → sbreload → killall) and
reset-to-defaults. Preference-bundle only. Build-verified inside tweak-with-prefs / tweak-per-app (not device-tested).
