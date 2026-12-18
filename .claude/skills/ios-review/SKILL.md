---
name: ios-review
description: Review an iOS tweak/app (own project or a library repo) for stability, code quality, safety and license compliance before building or installing it.
---
# /ios-review — 안정성·코드 품질·라이선스 검토

Checklist (cite file:line for each finding):
1. **Crash safety** — hooks on SpringBoard/backboardd: `%orig` always called where needed; nil/`respondsToSelector:` guards; no ObjC exceptions escaping hooks; no blocking I/O/sync IPC on main thread; heavy work off `%ctor`; version-gated `%group`s so missing classes don't crash (`%init` with `objc_getClass` checks).
2. **Safe disable** — enable toggle, safe-mode/kill switch, crash-loop guard, documented uninstall (`components/safe-mode`).
3. **Paths/packaging** — no hardcoded `/Library`, `/usr/lib`, `/var/mobile/Library/Preferences` without rootless handling; correct `THEOS_PACKAGE_SCHEME`, control `Architecture`, Depends.
4. **Filter plist** — injection scope minimal (not `com.apple.UIKit` unless necessary).
5. **Prefs** — reading prefs from sandboxed apps (cfprefsd), change notification, defaults.
6. **Privacy & policy** — no data exfiltration, no network calls with user data, no paid-feature unlocking, nothing that affects other people/accounts/devices. Flag and stop if present. Restricted items (detection hiding, pinning bypass, ad blocking, local confirmation skipping) are allowed on the user's own device but must be called out with their risk.
7. **License** — every copied snippet has provenance + compatible license (`THIRD_PARTY_NOTICES.md`); GPL contamination.
8. **Compatibility** — hooked classes vs target iOS (`/ios-compatibility`).
Optional: `python3 -I tools/kb.py search "<hooked class> crash" --only compat,feature` for known issues.
Output: severity-ranked findings + concrete fixes. Don't install or run anything on a device.
