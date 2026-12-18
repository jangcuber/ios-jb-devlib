# tweak-springboard — SpringBoard 커스터마이징 스타터

홈 화면/아이콘을 바꾸는 트윅의 출발점. 리스프링 루프를 피하는 패턴을 기본으로 포함 (rootless 기본).

## 사용
```sh
python3 -I tools/new_project.py tweak-springboard ~/dev/MyTweak --name MyTweak --bundle-id com.me.mytweak --author Me
cd ~/dev/MyTweak && make package FINALPACKAGE=1     # THEOS=~/theos
```

## 구성 (`Tweak.x`)
- `%group Icons`: `SBIconView -didMoveToWindow` 에서 `hideLabels` 설정 적용 (`setLabelHidden:` 은 `respondsToSelector` 로 확인 후 호출).
- `%group HomeScreen` + `%hook HomeVC`: iOS 13+ `SBHomeScreenViewController`, iOS 12 `SBIconController` 중 존재하는 클래스를 `%init(HomeScreen, HomeVC = cls)` 로 런타임 바인딩. `homeAlpha` 설정(0.2~1.0 로 clamp).
- `%group iOS16Up` / `%group iOS15`: `DL_IOS_AT_LEAST(16, 0)` 로 하나만 `%init` — 버전별로 다른 클래스/메서드를 훅할 때의 자리.
- 설정 실시간 반영: Darwin 알림 `<bundle-id>/prefs-changed` 수신 시 `CFPreferencesAppSynchronize` 후 다시 읽음 (리스프링 불필요). 기기에서 테스트: `notifyutil -p <bundle-id>/prefs-changed`.
- 설정 키 (도메인 = bundle id): `enabled`(bool), `hideLabels`(bool), `homeAlpha`(number).

## 리스프링 안전 수칙
- `%ctor` 첫 줄 safe-mode, 비공개 클래스/메서드는 모두 런타임 확인, 값은 clamp, 무거운 작업은 `%ctor` 에서 하지 않음.
- 클래스 이름/메서드는 iOS 버전마다 바뀜 → `python3 -I tools/kb.py sym SBIconView` 로 레퍼런스 확인.

## 빌드 확인
Theos 13c2237 + iPhoneOS16.5.sdk 에서 rootless `make package FINALPACKAGE=1` 성공. 기기 실행 미검증 (특히 iOS 15/16 각 group 동작).

## 안전한 비활성화/제거
1. **임시 비활성 (킬 스위치)**: 기기 터미널/SSH 에서 `touch /var/mobile/Library/Preferences/<bundle-id>.disabled` 후 리스프링(`killall -9 SpringBoard` 또는 `sbreload`). 재활성: 파일 삭제 + 리스프링. prefs 의 `enabled` 키를 `false` 로 해도 동일.
2. **크래시 루프 자동 차단**: 같은 프로세스가 20초 안에 3회 연속 종료되면 safe-mode 가 위 `.disabled` 파일을 자동 생성. 원인 수정 후 파일 삭제.
3. **패키지 제거**: `dpkg -r <bundle-id>` (또는 Sileo/Zebra 에서 제거) → 리스프링. 남는 사용자 데이터: `<bundle-id>.plist`, `.disabled`, `*.crashcount`, `/var/mobile/Library/Logs/<Name>/`.
4. **리스프링 루프/부팅 불가 시**: ElleKit/Substitute 의 Safe Mode(크래시 후 자동 진입, 트윅 미로드) 상태에서 1~3 수행. 그래도 안 되면 Dopamine/palera1n 앱에서 "Tweak Injection" 끄고 재탈옥, 또는 재부팅(rootless 는 재부팅 시 탈옥 해제 = 트윅 미로드) 후 다시 탈옥 전에 SSH 로 파일 삭제.
