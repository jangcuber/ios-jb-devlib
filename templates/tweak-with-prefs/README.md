# tweak-with-prefs — rootless Logos 트윅 + 설정 번들

SpringBoard 트윅 하나 + Settings 앱 설정 페이지(PreferenceLoader). 설정은 저장 즉시 트윅에 반영(Darwin 알림).
기반: Theos NIC `iphone/tweak_with_simple_preferences` + `iphone/preference_bundle` (CC0) 구조를 한 Makefile 로 합침.

```bash
python3 -I tools/new_project.py tweak-with-prefs ~/work/MyTweak --name MyTweak --bundle-id com.me.mytweak --author Me
cd ~/work/MyTweak && make package FINALPACKAGE=1        # THEOS 환경변수 필요
```

## 구성
| 경로 | 내용 |
|---|---|
| `Tweak.x` | `-[SpringBoard applicationDidFinishLaunching:]` 훅 — 설정에 따라 시작 인사 알림 (예제 동작) |
| `MyTweak.plist` | 필터 `com.apple.springboard` |
| `prefs/MyTweakRootListController.*` | `DLPrefsListController` 상속 (Root.plist 로드, 저장+리로드 알림, 리스프링/초기화) |
| `prefs/Resources/Root.plist` | 스위치·텍스트·슬라이더·목록선택·그룹 footer·리스프링·초기화 패턴 |
| `layout/Library/PreferenceLoader/Preferences/MyTweak.plist` | Settings 진입 항목 |
| `devlib/` | 컴포넌트 사본: jb-paths, prefs-manager, prefs-ui, safe-mode |

- 설정 도메인 = `--bundle-id` (`/var/mobile/Library/Preferences/<bundle-id>.plist`, rootless 도 같은 경로).
- 트윅 기본값(`DefaultPrefs()`)과 Root.plist `default` 를 같게 유지할 것.
- 설치 결과(rootless): `/var/jb/Library/MobileSubstrate/DynamicLibraries/MyTweak.dylib`, `/var/jb/Library/PreferenceBundles/MyTweakPrefs.bundle`, `/var/jb/Library/PreferenceLoader/Preferences/MyTweak.plist`.
- devlib ObjC 클래스는 `-D<클래스>=<Name><클래스>` 로 프로젝트별 접두사가 붙는다(여러 devlib 트윅 공존용).
- rootful 빌드: `make package THEOS_PACKAGE_SCHEME=` (rootful 은 iOS 14 이하 SDK/타깃 조정 필요, 미검증).

## 안전한 비활성화/제거
1. **설정에서 끄기**: Settings › MyTweak › Enabled 끄기 → 즉시 동작 중지. 이 상태로 리스프링하면 훅 자체를 설치하지 않음(safe-mode). 다시 켜면 리스프링 필요.
2. **킬 스위치 파일**: `touch /var/mobile/Library/Preferences/<bundle-id>.disabled` → 리스프링 시 로드 안 함. 삭제 후 리스프링으로 복구.
3. **크래시 루프 가드**: SpringBoard 가 트윅 로드 후 20초 안에 3회 연속 종료되면 자동으로 `.disabled` 생성 (safe-mode 컴포넌트).
4. **완전 제거**: Sileo/Zebra 에서 제거 또는 `dpkg -r <bundle-id>` 후 리스프링. 남는 파일: `<bundle-id>.plist` (설정), `.disabled`/카운터 파일 — 필요하면 수동 삭제.
5. **리스프링 루프 시**: ElleKit Safe Mode(볼륨업 누른 채 리스프링 시 진입) 또는 탈옥 앱에서 Tweak Injection 끄기 → 패키지 제거. rootless 는 재부팅하면 탈옥이 풀리므로 재부팅 후 재탈옥 전에 정리 가능.

## 테스트 방법 (기기 — 사용자가 직접)
설치 → Settings › MyTweak 에서 Show greeting 켜기 → Respring 버튼(확인 알림) → 인사 알림 표시. 로그: `log stream --predicate 'eventMessage CONTAINS "[MyTweak]"'` (macOS Console 로 기기 연결).

빌드 검증: 2026-12-18, Theos 13c2237, iPhoneOS16.5 SDK, Xcode 27.3, arm64+arm64e, rootless — `.deb` 생성 확인 (기기 미검증).
