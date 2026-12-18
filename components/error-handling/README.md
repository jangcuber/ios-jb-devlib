# error-handling (devlib component)

탈옥 트윅/앱에서 **예외 하나가 SpringBoard 리스프링 루프로 번지는 것을 막기 위한** 작은 Objective-C + Swift 헬퍼 모음. 의존성 없음, MIT, 원본 코드.

| 파일 | 언어 | 내용 |
|---|---|---|
| `DLErrorHandling.h/.m` | ObjC (ARC 필수) | `DLClassNamed`, `DLSelectorOn`, `DLInvoke`/`DLInvokeClass`(시그니처 검증 + NSError), `DLValueForKey`(KVC 예외 차단), `DLTry`, `DL_GUARD`/`DL_GUARD_END` 매크로, 인메모리 circuit breaker(`DLCircuit*`) |
| `DLResult.swift` | Swift (브리징 불필요) | `DLError`, `dlClass(named:)`, `dlSelector(_:on:)`, `dlPerform`, `Result.value(or:)`, `Result.catching`, `DLBreaker`, `dlRun` |
| `DLResult+ObjC.swift` | Swift (브리징 헤더 필요) | `dlTryObjC` (NSException → `Result`), `dlInvoke` |

## 사용법

템플릿의 `template.json`에 `"components": ["error-handling"]`을 넣으면 `new_project.py`가 `devlib/error-handling/`로 복사한다.

### Theos (ObjC / Logos)

```make
MyTweak_FILES = Tweak.x devlib/error-handling/DLErrorHandling.m
MyTweak_CFLAGS = -fobjc-arc -Idevlib/error-handling
```

```objc
#import "DLErrorHandling.h"

%hook SBIconView
- (void)layoutSubviews {
    %orig;                                   // 원래 동작은 먼저/항상 수행
    DL_GUARD("SBIconView.layoutSubviews", return) {
        NSError *err;
        id model = DLInvoke(self, @"icon", nil, &err);  // 없는 셀렉터여도 크래시 없이 nil + err
        if (!model) { DLLogError(@"icon", err); return; }
        ...
    } DL_GUARD_END("SBIconView.layoutSubviews", return)
}
%end

%ctor {
    DLErrorHandlingSetLogTag(@"MyTweak");
    DLCircuitSetThreshold(3);                       // 같은 지점에서 3번 예외 → 그 코드 경로 비활성
    DLCircuitSetGlobalDisabled(!prefsEnabled);      // 설정의 킬 스위치와 연결
}
```

### Swift (Theos / Xcode)

- `DLResult.swift`만: 브리징 없이 사용 가능.
- NSException까지 잡으려면 `DLErrorHandling.m`과 `DLResult+ObjC.swift`를 추가하고 브리징 헤더
  (`<Target>-Bridging-Header.h`)에 `#import "devlib/error-handling/DLErrorHandling.h"`.

```swift
let r = dlClass(named: "SBIconController").flatMap { dlSelector("sharedInstance", on: $0) }
switch dlInvoke(NSClassFromString("UIDevice"), "currentDevice") { ... }
let v = dlTryObjC("kvc") { obj.value(forKey: "maybeMissing") }.value(or: nil, label: "kvc")
```

## 왜 SpringBoard 훅의 예외가 리스프링 루프를 만드는가

1. 트윅 dylib은 SpringBoard가 뜰 때마다 주입되고 `%ctor`/훅이 **매번 같은 경로**로 실행된다.
2. 훅 안에서 잡히지 않은 `NSException`(없는 셀렉터 호출 `unrecognized selector`, `valueForKey:`의
   `NSUndefinedKeyException`, 배열 범위 초과, nil 삽입 등)은 `abort()` → SpringBoard 종료.
3. launchd가 SpringBoard를 재시작 → 같은 트윅이 다시 주입 → 같은 예외 → **리스프링 루프**.
   iOS 업데이트로 private 클래스/셀렉터가 바뀐 경우 가장 흔하다(버전별로 이름이 바뀐 클래스).
4. 반복되면 jailbreak의 safe mode(또는 사용자의 볼륨 버튼 우회)만이 탈출구가 된다.

### fail closed 원칙

- **원래 동작(`%orig`)을 기본값으로**: 우리 코드가 실패하면 원본 반환값/원본 동작으로 돌아간다.
- **존재 확인 후 호출**: `NSClassFromString`/`respondsToSelector:`로 확인 → 없으면 기능을 끄고 로그만 남긴다.
- **예외 경계**: 훅 본문을 `DL_GUARD`로 감싸 예외를 로그로 바꾼다.
- **circuit breaker**: 같은 지점에서 N번 실패하면 그 프로세스 수명 동안 해당 경로를 끈다.
- **전역 킬 스위치**: 설정 하나로 모든 가드 경로를 끌 수 있게 한다(`DLCircuitSetGlobalDisabled`).

### 이 컴포넌트가 막지 못하는 것 (중요)

- `@catch`는 **ObjC 예외만** 잡는다. `EXC_BAD_ACCESS`(잘못된 포인터, 해제된 객체), `SIGABRT`가 아닌
  시그널, Swift 런타임 트랩(`fatalError`, 강제 언래핑 nil, 배열 범위 초과)은 잡을 수 없다.
- C++ 예외/ObjC 예외가 C 프레임(예: libdispatch 콜백) 너머로 전파되는 경우도 신뢰할 수 없다.
- 그러므로 **실행 간 지속되는 크래시 루프 감지**(시작 시 센티널 파일 기록 → 정상 초기화 후 삭제,
  다음 시작에 센티널이 남아 있으면 훅을 건너뜀)가 따로 필요하다 → devlib `safe-mode` 컴포넌트를 함께 쓸 것.
- Swift의 `do/catch`는 NSException을 잡지 못한다 → `dlTryObjC` 사용.

## 제한

- `DLInvoke`는 **객체 인자만** 지원(스칼라/구조체 인자는 거부하고 NSError 반환). 반환은 객체, void(`NSNull`),
  일반 스칼라(NSNumber 박싱). `alloc/new/copy/mutableCopy/init` 계열은 소유권 문제로 거부.
- circuit breaker는 인메모리(프로세스 재시작 시 초기화).
- 로그는 `NSLog` + 선택적 sink(`DLErrorHandlingSetLogSink`). 파일 로깅은 `local-log` 컴포넌트와 연결.

## 검증

`ios-app-objc` 템플릿(ObjC, `DLErrorHandling.m`)과 `swiftui-app` 템플릿(브리징 헤더로 ObjC + Swift 전부)의
빌드 테스트에 포함되어 컴파일된다. 결과는 `component.json`의 `build_status` 참고. 디바이스 테스트는 하지 않았다.
