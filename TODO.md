# TODO (ordered by value)

## Unmet goals from the original brief (see PROGRESS.md for numbers)
- [ ] **Curated "valuable" projects: 163 core+valuable vs target 200.** Deep-analyse the triage shortlist the agents left behind:
      Hmmzzz/MarkTheme, w1tu/ntfy, sayaome/palette18, tomaszpoliszuk/HomeScreenQuickActions, jjolano/RootBridge,
      NightwindDev/oldabi-c, lich4/JBDev, Liddell, Vē, NetShield2, MakrSas/LineageQS, realAndi/carLy, scog3/iOS-WiFi-tether, Luki120/SmallTweaks
      (`/ios-analyze`). About 80 g6-assigned repos (mostly app tweaks) are still untriaged.
- [ ] **Device tests: 0.** No compatibility value is `device_test`. Add a workflow where the user reports a result, which is recorded as a `device_test` compat record (only with the user's device and approval).
- [ ] Deep-analyse restricted reference projects worth studying (e.g. A-Bypass, Shadow, SSLBypass, libkrw) as `reference-only` feature records.

## Quality (from the cross-validation, TEST_REPORT.md §3)
- [ ] KB-wide sweep: `classes` must list only classes named or hooked in the cited lines (protocols → `protocols` field; KVC-inferred → notes).
- [ ] KB-wide sweep: reconcile ios_versions.min with the Makefile deployment target; null out `max` values without an explicit gate.
- [ ] Re-check records whose project has `build.ci_package_schemes` but whose record has schemes = null (extractor v3 now provides them).
- [ ] Make the GPL reuse choice consistent (`adapt` only when the new project can be GPL; otherwise `reference-only`) and record it in reuse_notes.
- [ ] 6 records have `reuse_notes: null`.
- [ ] Grow eval to ~100 queries from real requests; add the independent 0–2 usefulness judgement to `kb.py eval` as an optional file.

## Coverage
- [ ] Thin categories (≤4 records): aod, location_time, external_input, connectivity, backup_restore, phone_messages, music, siri_search, shortcuts, haptics, privacy_security_ux.
- [ ] Retry the 4 failed APT repos (hbang, karen, nightwind, lightmann) and add more public repos → package id ↔ source mapping.
- [ ] Release detection for core projects (`kb.py update` → releases step) and fork-ahead tracking for abandoned core projects.
- [ ] Per-iOS-version header sets → automatic "class exists on iOS X?".

## Needs the user's OK
- [ ] Register the user's own tweaks (~/Desktop/ios_pj/jb_tweaks) as `projects/` entries.
- [ ] Delete `~/theos/vendor/orion/.theos_build` (≈291 MB Orion build cache, regenerable) if disk space matters.
