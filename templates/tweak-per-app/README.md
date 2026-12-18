# tweak-per-app — UIKit 앱 주입 트윅 + 앱별 설정 (AltList)

모든 UIKit 프로세스(`Filter Bundles = com.apple.UIKit`)에 주입되지만, `.app` 이고 사용자가 고른 앱에서만 동작.
설정: 전역 프로필 + 앱별 프로필(“Custom profile” 켠 앱만 덮어씀). 예제 동작: 창 tint 색, 애니메이션 0.5배속.

```bash
python3 -I tools/new_project.py tweak-per-app ~/work/MyAppTweak --name MyAppTweak --bundle-id com.me.myapptweak
cd ~/work/MyAppTweak && make package FINALPACKAGE=1
```

## 구성
| 경로 | 내용 |
|---|---|
| `Tweak.x` | `%ctor`: 앱 아니면/SpringBoard 면 즉시 종료 → safe-mode → 설정 로드 → `%init`. `-[UIWindow becomeKeyWindow]` 훅 |
| `prefs/MyAppTweakRootListController.m` | Root 페이지(AltList 런타임 로드) + `MyAppTweakAppProfileController`(앱별 페이지) |
| `prefs/Resources/Root.plist` | Enabled, 앱 선택(`ATLApplicationListMultiSelectionController` → `selectedApps`), 전역 프로필, 앱별 프로필 목록(`DLAppProfileAppListController` + `subcontrollerClass`) |
| `prefs/Resources/AppProfile.plist` | 앱 하나: `useCustomProfile`, tint, slowAnimations → `appProfiles[bundleID]` |
| `devlib/` | jb-paths, prefs-manager, prefs-ui, app-picker, safe-mode |

## AltList 연결 방법 (링크 안 함)
Theos 에 AltList.framework 가 없으므로(`$THEOS/vendor/lib` 확인) 빌드 시 링크하지 않는다.
- `control`: `Depends: com.opa334.altlist` → 기기에 `/var/jb/Library/Frameworks/AltList.framework` 설치됨.
- 설정 번들이 Root.plist 를 읽기 전에 `DLAltListLoad()` 가 `dlopen("@rpath/AltList.framework/AltList")` (번들 rpath 에 `/var/jb/Library/Frameworks` 포함 — `otool -l` 로 확인). 그 뒤 `detail` 클래스 이름이 해석된다.
- AltList 가 없으면 해당 행이 “(AltList not installed)” 비활성 행으로 바뀜 (크래시 없음).
- 대안: AltList 저장소의 `install_to_theos.sh` 로 Theos 에 설치 후 `_EXTRA_FRAMEWORKS = AltList` — Theos 를 수정하므로 이 템플릿은 사용하지 않음.

## 샌드박스 앱에서 설정 읽기 (중요)
App Store 앱은 컨테이너 샌드박스 안이다. DLPreferences 는 `kCFPreferencesNoContainer` SPI 로 `/var/mobile/Library/Preferences` 를 요청하지만, **cfprefsd 가 샌드박스 읽기를 허용해야** 값이 온다 — Cephei(`ws.hbang.common`, CepheiCfprefsd) 설치 시 허용됨(hbang/libcephei `cfprefsd/Tweak.x`), Dopamine 도 유사 훅이 있다는 주석이 있음(미검증). 안 되면 기본값으로 동작하고 로그에 `could not read ... defaults only` 가 남는다. 해결책은 `components/prefs-manager/README.md` “sandbox” 참고. 필요하면 control 에 `ws.hbang.common` 을 Depends 로 추가.

## 안전한 비활성화/제거
1. **Enabled 끄기**: 실행 중인 앱은 즉시 원래 tint/속도로 복귀(실시간), 이후 실행되는 앱에는 훅 자체를 설치하지 않음.
2. **앱 선택 해제**: 해당 앱만 즉시 원래대로.
3. **킬 스위치 파일**: `touch /var/mobile/Library/Preferences/<bundle-id>.disabled` → 이후 실행되는 모든 앱에서 로드 안 함 (앱 샌드박스에서 이 파일을 못 읽으면 무시될 수 있음 — 그때는 1번 사용).
4. **완전 제거**: Sileo/Zebra 제거 또는 `dpkg -r <bundle-id>`, 열려 있던 앱은 강제 종료 후 재실행. 설정 plist 는 남음.
5. **앱이 실행 즉시 종료될 때**: 그 앱 선택 해제 → 안 되면 Enabled 끄기 → 그래도 안 되면 탈옥 앱에서 Tweak Injection 끄고 패키지 제거. (safe-mode 의 크래시 카운터는 앱 샌드박스에서 기록 불가라 앱에서는 자동 차단이 동작하지 않을 수 있음.)

## 테스트 방법 (기기 — 사용자가 직접)
AltList 설치 → 패키지 설치 → Settings › MyAppTweak › Enabled apps 에서 앱 선택 → Global tint 변경 → 그 앱 실행 시 버튼 등 tint 변화 확인 → App profiles 에서 앱별 Custom profile 켜서 다른 색 지정.

빌드 검증: 2026-12-18, Theos 13c2237, iPhoneOS16.5 SDK, Xcode 27.3, arm64+arm64e, rootless — `.deb` 생성 확인. 기기 미검증.
