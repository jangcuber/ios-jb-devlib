# app-picker — 앱 선택 화면 + 앱별 프로필

| 파일 | 위치 | 용도 |
|---|---|---|
| `src/DLAppProfiles.h/.m` | 트윅(앱 주입) | 프로필 조회 (Foundation 만) |
| `src/prefs/DLAltListSupport.h/.m` | 설정 번들 | AltList 런타임 로드, 미설치 시 안전 처리, "Custom" 미리보기 컨트롤러 |
| `src/prefs/DLAppProfileListController.h/.m` | 설정 번들 | 앱 하나의 설정 페이지 (AppProfile.plist) |

필요: prefs-manager. 설정 번들 쪽은 Preferences.framework + 기기의 AltList(`com.opa334.altlist`, MIT).

## 저장 구조 (도메인 하나)
```
enabled        BOOL                  전체 on/off
<key>          값                    전역 프로필
selectedApps   [bundleID]            ATLApplicationListMultiSelectionController (defaultApplicationSwitchValue=NO → 허용 목록)
appProfiles    {bundleID: {useCustomProfile: BOOL, <key>: 값}}
```
조회: `appProfiles[앱][key]`(useCustomProfile 일 때만) → 전역 `key` → defaults.

```objc
// 트윅 (앱 안)
DLAppProfileStore *s = [[DLAppProfileStore alloc] initWithPreferences:prefs.storedValues defaults:defaults];
NSString *bid = [DLAppProfileStore currentBundleIdentifier];            // NSBundle.mainBundle
if (![s isAppSelected:bid listKey:DLSelectedAppsKey defaultSwitchValue:NO]) return;
double speed = [s doubleForKey:@"speed" bundleIdentifier:bid default:1.0];
```

## AltList 를 링크하지 않는 이유와 방법
Theos 에는 AltList.framework 가 없다(`$THEOS/vendor/lib` 에 Cephei·Orion·CydiaSubstrate 는 있으나 AltList 없음). AltList 의 `install_to_theos.sh` 로 Theos 를 수정하는 대신:
1. `control` 에 `Depends: com.opa334.altlist`
2. 루트 컨트롤러 `-specifiers` 에서 Root.plist 로드 **전에** `DLAltListLoad()` — `dlopen("@rpath/AltList.framework/AltList")` (Theos rootless 가 `-rpath /var/jb/Library/Frameworks`, `@loader_path/.jbroot/Library/Frameworks` 를 넣음; 빌드된 번들에서 `otool -l` 로 확인) → jbroot 경로 → `/Library/Frameworks`.
3. `detail` 클래스 이름(ATLApplicationListMultiSelectionController 등)이 `NSClassFromString` 으로 해석됨. 미설치면 `DLAltListSanitizeSpecifiers()` 가 `requiresAltList=YES` 행을 비활성 안내 행으로 바꿔 크래시를 막음.
4. 앱별 페이지는 `ATLApplicationListSubcontroller` 를 상속하지 않고 스펙의 `applicationIdentifier` 를 직접 읽는 `DLAppProfileListController` (링크 불필요). "Custom" 미리보기는 `DLAltListRegisterProfileListController()` 가 런타임에 `ATLApplicationListSubcontrollerController` 서브클래스를 만들어 제공.

Root.plist 예: `templates/tweak-per-app/files/prefs/Resources/Root.plist`, `AppProfile.plist`.

## English
Per-app profile store (bundle id → overrides, fallback to global) usable in app-injected tweaks, plus
preference-bundle helpers that use AltList without linking it (runtime dlopen, graceful degradation,
runtime subclass for preview strings). Build-verified in tweak-per-app; DLAppProfiles also in common-library. Not device-tested.
