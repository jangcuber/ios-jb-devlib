# INDEX — generated 2026-12-18

Start here: `python3 -I tools/kb.py search "<요청>"` or the `/ios-search` skill.

## Totals

- projects (analysed): **628**
- core projects: **37**
- candidates (metadata only): **4271**
- feature records: **517**
- hook methods indexed: **13581**
- hooked classes: **3408**
- SDK header classes: **59898**
- compatibility records: **145**
- components: **13**
- templates: **15**

## By category

### SpringBoard 일반 / SpringBoard general (`springboard`) — 5 features
- `IOS-ACTIONS-PULLOVER-AUTOCLOSE-004` 홈 이동/제어센터/알림센터/잠금 시 오버레이 자동 닫기 (SpringBoard 전환 훅) — Jond-ie/pulloverpro (source_analysis, reuse=adapt)
- `IOS-SB-CARPLAYCAST-DASHAPPS-001` 모든 앱을 CarPlay 대시보드에 표시 (가짜 CarPlay 선언) — EthanArbuckle/carplay-cast (source_analysis, reuse=full)
- `IOS-SB-MILKYWAY-PASSWINDOW-001` 터치를 통과시키는 SpringBoard 오버레이 윈도우 — 34306/MilkyWayReborn (source_analysis, reuse=reference-only)
- `IOS-SPRINGBOARD-PULLOVER-OVERLAYWINDOW-002` SpringBoard 상주 오버레이 창 (씬 부착, 터치 통과, 잠금 상태에 따라 표시) — Jond-ie/pulloverpro (source_analysis, reuse=adapt)
- `IOS-SPRINGBOARD-RESPRINGPROGRESS-BAR-001` 리스프링 중 애플 로고 아래 진행률 막대 표시 (backboardd PUIProgressWindow + CFMessagePort) — EthanArbuckle/RespringProgress (source_analysis, reuse=reference-only)
- projects: EthanArbuckle/carplay-cast, GoldenAppleGuy/confirmrotate-reborn, witchan/ios-mcp, akemin-dayo/simject, theos/headers, peterhajas/MobileNotifier, khanhduytran0/TrollPad, XXTouchNG/XXTouchNG, joncardasis/To-The-Apples-Core, sourcelocation/cardculator

### 홈 화면/아이콘 / Home screen & icons (`homescreen`) — 29 features
- `IOS-HOME-MILKYWAY-SHORTCUT-001` 앱 아이콘 길게 누르기 메뉴에 사용자 항목 추가 + 앱을 suspended 상태로 실행 — 34306/MilkyWayReborn (source_analysis, reuse=reference-only)
- `IOS-HOME-QUICKPREFS-SHORTCUTS-001` 설정 앱 아이콘 3D 터치/길게 누르기 메뉴에 트윅 설정 바로가기 추가 — AnthoPakPak/QuickPrefs (source_analysis, reuse=full)
- `IOS-HOMESCREEN-APPLIBCTRL-DISABLE-001` 앱 보관함 비활성화 / 마지막 페이지 오버스크롤 제스처 제어 — tomaszpoliszuk/AppLibraryController (source_analysis, reuse=reference-only)
- `IOS-HOMESCREEN-APPLIBCTRL-LABELS-003` 앱 보관함 라벨·카테고리 배경·폴더 제목 숨김, 배지 표시 — tomaszpoliszuk/AppLibraryController (source_analysis, reuse=reference-only)
- `IOS-HOMESCREEN-APPLIBCTRL-LISTMODE-002` 앱 보관함을 알파벳 목록(검색)으로 바로 열기 — tomaszpoliszuk/AppLibraryController (source_analysis, reuse=reference-only)
- `IOS-HOMESCREEN-COZYBADGES-LABELBADGE-001` 알림 배지를 아이콘 이름 라벨로 대체 (라벨 배경 색칠·'3 Messages' 텍스트) — NoisyFlake/CozyBadges (source_analysis, reuse=full)
- `IOS-HOMESCREEN-CYDELETE-UNINSTALLX-001` 탈옥 패키지 앱 아이콘에 삭제(X) 버튼 허용 (Apple/Cydia 보호 목록) — ryanb93/CyDelete (source_analysis, reuse=reference-only)
- `IOS-HOMESCREEN-CYLINDER-FRAMEFIX-004` 변환 적용된 아이콘/페이지의 frame/레이아웃 보정 (SBIconView/SBIconListView 훅) — rweichler/cylinder (source_analysis, reuse=reference-only)
- `IOS-HOMESCREEN-ICONORDER-PRESERVE-001` 홈 화면 아이콘 배치 보존 (SpringBoard 크래시/재부팅 시 초기화 방지) — ichitaso/IconOrder (source_analysis, reuse=reference-only)
- `IOS-HOMESCREEN-ICONSTATE-PRESERVE-001` 아이콘 배치를 SpringBoard NSUserDefaults에 보존 — NepetaDev/IconState (source_analysis, reuse=full)
- `IOS-HOMESCREEN-NEONBOARD-BADGES-005` 알림 배지 배경 이미지/글꼴 테마 — ArtikusHG/NeonBoard (source_analysis, reuse=reference-only)
- `IOS-HOMESCREEN-NEONBOARD-LABELS-004` 아이콘 레이블 글꼴/색상/그림자 커스터마이즈 (레이블 이미지 직접 렌더링) — ArtikusHG/NeonBoard (source_analysis, reuse=reference-only)
- … 17 more: `kb.py search --category homescreen ...`
- projects: ryannair05/Cylinder-Reborn, owngoal-dev/RemoveWidgetBackground, kolbicz/SBTweaker, utmapp/UTM, owngoal-dev/TrollRecorder, timschneeb/RootlessJamesDSP, bryanjclark/SwiftTweaks, AhmedBafkir/DLiPA, Lessica/TrollSpeed, Lessica/Reveil

### 독 / Dock (`dock`) — 17 features
- `IOS-DOCK-ASC-SWITCHERDOCK-001` iPad 앱 전환기에서 플로팅 독 숨기기 — tomaszpoliszuk/AppSwitcherController (source_analysis, reuse=reference-only)
- `IOS-DOCK-COZYBADGES-DOCKLABELS-003` 독 아이콘 라벨 표시 및 아이콘 위로 올리기 / 라벨 위치 오프셋 — NoisyFlake/CozyBadges (source_analysis, reuse=full)
- `IOS-DOCK-DOCKCTRL-BACKGROUND-006` 독 배경 숨기기/단색/라이트·다크 강제 — tomaszpoliszuk/DockController (source_analysis, reuse=reference-only)
- `IOS-DOCK-DOCKCTRL-FLOATINGIPHONE-001` 아이폰에서 아이패드식 플로팅 독 사용 — tomaszpoliszuk/DockController (source_analysis, reuse=reference-only)
- `IOS-DOCK-DOCKCTRL-INAPPGESTURE-002` 앱 안에서 스와이프로 플로팅 독 호출 / 앱 전환기에서 독 숨김 — tomaszpoliszuk/DockController (source_analysis, reuse=reference-only)
- `IOS-DOCK-DOCKCTRL-MAXITEMS-004` 독 아이콘 최대 개수 변경 (아이폰 5개 / 아이패드 20개) — tomaszpoliszuk/DockController (source_analysis, reuse=reference-only)
- `IOS-DOCK-DOCKCTRL-NODOCK-003` 독 완전히 없애기 (홈 화면 하단 여백 조정) — tomaszpoliszuk/DockController (source_analysis, reuse=reference-only)
- `IOS-DOCK-DOCKCTRL-RECENTS-005` 아이패드 독 최근/추천 앱 개수 조절 — tomaszpoliszuk/DockController (source_analysis, reuse=reference-only)
- `IOS-DOCK-DUODOCK-VERTICAL-001` iPad 플로팅 독을 화면 가장자리 세로 알약형 독으로 — Hoangnguyennaaa/DuoDock (source_analysis, reuse=full)
- `IOS-DOCK-FLOATINGDOCK7-ROUNDED-001` iOS 7 독을 둥근 플로팅 독 모양으로 (모서리·테두리·높이 축소) — antonfdiaz/floatingDock7 (source_analysis, reuse=full)
- `IOS-DOCK-HOMEDOCKX-FLOATDOCK-002` 아이폰에서 iPad 플로팅 독 활성화 (SBFloatingDockController) — brian9206/HomeDockX (source_analysis, reuse=adapt)
- `IOS-DOCK-INFINIDOCK16-CAPACITY-002` 독 모델 용량·레이아웃 열 수 확장 (iOS 15~16) — elevenY123/Infinidock16-test (source_analysis, reuse=adapt)
- … 5 more: `kb.py search --category dock ...`
- projects: kolbicz/SBTweaker, konstruktoid/ansible-role-docker-rootless, mogeko/docker-vlmcsd, tomaszpoliszuk/DockController, MTACS/Zephyr, Tonyk7/Tweaks, brian9206/HomeDockX, Shigz007/ReturnToLC-Edge, alienjax/Jax-Riffle, 551UK/SlideyDock16

### 폴더 / Folders (`folders`) — 8 features
- `IOS-FOLDERS-BOLDERS-FOLDERICON-004` 폴더 아이콘 미리보기 격자 3x3/3x4 유지 — NightwindDev/BoldersReborn (source_analysis, reuse=reference-only)
- `IOS-FOLDERS-BOLDERS-FULLSCREEN-002` 전체 화면 폴더 (배경 상자 제거, 탭으로 닫기, 페이지 점 숨김) — NightwindDev/BoldersReborn (source_analysis, reuse=reference-only)
- `IOS-FOLDERS-BOLDERS-GRID-001` 폴더 안 아이콘 행/열 개수 변경 (폴더 격자 확장) — NightwindDev/BoldersReborn (source_analysis, reuse=reference-only)
- `IOS-FOLDERS-BOLDERS-ICONSCALE-005` 폴더 안 아이콘 크기 조절 및 폴더 아이콘 배경 숨김 — NightwindDev/BoldersReborn (source_analysis, reuse=reference-only)
- `IOS-FOLDERS-BOLDERS-TITLE-003` 폴더 제목 크게 + 앱 개수 표시 — NightwindDev/BoldersReborn (source_analysis, reuse=reference-only)
- `IOS-FOLDERS-NEONBOARD-FOLDERBG-008` 폴더 아이콘 배경 및 열린 폴더 배경 이미지 테마 — ArtikusHG/NeonBoard (source_analysis, reuse=reference-only)
- `IOS-FOLDERS-SPEEDSTER-FOLDERANIM-002` 폴더 열기/닫기 애니메이션 속도 (즉시 열기) — Hoangdus/Speedster (source_analysis, reuse=reference-only)
- `IOS-FOLDERS-SPRINGLICIOUS-GRID-002` 폴더 행/열 수 변경 (SBIconListGridLayoutConfiguration, iOS 13~14) — zachary7829/Springlicious (source_analysis, reuse=full)
- projects: everettjf/Yolo, Hoangdus/Speedster, Skittyblock/Ersatz, onezens/WeChatBot, dayanch96/SponsorBlock-YouTubeMusic, qnblackcat/FBSideloadfix, shiftcmdk/AutoAlerts, NightwindDev/BoldersReborn, itsAllexB/FilesArchiver-iOS12

### 잠금 화면 / Lock screen (`lockscreen`) — 30 features
- `IOS-LOCKSCREEN-AFTERLOCK-LOCKSTATE-001` 잠금 후 N초 지나면 이벤트 실행 (잠금/해제 상태 감지) — guoc/afterlock (source_analysis, reuse=full)
- `IOS-LOCKSCREEN-AXON16-ICONBAR-002` 잠금화면 알림 영역에 커스텀 뷰(앱 아이콘 바) 추가 — dakotadawolfe/axon-ios16-compatibility (source_analysis, reuse=reference-only)
- `IOS-LOCKSCREEN-BBUDDY-CHARGE-002` 잠금화면 충전 배터리 표시에 커스텀 이미지 오버레이 — kissalexandra/BatteryBuddy (source_analysis, reuse=reference-only)
- `IOS-LOCKSCREEN-DIARY-SLIDEUNLOCK-002` 잠금화면 위로 밀어 잠금해제 제스처 (커스텀 영역) — kissalexandra/Diary (source_analysis, reuse=adapt)
- `IOS-LOCKSCREEN-DIARY-WIN10-001` Windows 10 스타일 잠금화면 시계·날짜·일정/미리알림/알람/날씨 오버레이 — kissalexandra/Diary (source_analysis, reuse=adapt)
- `IOS-LOCKSCREEN-FLEXCLOCK-BLANK-002` 시스템 시계/날짜 텍스트를 빈 문자열로 숨기기 — tr3tol/FlexClock (source_analysis, reuse=reference-only)
- `IOS-LOCKSCREEN-FLEXCLOCK-DIGITS-001` 이미지(GIF/APNG) 숫자 팩으로 잠금화면 시계 그리기 — tr3tol/FlexClock (source_analysis, reuse=reference-only)
- `IOS-LOCKSCREEN-HEARTLINES-TIMEDATE-001` 잠금화면 시계·날짜를 커스텀 레이아웃(좌/중/우, 포맷·로케일)으로 교체 — waruhachi/Heartlines (source_analysis, reuse=full)
- `IOS-LOCKSCREEN-HEARTLINES-UPNEXT-002` 잠금화면 '다음 일정' (캘린더·미리알림·다음 알람) + 인증 전 숨김 — waruhachi/Heartlines (source_analysis, reuse=full)
- `IOS-LOCKSCREEN-HOUDINI-HIDE-001` 잠금화면 시계/알림/퀵액션 숨기고 탭·길게 눌러 표시 — atar13/Houdini (source_analysis, reuse=adapt)
- `IOS-LOCKSCREEN-KUMQUAT-NOTIFADAPT-002` 알림 유무에 따라 잠금화면 플레이어 레이아웃 자동 전환 — Galactic-Dev/Kumquat (source_analysis, reuse=full)
- `IOS-LOCKSCREEN-KUMQUAT-PLAYERLAYOUT-001` 잠금화면 음악 플레이어 레이아웃·크기·아트워크 사용자화 (iOS 14~15) — Galactic-Dev/Kumquat (source_analysis, reuse=full)
- … 18 more: `kb.py search --category lockscreen ...`
- projects: aronsz26/LockScreenRestore, owngoal-dev/TrollRecorder, dayanch96/Glow, Ingan121/FSUntether, kissalexandra/Eneko, majd/libTransLock, thomasfinch/PriorityHub, kissalexandra/Diary, waruhachi/Jikan, Skittyblock/SixLS

### AOD (상시 표시) / Always-On Display (`aod`) — 5 features
- `IOS-AOD-LSTIMESEC-BACKLIGHT-003` 화면 꺼짐/켜짐(백라이트) 상태 감지로 타이머 정지 — Chenlin8023/LSTimeSeconds-iOS17 (source_analysis, reuse=adapt)
- `IOS-AOD-STOPCHILLIN-SESSIONTIMER-001` 화면 켜진 연속 사용 시간 알림(디지털 웰빙) — 백라이트 켜짐에서 타이머 시작, 잠금 시 취소, libbulletin 배너 — ArtikusHG/StopChillin (source_analysis, reuse=full)
- `IOS-AOD-TENDIESLEGACY-DISPLAYSTATE-001` 화면 켜짐/꺼짐 상태를 정확히 판별해 라이브 배경화면 재생 일시정지 — displayStatus notify 상태 + 백라이트 페이드 훅 + 시그니처 검사 — archikqqq/TendiesLegacy (source_analysis, reuse=full)
- `IOS-AOD-XRKIT-KEEPAWAKE-001` 화면 꺼짐 방지(자동 잠금·어두워짐 끄기) 토글 — SBUserAgent setIdleTimerDisabled:forReason: 어서션 — oryanfang/xrkit (source_analysis, reuse=adapt)
- `IOS-AOD-XRKIT-SCREENOFF-002` 버튼 한 번으로 화면 끄고 잠그기 — SBBacklightController _startFadeOutAnimationFromLockSource: — oryanfang/xrkit (source_analysis, reuse=adapt)
- projects: khanhduytran0/SpringBoardTS, Chenlin8023/LSTimeSeconds-iOS17, oryanfang/xrkit

### 상태 표시줄 / Status bar (`statusbar`) — 24 features
- `IOS-STATUSBAR-AIRPODSGLYPH-BTGLYPH-001` 상태바 블루투스 아이콘을 연결된 AirPods 모델 아이콘으로 교체 (_UIStatusBarBluetoothItem imageForUpdate:) — level3tjg/AirPodsGlyph (source_analysis, reuse=full)
- `IOS-STATUSBAR-AMPERE-IOS16STYLE-003` iOS 16 스타일 배터리 아이콘 (퍼센트 내부 표시, 색상 사용자화) — MTACS/Ampere (source_analysis, reuse=full)
- `IOS-STATUSBAR-BBI-OVERLAY-001` 상태바 영역에 블루투스 기기 배터리 오버레이 창 (탭하면 다음 기기, BCBatteryDevice 갱신) — lwlsw/BluetoothBatteryInfo (source_analysis, reuse=adapt)
- `IOS-STATUSBAR-BBUDDY-ICON-001` 상태바 배터리를 이미지(표정) 아이콘으로 교체 (Logos 없이 MSHookMessageEx) — kissalexandra/BatteryBuddy (source_analysis, reuse=reference-only)
- `IOS-STATUSBAR-BETTERUSAGEBAR-DOUBLEHEIGHT-001` 2배 높이 상태바(통화/내비) 제거 + 탭/길게 누르기 구분 (UIStatusBar touchesEnded tapCount) — Nosskirneh/BetterUsageBarX (source_analysis, reuse=full)
- `IOS-STATUSBAR-CATE-CARRIERDATE-001` 통신사 이름 대신 날짜 표시 (SBStatusBarStateAggregator, 구형 상태바) — guoc/cate (source_analysis, reuse=full)
- `IOS-STATUSBAR-COMPACTSB-GAUGE-001` 배터리/셀룰러/Wi-Fi를 하나의 원형 게이지로 합치기 (STUIStatusBar + _UIStatusBar 뷰 트리 탐색) — Hoangnguyennaaa/CompactStatusBar (source_analysis, reuse=full)
- `IOS-STATUSBAR-COMPACTSB-NETSPEED-003` 상태바 네트워크 속도(다운/업로드) 표시 — getifaddrs AF_LINK if_data 바이트 카운터 1초 샘플링 — Hoangnguyennaaa/CompactStatusBar (source_analysis, reuse=full)
- `IOS-STATUSBAR-FIVEA-NETTYPE-001` 상태바 네트워크 종류 문자열 교체 (5G+ → 5Gᴀ), 구형 아이템·STStatusBarData·현지화 3경로 (CarPlay 포함) — leixueyang/FiveA (source_analysis, reuse=full)
- `IOS-STATUSBAR-FLEXALL-LONGPRESS-001` 상태바 길게 눌러 FLEX 열기 (FLEXall, 원조 iOS 13 전달 기법) — DGh0st/FLEXall (source_analysis, reuse=reference-only)
- `IOS-STATUSBAR-FLEXING-LONGPRESS-001` 상태바 길게 눌러 FLEX 열기 (SpringBoard→앱 커스텀 탭 타입 전달) — NSExceptional/FLEXing (source_analysis, reuse=reference-only)
- `IOS-STATUSBAR-HGFULL-MODERNSB-002` 구형 기기에 iPhone X 스타일(노치형) 상태바 강제 적용 — midnightchip/HomeGesture-Full (source_analysis, reuse=adapt)
- … 12 more: `kb.py search --category statusbar ...`
- projects: MTACS/Ampere, owngoal-dev/SingleMute, NSExceptional/FLEXing, pwnless/AutoFLEX, duraidabdul/Neptune, kissalexandra/BatteryBuddy, mikaelbo/ProxySwitcher, DGh0st/FLEXall, midnightchip/HomeGesture-Full, BesiktasliSeba/MacStatusBarAndDock

### 제어 센터 / Control Center (`controlcenter`) — 20 features
- `IOS-CC-TROLLPAD-HOMEBTNCC-001` 홈 버튼 아이폰에서 iPad식 제스처/제어 센터 위치 강제 — khanhduytran0/TrollPad (source_analysis, reuse=reference-only)
- `IOS-CONTROLCENTER-ABS-SLIDER-002` 제어 센터 밝기 슬라이더 범위 확장 (팬 제스처·글리프 상태 재정의) — jschiefner/advanced-brightness-slider-tweak (source_analysis, reuse=reference-only)
- `IOS-CONTROLCENTER-AMPERE-LPMSTATS-004` 저전력 모드 CC 토글 길게 눌러 배터리 통계 확장 화면 표시 — MTACS/Ampere (source_analysis, reuse=full)
- `IOS-CONTROLCENTER-APPCENTER-APPPAGE-001` 제어 센터 페이지에 실행 중인 앱을 라이브 호스팅 (FBSceneHostManager) — eswick/appcenter (source_analysis, reuse=reference-only)
- `IOS-CONTROLCENTER-BEGONECIA-TOGGLE-003` CC 토글 + 샌드박스 앱이 읽을 수 있는 notify 상태 공유 + 앱별·통화 중 예외 — Jond-ie/begonecia (source_analysis, reuse=full)
- `IOS-CONTROLCENTER-CCPAGE-ADDPAGE-001` iOS 10 제어 센터에 페이지 추가 (CCUIControlCenterViewController) — Skittyblock/CCPage (source_analysis, reuse=full)
- `IOS-CONTROLCENTER-CCSHORTCUT-PROVIDER-001` CCSupport 모듈 프로바이더로 슬롯 수만큼 CC 모듈 동적 제공 + 리스프링 없이 재로드 — dinhno12313/CCShortcutLauncher (source_analysis, reuse=full)
- `IOS-CONTROLCENTER-CCSUPPORT-CONFIG-002` 제어 센터 모듈 구성 파일 분리 및 고정 모듈 해제 — opa334/CCSupport (source_analysis, reuse=full)
- `IOS-CONTROLCENTER-CCSUPPORT-HOMEPROVIDER-006` 홈 컨트롤 모듈 재제공 (Apple 모듈 서브클래싱 + 식별자 위장) — opa334/CCSupport (source_analysis, reuse=full)
- `IOS-CONTROLCENTER-CCSUPPORT-LOADBUNDLES-001` 서드파티 제어 센터 모듈 번들 로드 (화이트리스트 해제) — opa334/CCSupport (source_analysis, reuse=full)
- `IOS-CONTROLCENTER-CCSUPPORT-PROVIDER-003` 모듈 프로바이더 플러그인 API (코드로 CC 모듈 동적 제공) — opa334/CCSupport (source_analysis, reuse=full)
- `IOS-CONTROLCENTER-CCSUPPORT-SAFETY-007` 시스템 파일 수정 감지 시 훅 비활성화 + 경고 (안전 장치) — opa334/CCSupport (source_analysis, reuse=full)
- … 8 more: `kb.py search --category controlcenter ...`
- projects: opa334/CCSupport, brendonjkding/VolumeMixer, theos/templates, NoisyFlake/MagmaEvo, Jond-ie/begonecia, dinhno12313/CCShortcutLauncher, repos1tory/SoundDeck, witchan/ios-mcp, sourcelocation/cardculator, Batchhh/SilentPwn

### 알림 / Notifications (`notifications`) — 35 features
- `IOS-NOTIF-EXACTTIME-TIMESTAMP-001` 알림/메시지/통화/메일 목록에 정확한 시각 표시 — gilshahar7/ExactTime (source_analysis, reuse=reference-only)
- `IOS-NOTIF-NOTIFYMUSIC-TRACKBULLETIN-001` 곡 변경 시 아트워크 포함 배너 알림 생성 (libbulletin) — gilshahar7/NotifyMusic (source_analysis, reuse=reference-only)
- `IOS-NOTIF-SAFARIPLUS-ENTSPOOF-001` 앱에 로컬 알림 권한 부여 (LSBundleProxy 엔타이틀먼트 스푸핑) — opa334/SafariPlus (source_analysis, reuse=full)
- `IOS-NOTIFICATIONS-AXON16-GROUPING-001` 잠금화면 알림을 앱별로 묶고 앱 아이콘으로 필터링 (Priority Hub 방식) — dakotadawolfe/axon-ios16-compatibility (source_analysis, reuse=reference-only)
- `IOS-NOTIFICATIONS-BADGESYNC-COUNT-001` 알림을 지우면 앱 아이콘 배지 숫자를 남은 알림 수로 동기화 — waresnew/badgesync (source_analysis, reuse=reference-only)
- `IOS-NOTIFICATIONS-BULLETINH4X-CRAFT-001` 다른 프로세스에서 분산 알림으로 시스템 배너 띄우기 (tvOS PineBoard) — lechium/bulletinh4x (source_analysis, reuse=full)
- `IOS-NOTIFICATIONS-CUCU-BANNER-001` 알림 배너 표시 시간 변경 및 남은 시간 타이머/채움 애니메이션 — xyaman/cucu (source_analysis, reuse=adapt)
- `IOS-NOTIFICATIONS-CUCU-TAPGUARD-002` 배너 표시 직후 실수 탭 방지 — xyaman/cucu (source_analysis, reuse=adapt)
- `IOS-NOTIFICATIONS-CUCU-TESTBULLETIN-003` BBServer로 테스트 알림(불리틴) 직접 발행 — xyaman/cucu (source_analysis, reuse=adapt)
- `IOS-NOTIFICATIONS-EVERYNOTIFYVIBE-VIBRATE-001` 모든 알림마다 진동 강제 (집중 모드 시 제외, 앱별 설정) — 551UK/EveryNotifyVibe (source_analysis, reuse=full)
- `IOS-NOTIFICATIONS-FORWARDNOTIFIER-FORWARD-001` 아이폰 알림을 PC/다른 기기로 전달 (SSH 또는 HTTP 서버) — Greg0109/ForwardNotifier (source_analysis, reuse=reference-only)
- `IOS-NOTIFICATIONS-IMREAD-MARKREAD-001` 메시지 알림을 지우면 해당 iMessage 읽음 처리 — 3h6-1/IMRead (source_analysis, reuse=adapt)
- … 23 more: `kb.py search --category notifications ...`
- projects: aronsz26/LockScreenRestore, belubruh123/Velvet3, burc334/NotiFilter, sourcelocation/DebToIPA, aozhimin/MOSEC-2017, kissalexandra/Ve, thomasfinch/PriorityHub, Greg0109/ForwardNotifier, Skittyblock/Dune, kissalexandra/Liddell

### 시스템 제스처 / System gestures (`gestures`) — 16 features
- `IOS-GESTURES-GESTURES13-ENABLE-001` iOS 13 홈버튼 기기에 iPhone X 제스처 (홈바 숨김, 홈버튼 Siri 유지, 스크린샷 조합 복원) — iCrazeiOS/Gestures-13 (source_analysis, reuse=adapt)
- `IOS-GESTURES-HGFULL-ENABLE-001` iPhone X 홈 제스처 활성화 + 버튼 기능 복원 (설정 가능한 버전) — midnightchip/HomeGesture-Full (source_analysis, reuse=adapt)
- `IOS-GESTURES-HGFULL-HOMEBAR-003` 홈 바(필) 숨기기/색상 변경 및 잠금화면 힌트 제거 — midnightchip/HomeGesture-Full (source_analysis, reuse=adapt)
- `IOS-GESTURES-HOMEDOCKX-REGION-001` 홈 제스처 영역 제한 (화면 절반/키보드 표시 중 무시) - SBHomeGesturePanGestureRecognizer — brian9206/HomeDockX (source_analysis, reuse=adapt)
- `IOS-GESTURES-HOMEGESTURE-ENABLE-001` 홈 버튼 기기에서 iPhone X 홈 제스처 활성화 (BSPlatform homeButtonType=2) — VitaTaf/HomeGesture (source_analysis, reuse=adapt)
- `IOS-GESTURES-MACSB-EDGESTRIP-001` 상단 가장자리 터치 스트립 창 (SBMainScreenActiveInterfaceOrientationWindow 런타임 서브클래스) + 상태바 창 레벨 올리기 (자동 숨김 메뉴바) — BesiktasliSeba/MacStatusBarAndDock (source_analysis, reuse=adapt)
- `IOS-GESTURES-NEPTUNE-FLUID-001` 모든 기기에 iOS 플루이드 제스처 인터페이스 활성화 + 하드웨어 버튼 초기화 리맵 — duraidabdul/Neptune (source_analysis, reuse=adapt)
- `IOS-GESTURES-NEPTUNE-INSETS-003` 홈 인디케이터용 하단 안전 영역(safe area) 앱별 조정 + PiP 강제 활성화 (MGGetBoolAnswer) — duraidabdul/Neptune (source_analysis, reuse=adapt)
- `IOS-GESTURES-PULLOVER-EDGEHANDLE-003` 화면 가장자리 핸들 끌어서 패널 열기 (페이징 UIScrollView) — Jond-ie/pulloverpro (source_analysis, reuse=adapt)
- `IOS-GESTURES-SBTWEAKER-DT2LOCK-012` 홈 화면/잠금 화면 두 번 탭하여 화면 잠금 — kolbicz/SBTweaker (source_analysis, reuse=full)
- `IOS-GESTURES-TOUCHVIZ-SYSTEMTOUCHES-001` SpringBoard에서 모든 화면 터치 가로채기 (_UISystemGestureWindow sendEvent:) → 터치 시각화, 녹화 중에만 표시 — owngoal-dev/Touch-Viz (source_analysis, reuse=full)
- `IOS-GESTURES-TRIGGR-EDGE-020` 화면 가장자리 슬라이드 제스처 (SBSystemGestureManager에 시스템 제스처 등록) — Jond-ie/triggr (source_analysis, reuse=adapt)
- … 4 more: `kb.py search --category gestures ...`
- projects: owngoal-dev/Touch-Viz, burc334/SwipeSelectionReborn, duraidabdul/Neptune, MatoiDev/Witcher, qnblackcat/rootless-tweaks, VitaTaf/HomeGesture, AnthoPakPak/PanCake, iamdega/UIScroller, midnightchip/HomeGesture-Full, r-plus/SwipeShiftCaret

### 물리 버튼 / Hardware buttons (`hardware_buttons`) — 11 features
- `IOS-HWBTN-DING-SWITCHACTION-001` 무음 스위치를 토글 스위치로 재활용 (손전등/회전잠금/비행기/Wi-Fi/BT/저전력/방해금지/셀룰러/다크모드) — itsnebulalol/ding (source_analysis, reuse=adapt)
- `IOS-HWBTN-DVIRTUALHOME-TOUCHID-001` Touch ID 센서 탭/더블탭/길게/탭후홀드 제스처 추가 (가상 홈버튼) + 손 닿으면 진동 — DGh0st/DVirtualHome (source_analysis, reuse=reference-only)
- `IOS-HWBTN-LOCKBUTTONX-LONGPRESS-001` 측면 버튼 길게 누르기 = Siri 대신 전원 끄기 메뉴 (Orion/Swift) — NightwindDev/LockButtonX (source_analysis, reuse=full)
- `IOS-HWBTN-SAFELOCK-BLOCKBUTTONS-001` 볼륨 위+아래 동시 누름으로 보안 잠금창 활성화, 잠금 중 모든 하드웨어 버튼·생체인증 차단 — hoangnhatkhang24062/Safelock (source_analysis, reuse=full)
- `IOS-HWBTN-TRIGGR-COMBO-016` 버튼 조합 감지 (볼륨 둘 다, 측면+볼륨) - 원시 UIPress 이벤트 — Jond-ie/triggr (source_analysis, reuse=adapt)
- `IOS-HWBTN-TRIGGR-HOME-014` 홈 버튼 단일/더블/트리플/짧게/길게 누르기와 Touch ID 가볍게 두 번 탭 — Jond-ie/triggr (source_analysis, reuse=adapt)
- `IOS-HWBTN-TRIGGR-HOMEBUTTONTYPE-028` 홈 버튼 유무(Face ID/Touch ID 기기) 판별 (MGCopyAnswer HomeButtonType) — Jond-ie/triggr (source_analysis, reuse=adapt)
- `IOS-HWBTN-TRIGGR-LOCK-017` 잠금(측면) 버튼 단일/더블/트리플/길게 - Touch ID·Face ID 기기별 처리와 SOS 보호 — Jond-ie/triggr (source_analysis, reuse=adapt)
- `IOS-HWBTN-TRIGGR-MUTE-018` 무음(링어) 스위치 전환 트리거 — Jond-ie/triggr (source_analysis, reuse=adapt)
- `IOS-HWBTN-TRIGGR-TOUCHID-019` Touch ID 손가락 올림/일치 이벤트 트리거 — Jond-ie/triggr (source_analysis, reuse=adapt)
- `IOS-HWBTN-TRIGGR-VOLUME-015` 볼륨 버튼 누르기/길게/연속(업→다운) 트리거 — Jond-ie/triggr (source_analysis, reuse=adapt)
- projects: owngoal-dev/SingleMute, itsnebulalol/ding, Jond-ie/triggr, midkin/SmartVolumeControl3, VitaTaf/HomeGesture, iCrazeiOS/QuickSearch, DGh0st/DVirtualHome, Jond-ie/triggr-beta, theiphoneos1project/MicroInjector, NightwindDev/LockButtonX

### 사용자 지정 액션/자동화 / Custom actions & automation (`actions_automation`) — 20 features
- `IOS-ACTIONS-ACTIVATOR-EVENTS-002` Activator 이벤트 이름 목록과 커스텀 이벤트 송출 (LAEvent / LAEventDataSource) — rpetrich/libactivator (source_analysis, reuse=reference-only)
- `IOS-ACTIONS-ACTIVATOR-LISTENER-001` Activator 리스너 구현: 제스처/버튼 이벤트에 내 동작 연결 (LAListener) — rpetrich/libactivator (source_analysis, reuse=reference-only)
- `IOS-ACTIONS-AL4POWERCUFF-PREFDRIVE-001` 다른 트윅을 액션으로 제어: 대상 트윅 설정 키 변경 + Darwin 알림 (Powercuff 전력 모드) — tomaszpoliszuk/ActivatorListenerForPowercuff (source_analysis, reuse=adapt)
- `IOS-ACTIONS-DVIRTUALHOME-PERFORMACTION-002` 시스템 동작 디스패처 (홈/잠금/앱전환기/한손모드/Siri/스크린샷/제어센터/알림센터/이전앱/회전잠금), iOS 10-13 분기 — DGh0st/DVirtualHome (source_analysis, reuse=reference-only)
- `IOS-ACTIONS-LIBTRIGGR-API-001` libtriggr: 다른 트윅에서 Triggr 트리거/액션 등록 API (libactivator 대체) — Jond-ie/libtriggr (source_analysis, reuse=full)
- `IOS-ACTIONS-PULLOVER-DARWINCMD-005` 다른 트윅에서 제어하는 Darwin 알림 명령 (열기/닫기/토글) — Jond-ie/pulloverpro (source_analysis, reuse=adapt)
- `IOS-ACTIONS-TRIGGR-ACTIONTABLE-005` 시스템 액션 테이블 (스크린샷, 홈, 잠금, 제어센터, 알림센터, 스포트라이트, 앱 종료 등) — Jond-ie/triggr (source_analysis, reuse=adapt)
- `IOS-ACTIONS-TRIGGR-API-013` 외부 트윅/CLI용 Darwin 알림 API와 plist 액션 확장 — Jond-ie/triggr (source_analysis, reuse=adapt)
- `IOS-ACTIONS-TRIGGR-CALLSMUSIC-029` 전화/음악/알림 이벤트 트리거 (CXCallObserver, SBMediaController, NCNotificationDispatcher) — Jond-ie/triggr (source_analysis, reuse=adapt)
- `IOS-ACTIONS-TRIGGR-DISPATCH-004` Activator식 트리거→액션 디스패처 (모드/앱별 할당, 빠른 경로) — Jond-ie/triggr (source_analysis, reuse=adapt)
- `IOS-ACTIONS-TRIGGR-EVENTS-024` 이벤트 트리거 (Wi-Fi/블루투스 연결, 배터리 %, 충전기, 이어폰, 잠금/화면, 예약 시간) + 루프 방지 — Jond-ie/triggr (source_analysis, reuse=adapt)
- `IOS-ACTIONS-TRIGGR-FLASHLIGHT-007` 손전등 켜기/끄기 (SBUIFlashlightController, AVCaptureDevice 대체) — Jond-ie/triggr (source_analysis, reuse=adapt)
- … 8 more: `kb.py search --category actions_automation ...`
- projects: Jond-ie/triggr, EolnMsuk/HaptiX, utmapp/UTM, timschneeb/RootlessJamesDSP, opa334/Choicy, 0xjohnnydev/FilzaSlop, XXTouchNG/XXTouchNG, rpetrich/libactivator, konstruktoid/ansible-role-docker-rootless, qnblackcat/rootless-tweaks

### 앱별 시스템 설정 / Per-app settings (`app_settings`) — 6 features
- `IOS-APPSET-CALLMEMAYBE-TABMENU-001` 앱 탭 바 길게 눌러 트윅 설정 열기 + 전화 앱 탭/통화 종류 숨기기 — dayanch96/CallMeMaybe (source_analysis, reuse=reference-only)
- `IOS-APPSETTINGS-ALTLIST-APPENUM-004` SpringBoard 없이 설치 앱 목록·숨김 앱 판별 (LSApplicationWorkspace 카테고리) — opa334/AltList (source_analysis, reuse=full)
- `IOS-APPSETTINGS-ALTLIST-BASE-005` 앱 목록 컨트롤러 공통: 검색바, 아이콘 비동기 로딩, 설치/삭제 자동 갱신, 알파벳 인덱스 — opa334/AltList (source_analysis, reuse=full)
- `IOS-APPSETTINGS-ALTLIST-MULTISEL-002` AltList 앱별 스위치 목록 (ATLApplicationListMultiSelectionController) — opa334/AltList (source_analysis, reuse=full)
- `IOS-APPSETTINGS-ALTLIST-SINGLESEL-001` AltList 앱 하나 선택 목록 (ATLApplicationListSelectionController) — opa334/AltList (source_analysis, reuse=full)
- `IOS-APPSETTINGS-ALTLIST-SUBCTRL-003` AltList 앱별 하위 설정 페이지 (ATLApplicationListSubcontrollerController) — opa334/AltList (source_analysis, reuse=full)
- projects: opa334/AltList, PoomSmart/YTSettingsExamples, dayanch96/CallMeMaybe, PoomSmart/YouGroupSettings, tomaszpoliszuk/AlertController, blackios666/BlackManager, SoulRune/CrossFamilyInstall

### 멀티태스킹/앱 전환기 / Multitasking & app switcher (`multitasking`) — 14 features
- `IOS-MULTI-ASC-BGEFFECT-001` 앱 전환기 배경(홈 화면/배경화면) 크기·블러·투명도·어둡기 조절 — tomaszpoliszuk/AppSwitcherController (source_analysis, reuse=reference-only)
- `IOS-MULTI-ASC-CARDUI-001` 앱 전환기 카드 아이콘/이름 숨기기, 상태바 표시, 앱 제안 숨김 — tomaszpoliszuk/AppSwitcherController (source_analysis, reuse=reference-only)
- `IOS-MULTI-ASC-STYLE-001` 앱 전환기 스타일(덱/그리드) 선택 및 카드 크기·간격 조절 — tomaszpoliszuk/AppSwitcherController (source_analysis, reuse=reference-only)
- `IOS-MULTI-CARPLAYCAST-KEEPALIVE-001` 백그라운드/잠금 시에도 앱을 포그라운드로 유지 — EthanArbuckle/carplay-cast (source_analysis, reuse=full)
- `IOS-MULTI-IPADSWITCHER-STYLE-001` 아이폰에 iPad 그리드 앱 전환기 적용 (카드 크기/간격/모서리) — schlub51/iPadSwitcher-Revived (source_analysis, reuse=full)
- `IOS-MULTI-MILKYWAY-FOREGROUND-001` 창 모드 앱이 백그라운드로 가지 않게 씬 설정 강제 (foreground/deactivationReasons) — 34306/MilkyWayReborn (source_analysis, reuse=reference-only)
- `IOS-MULTI-MILKYWAY-RBSASSERT-001` RunningBoard 어서션으로 앱 프로세스 정지(suspend) 방지 — 34306/MilkyWayReborn (source_analysis, reuse=reference-only)
- `IOS-MULTI-MILKYWAY-SWITCHERLP-001` 앱 전환기 카드 길게 누르기 동작 추가 — 34306/MilkyWayReborn (source_analysis, reuse=reference-only)
- `IOS-MULTI-SHIELDXI-SNAPBLUR-001` 앱 전환기에서 잠긴 앱 스냅샷 흐리게 처리 — useignition/ShieldXI (source_analysis, reuse=full)
- `IOS-MULTI-TROLLPAD-GRIDSWITCHER-001` iPad식 그리드 앱 전환기 (크기/간격 조정) — khanhduytran0/TrollPad (source_analysis, reuse=reference-only)
- `IOS-MULTI-VAON-BTBATTERY-001` 앱 전환기에 블루투스 기기 배터리 표시 — atar13/Vaon (source_analysis, reuse=full)
- `IOS-MULTITASK-PULLOVER-RECENTS-006` 최근 앱 목록과 앱 아이콘 가져오기 (스위처 레이아웃) — Jond-ie/pulloverpro (source_analysis, reuse=adapt)
- … 2 more: `kb.py search --category multitasking ...`
- projects: Jond-ie/pulloverpro, peterhajas/MobileNotifier, 34306/MilkyWayReborn, hanleyweng/iOS-Stereoscopic-ARKit-Template, c1d3rdev/PullOver-Pro, MatoiDev/Witcher, ashikase/LastApp, qnblackcat/FBSideloadfix, atar13/Vaon, tomaszpoliszuk/AppSwitcherController

### 플로팅 앱/창 관리 / Floating apps & windows (`floating_windows`) — 5 features
- `IOS-FLOAT-CARPLAYCAST-SCALE-001` 호스팅된 앱 화면 크기 조정/스케일 (창 크기, 가로·세로) — EthanArbuckle/carplay-cast (source_analysis, reuse=full)
- `IOS-FLOAT-CARPLAYCAST-SCENEHOST-001` 앱 씬을 별도 윈도우/외부 디스플레이에 라이브로 호스팅 — EthanArbuckle/carplay-cast (source_analysis, reuse=full)
- `IOS-FLOAT-FREEPIP-UNSNAP-001` PiP 창 자유 위치/무제한 확대 (스냅 해제) — sohsatoh/FreePIP (source_analysis, reuse=reference-only)
- `IOS-FLOAT-MILKYWAY-WINDOW-001` 실행 중인 앱을 떠 있는 창으로 표시 (_UISceneLayerHostContainerView) — 34306/MilkyWayReborn (source_analysis, reuse=reference-only)
- `IOS-FLOATWIN-PULLOVER-SCENEHOST-001` 다른 앱을 라이브로 띄우기 (FBScene 프레젠터로 앱 씬 호스팅) — Jond-ie/pulloverpro (source_analysis, reuse=adapt)
- projects: EthanArbuckle/carplay-cast, Jond-ie/pulloverpro, akemin-dayo/simject, PoomSmart/YouPiP, 34306/MilkyWayReborn, theiphoneos1project/Antares, c1d3rdev/PullOver-Pro, eswick/appcenter, sohsatoh/FreePIP, p-x9/ShowTouch

### 키보드 / Keyboard (`keyboard`) — 10 features
- `IOS-KEYBOARD-ALWAYSEMOJI-KEY-001` iOS 18 키보드에 이모지 키 항상 표시 (지구본 키를 이모지 키로) — burc334/AlwaysShowEmojiKey (source_analysis, reuse=full)
- `IOS-KEYBOARD-KBCTRL-LAYOUT-001` 한 손 키보드 고정, 받아쓰기/지구본 키 표시, 이모지 스킨톤 도움말, 키 파란 테마 제어 — tomaszpoliszuk/KeyboardController (source_analysis, reuse=reference-only)
- `IOS-KEYBOARD-KBCTRL-TRACKPAD-001` 키보드 트랙패드 모드(스페이스바 길게/3D 터치) 제어 및 스크롤 시 키보드 닫기 방식 — tomaszpoliszuk/KeyboardController (source_analysis, reuse=reference-only)
- `IOS-KEYBOARD-KBCTRL-TRAITS-001` 모든 앱의 키보드 종류/리턴키/외형(다크) 강제 변경 — tomaszpoliszuk/KeyboardController (source_analysis, reuse=reference-only)
- `IOS-KEYBOARD-OLEDKB-BLACK-001` 다크 모드 키보드를 완전 검정(OLED)으로 — dayanch96/OledKeyboard (source_analysis, reuse=reference-only)
- `IOS-KEYBOARD-SBTWEAKER-FASTKB-016` 키보드 표시/숨김 애니메이션 가속 — kolbicz/SBTweaker (source_analysis, reuse=full)
- `IOS-KEYBOARD-STAGEPAD-KEEPSWKB-001` 하드웨어 키보드/포인터 연결 시에도 소프트웨어 키보드 유지 — andyching168/stagepad (source_analysis, reuse=full)
- `IOS-KEYBOARD-SWIPESEL-CARET-001` 키보드 스와이프로 커서 이동 / Shift·Delete에서 스와이프로 텍스트 선택 — burc334/SwipeSelectionReborn (source_analysis, reuse=full)
- `IOS-KEYBOARD-SWIPESHIFTCARET-CARET-001` 텍스트 뷰 스와이프로 커서 한 칸씩 이동 (일본어 IME 변환 대응) — r-plus/SwipeShiftCaret (source_analysis, reuse=reference-only)
- `IOS-KEYBOARD-TROLLPAD-PADKB-001` 아이폰에서 iPad 키보드/플로팅 키보드 사용 — khanhduytran0/TrollPad (source_analysis, reuse=reference-only)
- projects: burc334/SwipeSelectionReborn, kissalexandra/Kayoko, dayanch96/OledKeyboard, Skittyblock/FilzaPlus, r-plus/MenuSupport, r-plus/SwipeShiftCaret, PoomSmart/EmojiPort-PE, crazymind90/KeyboardTools, tomaszpoliszuk/KeyboardController, level3tjg/AlienIsolationPatch

### 배터리/충전 / Battery & charging (`battery_charging`) — 9 features
- `IOS-BATTERY-AMPERE-IOKITSTATS-001` IOKit(IOPMPowerSource)로 배터리 온도·사이클·용량·전류·전압 읽기 — MTACS/Ampere (source_analysis, reuse=full)
- `IOS-BATTERY-AMPERE-LPMTOGGLE-002` 상태바 배터리 아이콘 탭으로 저전력 모드 토글 — MTACS/Ampere (source_analysis, reuse=full)
- `IOS-BATTERY-BATTERYSTATUS-BTLEVEL-001` 블루투스 헤드폰 배터리를 BatteryCenter 값으로 상태바에 표시 — ipadkid358/BatteryStatus (source_analysis, reuse=adapt)
- `IOS-BATTERY-LOWPOWERSLEEP-LOCKLPM-001` 잠금 버튼으로 잠글 때 저전력 모드 켜고 잠금 해제 시 복원 — Hoangdus/LowPowerSleep (source_analysis, reuse=adapt)
- `IOS-BATTERY-NIGHTNIGHT-HIBERNATE-001` 배터리 저잔량 시 '절전 동면': 저전력·비행기·Wi-Fi·블루투스·벨소리·화면 끄기 후 복원 — burc334/NightNight (source_analysis, reuse=full)
- `IOS-BATTERY-QUANTA-CASEPCT-001` 배터리 케이스 결합 잔량을 상태바 배터리에 표시 (_UIStatusBarData setMainBatteryEntry:) — hbang/Quanta (source_analysis, reuse=full)
- `IOS-BATTERY-RSB-HEALTH-001` 배터리 성능 상태(최대 용량)를 IOKit BMS 값으로 표시 — 551UK/Replaced-Screen-Battery (source_analysis, reuse=reference-only)
- `IOS-BATTERY_CHARGING-JIKAN-IOKIT-003` IOPMPowerSource에서 배터리·충전기 정보 읽기 — waruhachi/Jikan (source_analysis, reuse=reference-only)
- `IOS-BATTERY_CHARGING-JIKAN-LSESTIMATE-001` 잠금화면 날짜 줄/인라인 위젯에 충전 완료 예상 시간 표시 — waruhachi/Jikan (source_analysis, reuse=reference-only)
- projects: MTACS/Ampere, kissalexandra/BatteryBuddy, waruhachi/Jikan, BestAIApps/Bootstra-AI-App, atar13/Vaon, Andrew6rant/VerticalBatteryDrain, hbang/Quanta, ipadkid358/BatteryStatus, tomaszpoliszuk/ActivatorListenerForPowercuff, 551UK/Replaced-Screen-Battery

### 밝기/색상/회전 / Brightness, color & rotation (`display`) — 9 features
- `IOS-DISPLAY-ABS-BRIGHTNESS-001` 화면 밝기 설정 + 화이트 포인트 감소 + 자동 밝기 토글 (버전별 API) — jschiefner/advanced-brightness-slider-tweak (source_analysis, reuse=reference-only)
- `IOS-DISPLAY-CARPLAYCAST-BLANK-001` 화면 꺼짐 상태에서도 애니메이션/동영상 렌더링 유지 (BKSDisplayServicesSetScreenBlanked) — EthanArbuckle/carplay-cast (source_analysis, reuse=full)
- `IOS-DISPLAY-CARPLAYCAST-ORIENT-001` 다른 앱의 화면 방향 강제 지정 (분산 알림 + _setRotatableViewOrientation) — EthanArbuckle/carplay-cast (source_analysis, reuse=full)
- `IOS-DISPLAY-CONFIRMROTATE-APPMASK-002` 전면 앱의 지원 방향(supportedInterfaceOrientations) 조회 및 앱별 제외 — GoldenAppleGuy/confirmrotate-reborn (source_analysis, reuse=full)
- `IOS-DISPLAY-CONFIRMROTATE-HOLD-001` 화면 회전 보류: SpringBoard 방향 파이프라인에 고정 방향 주입 (iOS 15~26) — GoldenAppleGuy/confirmrotate-reborn (source_analysis, reuse=full)
- `IOS-DISPLAY-CONFIRMROTATE-ORLOCK-003` 회전 확인 버튼 오버레이 창 + 회전 잠금 연동 + CC 토글 — GoldenAppleGuy/confirmrotate-reborn (source_analysis, reuse=full)
- `IOS-DISPLAY-SHOWMYTOUCHES-INDICATOR-001` 터치 표시 (화면 녹화 중에만 옵션, 모프/혜성 효과) — dayanch96/ShowMyTouches (source_analysis, reuse=reference-only)
- `IOS-DISPLAY-SHOWTOUCH-INDICATOR-001` 화면 터치 위치 표시 (Orion Swift, UIWindow sendEvent 스위즐) — p-x9/ShowTouch (source_analysis, reuse=full)
- `IOS-DISPLAY-TROLLPAD-ROTATE-001` 홈 화면/잠금 화면 가로·뒤집기 회전 허용 — khanhduytran0/TrollPad (source_analysis, reuse=reference-only)
- projects: GoldenAppleGuy/confirmrotate-reborn, nst/iOS-Runtime-Headers, bryanjclark/SwiftTweaks, hbang/Alderis, hack0z/itrace, dayanch96/ShowMyTouches, therealFoxster/DontEatMyContent, jkhsjdhjs/youtube-native-share, jschiefner/advanced-brightness-slider-tweak, junhoyeo/awesome-jailbreak

### 시스템 애니메이션 / System animations (`animations`) — 17 features
- `IOS-ANIM-TRANSMSG-NAVTRANSITION-001` 메시지 앱 대화 화면 진입/복귀에 커스텀 인터랙티브 전환 애니메이션 — aydenp/TranslucentMessages (source_analysis, reuse=full)
- `IOS-ANIMATIONS-CYLINDER-LUA-002` SpringBoard에 LuaJIT 내장해 사용자 스크립트로 애니메이션 정의 — rweichler/cylinder (source_analysis, reuse=reference-only)
- `IOS-ANIMATIONS-CYLINDER-LUABRIDGE-003` Lua↔UIView/CALayer 브리지 (alpha, transform, rotate/translate/scale) — rweichler/cylinder (source_analysis, reuse=reference-only)
- `IOS-ANIMATIONS-CYLINDER-PAGESCROLL-001` 홈 화면 페이지 스와이프 시 아이콘 3D 애니메이션 (스크롤 오프셋 기반) — rweichler/cylinder (source_analysis, reuse=reference-only)
- `IOS-ANIMATIONS-CYLREBORN-LAUNCHZOOM-003` 페이지 효과 중 앱 실행/닫기 확대 애니메이션 아이콘 위치 보정 — ryannair05/Cylinder-Reborn (source_analysis, reuse=full)
- `IOS-ANIMATIONS-CYLREBORN-LUA-002` SpringBoard 내장 Lua 스크립트 엔진 (효과 스크립트 샌드박스) — ryannair05/Cylinder-Reborn (source_analysis, reuse=full)
- `IOS-ANIMATIONS-CYLREBORN-PAGESCROLL-001` 홈 화면 페이지 넘김 3D 효과 (큐브 등) – 스크롤 시 아이콘 변형 — ryannair05/Cylinder-Reborn (source_analysis, reuse=full)
- `IOS-ANIMATIONS-LSRESTORE-UNLOCKANIM-008` 잠금해제 전환 애니메이션 파라미터 변경 — aronsz26/LockScreenRestore (source_analysis, reuse=adapt)
- `IOS-ANIMATIONS-NOSLOWANIM-FACTOR-001` SpringBoard 전체 애니메이션 속도 배율 (slowDownFactor, iOS 7~9) — singhofmarco/NoSlowAnimations (source_analysis, reuse=full)
- `IOS-ANIMATIONS-SBTWEAKER-DRAGCOEF-013` 시스템 애니메이션 속도 조절 (UIAnimationDragCoefficient 전역 변수 직접 기록) — kolbicz/SBTweaker (source_analysis, reuse=full)
- `IOS-ANIMATIONS-SBTWEAKER-FASTCOPY-017` 복사/붙여넣기 메뉴 즉시 표시 (Fast Copy) — kolbicz/SBTweaker (source_analysis, reuse=full)
- `IOS-ANIMATIONS-SBTWEAKER-FASTTRANS-015` 앱 내 화면 전환/시트 애니메이션 가속 (CALayer addAnimation 클램프) — kolbicz/SBTweaker (source_analysis, reuse=full)
- … 5 more: `kb.py search --category animations ...`
- projects: ryannair05/Cylinder-Reborn, theos/headers, rweichler/cylinder, dayanch96/ShowMyTouches, Hoangdus/Speedster, TouchFriend/BiliBiliTweak, AnthoPakPak/PanCake, owngoal-dev/WTVRBGLauncher, tomaszpoliszuk/AppSwitcherController, Stealth2115/Ios26-anim

### 테마/디자인 / Theming & design (`theming`) — 16 features
- `IOS-THEMING-ANEMONE-BUNDLEREDIRECT-001` 테마 엔진: NSBundle 리소스 경로를 /Library/Themes로 리다이렉트 — AnemoneTeam/Anemone-OSS (source_analysis, reuse=reference-only)
- `IOS-THEMING-ANEMONE-CGIMAGE-002` CGImageSource 파일 로드 함수 후킹으로 이미지 테마 적용 — AnemoneTeam/Anemone-OSS (source_analysis, reuse=reference-only)
- `IOS-THEMING-ANEMONE-NORESPRING-003` 리스프링 없이 테마 적용 (아이콘 뷰 재사용 리셋) — AnemoneTeam/Anemone-OSS (source_analysis, reuse=reference-only)
- `IOS-THEMING-COZYBADGES-DOMINANT-002` 아이콘 대표색(주색) 추출해 라벨 색칠 — NoisyFlake/CozyBadges (source_analysis, reuse=full)
- `IOS-THEMING-HEARTLINES-ARTWORKCOLOR-003` 재생 중인 앨범 아트 색상으로 잠금화면 텍스트 색 변경 — waruhachi/Heartlines (source_analysis, reuse=full)
- `IOS-THEMING-KATTERY-GLOW-001` 상태바 배터리/Wi-Fi/셀룰러 아이콘 색상과 글로우(그림자) 커스터마이즈 — R31GNDEV/Kattery (source_analysis, reuse=adapt)
- `IOS-THEMING-LIBCOLORPICKER-ALERT-002` 어디서나 띄우는 색상 선택 팝업 (PFColorAlert, 별도 UIWindow) 과 'hex:alpha' 파서 — atomikpanda/libcolorpicker (source_analysis, reuse=full)
- `IOS-THEMING-MATCHLABELS-AVGCOLOR-001` 아이콘 평균색으로 라벨 글자색 맞추기 — NightwindDev/MatchingIconLabels (source_analysis, reuse=full)
- `IOS-THEMING-NEONBOARD-ASSETS-002` 앱/시스템 UI 이미지(에셋 카탈로그·SF 심볼) 테마 적용 — ArtikusHG/NeonBoard (source_analysis, reuse=reference-only)
- `IOS-THEMING-NEONBOARD-ICONBUNDLES-001` 테마 아이콘 교체 (LaunchServices 아이콘 정보 후킹, IconBundles) — ArtikusHG/NeonBoard (source_analysis, reuse=reference-only)
- `IOS-THEMING-NEONBOARD-ICONFX-009` 아이콘 효과(언더레이/오버레이) 사전 렌더링 캐시 — ArtikusHG/NeonBoard (source_analysis, reuse=reference-only)
- `IOS-THEMING-NEONBOARD-MASKS-003` 아이콘 모양(마스크) 변경 및 폴더 아이콘 마스크 — ArtikusHG/NeonBoard (source_analysis, reuse=reference-only)
- … 4 more: `kb.py search --category theming ...`
- projects: NoisyFlake/MagmaEvo, belubruh123/Velvet3, nst/iOS-Runtime-Headers, theos/theos, 34306/FilzaJailedDS, Xplo8E/Liter8, hbang/Alderis, Kyle-Hosman/xdj-az-mods, kissalexandra/Eneko, ryannair05/ApolloAPI

### 카메라 / Camera (`camera`) — 10 features
- `IOS-CAMERA-BEGONECIA-CAMLOC-002` 카메라 입력 제거 및 위치 델리게이트 차단 (AVCaptureSession/CLLocationManager) — Jond-ie/begonecia (source_analysis, reuse=full)
- `IOS-CAMERA-BULB-TORCHSTATE-001` 손전등 켜짐 감지 후 상태바 아이콘 표시 (AVFlashlight/AVCaptureDevice 토치 훅) — noahsaso/Bulb (source_analysis, reuse=full)
- `IOS-CAMERA-CAMERAFLIP-FLIPREC-001` 녹화 중 끊김 없이 전/후면 카메라 전환 (AVAssetWriter 자체 녹화) — mbucc9000/CameraFlip (source_analysis, reuse=full)
- `IOS-CAMERA-CAMERALEVEL-LEVEL-001` 카메라 격자에 수평계 표시 (CoreMotion 중력) — mbucc9000/CameraLevel (source_analysis, reuse=full)
- `IOS-CAMERA-MIRRORFRONT-SAVE-001` 전면 카메라 사진/동영상을 미리보기처럼 좌우반전 저장 — mbucc9000/MirrorFront (source_analysis, reuse=full)
- `IOS-CAMERA-MUTELOCK-BLOCK-001` 카메라/마이크 차단: AVCaptureSession 입력 거부 + 녹음 권한 거부 + AudioUnitRender 입력 0 (임시 해제 지원) — Yousef-Dev921/MuteLock (source_analysis, reuse=full)
- `IOS-CAMERA-NME-LONGEXPOSURE-001` 카메라 야간 모드 노출 시간 최대 수 분까지 연장 (천체 사진) — 34306/NightModeExtender (source_analysis, reuse=reference-only)
- `IOS-CAMERA-RECORDPAUSE-PAUSE-001` 카메라 앱 동영상 녹화 일시정지/재개 버튼 추가 — PoomSmart/RecordPause (source_analysis, reuse=reference-only)
- `IOS-CAMERA-TAPVIDEOCFG-VIDEOCFG-001` 카메라 앱에서 해상도/프레임률 표시를 탭해 비디오 구성 변경 — PoomSmart/TapVideoConfig (source_analysis, reuse=full)
- `IOS-CAMERA-ZOOMSLIDER-DIAL-001` 카메라 줌을 다이얼형(신형) 컨트롤로 강제 — tomaszpoliszuk/CameraZoomSlider (source_analysis, reuse=reference-only)
- projects: PoomSmart/TapVideoConfig, hanleyweng/iOS-Stereoscopic-ARKit-Template, 34306/NightModeExtender, PoomSmart/RecordPause, tomaszpoliszuk/CameraZoomSlider, noahsaso/Bulb, NathanJ60/TikTokVirtualCam, Bemly/mowanbox-mc, mbucc9000/QRScanner, awolfafterdark/Vcam

### 오디오/미디어 / Audio & media (`audio_media`) — 27 features
- `IOS-AUDIO-AL4MUSIC-MEDIACMDS-001` 음악 제어 액션 (좋아요/싫어요/탐색 시작·끝/반복/셔플) - SBMediaController _sendMediaCommand: — tomaszpoliszuk/ActivatorListenersForMusicApp (source_analysis, reuse=adapt)
- `IOS-AUDIO-BEGONECIA-MICZERO-001` 마이크 입력 전역 무음화 (AudioUnitRender/AudioQueue 입력 버퍼 0으로) — Jond-ie/begonecia (source_analysis, reuse=full)
- `IOS-AUDIO-CRESCENDO-HUDSUPPRESS-002` cross-process 상태(notify_set_state)로 시스템 볼륨 HUD 억제 및 다이내믹 아일랜드 제스처 차단 — Yves000/Crescendo (source_analysis, reuse=reference-only)
- `IOS-AUDIO-CRESCENDO-LSVOLUME-001` 잠금화면 미디어 플레이어에 숨겨진 볼륨 슬라이더 다시 켜기 (iOS 16~26) — Yves000/Crescendo (source_analysis, reuse=reference-only)
- `IOS-AUDIO-MAGMAEVO-NOWPLAYING-005` 제어 센터/잠금화면 미디어 컨트롤(재생 버튼·시간바·라벨) 색상 변경 — NoisyFlake/MagmaEvo (source_analysis, reuse=full)
- `IOS-AUDIO-MICSELECT-INPUTROUTE-001` 앱 마이크 입력 강제 선택 (내장 마이크/헤드셋) — AVAudioSession setPreferredInput — lemonde21/MicSelect (source_analysis, reuse=full)
- `IOS-AUDIO-MPCC-COLOR-001` iOS 16 미디어 플레이어 요소별 색상 지정 (updateVisualStyling 무력화) — NightwindDev/MusicPlayerControlsColor (source_analysis, reuse=full)
- `IOS-AUDIO-NEXTUP3-IPC-002` 미디어 앱(제공자) ↔ MediaRemoteUI/SpringBoard(표시) 간 LightMessaging + libSandy IPC — Yves000/NextUp3 (source_analysis, reuse=reference-only)
- `IOS-AUDIO-NEXTUP3-MEDIAREMOTE-003` MediaRemote로 현재 재생 앱 추적 및 재생 명령 전송 (dlsym) — Yves000/NextUp3 (source_analysis, reuse=reference-only)
- `IOS-AUDIO-PDSTM-NOPAUSE-001` 다른 앱이 배경 음악을 끊지 않도록 AVAudioSession MixWithOthers 강제 — mikey820/PleaseDontStopTheMusic (source_analysis, reuse=reference-only)
- `IOS-AUDIO-SOUNDDECK-NATIVEVOL-002` AVPlayer/AVAudioPlayer/AudioQueue 네이티브 볼륨 어댑터 + MixWithOthers 강제 — repos1tory/SoundDeck (source_analysis, reuse=full)
- `IOS-AUDIO-SOUNDDECK-PCMGAIN-001` 앱별 PCM 게인: RemoteIO 렌더 콜백 교체 / 렌더 노티파이로 샘플 스케일링 (램프 포함) — repos1tory/SoundDeck (source_analysis, reuse=full)
- … 15 more: `kb.py search --category audio_media ...`
- projects: brendonjkding/VolumeMixer, itsnebulalol/ding, midkin/SmartVolumeControl3, Jond-ie/begonecia, repos1tory/SoundDeck, Rov3r/scmusicplus, alienware377/RootlessViPER4Android, dlevi309/ipatool-ios, kissalexandra/Diary, mikey820/PleaseDontStopTheMusic

### Safari / Safari (`safari`) — 14 features
- `IOS-SAFARI-FLOATSAFARI-CAPSULE-001` 사파리 하단 탭 바를 떠 있는 캡슐(iOS 15 베타 스타일)로 — NightwindDev/FloatingSafari (source_analysis, reuse=full)
- `IOS-SAFARI-SAFARIPLUS-BIOAUTH-001` Face ID/Touch ID로 탭/개인정보 모드 보호 — opa334/SafariPlus (source_analysis, reuse=full)
- `IOS-SAFARI-SAFARIPLUS-CTXMENU-001` 링크 길게 누르기 메뉴에 항목 추가 (반대 모드로 열기) — opa334/SafariPlus (source_analysis, reuse=full)
- `IOS-SAFARI-SAFARIPLUS-DESKTOP-001` 탭 전환기 데스크톱 모드 전역 스위치 / 사용자 에이전트 변경 — opa334/SafariPlus (source_analysis, reuse=full)
- `IOS-SAFARI-SAFARIPLUS-DOWNLOAD-001` 사파리 다운로드 가로채기 + 백그라운드 다운로드 매니저 — opa334/SafariPlus (source_analysis, reuse=full)
- `IOS-SAFARI-SAFARIPLUS-HTTPS-001` 강제 HTTPS (예외 사이트 지원) — opa334/SafariPlus (source_analysis, reuse=full)
- `IOS-SAFARI-SAFARIPLUS-LIFECYCLE-001` 사파리 종료/백그라운드 시 탭 자동 닫기·데이터 삭제·모드 전환 — opa334/SafariPlus (source_analysis, reuse=full)
- `IOS-SAFARI-SAFARIPLUS-LOCKTAB-001` 사파리 탭 잠금 (닫기 방지) — opa334/SafariPlus (source_analysis, reuse=full)
- `IOS-SAFARI-SAFARIPLUS-NEWTAB-001` 링크를 항상 새 탭(백그라운드)에서 열기 — opa334/SafariPlus (source_analysis, reuse=full)
- `IOS-SAFARI-SAFARIPLUS-SEARCHENGINE-001` 사파리 사용자 지정 검색 엔진 추가 — opa334/SafariPlus (source_analysis, reuse=full)
- `IOS-SAFARI-SAFARIPLUS-TOOLBAR-001` 사파리 툴바 버튼 순서 변경/커스텀 버튼 추가 — opa334/SafariPlus (source_analysis, reuse=full)
- `IOS-SAFARI-SAFARIPLUS-UPLOAD-001` 웹 파일 업로드에 로컬 파일 선택 옵션 추가 — opa334/SafariPlus (source_analysis, reuse=full)
- … 2 more: `kb.py search --category safari ...`
- projects: opa334/SafariPlus, nabla-c0d3/ssl-kill-switch2, Samgisaninja/sillyo, Skittyblock/LiveSafari, Computershik73/Venetium-iOS, NightwindDev/FloatingSafari, M4cs/Ocean, BaklaLabs/BaklaFox, eltongo/fileProto, Qusic/ContinuityBrowser

### 사진 앱 / Photos app (`photos`) — 5 features
- `IOS-PHOTOS-CLEANSHOT-NOSTATUSBAR-001` 상태바 없이 스크린샷 저장(상단 20pt 잘라내기) — SBScreenShotter saveScreenshot: 대체 + SBScreenFlash — noahsaso/CleanShot (source_analysis, reuse=full)
- `IOS-PHOTOS-SHAMSARA-DATES-001` 사진 앱 날짜를 다른 달력(이란력)으로 표시 + 사진 날짜로 캘린더 열기·날짜별 사진 보기 — PUPhotoBrowserTitleViewController / PUPhotosSectionHeaderView — MilMit/Shamsara (source_analysis, reuse=full)
- `IOS-PHOTOS-SMALLTWEAKS-KAIA-001` 사진 앱 '가려진 항목' 앨범 열 때 Touch ID/암호 요구 + 제어센터 토글 (Kaia) — Luki120/SmallTweaks (source_analysis, reuse=adapt)
- `IOS-PHOTOS-SNAPVELA-PROBE-001` 사진 앱 삭제 확인·확대 배율 훅 지점 진단(관찰 전용) — PXPhotoKitDeletePhotosActionController / PUUserTransformView, ABI 검증 후 설치 — Allukardh/TweakRevival-Lab (source_analysis, reuse=full)
- `IOS-PHOTOS-XRKIT-NOSSPREVIEW-003` 스크린샷 왼쪽 아래 미리보기(썸네일) 끄고 바로 사진 앱에 저장 — SSScreenCapturer shouldUseScreenCapturerForScreenshots — oryanfang/xrkit (source_analysis, reuse=adapt)
- projects: 34306/NightModeExtender, Akebu/Nocturne, Sn50Repo/AppSelector, waruhachi/Call17, Allukardh/TweakRevival-Lab, mbucc9000/MirrorFront

### 음악 앱 / Music app (`music`) — 6 features
- `IOS-MUSIC-BETTERMUSIC-SWIFTSTYLE-001` 음악 앱(Swift) UI 재스타일링 — MusicApplication.* Swift 클래스를 %init 별칭으로 훅 + 크래시 루프 자동 안전 모드 — Rocketkid300/better-music (source_analysis, reuse=full)
- `IOS-MUSIC-CLEANERDLMUSIC-SONGCELL-001` 음악 앱 다운로드된 곡 셀에서 다운로드 아이콘·… 버튼 숨기고 제목 영역 넓히기 — Swift 트윅에서 MusicApplication.SongCell layoutSubviews 훅 — NightwindDev/CleanerDownloadedMusic (source_analysis, reuse=full)
- `IOS-MUSIC-LYRICATION-SYNCLYRICS-001` 재생 위치에 맞춘 실시간 가사 줄 계산·브로드캐스트 (MediaRemote 타이밍) — thatmarcel/lyrication (source_analysis, reuse=reference-only)
- `IOS-MUSIC-MUSICREMOTE-LOVE-002` 현재 곡 '좋아요(Love)' 설정 — MPMediaLibrary setValues:forProperties:forItemPersistentIDs: — saihgupr/musicremote (source_analysis, reuse=full)
- `IOS-MUSIC-MUSICREMOTE-QUEUE-001` CLI에서 음악 앱 큐 제어 (앨범/아티스트/스토어ID 큐잉, 재생, 탐색) — 파일+Darwin 알림 브리지 — saihgupr/musicremote (source_analysis, reuse=full)
- `IOS-MUSIC-NEXTUP3-QUEUE-001` Apple Music 재생 대기열(다음 곡) 읽기 및 다음 곡 건너뛰기/제거 — Yves000/NextUp3 (source_analysis, reuse=reference-only)
- projects: gilshahar7/NotifyMusic, Yves000/NextUp3, MeloDreek/Music-Tag-Editor, PoomSmart/YouMusicPiP, owngoal-dev/ArtworkSpinner, Stiven-Gjekaj/Groovelet, NightwindDev/CleanerDownloadedMusic, NightwindDev/MusicPlayerColor, realAndi/carLy, thatmarcel/lyrication

### 설정 앱 / Settings app (`settings_app`) — 7 features
- `IOS-CONTROLCENTER-CCSUPPORT-SETTINGS-005` 설정 앱 제어 센터 목록에 모듈별 설정 페이지/리셋 버튼 추가 — opa334/CCSupport (source_analysis, reuse=full)
- `IOS-SETTINGS-OLDSETTINGS-IOS14LOOK-001` 설정 앱을 iOS 14 스타일(둥근 모서리 없는 grouped 테이블)로 — NightwindDev/OldSettings (source_analysis, reuse=full)
- `IOS-SETTINGS-POWERSETTINGS-NAVBTN-001` 설정 앱 루트 화면에 버튼 추가 (Swift + MSHookMessageEx, iOS 18 SwiftUI 대응) — NightwindDev/PowerSettings (source_analysis, reuse=full)
- `IOS-SETTINGS-RSB-HIDEWARN-002` 설정 앱의 '정품 부품 확인 불가' 경고/부품 이력 섹션 숨기기 (표시만) — 551UK/Replaced-Screen-Battery (source_analysis, reuse=reference-only)
- `IOS-SETTINGS-SETCOLLAPSE-SECTIONS-001` 설정 앱 섹션 접기/펼치기 (접힌 섹션은 아이콘 가로 스크롤) — shiftcmdk/SettingsCollapse (source_analysis, reuse=reference-only)
- `IOS-SETTINGS-TROLLPAD-SPECREDIRECT-001` Apple 설정 패널의 스펙 키를 리다이렉트/비활성화 — khanhduytran0/TrollPad (source_analysis, reuse=reference-only)
- `IOS-SETTINGS-WIFIPW-SHOW-001` 설정 앱 Wi-Fi 상세에서 저장된 비밀번호 보기/복사 (iOS 16 미만) — NightwindDev/SettingsWiFiPassword (source_analysis, reuse=full)
- projects: hbang/libcephei, DHowett/preferenceloader, opa334/CCSupport, NightwindDev/PowerSettings, nabla-c0d3/ssl-kill-switch2, CreatureSurvive/TweakSettings, NguyenASang/SNMessenger, zhaojiafu/zhaojiafutheos, AnthoPakPak/QuickPrefs, Mark02-2012/YTPlaybackFix

### 트윅 설정 라이브러리 / Tweak preference libraries (`tweak_prefs`) — 18 features
- `IOS-PREFS-CARPLAYCAST-APPLIST-001` 설정 번들이 SpringBoard에 설치 앱 목록+아이콘 요청 (분산 알림 IPC) — EthanArbuckle/carplay-cast (source_analysis, reuse=full)
- `IOS-PREFS-PRELOADER-ENTRY-001` PreferenceLoader: 설정 앱에 트윅 설정 항목 로드 (/Library/PreferenceLoader/Preferences) — DHowett/preferenceloader (source_analysis, reuse=reference-only)
- `IOS-PREFS-SAFARIPLUS-LIBSANDY-001` 샌드박스 앱에서 트윅 설정 plist 읽기/쓰기 (libSandy) — opa334/SafariPlus (source_analysis, reuse=full)
- `IOS-THEMING-CEPHEI-APPEARANCE-006` HBAppearanceSettings로 설정 화면 틴트/내비바/셀 색상 일괄 지정 — hbang/libcephei (source_analysis, reuse=adapt)
- `IOS-TWEAKPREFS-ACTIVATOR-SETTINGS-003` 내 설정 화면에 Activator 이벤트/리스너 설정 컨트롤러 삽입 — rpetrich/libactivator (source_analysis, reuse=reference-only)
- `IOS-TWEAKPREFS-ALTLIST-BUNDLELESS-006` 번들 없이 PreferenceLoader entry.plist만으로 앱 목록 설정 만들기 — opa334/AltList (source_analysis, reuse=full)
- `IOS-TWEAKPREFS-CEPHEI-CFPREFSD-003` cfprefsd sandbox_check 훅으로 샌드박스 앱에 트윅 설정 도메인 허용 — hbang/libcephei (source_analysis, reuse=adapt)
- `IOS-TWEAKPREFS-CEPHEI-CONTAINER-002` 샌드박스 앱 안에서 트윅 설정 도메인 읽기/쓰기 (컨테이너 우회 CFPreferences) — hbang/libcephei (source_analysis, reuse=adapt)
- `IOS-TWEAKPREFS-CEPHEI-HBLIST-004` HBListController: specifierPlist 자동 로드, iOS 버전 필터, SF Symbol 아이콘 — hbang/libcephei (source_analysis, reuse=adapt)
- `IOS-TWEAKPREFS-CEPHEI-HBPREFS-001` HBPreferences: 변수 포인터 등록으로 프로세스 간 실시간 설정 반영 — hbang/libcephei (source_analysis, reuse=adapt)
- `IOS-TWEAKPREFS-CEPHEI-SLIDER-009` PSSliderCell 값 탭 시 숫자 직접 입력 팝업 — hbang/libcephei (source_analysis, reuse=adapt)
- `IOS-TWEAKPREFS-CEPHEI-SUPPORT-008` 지원 메일 작성기: 기기 정보와 설정 plist 첨부 — hbang/libcephei (source_analysis, reuse=adapt)
- … 6 more: `kb.py search --category tweak_prefs ...`
- projects: hbang/libcephei, opa334/AltList, DHowett/preferenceloader, NightwindDev/PowerSettings, donato-fiore/GameSeagull, rpetrich/libactivator, MTACS/TweakGuide, CreatureSurvive/TweakSettings, doraorak/launchbad, atomikpanda/libcolorpicker

### 파일/패키지 관리 / Files & package management (`files_packages`) — 12 features
- `IOS-FILESPKG-CEPHEI-PKGCELL-007` HBPackageTableCell: 패키지 셀에서 Sileo/Zebra로 패키지 페이지 열기 — hbang/libcephei (source_analysis, reuse=adapt)
- `IOS-FILESPKG-CYDELETE-OWNER-002` 앱 번들의 소유 dpkg 패키지 찾기(/var/lib/dpkg/info/*.list 스캔) 후 apt로 제거 — ryanb93/CyDelete (source_analysis, reuse=reference-only)
- `IOS-FILESPKG-IAMLAZY-DPKGLOCK-004` 중단된 dpkg 감지(updates/tmp.i)와 잠금 해제·--configure -a 복구 — L1ghtmann/IAmLazy (source_analysis, reuse=full)
- `IOS-FILESPKG-RPATCHER-RULESET-002` rootless 경로 변환 규칙(블랙리스트/부트스트랩 목록)과 control·plist·스크립트 변환 — NightwindDev/rootless-patcher (source_analysis, reuse=full)
- `IOS-FILESPKG-SILEO-APTINSTALL-001` apt-get 설치 트랜잭션 실행과 진행률(Status-Fd)·finish 프로토콜 파싱 — Sileo/Sileo (source_analysis, reuse=adapt)
- `IOS-FILESPKG-SILEO-APTSIMULATE-002` apt-get -s JSON 출력으로 의존성/충돌 사전 계산 — Sileo/Sileo (source_analysis, reuse=adapt)
- `IOS-FILESPKG-SILEO-CONTROLPARSE-004` C로 구현한 고속 deb control 파서와 dpkg 버전 비교 — Sileo/Sileo (source_analysis, reuse=adapt)
- `IOS-FILESPKG-SILEO-REPOREFRESH-003` 저장소 새로고침: Release/Packages 압축 포맷 순차 시도와 GPG 서명·해시 검증 — Sileo/Sileo (source_analysis, reuse=adapt)
- `IOS-FILESPKG-SILEO-URLSCHEME-008` sileo:// URL 스킴으로 패키지 페이지 열기와 저장소 요청 헤더 — Sileo/Sileo (source_analysis, reuse=adapt)
- `IOS-FILESPKG-TWEAKGUIDE-CONTROL-006` deb control 파일 필드 설명 (Package, Depends, Architecture, Section) (가이드 4장) — MTACS/TweakGuide (source_analysis, reuse=reference-only)
- `IOS-FILESPKG-ZEBRA-PARSEL-003` Packages/Release 파일을 C로 파싱해 SQLite에 적재 (Parsel) — zbrateam/Zebra (source_analysis, reuse=reference-only)
- `IOS-FILESPKG-ZEBRA-QUEUE-002` 설치 대기열을 단계별 apt/dpkg 명령으로 변환 (필수 패키지 제거는 dpkg) — zbrateam/Zebra (source_analysis, reuse=reference-only)
- projects: L1ghtmann/IAmLazy, theos/dm.pl, Sileo/Sileo, zbrateam/Zebra, ProcursusTeam/Procursus, TheResonanceTeam/TrollApps, 34306/FilzaJailedDS, 0xjohnnydev/FilzaSlop, seemoo-lab/CellGuard, FouadRaheb/Regram-for-Instagram

### 백업/복원 / Backup & restore (`backup_restore`) — 4 features
- `IOS-BACKUP-IAMLAZY-REBUILDDEBS-001` 설치된 트윅을 dpkg status/info에서 .deb로 재구성해 tar.gz 백업 — L1ghtmann/IAmLazy (source_analysis, reuse=full)
- `IOS-BACKUP-IAMLAZY-RESTORE-002` 백업 복원: 부트스트랩/rootless 일치 검증 후 dpkg -i 순차 설치와 apt -f 정리 — L1ghtmann/IAmLazy (source_analysis, reuse=full)
- `IOS-BACKUP-LCBACKUP-AEAJOURNAL-001` 암호화 전체 백업(Apple Encrypted Archive) + 저널 기반 안전 복원(중단 시 롤백) — LiveContainer 앱/데이터 — caliboycoder/LiveContainerBackupRestore (source_analysis, reuse=full)
- `IOS-BACKUP-ZEBRA-SOURCES-005` 저장소 목록 내보내기/가져오기 (.list deb 형식, .sources deb822 형식) — zbrateam/Zebra (source_analysis, reuse=reference-only)
- projects: L1ghtmann/IAmLazy, 34306/watched, matteozappia/DynamicCowTS, ichitaso/IconOrder, ichitaso/NonceSetX, NepetaDev/IconState, Yuie3/EdgeSyncFix, caliboycoder/LiveContainerBackupRestore

### iPadOS 전용 / iPadOS specific (`ipados`) — 6 features
- `IOS-IPADOS-APPLIBCTRL-IPADLAYOUT-004` iPad 앱 보관함 레이아웃 보정 (검색 배경·폴더 폭·아이콘 간격) — tomaszpoliszuk/AppLibraryController (source_analysis, reuse=reference-only)
- `IOS-IPADOS-MILKYWAY-MEDUSA-001` 앱별 멀티태스킹(Split View) 지원 강제 (isMedusaCapable) — 34306/MilkyWayReborn (source_analysis, reuse=reference-only)
- `IOS-IPADOS-SPLITVIEWENABLER-MEDUSA-001` Slide Over만 되는 iPad에서 Split View 활성화 (medusaCapabilities) — itsAllexB/SplitViewEnabler-iOS12 (source_analysis, reuse=reference-only)
- `IOS-IPADOS-TROLLPAD-IDIOM-001` 특정 SpringBoard 코드 경로에서만 iPad idiom 위장 — khanhduytran0/TrollPad (source_analysis, reuse=reference-only)
- `IOS-IPADOS-TROLLPAD-MEDUSA-001` 아이폰에서 Split View/Slide Over 활성화 — khanhduytran0/TrollPad (source_analysis, reuse=reference-only)
- `IOS-IPADOS-TROLLPAD-STAGEMGR-001` 아이폰 Stage Manager 활성화 + 외부 디스플레이 — khanhduytran0/TrollPad (source_analysis, reuse=reference-only)
- projects: andyching168/stagepad, TouchFriend/BiliBiliMApp, Aminark/legado-ios, khanhduytran0/TrollPad, BesiktasliSeba/MacStatusBarAndDock, amiamii1983/iosdm, tomaszpoliszuk/DockController, haikiseven/SwiftPili, tomaszpoliszuk/AppLibraryController, brendonjkding/ProperCCBackground

### 외부 키보드/마우스/트랙패드 / External keyboard, mouse & trackpad (`external_input`) — 4 features
- `IOS-EXTINPUT-ARROWFINALLY-CURSOR-001` iPad 마우스 포인터를 macOS 화살표로 교체(호버 모양 유지·회전·접근성 크기·자동 숨김) — pointeruid PUIDPointerShapeView — andyching168/arrow-finally (source_analysis, reuse=full)
- `IOS-EXTINPUT-CARBRIDGEPAD-BGGAMEPAD-001` 앱이 백그라운드여도 게임패드(DualSense/Xbox/MFi) 입력 계속 받기 — GCController shouldMonitorBackgroundEvents — adrielmendes28/CarBridgePad (source_analysis, reuse=full)
- `IOS-EXTINPUT-STAGEPAD-VHID-001` 가상 HID 마우스 장치 생성 (IOHIDUserDevice) — iPad를 트랙패드로 — andyching168/stagepad (source_analysis, reuse=full)
- `IOS-EXTINPUT-TROLLPAD-POINTER-001` 아이폰에서 포인터(마우스/트랙패드) 인터랙션·호버 활성화 — khanhduytran0/TrollPad (source_analysis, reuse=reference-only)
- projects: andyching168/stagepad, amineross/showcase, crazymind90/KeyboardTools, level3tjg/AlienIsolationPatch, andyching168/arrow-finally

### Apple 단축어 연동 / Apple Shortcuts integration (`shortcuts`) — 4 features
- `IOS-SHORTCUTS-CCSHORTCUT-BGRUN-002` 단축어를 앱 전환 없이 백그라운드 실행 (WFSpringBoardWorkflowRunnerClient) — dinhno12313/CCShortcutLauncher (source_analysis, reuse=full)
- `IOS-SHORTCUTS-SHARECUTS-SHARING-001` 단축어 파일 공유·구형 파일 허용·실행 진행 배너 숨기기 — dlevi309/Sharecuts (source_analysis, reuse=reference-only)
- `IOS-SHORTCUTS-TRIGGR-RUNSHORTCUT-011` 단축어(Shortcuts) 실행 액션 (URL 스킴) — Jond-ie/triggr (source_analysis, reuse=adapt)
- `IOS-SHORTCUTS-TRUECUTS-AUTORUN-001` 단축어 개인 자동화를 확인 없이 실행 + 단축어 파일 공유 허용 (iOS 13) — EthanRDoesMC/Truecuts (source_analysis, reuse=full)
- projects: dinhno12313/CCShortcutLauncher, EthanRDoesMC/Truecuts, dlevi309/Sharecuts, 0xilis/QMCDumper-Simulator, skfallin/ShortcutsNoConfirm

### 시스템 유틸리티 / System utilities (`system_utility`) — 12 features
- `IOS-SYSUTIL-CEPHEI-RESPRING-005` HBRespringController: FBSSystemService로 리스프링 후 설정 화면 복귀 — hbang/libcephei (source_analysis, reuse=adapt)
- `IOS-SYSUTIL-IAMLAZY-SETUIDHELPER-003` 부모 프로세스 inode 검증하는 setuid root 헬퍼 (명령 서브커맨드 고정) — L1ghtmann/IAmLazy (source_analysis, reuse=full)
- `IOS-SYSUTIL-KAYOKO-CLIPHISTORY-001` 클립보드 기록 관리자 (데몬 감시 + SpringBoard 오버레이 + 키보드 예측바 버튼) — kissalexandra/Kayoko (source_analysis, reuse=reference-only)
- `IOS-SYSUTIL-POWERSETTINGS-POWER-001` 리스프링/안전 모드/유저스페이스 재부팅/재부팅/종료 실행 — NightwindDev/PowerSettings (source_analysis, reuse=full)
- `IOS-SYSUTIL-QUICKREFRESH-NOTIFY-001` Darwin 알림으로 리스프링/userspace 재부팅/재시작/종료 실행 (SpringBoard 헬퍼) — Checkm8ra1n/QuickRefresh-Helper (source_analysis, reuse=adapt)
- `IOS-SYSUTIL-SILEO-BOOTSTRAP-006` rootless/rootful 부트스트랩 감지와 /var/jb 경로 접두사 결정 — Sileo/Sileo (source_analysis, reuse=adapt)
- `IOS-SYSUTIL-SILEO-ROOTSPAWN-005` 앱에서 root로 명령 실행: persona posix_spawn / setuid 헬퍼(부모 경로 검증) — Sileo/Sileo (source_analysis, reuse=adapt)
- `IOS-SYSUTIL-SILEO-UICACHE-007` 패키지 설치 후 변경된 .app만 골라 uicache -p 실행 — Sileo/Sileo (source_analysis, reuse=adapt)
- `IOS-SYSUTIL-SILEORESPRINGFIX-KILLALL-001` Sileo의 리스프링 버튼을 sbreload 대신 killall SpringBoard로 교체 (Swift 클래스 후킹) — NightwindDev/SileoRespringFix (source_analysis, reuse=full)
- `IOS-SYSUTIL-ZEBRA-ENV-006` 부트스트랩·prefix 감지와 안전한 PATH 구성, apt/dpkg 선택 — zbrateam/Zebra (source_analysis, reuse=reference-only)
- `IOS-SYSUTIL-ZEBRA-RESPRING-004` 리스프링/재부팅/uicache 단계적 폴백 (sbreload→launchctl→killall, userspace reboot→ldrestart→reboot) — zbrateam/Zebra (source_analysis, reuse=reference-only)
- `IOS-SYSUTIL-ZEBRA-ROOTCMD-001` ZBCommand: posix_spawn 래퍼 (persona root / supersling, CYDIA finish fd) — zbrateam/Zebra (source_analysis, reuse=reference-only)
- projects: lucasjacks0n/EggShell, Sileo/Sileo, zbrateam/Zebra, AhmedBafkir/DLiPA, sourcelocation/TrollTools, KpwnZ/Def1nit3lyN0tAJa1lbr3akTool, GeoSn0w/OpenJailbreak, iOSGuides/installing-trollstore, GeoSn0w/iDevice-Toolkit, Cannathea/afc2d-arm64

### 디버깅/안정성 / Debugging & stability (`debugging`) — 13 features
- `IOS-DEBUG-CEPHEI-HBPREFSCLI-010` hbprefs CLI 및 HBOutputForShellCommand (posix_spawn 셸 실행) — hbang/libcephei (source_analysis, reuse=adapt)
- `IOS-DEBUG-FLEX-ACTIVATE-001` FLEX 탐색기 활성화: 오버레이 UIWindow와 toggleExplorer — FLEXTool/FLEX (source_analysis, reuse=adapt)
- `IOS-DEBUG-FLEX-EXTEND-007` FLEX 확장: 전역 항목 등록, 키보드 단축키, 뷰 필터 — FLEXTool/FLEX (source_analysis, reuse=adapt)
- `IOS-DEBUG-FLEX-HEAP-003` 힙의 살아있는 객체 열거 (malloc zone 순회) — FLEXTool/FLEX (source_analysis, reuse=adapt)
- `IOS-DEBUG-FLEX-INVOKE-006` 런타임에서 임의 메서드 호출·인자 파싱 (NSInvocation) — FLEXTool/FLEX (source_analysis, reuse=adapt)
- `IOS-DEBUG-FLEX-NETWORK-004` NSURLSession/NSURLConnection 네트워크 요청 기록 (델리게이트 스위즐링) — FLEXTool/FLEX (source_analysis, reuse=adapt)
- `IOS-DEBUG-FLEX-OSLOG-005` 앱 내부에서 os_log 시스템 로그 스트리밍 (LoggingSupport SPI) — FLEXTool/FLEX (source_analysis, reuse=adapt)
- `IOS-DEBUG-FLEX-VIEWPICK-002` 탭 위치의 뷰 계층 선택 (숨김/비활성 뷰 포함) — FLEXTool/FLEX (source_analysis, reuse=adapt)
- `IOS-DEBUG-FLEXIT-ACTIVATOR-001` Activator 제스처로 현재 앱(또는 SpringBoard)에 FLEX 탐색기 열기 (notify_post 앱별 채널) — ipadkid358/FLEXit (source_analysis, reuse=adapt)
- `IOS-DEBUG-LOGOS-LOGIFY-005` logify.pl: 클래스 헤더로부터 모든 메서드 로깅 훅 자동 생성 — theos/logos (source_analysis, reuse=adapt)
- `IOS-DEBUG-LOOKINLOADER-INJECT-001` 선택한 앱에 LookinServer 주입해 UI 계층 2D/3D 검사 (흔들기 메뉴, AppList 앱별 토글) — creantan/LookinLoader (source_analysis, reuse=reference-only)
- `IOS-DEBUG-RESPRINGPROGRESS-INITCOUNT-002` SpringBoard 시작 진행률 추정: SB* 클래스 -init 호출 수 카운트 (런타임 스위즐링) — EthanArbuckle/RespringProgress (source_analysis, reuse=reference-only)
- … 1 more: `kb.py search --category debugging ...`
- projects: FLEXTool/FLEX, theos/logos, owngoal-dev/Touch-Viz, iSECPartners/Introspy-iOS, lich4/JBDev, SmileZXLee/ZXHookUtil, HierarchThurs/DYKiller, NSExceptional/FLEXing, rustymagnet3000/ios_debugger_challenge, dlevi309/ipatool-ios

### 3rd-party 앱 개선 / Third-party app tweaks (`app_tweaks_social`) — 4 features
- `IOS-APPTWEAK-DEMC-SAFEAREA-001` YouTube 전체화면 영상이 노치/다이내믹 아일랜드에 가리지 않게 (safe area 제약) — therealFoxster/DontEatMyContent (source_analysis, reuse=full)
- `IOS-APPTWEAK-YOUGROUP-GROUP-001` 호스트 앱 설정에 '트윅' 그룹 추가해 여러 트윅 설정 모으기 — PoomSmart/YouGroupSettings (source_analysis, reuse=full)
- `IOS-APPTWEAK-YTSETEX-INJECT-001` 서드파티 앱(YouTube) 설정 화면에 트윅 설정 섹션 주입 — PoomSmart/YTSettingsExamples (source_analysis, reuse=full)
- `IOS-STATUSBAR-DISCORDSTT-SCROLLTOTOP-001` 앱 안에서 상태바 탭으로 맨 위/최신으로 스크롤 (UIStatusBarManager handleTapAction:, Discord) — DimitarNestorov/DiscordScrollToTop (source_analysis, reuse=adapt)
- projects: PoomSmart/YTSettingsExamples, theos/theos, FouadRaheb/Watusi-for-WhatsApp, SoCuul/SCInsta, sourcelocation/DebToIPA, sourcelocation/TrollTools, FouadRaheb/Regram-for-Instagram, level3tjg/RedditFilter, haoict/tiktok-god, HierarchThurs/DYKiller

### 전화/메시지 앱 / Phone & Messages apps (`phone_messages`) — 3 features
- `IOS-PHONE-CALLENDTIME-LABEL-001` 최근 통화 상세에 통화 종료 시각 표시 — NightwindDev/CallEndTime (source_analysis, reuse=full)
- `IOS-PHONE-CALLMEMAYBE-CONFIRM-001` 최근 통화/즐겨찾기 탭 시 전화 걸기 전 확인창 — dayanch96/CallMeMaybe (source_analysis, reuse=reference-only)
- `IOS-PHONE-TRANSMSG-TRANSLUCENT-001` 메시지 앱 배경을 반투명(홈 배경화면 블러)으로 — aydenp/TranslucentMessages (source_analysis, reuse=full)
- projects: roothide/Developer, LiveContainer/LiveExec32, seemoo-lab/satellite-messenger, dayanch96/CallMeMaybe, ExcelCoin/RedirectVoWiFiTweak, Skittyblock/Spectrum, gilshahar7/ExactTime, aydenp/TranslucentMessages, rustymagnet3000/ios_devicecheck_app_attest, thatmarcel/crunchyrold

### Siri/Spotlight 검색 / Siri & Spotlight (`siri_search`) — 4 features
- `IOS-SIRI-DUODOCK-SPOTLIGHT-001` 버튼으로 Spotlight 검색 열기/닫기 (iOS 15-18 여러 API 폴백) — Hoangnguyennaaa/DuoDock (source_analysis, reuse=full)
- `IOS-SIRISEARCH-SBTWEAKER-SPOTDISMISS-021` Spotlight 결과 실행 후 검색창 닫고 검색어 지우기 — kolbicz/SBTweaker (source_analysis, reuse=full)
- `IOS-SIRI_SEARCH-LSHEYSIRI-VOICETRIGGER-001` 잠금화면 켜져 있을 때 충전 없이 '시리야' 활성화 — noahsaso/LockScreenHeySiri (source_analysis, reuse=full)
- `IOS-SIRI_SEARCH-SIRISPOTLIGHT-HANDOFF-001` Spotlight 검색어를 Siri에 텍스트로 넘기기 ('siri ...' + 취소) — gilshahar7/SiriSpotlight (source_analysis, reuse=reference-only)
- projects: SpartacusDev/Tweakio, NightwindDev/SearchDots, gilshahar7/SiriSpotlight, NightwindDev/HomeBarSiri, noahsaso/LockScreenHeySiri, guacforlife/MapsRecentre

### 위젯 / Widgets (`widgets`) — 8 features
- `IOS-WIDGETS-HSWIDGETS-EDITDRAG-004` 편집 모드에서 위젯 드래그·추가·삭제 및 아이콘 드래그 조정 — DGh0st/HSWidgets (source_analysis, reuse=full)
- `IOS-WIDGETS-HSWIDGETS-GRIDRESERVE-001` 홈 화면 아이콘 그리드에 위젯 자리 확보 (아이콘 좌표 재배치) — DGh0st/HSWidgets (source_analysis, reuse=full)
- `IOS-WIDGETS-HSWIDGETS-PLUGINAPI-002` 홈 화면 위젯 플러그인 API (번들 로더, HSWidgetViewController 서브클래스) — DGh0st/HSWidgets (source_analysis, reuse=full)
- `IOS-WIDGETS-HSWIDGETS-TODAYHOST-003` Today(오늘 보기) 위젯을 홈 화면에 호스팅 — DGh0st/HSWidgets (source_analysis, reuse=full)
- `IOS-WIDGETS-RWB-FORCEDARK-003` 위젯 강제 다크 모드 — owngoal-dev/RemoveWidgetBackground (source_analysis, reuse=full)
- `IOS-WIDGETS-RWB-RBSHAPE-001` 홈 화면 위젯 배경 제거 (렌더 프로세스 RBShape 크기 필터) — owngoal-dev/RemoveWidgetBackground (source_analysis, reuse=full)
- `IOS-WIDGETS-RWB-SBSNAPSHOT-002` SpringBoard 위젯 호스트의 배경 머티리얼·스냅샷 비활성화 — owngoal-dev/RemoveWidgetBackground (source_analysis, reuse=full)
- `IOS-WIDGETS-SBTWEAKER-ANYROW-004` 사용자 지정 격자에서 위젯을 아무 행/열에 배치 (iOS 17/18) — kolbicz/SBTweaker (source_analysis, reuse=full)
- projects: owngoal-dev/RemoveWidgetBackground, TouchFriend/BiliBiliMApp, TouchFriend/BiliBiliTweak, DGh0st/HSWidgets, 0xdbug/ReachInfo, waruhachi/Soko, Hoangdus/KonbanXV

### 다이내믹 아일랜드/라이브 액티비티 / Dynamic Island & Live Activities (`dynamic_island`) — 10 features
- `IOS-DYNAMIC_ISLAND-ISLANDSWIPE-IDLEHIDE-002` 다이내믹 아일랜드 비어 있을 때 검은 영역 숨기기 (GainMap 레이어) — chxhua2k7/IslandSwipe (source_analysis, reuse=reference-only)
- `IOS-DYNAMIC_ISLAND-ISLANDSWIPE-SWIPEHIDE-001` 다이내믹 아일랜드 요소(라이브 액티비티·통화·녹화 pill) 스와이프로 숨기기/복원 — chxhua2k7/IslandSwipe (source_analysis, reuse=reference-only)
- `IOS-DYNAMIC_ISLAND-MINELAND-POSITION-001` 다이내믹 아일랜드 위치 내리기·투명도·숨기기 (노치 기기용) — 34306/mineland (source_analysis, reuse=adapt)
- `IOS-DYNAMIC_ISLAND-MINELAND-UPSIDEDOWN-002` 홈/잠금화면 거꾸로 회전 허용 + 다이내믹 아일랜드 방향 보정 — 34306/mineland (source_analysis, reuse=adapt)
- `IOS-DYNAMIC_ISLAND-SHIMASTYLE-CUSTOMBG-002` 실제 다이내믹 아일랜드 배경을 이미지/영상/색상으로 + 테두리 — 34306/ShimaStyle (source_analysis, reuse=reference-only)
- `IOS-DYNAMIC_ISLAND-SHIMASTYLE-NOTIFOVERLAY-001` 모든 알림을 다이내믹 아일랜드 모양 오버레이로 표시 (시스템 배너 대체) — 34306/ShimaStyle (source_analysis, reuse=reference-only)
- `IOS-DYNAMIC_ISLAND-VISIBLEISLAND-FIX-001` 노치 기기용 다이내믹 아일랜드 위치·크기·색 보정 및 배너 위치 수정 — ethxnn88/VisibleIsland (source_analysis, reuse=reference-only)
- `IOS-DYNISLAND-CRESCENDO-DIVOLUME-003` 다이내믹 아일랜드 확장 미디어 플레이어에 볼륨 슬라이더 추가 — Yves000/Crescendo (source_analysis, reuse=reference-only)
- `IOS-DYNISLAND-SPINNER-PROGRESS-002` 다이내믹 아일랜드 테두리에 재생 진행률 링 표시 — owngoal-dev/ArtworkSpinner (source_analysis, reuse=full)
- `IOS-DYNISLAND-YOUHIDE-DEFERNP-001` 앱이 전면일 때 Now Playing 게시를 보류해 다이내믹 아일랜드 숨김 — Sohday67/YouHideIsland (source_analysis, reuse=full)
- projects: ethxnn88/VisibleIsland, 34306/mineland, 34306/ShimaStyle, Sohday67/YouHideIsland, chxhua2k7/IslandSwipe

### 햅틱/진동 / Haptics & vibration (`haptics`) — 6 features
- `IOS-HAPTICS-AHFL-LISTENERS-001` Activator 리스너로 햅틱 9종 제공 (Impact 5종 + Notification 3종 + Selection) — tomaszpoliszuk/ActivatorHapticFeedbackListener (source_analysis, reuse=adapt)
- `IOS-HAPTICS-HAPTIX-ENGINE-001` 햅틱 엔진 헬퍼: 50ms 디바운스 + 트리거별 강도 + UIKit 전역 훅(키보드/버튼/스위치/셀/스크롤 경계) — EolnMsuk/HaptiX (source_analysis, reuse=adapt)
- `IOS-HAPTICS-LOCKDROIDHAPTICS-NODE-001` 다른 트윅(LockDroid 패턴 잠금) 노드 선택 시 햅틱 — 늦게 로드되는 클래스를 objc_addLoadImageFunc로 기다렸다가 타입 인코딩 확인 후 훅 — dpakkia/lockdroidhaptics (source_analysis, reuse=full)
- `IOS-HAPTICS-TAPTICALERTS-VIBEPATTERN-001` 알림 진동 패턴 교체 (mediaserverd의 FigVibratorPlayVibrationWithDictionary 훅) — mbucc9000/TapticAlerts (source_analysis, reuse=full)
- `IOS-HAPTICS-TAPTICBOARD-KEYHAPTIC-001` 키보드 타이핑 햅틱 강도/스타일 변경 — xxhhlk/TapticBoard (source_analysis, reuse=full)
- `IOS-HAPTICS-TICKLOCK-LOCKSTATE-001` 잠금/잠금해제 시 짧은 진동 틱 (lockstate Darwin 알림 감지) — mbucc9000/TickLock (source_analysis, reuse=full)
- projects: EolnMsuk/HaptiX, tomaszpoliszuk/ActivatorHapticFeedbackListener, 551UK/EveryNotifyVibe, mbucc9000/TapticAlerts, mbucc9000/TickLock

### 네트워크/연결 / Connectivity (Wi-Fi, Bluetooth, cellular) (`connectivity`) — 7 features
- `IOS-CONNECT-WOL-MAGICPACKET-001` Wake-on-LAN 매직 패킷 전송 액션 (UDP 브로드캐스트, Activator) — uroboro/WOL-Listener (source_analysis, reuse=adapt)
- `IOS-CONNECTIVITY-AUTOHOTSPOT-BTPROXIMITY-001` 내 다른 기기가 블루투스로 근처에 있고 Wi-Fi 미연결일 때 개인용 핫스팟 자동 켜기/끄기 — launchd 데몬, MISManager + SCDynamicStore + CoreBluetooth — 27445688/AutoHotspot (source_analysis, reuse=full)
- `IOS-CONNECTIVITY-LEGACYWIFIFIX-RSNAKM-001` 구형 iOS(3~12)에서 WPA2/WPA3 혼합 Wi-Fi 연결 실패 수정 — wifid RSN IE 파서 함수 시그니처 검색 후 MSHookFunction, 미지원 AKM 제거 — PlayDay-iOS/LegacyWiFiFix (source_analysis, reuse=full)
- `IOS-CONNECTIVITY-MAGMAEVO-CONNMODULE-002` 제어 센터 연결성 모듈(Wi-Fi/블루투스/셀룰러/비행기) 버튼 색상·순서 변경 — NoisyFlake/MagmaEvo (source_analysis, reuse=full)
- `IOS-CONNECTIVITY-VPNSHARE-PFRULES-001` 개인용 핫스팟으로 VPN 공유: misd의 PF 규칙 설치 차단 — AnAgTeam/VPNShare (source_analysis, reuse=full)
- `IOS-CONNECTIVITY-XRKIT-HOTSPOT-006` 개인용 핫스팟 켜기/끄기 토글 — Netrb _NETRBClientSetGlobalServiceState(1023/1022) — oryanfang/xrkit (source_analysis, reuse=adapt)
- `IOS-CONNECTIVITY-XRKIT-NETSPEED-005` 제어센터 실시간 네트워크 속도(다운/업) 모듈 — getifaddrs 바이트 카운터, 제어센터 표시 중에만 1초 갱신 — oryanfang/xrkit (source_analysis, reuse=adapt)
- projects: sourcelocation/AirTroller, amineross/showcase, NyaMisty/Surge4Advanced, joncardasis/To-The-Apples-Core, Greg0109/ForwardNotifier, mikaelbo/ProxySwitcher, PoomSmart/LetMeBlock, dlevi309/TrustEvaluator, itaybre/WiFi-List, sqmrak/senko

### 개인정보/보안 UX / Privacy & security UX (user-owned) (`privacy_security_ux`) — 5 features
- `IOS-PRIV-SHIELDXI-APPLOCK-001` 앱 실행 시 Touch ID/Face ID 잠금 (앱 잠금) — useignition/ShieldXI (source_analysis, reuse=full)
- `IOS-PRIVACY_SECURITY_UX-CHUSMA-LOCATEALERT-001` 누군가 '나의 찾기'로 내 위치를 조회하면 알림 받기 — itaybre/Chusma (source_analysis, reuse=reference-only)
- `IOS-PRIVACY_SECURITY_UX-DIARY-PASSCODEUI-003` 커스텀 암호 입력 화면 (텍스트 필드 → 시스템 암호 검증) — kissalexandra/Diary (source_analysis, reuse=adapt)
- `IOS-PRIVACY_SECURITY_UX-GOAWAY-DISABLEDTEXT-001` 'iPhone 사용 불가' 화면 문구 변경 (표시만, 잠금 동작 변경 없음) — gilshahar7/GoAway (source_analysis, reuse=full)
- `IOS-PRIVACY_SECURITY_UX-LITEFACE-TOAST-001` 모든 Face ID 프롬프트를 상단 작은 글리프(경량 UI)로 표시 — Jond-ie/liteface (source_analysis, reuse=reference-only)
- projects: iSECPartners/Introspy-iOS, roothide/Developer, GeoSn0w/iSecureOS, Kc57/iHide, roothide/RootHideManagerApp, PoomSmart/LetMeBlock, EamonTracey/SecretShot, yazgx97/HiddenJailbreak, useignition/ShieldXI, rustymagnet3000/ios_devicecheck_app_attest

### 위치/시간/캘린더 / Location, time & calendar (`location_time`) — 4 features
- `IOS-LOCATION_TIME-HEARTLINES-WEATHER-004` 잠금화면 날씨 텍스트 (비공개 Weather 위젯 모델 사용) — waruhachi/Heartlines (source_analysis, reuse=full)
- `IOS-LOCATION_TIME-SHAMSARA-CALNAV-002` 캘린더 앱 상단에 오늘 날짜(다른 달력) 프롬프트와 달력 버튼 추가 — RootNavigationController updateNavigationBarButtonItemsWithViewController: — MilMit/Shamsara (source_analysis, reuse=full)
- `IOS-LOCATION_TIME-WEATHERDATE-LSWEATHER-001` 잠금화면 날짜 아래 날씨 라벨 (배터리 고려 갱신 주기·위치 갱신 주기) — rllbe/weatherdate (source_analysis, reuse=reference-only)
- `IOS-LOCATION_TIME-XRKIT-LOCTOGGLE-004` 위치 서비스 켜기/끄기 토글 — +[CLLocationManager setLocationServicesEnabled:] (연타 보호 포함) — oryanfang/xrkit (source_analysis, reuse=adapt)
- projects: buginux/DingTalkGPSFaker, sourcelocation/Evyrest, JonathanSeals/locationfaker, regulad/GeoShim, Ricko48/LocationSpooferTweak, rllbe/weatherdate, NightwindDev/CallEndTime, MilMit/Shamsara, iCrazeiOS/AlarmSearch, itsAllexB/WeatherPad-iOS12

### 런타임/후킹 프레임워크 / Runtime & hooking frameworks (`dev_runtime`) — 18 features
- `IOS-DEVRUNTIME-COMPACTSB-SAFESWIZZLE-002` MSHookMessageEx 동적 해석 + ObjC 런타임 폴백 스위즐 (Logos 없이, ElleKit/Substrate 경로 탐색) — Hoangnguyennaaa/CompactStatusBar (source_analysis, reuse=full)
- `IOS-DEVRUNTIME-LOGOS-BACKENDS-002` Logos 생성기 백엔드 선택 (MobileSubstrate / libhooker / internal objc 런타임) — theos/logos (source_analysis, reuse=adapt)
- `IOS-DEVRUNTIME-LOGOS-HOOKF-004` %hookf로 C 함수 후킹 (MSFindSymbol/dlsym 대상) — theos/logos (source_analysis, reuse=adapt)
- `IOS-DEVRUNTIME-LOGOS-PREPROCESS-001` Logos 전처리기: %hook/%orig/%new/%group/%init/%ctor를 C/ObjC 코드로 변환 — theos/logos (source_analysis, reuse=adapt)
- `IOS-DEVRUNTIME-LOGOS-PROPERTY-003` %property로 기존 클래스에 저장 프로퍼티 추가 (연관 객체) — theos/logos (source_analysis, reuse=adapt)
- `IOS-DEVRUNTIME-ORION-BACKEND-004` Orion 후킹 백엔드 교체 (Substrate / Internal 스위즐링 / Fishhook) — theos/orion (source_analysis, reuse=full)
- `IOS-DEVRUNTIME-ORION-CLASSHOOK-001` Orion ClassHook: Swift로 ObjC 메서드 후킹 (orig/supr/target) — theos/orion (source_analysis, reuse=full)
- `IOS-DEVRUNTIME-ORION-DEINIT-006` Orion deinitializer 훅 (dealloc 대체) — theos/orion (source_analysis, reuse=full)
- `IOS-DEVRUNTIME-ORION-FUNCHOOK-002` Orion FunctionHook: C 함수 후킹 (Function.symbol/address) — theos/orion (source_analysis, reuse=full)
- `IOS-DEVRUNTIME-ORION-GROUP-003` Orion HookGroup: iOS 버전/설정에 따라 훅 묶음 지연 활성화 — theos/orion (source_analysis, reuse=full)
- `IOS-DEVRUNTIME-ORION-PROPERTY-005` Orion @Property·Ivars·Dynamic: 후킹 클래스에 프로퍼티 추가, ivar 접근, 비공개 클래스 호출 — theos/orion (source_analysis, reuse=full)
- `IOS-DEVRUNTIME-RPATCHER-LOADCMDS-003` 로드 커맨드를 @rpath로 재작성 (CydiaSubstrate→libsubstrate, Cephei 프레임워크) — NightwindDev/rootless-patcher (source_analysis, reuse=full)
- … 6 more: `kb.py search --category dev_runtime ...`
- projects: FLEXTool/FLEX, opa334/SafariPlus, theos/orion, theos/logos, theos/dm.pl, Lessica/TrollFools, ProcursusTeam/Procursus, kabiroberai/theos-jailed, lich4/JBDev, NightwindDev/Tweak-Tutorial

### 일반 iOS 앱 개발 / General iOS app development (`app_dev`) — 0 features
- projects: theos/templates, Lessica/TrollFools, Lessica/TrollSpeed, Lessica/Reveil, DevelopCubeLab/BatteryInfo, kabiroberai/theos-jailed, sohsatoh/ReProvision-Reborn, owngoal-dev/Unseen, Randomblock1/theos-action, iCrazeiOS/AppEnumFix

## Components

- `app-picker` (MIT) — Tweak side: DLAppProfileStore (Foundation only) - effective per-app profile (defaults <- global <- appProfiles[bundleID] when useCustomProfile), AltList multi-selection semantics (defaultApplicationSwitchValue inversion). Prefs side: DLAltListLoad() dlopens AltList at runtime (no link, Theos has no AltList.framework), DLAltListSanitizeSpecifiers() degrades gracefully when AltList is missing, DLAltListRegisterProfileListController() creates a runtime subclass of ATLApplicationListSubcontrollerController showing 'Custom', DLAppProfileListController stores AppProfile.plist values in appProfiles[bundleID].
- `custom-actions` (MIT) — String id -> block registry with built-ins: app.open (SpringBoard launchApplicationWithIdentifier:suspended:, fallback LSApplicationWorkspace openApplicationWithBundleID: off the main thread), url.open (public openURL), torch.toggle (SBUIFlashlightController level, fallback AVCaptureDevice torch), device.lock (_simulateLockButtonPress), screenshot (takeScreenshot), respring (FBSystemService exitAndRelaunch:, asks for confirmation unless params.confirmed). All private calls are respondsToSelector-guarded.
- `darwin-events` (MIT) — Block-based notify_register_dispatch / notify_post / notify_set_state wrappers, CFNotificationCenter Darwin variant, DLDeviceIsLocked(), coalescing settings-change observer for '<domain>/ReloadPrefs', and a list of system notification names with evidence (notifications.json).
- `error-handling` (MIT) — Objective-C + Swift helpers: NSClassFromString/respondsToSelector guards returning NSError, signature-checked NSInvocation calls (DLInvoke), safe KVC, @try/@catch boundary (DLTry, DL_GUARD macros for Logos hook bodies) with logging, in-memory per-label circuit breaker + global kill switch, Swift Result wrappers (dlClass, dlSelector, dlRun, Result.catching, dlTryObjC). README explains why exceptions in SpringBoard hooks cause respring loops and what @catch cannot catch.
- `gesture-kit` (MIT) — DLGestureKit: block-based multi-tap sets chained with requireGestureRecognizerToFail, edge pan with distance/direction threshold, long press, shared delegate for conflict avoidance (simultaneous recognition, cancelsTouchesInView=NO, ignore UIControls), SpringBoard home-screen window lookup. DLGestureKitInstallStatusBarTaps(): hooks -[UIStatusBar_Base didMoveToWindow] to add double/triple tap to every status bar.
- `hw-buttons` (MIT) — DLPressStateMachine (pure Foundation, host-tested): debounce, single/double/triple, long-press began/ended. DLHardwareButtons.x: SpringBoard hooks installed on demand - -[SpringBoard _handlePhysicalButtonEvent:] raw UIPress types 102/103/104 (observe-only, chords volume-both / side+volume), SBVolumeHardwareButton volumeIncreasePress:/volumeDecreasePress: to optionally consume volume presses (fallback event source). Side button is observe-only.
- `jb-paths` (MIT) — Resolve jailbreak-owned and user-data paths for rootful (/), rootless (/var/jb) and roothide (jbroot()) builds; prefs plist / Application Support / Logs helpers
- `local-log` (MIT) — os_log wrapper (subsystem = bundle id) with optional size-capped, rotated file log under /var/mobile/Library/Logs/<name>/
- `overlay-window` (MIT) — DLOverlayWindow: UIWindow subclass created on the foreground UIWindowScene (iOS 13+), windowLevel UIWindowLevelAlert-1, pass-through hitTest (background touches fall to the window below), never key, optional private _isSecure override for the lock screen. DLFloatingButton: draggable round button snapping to the nearest edge, optional persisted position.
- `prefs-manager` (MIT) — DLPreferences: reads the tweak's prefs domain through cfprefsd as user 'mobile' (falls back to the plist file / extra mirror paths), typed getters with defaults, writes + '<domain>/ReloadPrefs' Darwin notification, change observers. Bypasses the app container in sandboxed apps via CF SPI _CFPreferences*WithContainer(kCFPreferencesNoContainer); cfprefsd may still refuse without a cfprefsd hook (Cephei/jailbreak).
- `prefs-ui` (MIT) — DLPrefsListController (PSListController subclass): loads Root.plist, stores values via DLPreferences and posts '<domain>/ReloadPrefs' + optional PostNotification, built-in actions respring (confirmation alert -> DLRespring), resetToDefaults (confirmation, removes all keys), openURL. DLRespring: FBSSystemService+SBSRelaunchAction, fallback sbreload / killall.
- `safe-mode` (MIT) — Skip all hooks when an 'enabled' pref is NO, a <bundle>.disabled file exists, or the process crashed early >=3 times in a row (auto-disable)
- `version-compat` (MIT) — DL_IOS_AT_LEAST / DL_IOS_BELOW via NSProcessInfo, objc_getClass / respondsToSelector guards, %group-per-iOS + %init(Group, Cls = ...) pattern, kCFCoreFoundationVersionNumber notes

## Templates

- `automation-approval-app` [build_verified] — SwiftUI app (iOS 16+) where automations are rules of shell-free steps (open URL/scheme, run Apple Shortcut via shortcuts://run-shortcut, set an in-app flag, copy text). EVERY run needs an explicit tap in an approval sheet that lists exactly what will happen; append-only JSONL audit log; global kill switch; URL scheme (<lower>://run?rule=) and App Intent requests only queue. No background execution, no private data access.
- `cc-module` [build_verified] — Control Center 1x1 toggle module (CCUIToggleModule) for CCSupport that flips a bool pref and posts '<id>/ReloadPrefs' + '<id>/toggled' (notify state)
- `common-library` [build_verified] — Theos framework bundling devlib runtime components (prefs-manager, darwin-events, custom-actions, overlay-window, hw-buttons, gesture-kit, DLAppProfiles, jb-paths) for reuse across tweaks; SDK copy kept inside the project (.theos/sdk), Theos untouched
- `ios-app-objc` [build_verified] — UIKit Objective-C app built with Theos and packaged as a rootless jailbreak .deb (/var/jb/Applications). Includes environment info screen and error-handling demo; TrollStore .tipa packaging documented.
- `ipados-app` [build_verified] — SwiftUI app tuned for iPadOS 16+: UIApplicationSupportsMultipleScenes, WindowGroup(for:) + openWindow secondary windows, 3-column NavigationSplitView, .commands/.keyboardShortcut menu, .hoverEffect/.contextMenu for pointer, Stage Manager-friendly adaptive layout (ViewThatFits, no fixed sizes). Also runs on iPhone (split view collapses). Theos, rootless .deb.
- `swiftui-app` [build_verified] — SwiftUI app (iOS 15+) built with Theos against Xcode's iPhoneOS SDK (TARGET iphone:clang:latest:15.0), packaged as rootless .deb with uicache postinst. Notes stored as JSON, environment info, error-handling demo via bridging header. README covers Xcode 27 xcodebuild + ldid alternative and .tipa.
- `tweak-gesture` [build_verified] — Gesture tweak: two-finger double-tap on the SpringBoard home screen runs a pluggable action block (log / flash / Darwin notify); notes on gesture conflicts
- `tweak-logos-rootful` [build_verified] — Logos tweak for rootful jailbreaks (iOS 12-14 era, installs under /), with devlib components
- `tweak-logos-rootless` [build_verified] — Logos tweak for rootless jailbreaks (/var/jb, iOS 15+), wired with jb-paths, safe-mode, local-log, version-compat
- `tweak-objc-runtime` [build_verified] — Tweak in plain Objective-C (no Logos): MSHookMessageEx + runtime swizzling from __attribute__((constructor))
- `tweak-orion-swift` [build_verified] — Orion (Swift) tweak, rootless: ClassHook with targetName, HookGroup activated per iOS version, safe-mode before orion_init()
- `tweak-per-app` [build_verified] — Tweak injected into UIKit apps (Filter com.apple.UIKit, bails out unless a selected .app) with global + per-app profiles chosen through AltList (dlopen at runtime, not linked; Depends com.opa334.altlist)
- `tweak-roothide` [build_verified] — Logos tweak for roothide (random jbroot, jbroot() paths); needs roothide/theos fork
- `tweak-springboard` [build_verified] — SpringBoard customization starter: SBIconView / home-screen hooks, per-iOS %group selection, runtime class binding, live prefs reload, safe-mode
- `tweak-with-prefs` [build_verified] — Rootless SpringBoard Logos tweak + preference bundle (PreferenceLoader) with live-reloading settings, confirmed respring, reset-to-defaults and safe-mode kill switch

## Compatibility

See COMPATIBILITY.md and `compatibility/ios/*.json`.
