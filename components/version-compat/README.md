# version-compat — iOS 버전/런타임 호환 헬퍼

`src/DLVersion.h` (header-only).

```objc
if (DL_IOS_AT_LEAST(16, 0)) { ... }
Class cls = DLClass("SBIconView");             // 없으면 nil
if (DL_RESPONDS(obj, @selector(foo))) [obj foo];
```

## %group 으로 iOS 버전별 훅 선택
```logos
%group iOS16Up
%hook SBFoo  - (void)bar { %orig; }  %end
%end
%group iOS15
%hook SBOldFoo - (void)bar { %orig; } %end
%end
%ctor {
    if (DL_IOS_AT_LEAST(16, 0)) %init(iOS16Up); else %init(iOS15);
}
```
- 존재하지 않는 클래스를 `%hook` 하면 Logos 는 조용히 무시 → 기능이 "안 되는" 원인 파악이 어려움. `DLClass()` 로 확인 후 로그를 남길 것.
- 클래스가 런타임에 늦게 로드되면(번들/프레임워크) `%init(Group, Cls = objc_getClass("..."))` 를 해당 이미지 로드 후 호출.
- `NSProcessInfo isOperatingSystemAtLeastVersion:` 를 우선 사용. `kCFCoreFoundationVersionNumber` 표(iOS 12~16, Theos `version.h` 기준)는 헤더 주석 참고; iOS 17+ 는 NSProcessInfo 사용.
- `DLValueForKey()` 는 비공개 ivar 접근 시 예외 대신 nil.

English: `DL_IOS_AT_LEAST`, `DL_IOS_BELOW`, `DL_IOS_BETWEEN`, `DLIOSVersionString`, `DLClass`, `DL_RESPONDS`, `DL_CLASS_RESPONDS`, `DL_CLASS_HAS_CLASS_METHOD`, `DLValueForKey`.
