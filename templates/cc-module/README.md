# cc-module — 제어 센터 토글 모듈 (CCSupport)

제어 센터 1×1 토글. 누르면 설정 값 `enabled`(도메인 = bundle id)를 뒤집고 Darwin 알림 두 개를 보낸다:
`<bundle-id>/ReloadPrefs` (prefs-manager 규칙) 와 `<bundle-id>/toggled` (notify state 1=켜짐/0=꺼짐).
기반: Theos NIC `iphone/control_center_module-11up` (CC0), 비-CAML 아이콘 방식.

```bash
python3 -I tools/new_project.py cc-module ~/work/MyToggle --name MyToggle --bundle-id com.me.mytoggle
cd ~/work/MyToggle && make package FINALPACKAGE=1
```

## 서드파티 CC 모듈은 CCSupport 가 필요
iOS 는 `/System/Library/ControlCenter/Bundles` 의 Apple 모듈만 로드한다. **CCSupport** (opa334/CCSupport, MIT) 가 SpringBoard·Preferences 에 주입(`CCSupport.plist` 필터)되어 `<jbroot>/Library/ControlCenter/Bundles` 의 번들을 추가로 로드한다 (`Defines.h: CCSupportModulesPath = JBROOT_PATH_NSSTRING(@"/Library/ControlCenter/Bundles")`). 그래서:
- `control`: `Depends: com.opa334.ccsupport`
- 설치 경로: `/Library/ControlCenter/Bundles/MyToggle.bundle` (rootless → `/var/jb/...`)
- `Resources/Info.plist`: `NSPrincipalClass` = 모듈 클래스, `CCSModuleSize`(Portrait/Landscape Width·Height), `CCSGetModuleSizeAtRuntime` — CCSupport 전용 키 (위키: https://github.com/opa334/CCSupport/wiki)
- 설치 후 Settings › Control Center 에서 모듈 추가.
- CCSupport 는 모듈 구성을 별도 파일(`ModuleConfiguration_CCSupport.plist`)에 저장해 CCSupport 가 없을 때 기본 구성이 깨지지 않게 한다.

## 다른 트윅에서 토글 받기
```objc
DLDarwinObserve("com.me.mytoggle/toggled", ^(NSString *n, uint64_t on) { /* on == 1 */ });
// 또는 prefs-manager:
[[DLPreferences preferencesForDomain:@"com.me.mytoggle"] addChangeObserver:^{ ... }];
```
아이콘: `Resources/icon*.png` (흰색 글리프, @2x 높이 48px / @3x 72px 권장 — `CCUIToggleModule.h` 주석).

## 안전한 비활성화/제거
1. **모듈 숨기기**: Settings › Control Center 에서 모듈 제거 → 로드되지 않음 (CCSupport 는 화면에 있는 모듈만 인스턴스화).
2. **완전 제거**: Sileo/Zebra 제거 또는 `dpkg -r <bundle-id>` 후 리스프링. 설정 plist 는 남음.
3. **SpringBoard 크래시 시**: CC 를 열 때만 모듈이 생성되므로 CC 를 열지 말고 패키지 제거 → 리스프링. 리스프링 루프면 ElleKit Safe Mode / 탈옥 앱 Tweak Injection 끄기 후 제거.

빌드 검증: 2026-12-18, Theos 13c2237, iPhoneOS16.5 SDK, Xcode 27.3, arm64+arm64e, rootless — `.deb` 생성 확인 (기기 미검증, CCSupport 동작 미검증).
