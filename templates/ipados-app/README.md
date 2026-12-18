# ipados-app — iPadOS 최적화 SwiftUI 앱

iPadOS 16+용 SwiftUI 앱 템플릿(Theos, rootless `.deb`). iPhone에서도 그대로 빌드·실행된다(사이드바가 스택으로 접힘).
예제 데이터는 "스니펫 라이브러리"(제목/본문/태그/즐겨찾기, JSON 저장).

## 생성 / 빌드

```sh
python3 -I tools/new_project.py ipados-app ~/dev/MyPad --name MyPad --bundle-id com.me.mypad
cd ~/dev/MyPad && THEOS=~/theos make package FINALPACKAGE=1
```

`TARGET := iphone:clang:latest:16.0` — Swift 앱은 Xcode 내장 SDK가 필요하다(16.5 SDK + Swift 6.4는 실패, `swiftui-app` README 참고).
배포 타깃 16.0은 `NavigationSplitView`, `WindowGroup(for:)`, `openWindow`, `focusedSceneValue`, `ViewThatFits` 때문.

## iPad 기능 체크리스트

| 기능 | 구현 위치 | 메모 |
|---|---|---|
| 여러 윈도우(씬) | `Info.plist` `UIApplicationSceneManifest/UIApplicationSupportsMultipleScenes = true` | SwiftUI 라이프사이클이라 씬 델리게이트 설정 불필요 |
| 보조 윈도우 타입 | `WindowGroup("Snippet", id: "snippet", for: Snippet.ID.self)` + `openWindow(id:value:)` | 행 컨텍스트 메뉴 "Open in New Window", ⌥⌘N. `supportsMultipleWindows`가 false면(iPhone) 메뉴 숨김 |
| 윈도우 간 데이터 공유 | `App`의 `@StateObject SnippetLibrary`를 모든 씬에 `environmentObject`로 주입 | 선택 상태는 씬별 `@State` |
| 사이드바 | 3열 `NavigationSplitView` (필터 → 목록 → 상세) | compact 폭에서 자동으로 스택 |
| 키보드 단축키 | `.commands { LibraryCommands }` + `.keyboardShortcut` | ⌘N 새 스니펫, ⌥⌘N 새 윈도우로 열기, ⌘D 즐겨찾기, ⌘⌫ 삭제, ⌘F 검색(`.searchable`). ⌘ 길게 누르면 목록 표시 |
| 포커스된 윈도우 기준 명령 | `focusedSceneValue(\.selectedSnippet, …)` + `@FocusedValue` | 메뉴 명령이 현재 앞에 있는 윈도우의 선택을 대상으로 동작 |
| 포인터 | `.hoverEffect(.highlight)`, 툴바 버튼 `.hoverEffect()`, `.contextMenu`(우클릭) | `UIApplicationSupportsIndirectInputEvents = true` |
| Stage Manager / Split View 리사이즈 | 고정 프레임 없음, `ViewThatFits`, `horizontalSizeClass` 분기, `UIRequiresFullScreen = false`, iPad 4방향 모두 지원 | 4방향 + 런치 스크린(`UILaunchScreen`)이 멀티태스킹 요건 |

## 확장 아이디어

- 윈도우 상태 복원: 선택값을 `@SceneStorage("selection")`(String/UUID 문자열)로 바꾸면 재실행 시 윈도우별 복원.
- 드래그 앤 드롭: 행에 `.draggable`/`.dropDestination`(iOS 16+), 윈도우 간 이동.
- 외부 디스플레이: iPadOS 16.1+ Stage Manager는 외부 화면에도 같은 씬을 띄운다 — 추가 코드 불필요.
- 메뉴 막대: iPadOS 26+는 화면 상단 메뉴 막대에 `.commands`가 그대로 나타난다(기존 버전은 ⌘ 길게 누르기 오버레이).

## 빌드 검증

`template.json` 참고: Theos `latest`(iPhoneOS27.3.sdk), Swift 6.4.4, arm64, rootless → `.deb` 생성.
**iPad/iPhone 실기기·시뮬레이터 실행은 하지 않았다** — 멀티 윈도우/단축키 동작은 코드 리뷰 수준(source_analysis).

## 출처 / 라이선스

devlib 원본 코드(MIT). Makefile/Info.plist 구성은 Theos NIC `application_swiftui`(CC0-1.0) 참고.
