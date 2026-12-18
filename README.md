# iOS Jailbreak Dev Library (→ Personal Dev Library)

탈옥된 **본인 소유** iPhone/iPad용 앱·트윅을 빠르게 개발하기 위한 로컬 AI 개발 인프라입니다.
링크 모음이 아니라, 실제 오픈소스 소스 코드를 커밋 단위로 보관하고 다음 정보를 검색할 수 있게 인덱싱합니다.

- 기능별 구현 사례: 어느 저장소의 어느 파일·줄·클래스·메서드에서 어떻게 구현했는지
- 훅 지점: 모든 `%hook`, Orion `ClassHook`, `MSHookMessageEx` 등 자동 추출
- 호환성: iOS 버전별 클래스 변경, rootful/rootless/roothide 패키징, arm64e ABI, 의존성
- 재사용 컴포넌트와 빌드 검증된 템플릿
- 라이선스·출처·커밋 정보와 검증 수준(주장 / 커뮤니티 / 정적 분석 / 소스 분석 / 빌드 / 실기기)

나중에 Android, macOS, Windows, Linux, 브라우저 확장을 포괄하는 **Personal Dev Library**로 통합할 수 있게
범용 코어(`tools/devlib`)와 플랫폼 플러그인(`tools/platforms/<p>`)을 분리했습니다.

## 빠른 시작
```bash
python3 -I tools/kb.py search "볼륨 버튼 길게 눌러 앱 실행" --scheme rootless --reusable
python3 -I tools/kb.py sym SBVolumeHardwareButton
python3 -I tools/kb.py show <FEATURE-ID>
python3 -I tools/new_project.py --list
python3 -I tools/new_project.py tweak-logos-rootless projects/MyTweak --name MyTweak
cd projects/MyTweak && THEOS=~/theos make package FINALPACKAGE=1
```
Claude Code에서는 `/ios-search`, `/ios-build`, `/ios-analyze`, `/ios-update`, `/ios-port`,
`/ios-compatibility`, `/ios-combine`, `/ios-review`를 사용합니다.

## 문서
| 파일 | 내용 |
|---|---|
| [CLAUDE.md](CLAUDE.md) | 에이전트 작업 규칙 및 명령 |
| [INDEX.md](INDEX.md) | 카테고리별 진입점(자동 생성) |
| [SOURCES.md](SOURCES.md) | 분석한 저장소·라이선스·커밋(자동 생성) |
| [COMPATIBILITY.md](COMPATIBILITY.md) | iOS·탈옥 환경 호환성 개요 |
| [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) | 컴포넌트·템플릿의 외부 코드 출처 |
| [TEST_REPORT.md](TEST_REPORT.md) | 빌드·검색 품질 평가 결과 |
| [PROGRESS.md](PROGRESS.md) · [TODO.md](TODO.md) · [ROADMAP.md](ROADMAP.md) | 진행 기록·할 일·계획 |
| [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) · [docs/DATA_FORMAT.md](docs/DATA_FORMAT.md) · [docs/DB_SCHEMA.md](docs/DB_SCHEMA.md) | 구조·데이터 형식·DB 스키마 |

## 요구 사항
Python 3.10+(표준 라이브러리만 사용), `git`, `gh`(GitHub 로그인, 수집용), `ripgrep`, Theos(`~/theos`), Xcode.
외부 유료 API는 쓰지 않습니다.

## 안전 원칙
**정책 (2026-12-18 사용자 요청으로 완화):**
- **완전 제외** (제3자에게 피해): 불법 복제·유료/프리미엄 기능 해제·IPA 재배포, 사기 방지·앱 무결성(App Attest)·은행 앱 보안 우회, 다른 사람의 개인정보 침해(삭제된 메시지 보관, 몰래 보기, 캡처 알림 우회, 콘텐츠 다운로드), 악성코드·암호 무차별 대입·괴롭힘, 온라인 게임 치트, DRM 녹음, 기기 식별 정보 위장.
- **제한 참고 자료** (수집하되 `[RESTRICTED: …]` 표시, 참고용): 공개 탈옥 익스플로잇·도구, 탈옥 감지 숨기기, SSL 피닝 우회, 광고 차단, 내 기기 위치 위장, 확인 창 건너뛰기. 스크립트·바이너리는 실행하지 않고 읽기만 합니다.
외부 저장소의 스크립트나 바이너리는 실행하지 않습니다. 기기 설치, Respring, 재부팅은 사용자 승인 후에만 합니다.

## 라이선스
이 저장소의 도구(`tools/`), 템플릿(`templates/`), 컴포넌트(`components/`), 문서와 분석 기록은 [MIT 라이선스](LICENSE)를 따릅니다.
단, 목록에 인용된 다른 프로젝트의 이름·설명·패키지 정보는 각 원저작자의 것이며, 분석한 외부 저장소의 코드는 이 저장소에 포함되어 있지 않습니다.
외부 코드를 가져다 쓸 때는 각 기록의 `license` / `reuse` 값과 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)를 따르세요.
