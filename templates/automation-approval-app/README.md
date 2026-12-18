# automation-approval-app — 사용자 승인 기반 자동화 앱

자동화를 "규칙(rule)"으로 정의하되 **모든 실행에 사용자의 명시적 승인**이 필요한 SwiftUI 앱 템플릿(iOS 16+, Theos, rootless `.deb`).
쉘 실행, private API, 개인 데이터 접근, 백그라운드 실행이 **없다**.

## 생성 / 빌드

```sh
python3 -I tools/new_project.py automation-approval-app ~/dev/MyAuto --name MyAuto --bundle-id com.me.myauto
cd ~/dev/MyAuto && THEOS=~/theos make package FINALPACKAGE=1
```

`TARGET := iphone:clang:latest:16.0` (Swift는 Xcode 내장 SDK 필요 — `swiftui-app` README 참고. 16.0은 App Intents/ShareLink 때문).

## 지원하는 단계(Step)

| Step | 동작 | 앱을 떠나는가 |
|---|---|---|
| `openURL` | URL/앱 URL 스킴 열기 (`UIApplication.open`) | 예 |
| `runShortcut` | `shortcuts://run-shortcut?name=<이름>[&input=text&text=<텍스트>]` | 예 (단축어 앱) |
| `setFlag` | **이 앱 자신의** 설정(`UserDefaults` `flag.<key>`) 켜기/끄기 | 아니오 |
| `copyText` | 텍스트를 클립보드에 **쓰기**(읽지 않음) | 아니오 |

## 안전 불변식 (`Sources/ApprovalCenter.swift`)

1. **승인 없이는 아무것도 실행되지 않는다.** 실행 함수 `approve(_:)`는 승인 시트의 "Run" 버튼에서만 호출된다.
   앱 내 "Run…" 버튼, URL 스킴, App Intent는 모두 **요청을 대기열에 넣을 뿐**이다.
2. **승인 시트는 정확히 무엇이 일어날지**를 순서대로 보여준다: 단계별 설명 + 열릴 URL 원문, 경고(전화/문자/설치/설정 스킴),
   요청 출처(앱 내 탭 / URL 스킴 / Shortcuts). 외부 요청이면 "직접 요청하지 않았다면 취소" 안내.
   시트는 스와이프로 닫을 수 없다(`interactiveDismissDisabled`) — Run 또는 Cancel을 명시적으로 눌러야 한다.
3. **승인 시점의 스냅샷만 실행**: 시트가 떠 있는 동안 규칙이 편집돼도 사용자가 본 내용 그대로 실행.
4. **전역 킬 스위치**(규칙 탭 좌상단 전원 버튼, 설정 탭): 끄면 모든 요청 차단 + 대기 중 요청 취소 + 로그 기록.
   요청 시점과 실행 직전에 두 번 검사한다.
5. **감사 로그**: 요청/승인/거부/차단/단계별 성공·실패를 `Documents/<lower>-audit.jsonl`(JSON Lines, 추가 전용)에 기록.
   ShareLink로 내보내기 가능. 로그 지우기도 새 로그의 첫 줄로 기록된다.
6. **백그라운드 실행 없음**: 타이머, 백그라운드 태스크, 알림 트리거가 없다.
7. **앱을 떠나는 단계는 최대 1개, 반드시 마지막** — 앱이 백그라운드로 간 뒤 나머지 단계가 실행되는 일을 막는다(`Rule.problems`).
8. **URL 정책**(`URLPolicy`): `file:`, `javascript:`, `data:`, `about:` 차단. `tel:`, `sms:`, `facetime:`, `mailto:`,
   `itms-services:`, `prefs:`/`App-prefs:` 등은 허용하되 승인 시트에 경고.
9. 대기열 최대 5개, 같은 규칙 중복 요청 차단(외부 앱이 요청을 폭주시키는 것 방지).

확장할 때 이 불변식을 약화시키지 말 것(예: "항상 허용" 옵션, 자동 승인 타이머, 백그라운드 URL 처리).

## Apple Shortcuts 연동

| 방향 | 방법 | 상태 |
|---|---|---|
| 앱 → 단축어 실행 | `runShortcut` 단계 → `shortcuts://run-shortcut?name=…` | 빌드 확인 |
| 단축어 → 앱에 요청 | 단축어 "URL 열기" 동작: `<lower>://run?rule=<규칙 이름>` → 앱이 열리고 승인 시트 표시 | 빌드 확인 (`CFBundleURLTypes`, `.onOpenURL`) |
| App Intent | `Sources/Intents.swift` `RequestRuleIntent` (`openAppWhenRun = true`, 규칙을 대기열에 넣기만 함) | **컴파일됨, 그러나 Theos 빌드에서는 단축어 앱에 나타나지 않음** |

App Intent 주의: 단축어 앱이 인텐트를 찾으려면 빌드 시 Xcode의 `appintentsmetadataprocessor`가 만든
`Metadata.appintents`가 번들에 있어야 한다. Theos는 이 단계를 실행하지 않으므로 Theos `.deb`에서는 인텐트가 등록되지 않는다.
필요하면 `swiftui-app` README의 "Xcode 27로 빌드" 절차로 빌드할 것(이 경로는 검증하지 않음). 그 전까지는 URL 스킴을 사용.

## 파일

| 파일 | 내용 |
|---|---|
| `Sources/Models.swift` | `Step`, `Rule`(검증), `URLPolicy`, `RunRequest`, `AuditEntry` |
| `Sources/Stores.swift` | `RuleStore`(JSON), `AuditLog`(JSONL 추가 전용), `AppFlags` |
| `Sources/ApprovalCenter.swift` | 대기열, 킬 스위치, 승인/거부, 실행기 (유일한 실행 지점) |
| `Sources/ContentView.swift` | 탭(규칙/감사 로그/설정), 승인 시트 |
| `Sources/RuleEditor.swift` | 규칙 편집(단계 추가/삭제/순서 변경, 문제·경고 표시) |
| `Sources/Intents.swift` | App Intent 스텁 |
| `Resources/Info.plist` | URL 스킴 `<lower>`, `LSApplicationQueriesSchemes: shortcuts`, 단일 윈도우(승인 화면을 한 곳으로) |

## 알려진 한계

- 규칙 편집 시트가 열린 상태에서 외부 요청이 오면 승인 시트가 바로 뜨지 않을 수 있다(SwiftUI 시트 중첩 제약, 미검증). 요청은 대기열과 설정 탭에 남는다.
- 단계 실패 시 롤백하지 않는다(`setFlag`는 이미 적용됨). 실패는 로그에 남는다.
- 기기/시뮬레이터 실행은 테스트하지 않았다. 빌드(`.deb` 생성)만 확인.

## 빌드 검증 / 출처

`template.json` 참고. devlib 원본 코드(MIT). Makefile/Info.plist 구성은 Theos NIC `application_swiftui`(CC0-1.0) 참고.
