---
name: ios-build
description: Develop a new iOS app or jailbreak tweak (Logos/Orion/ObjC/SwiftUI, rootless/rootful/roothide) for the user's own jailbroken device, reusing the local dev library's existing implementations, components and build-verified templates first.
---
# /ios-build — 새 앱/트윅 개발

## 1. Reuse check first
- Run `/ios-search` logic: `python3 -I tools/kb.py search "<request>" -n 8 --reusable` (+ `--ios`, `--scheme` if the user gave device/jailbreak info; ask only if it changes the build: iOS version, rootless/rootful/roothide, device arch).
- If an existing project already does everything → tell the user, link it, stop unless they still want a custom build.
- Check device/env compatibility via `/ios-compatibility` notes for the target iOS (`kb.py search "<class> iOS <ver>" --only compat`).

## 2. Pick a template (build-verified first)
```bash
python3 -I tools/new_project.py --list
python3 -I tools/new_project.py <template-id> projects/<Name> --name <Name> --bundle-id com.<author>.<name>
```
Templates copy needed `components/<id>/src` into `projects/<Name>/devlib/<id>/`. Read the component README only for the components you use.

## 3. Implement
- Hook targets: confirm each class/selector exists for the target iOS: `kb.py sym <Class>`; read the reference implementation at the cited file:line.
- Copy code only from permissive licenses (MIT/BSD/Apache) and record provenance in `projects/<Name>/PROVENANCE.md` (repo, commit, path, license). GPL code: re-implement from the mechanism unless the user accepts GPL for the project.
- Mandatory for system tweaks: enable switch, safe-mode/kill switch (`components/safe-mode`), no work in `%ctor` beyond hook install, version-gated `%group`s, nil/respondsToSelector guards, rootless-aware paths (`components/jb-paths`).

## 4. Build (local only)
```bash
cd projects/<Name> && THEOS=~/theos make package FINALPACKAGE=1
```
Fix errors; record toolchain + result in `projects/<Name>/BUILD.md`.
Never install on a device, ssh, respring or reboot without explicit user approval in chat. Give the user the .deb path and the install/uninstall + safe-disable steps instead.

## 5. Register back into the library
- Write `projects/<Name>/project.json` (id `local/<Name>`, features, build result, test results, failures & fixes) and, for new reusable mechanisms, a feature record in `knowledge/ios/features/` (`evidence: build_verified`, or `device_test` only after the user reports a real test).
- Then `python3 -I tools/kb.py index`.
