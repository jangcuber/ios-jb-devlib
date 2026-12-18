---
name: ios-port
description: Review and plan porting an existing tweak to another iOS version or jailbreak environment (rootful→rootless/roothide, iOS 14→16/17, arm64e ABI), using the library's compatibility DB and hook-site index.
---
# /ios-port — 기존 트윅 이식 검토

Input: tweak repo (or local path) + target iOS version + jailbreak type.

1. Ensure the source is in the library (`kb.py show owner/repo`; otherwise `/ios-analyze`).
2. List what the tweak touches:
   ```bash
   sqlite3 data/devlib.sqlite "select distinct cls from symbols where project_id='owner/repo' and kind in ('logos_hook','orion_classhook','mshook_message','hook_method')"
   python3 -I tools/kb.py show owner/repo     # build.package_schemes, control_architectures, targets, dependencies
   ```
3. For every hooked class/selector: `python3 -I tools/kb.py search "<Class> <target iOS>" --only compat,symbol` and `kb.py sym <Class>` — find renames/replacements and other repos that hook the same thing on the target iOS (they show the new class names).
4. Packaging: read `compatibility/ios/packaging.json` (rootless paths, `THEOS_PACKAGE_SCHEME`, control Architecture, libroot/jbroot). grep the source for hardcoded paths: `kb.py grep '"/Library/|/var/mobile/Library/Preferences|/usr/lib' --repo owner/repo`.
5. ABI/toolchain: `compatibility/ios/abi_toolchain.json` (arm64e new ABI, SDK).
6. Dependencies: `compatibility/ios/dependencies.json` (Cephei/AppList→AltList/libactivator availability).
7. Output a port plan table: item | current | target | change | evidence | risk. Mark unverified items clearly. If license permits, do the port in `projects/<Name>-port/`, build it locally, and register the result as a `porting_case` compat record + feature evidence `build_verified`.
