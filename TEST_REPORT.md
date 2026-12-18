# TEST_REPORT

Results of builds, search evaluation and independent cross-validation. Newest entries first.
Failures and their causes are logged here; tasks go into TODO.md.

---

## 2026-12-18 — session 1

### 1. Template builds (Theos @13c2237, Xcode 27.3, macOS 27.3)

| Template | Result | SDK / target | Notes |
|---|---|---|---|
| ios-app-objc | build_verified | iPhoneOS16.5, TARGET 16.5:15.0, rootless | |
| swiftui-app | build_verified | iPhoneOS27.3 (Xcode), rootless | independently rebuilt by the coordinator in a scratch dir → .deb |
| ipados-app | build_verified | iPhoneOS27.3 (Xcode), rootless | |
| automation-approval-app | build_verified | iPhoneOS27.3 (Xcode), rootless | |
| tweak-logos-rootless | build_verified | iPhoneOS16.5 | |
| tweak-logos-rootful | build_verified | iPhoneOS14.5 | |
| tweak-objc-runtime | build_verified | iPhoneOS16.5 | |
| tweak-orion-swift | build_verified | iPhoneOS16.5 | the first build created the Orion runtime cache in `~/theos/vendor/orion/.theos_build` (≈291 MB, git-ignored, can be deleted) |
| tweak-with-prefs | build_verified | iPhoneOS16.5 | |
| tweak-per-app | build_verified | iPhoneOS16.5 | independently rebuilt by the coordinator → .deb |
| tweak-springboard | build_verified | iPhoneOS16.5 | |
| tweak-gesture | build_verified | iPhoneOS16.5 | |
| cc-module | build_verified | iPhoneOS16.5 | |
| common-library | build_verified | iPhoneOS16.5 | |
| tweak-roothide | build_verified | iPhoneOS16.5 via `~/theos-roothide` (roothide/theos @09a05c56) | first attempt failed (`'roothide' package scheme does not exist`); after the user approved, the fork was cloned to `~/theos-roothide` with SDKs symlinked from ~/theos → `iphoneos-arm64e` .deb |

**15/15 build_verified**: "build_verified" means compiled, linked and packaged as a .deb. Nothing was installed on a device, so **none is device_test**.
Components: all 13 (`components/*`) compile inside the templates that include them (build_verified, MIT).

### 2. Search evaluation: mechanical (`kb.py eval`, 63 queries, k=5)

Relevance comes from each query's expected category, class regex or keywords. It checks for regressions; it is not a judgement of usefulness.

| Stage | features | any | feature | symbol | project | MRR |
|---|---|---|---|---|---|---|
| baseline (seed+batch1, no curated features) | 0 | 0.984 | 0.000 | 0.524 | 0.984 | 0.684 |
| + batch 2 clones, 79 features | 79 | 0.968 | 0.651 | 0.889 | 0.968 | 0.728 |
| + 6 analysis agents | 494 | 1.000 | 0.952 | 0.873 | 0.968 | 0.925 |
| + IDF-weighted concept ranking, 10 synonym groups, net-speed record | 495 | 1.000 | 0.952 | 0.889 | 0.984 | 0.926 |
| + gap-fill agent (aod, photos/screenshot, connectivity, input, music, backup) | 517 | 1.000 | 0.984 | 0.889 | 0.984 | 0.944 |

Remaining miss (feature hit@5 = 0): Q008 "여러 기존 트윅의 기능을 하나로 조합". It is a meta request handled by `/ios-combine`, not a feature lookup. Q038 (Photos) and Q062 (screenshot) were fixed by the gap-fill records. Screenshot *sound/flash* suppression still has no record; only the preview thumbnail is covered.

### 3. Independent cross-validation (separate subagent, `tests/ios/crossval_results.json`)

The reviewer received the code but not my conclusions. Samples: 40 random feature records (seed 42), 16 random eval queries, and 10 compat records (seed 7).

**Feature records (40)**

| check | ok | minor | wrong |
|---|---|---|---|
| file/line location | 35 | 5 | 0 |
| commit = clone HEAD | 40 | 0 | 0 |
| mechanism matches code | 40 | 0 | 0 |
| license matches LICENSE file | 39 | 1 | 0 |
| reuse consistent with license | 40 | 0 | 0 |
| compatibility claims evidenced | 28 | 12 | 0 |

24 of 40 records were clean on every check. No check scored "wrong".

**Compat records (10):** 9 supported, 1 minor (code comments labelled source_analysis); all SHAs match.

**Search usefulness (16 queries, human-style judgement 0-2):** mean 1.56/2 (78%); 9 directly useful, 7 partially, 0 useless. For 9 queries the KB held a better record than the top 5 showed.

**Systematic problems found and what was done:**

| Problem | Fix |
|---|---|
| 35 records had merged evidence (`source_analysis+developer_claim`) | Split into `evidence` plus `other_evidence[]`. The validator now rejects merged levels (validate.py). |
| Guessed `max` versions (MagmaEvo, CCSupport); `min` below the deployment target (Heartlines); CC-module min 10.0 vs API 11 | Corrected those records. The rules are documented in DATA_FORMAT.md (ios_versions comment). |
| Schemes left null although CI builds rootless/roothide | Extractor v3 parses `.github/workflows` → `build.ci_package_schemes`, and the rootless/roothide signals use it. All 634 clones re-extracted (33 s). Heartlines/TrollPad records fixed. |
| Line ranges past EOF / missing key lines | The validator now checks the range against the file length. 4 records clamped, and TranslucentMessages ranges extended. |
| `classes` listing protocols or inferred classes | Lyrication and DuoDock fixed. *KB-wide sweep not done* (TODO). |
| NOASSERTION stored as the license (appcenter) | Set to a LicenseRef for its custom licence. |
| Ranking: generic words (표시/변경/토글) outweigh specific ones, and query words outside synonym groups are ignored | Coverage now counts bare query words as concepts, weights each concept by IDF over feature texts, and adds a title-match bonus. 10 synonym groups added (Wi-Fi, Bluetooth, lyrics, crash, safe mode, player, design, cellular, airplane mode, network speed). Re-tested: Wi-Fi/BT toggle, banner design, lyrics and safe-mode queries now surface the reviewer's "better match" in the top 3. |
| No record for network speed | Added IOS-STATUSBAR-COMPACTSB-NETSPEED-003 after checking the source. |

### 4. Pipeline tests

- `kb.py update --no-discover --new 5`: 5 new repos cloned; unchanged repos skipped by commit; only new or changed commits extracted; index rebuilt; change report `reports/changes-2026-12-18.md` written. **Pass.**
- `kb.py export`: `export/ios/{projects,candidates,features,compatibility,symbols}.jsonl` + `manifest.json`. **Pass.**
- `kb.py validate`: features 495, compat 145, invalid 0. **Pass.**
- `kb.py policy`: 72 curated-`excluded` projects; their clones are deleted and their catalog records (with reasons) kept; `search` hides them. **Pass.**
- Injection scan of all agent output (rg for instruction-like text, `curl|sh`, `sudo`, credentials): clean.

### 5. Failures and known limitations

- tweak-roothide: fixed 2026-12-18 (roothide Theos fork installed to ~/theos-roothide with the user's approval).
- **APT metadata**: 4 of 14 package repos failed to fetch (hbang, karen, nightwind, lightmann), so 11,503 packages come from the other 10.
- **Index bug (fixed)**: `DELETE FROM fts_symbols` on the external-content FTS table corrupted the index. The full rebuild now writes a temp file and renames it into place.
- **Discovery race (fixed procedurally)**: running `refilter` during discovery was overwritten, so it was re-run after discovery finished.
- **Evaluation optimism**: mechanical hit@5 (0.95) is higher than the independent usefulness judgement (78%). Use the latter as the real quality signal.
- **No device tests**: every compatibility value is at most `source_analysis` or `build_verified`. Nothing was run on a device.
