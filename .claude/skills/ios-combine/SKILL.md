---
name: ios-combine
description: Combine features from several open-source tweaks into one new tweak — decompose the request, pick an implementation per sub-feature, check license compatibility and hook conflicts, then build from templates.
---
# /ios-combine — 여러 오픈소스 기능 조합

1. Decompose the request into atomic sub-features (trigger, gesture/event, action, UI, settings, per-app scope, persistence).
2. For each: `python3 -I tools/kb.py search "<sub-feature>" -n 5 --reusable` → choose one implementation (prefer evidence ≥ source_analysis, permissive license, rootless, recent).
3. License compatibility matrix: MIT/BSD/Apache mix freely (keep notices); any GPL piece ⇒ the combined tweak is GPL (ask the user) or re-implement it; no-license ⇒ re-implement from mechanism only.
4. Conflict check: same class+selector hooked by several pieces (`sqlite3 data/devlib.sqlite "select cls, sel, group_concat(distinct project_id) from symbols where kind='hook_method' and cls in (...) group by cls, sel having count(distinct project_id)>1"`) → merge into one hook with ordered handlers; same gesture region; same pref domain.
5. Build via `/ios-build` with a single prefs domain, one safe-mode switch, and per-sub-feature enable toggles.
6. Record provenance (THIRD_PARTY notices in the project) and register the combined result.
