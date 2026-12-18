# swiftui-app — SwiftUI 앱 (Theos / rootless .deb)

Theos 공식 NIC `iphone/application_swiftui`(CC0)를 바탕으로 다시 작성한 SwiftUI 앱 템플릿(iOS 15+).
탈옥 기기(본인 소유)에 `.deb`로 설치되는 `/var/jb/Applications/<Name>.app`을 만든다.

## 생성 / 빌드

```sh
python3 -I tools/new_project.py swiftui-app ~/dev/MyApp --name MyApp --bundle-id com.me.myapp
cd ~/dev/MyApp
THEOS=~/theos make package FINALPACKAGE=1
```

## SDK 선택 (중요)

| TARGET | 결과 (Xcode 27.3, Swift 6.4.4) |
|---|---|
| `iphone:clang:16.5:15.0` (theos/sdks의 16.5 SDK) | **실패**: `failed to build module 'SwiftUI'; this SDK is not supported by the compiler (the SDK is built with 'Apple Swift version 5.8 …')` |
| `iphone:clang:latest:15.0` (Xcode의 iPhoneOS27.3.sdk) | **성공** → `.deb` 생성, 바이너리 `minos 15.0 / sdk 27.3` |

Swift 코드는 SDK의 `.swiftinterface`가 컴파일러와 맞아야 한다. 오래된 SDK + 최신 Xcode Swift 조합은 실패하므로
Swift 앱은 `latest`(Xcode 내장 SDK)를 쓰고, 최소 iOS는 배포 타깃(`:15.0`)으로 정한다. ObjC 전용 프로젝트는
16.5 SDK도 문제없다(`ios-app-objc`). 최신 SDK로 빌드하면 iOS 16+ API도 컴파일되므로 `if #available(iOS 16, *)`
가드를 반드시 쓸 것(컴파일러가 배포 타깃 기준으로 강제한다).

## 구조

| 파일 | 설명 |
|---|---|
| `Sources/<Name>App.swift` | `@main` App, `NoteStore` 주입 |
| `Sources/ContentView.swift` | 노트 목록(추가/삭제), 환경 정보, error-handling 데모. iOS 15 호환(`NavigationView` + `.stack`) |
| `Sources/NoteStore.swift` | Documents의 `<lower>-notes.json`에 JSON으로 저장(이식 가능한 형식) |
| `Sources/EnvironmentInfo.swift` | iOS 버전/기기/설치 위치(rootless·roothide·rootful·컨테이너) 판별 — 공개 API와 경로만 사용 |
| `<Name>-Bridging-Header.h` | `DLErrorHandling.h`를 Swift에 노출 |
| `devlib/error-handling/` | `DLResult.swift`, `DLResult+ObjC.swift`, `DLErrorHandling.m` 모두 컴파일됨 |
| `packaging/` | `postinst`/`prerm`(uicache), `make_tipa.sh` — `ios-app-objc`와 동일 |

## Xcode 27로 같은 앱 빌드하기 (대안, 문서만 — 이 저장소에서 검증하지 않음)

Theos 대신 Xcode 프로젝트를 쓰고 싶을 때:

1. Xcode 27 → New Project → iOS App (SwiftUI, Swift). Product Name = `<Name>`, Bundle ID 동일.
   `Deployment Target`을 15.0(또는 원하는 값)으로.
2. `Sources/*.swift`와 `devlib/error-handling/*`를 프로젝트에 추가, Build Settings의
   `Objective-C Bridging Header`에 `<Name>-Bridging-Header.h` 지정. 기본 생성된 `ContentView.swift`/`<Name>App.swift`는 삭제.
3. 서명 없이 빌드:
   ```sh
   xcodebuild -project <Name>.xcodeproj -scheme <Name> -configuration Release \
     -sdk iphoneos -destination 'generic/platform=iOS' \
     -derivedDataPath build CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY="" build
   APP=build/Build/Products/Release-iphoneos/<Name>.app
   ```
4. 탈옥용 가짜 서명(ldid): `ldid -S $APP/<Name>` (엔트리먼트가 있으면 `ldid -S<Name>.entitlements $APP/<Name>`).
   앱 안에 프레임워크/익스텐션이 있으면 각각 `ldid -S` 해야 한다.
5. 패키징
   - `.deb`(rootless): `mkdir -p pkg/var/jb/Applications pkg/DEBIAN && cp -R $APP pkg/var/jb/Applications/`,
     `control`(Architecture `iphoneos-arm64`)과 `packaging/postinst.sh`(`@PREFIX@`→`/var/jb`)를 `pkg/DEBIAN/`에,
     `dpkg-deb -Zxz --root-owner-group -b pkg <id>_<ver>_iphoneos-arm64.deb`.
   - `.tipa`(TrollStore): `mkdir Payload && cp -R $APP Payload/ && zip -qry <Name>.tipa Payload`.

Theos 경로가 더 짧고(서명·패키징 자동), Xcode 경로는 Asset Catalog, SwiftUI Preview, App Intents 메타데이터
추출(`appintentsmetadataprocessor`), 확장(Widget/Intents extension)이 필요할 때 유리하다.

## TrollStore

`sh packaging/make_tipa.sh` → `packages/<Name>.tipa`. 자세한 주의점은 `ios-app-objc/README.md` 참고(문서만, 미검증).

## 빌드 검증

`template.json` 참고: Theos `latest`(iPhoneOS27.3.sdk) + Swift 6.4.4, arm64, rootless → `.deb` 생성 확인.
바이너리는 `libswift_Concurrency`, `libswiftFoundation`을 링크한다(iOS 15에 존재). **기기 실행은 테스트하지 않았다.**

## 출처 / 라이선스

devlib 원본 코드(MIT). Makefile/Info.plist 구성은 Theos NIC `application_swiftui`(CC0-1.0) 참고.
