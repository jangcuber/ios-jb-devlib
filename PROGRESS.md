# PROGRESS (dated log — newest last)

## 2026-12-18 — session 1 (initial build-out)
- Environment: macOS 27.3 arm64, Xcode 27.3 (iPhoneOS27.3 SDK), Theos @13c2237 (SDKs ≤ iPhoneOS16.5), gh logged in, Python 3.14 stdlib only (no PyYAML → JSON everywhere).
- No existing "Android Root Dev Library" found on disk → core written generic (`tools/devlib`) with an iOS plugin, per the later instruction to prepare a multi-platform Personal Dev Library.
- Discovery: 138 GitHub queries (21 topics, 40 keyword searches, 13 code searches, 66 developer accounts) → **9,089 repos seen, 4,804 kept as candidates** after policy/off-topic/language filters (205 policy-excluded).
- Cloning: batch 1 = 320 top-scored, batch 2 = 450 small focused tweak repos (+18 seeds). After policy enforcement (49 excluded: premium unlockers, SSL-pinning/jailbreak-detection bypass, sandbox escape, memory cheat/decrypt tools, LLM "jailbreak" prompt repos) and relevance pruning (33) → **~706 analysed projects, ~3.4 GB**.
- Static extraction: 98k symbols (13.5k hook methods over 3.4k hooked classes, 70k SDK header classes), Theos build facts, filters, prefs domains, Darwin notifications, version gates, markdown doc chunks.
- Search: ko/en synonym expansion (110 groups) + FTS5 + coverage re-rank. Baseline eval (no curated features yet): hit@5 any 0.98 (lenient), symbol 0.52, feature 0.00.
- Templates: Theos rootless tweak build verified locally (arm64+arm64e → iphoneos-arm64 .deb). Template/component agents: 6/7 tweak templates build_verified, roothide failed (Theos lacks roothide scheme). Note: first Orion build created a 291 MB git-ignored build cache at ~/theos/vendor/orion/.theos_build (automatic Theos behaviour).
- Skills: 8 `/ios-*` skills written.
- Feature analysis: 6 category agents plus 1 gap-fill agent → **517 feature records** from 219 projects (58+ with ≥3 records). Every record carries file:line, a full commit, license-driven reuse and evidence `source_analysis`. Reuse split: full ≈ 44%, adapt ≈ 24%, reference-only ≈ 33%.
- Curation: 464 projects carry a `curated` section: core 37, valuable 126, candidate 79, reference-only 150, **excluded 72**. Excluded covers detection/auth bypass, premium unlocks, exploits, spoofing and others' privacy. Their clones are deleted; the records and reasons are kept, and search hides them.
- Compatibility DB: 145 records (109 source_analysis, 30 developer_claim, 6 community_report). No device_test.
- Templates: 14/15 build_verified, roothide failed (no roothide Theos fork). Components: 13 build_verified.
- Independent cross-validation (TEST_REPORT §3): commits, mechanisms and reuse were 100% ok on 40 sampled records, licenses 39/40, compatibility fields 28/40 ok with 12 minor issues. Search usefulness was judged 78%. Fixes: evidence split and validator rule, extractor v3 (CI workflow schemes, all 634 clones re-extracted), EOF line-range check, IDF-weighted ranking and 10 synonym groups.
- Eval (63 queries, k=5): feature hit 0.984, symbol 0.889, project 0.984, MRR 0.944.
- Update pipeline tested end-to-end (5 new repos, incremental extract, report). JSONL export is in export/ios/. sources/ is 3.1 GB, 634 clones.
- **Goals not met:** curated core+valuable projects 163 vs 200; device tests 0; roothide template unbuilt. Feature records (517 ≥ 500), deep-analysed projects (58 ≥ 50) and candidates (4,185 ≥ 500) are met.
- **Later on 2026-12-18 (user decisions):** (1) the user approved installing the roothide Theos fork → `~/theos-roothide`, and tweak-roothide now builds (15/15 templates). (2) The user asked to include excluded material ("유용한 자료는 많을수록 좋다"). The policy is now in two levels:
  - **Restricted reference:** 35 curated projects restored, plus 5 POLICY_DENY entries (public jailbreak exploits/tools, detection hiding, SSL-pinning bypass, ad blocking, own-device location spoofing, ShortcutsNoConfirm). 102 discovered repos came back, 154 candidates carry the restricted flag, and 40 repos were re-cloned (sources 3.7 GB). They show in search as `[RESTRICTED: …]` and are never executed.
  - **Still hard-excluded:** 37 projects that harm third parties (piracy/premium unlock, fraud/attestation bypass, others' privacy, malware, cheats, DRM, identity spoofing). Forks and copies of them are now excluded by name too (38 candidates).
- Not done by policy (needs the user's OK): installing to a device, installing the roothide Theos fork, registering ~/Desktop/ios_pj/jb_tweaks. Nothing is committed to git.
