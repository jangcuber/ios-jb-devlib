# ROADMAP

## Phase 1 — iOS foundation (2026-12-18, this session)
- [x] Generic core (`tools/devlib`) + iOS plugin (`tools/platforms/ios`), JSON source of truth, SQLite FTS5 index
- [x] Discovery (GitHub topics/keywords/code search/developers), policy filter, resumable shallow cloning
- [x] Static extraction (Logos / Orion / MSHook / CaptainHook / ZKSwizzle / Theos build files / filters / prefs / Darwin notifications / version gates / markdown docs)
- [x] Hybrid ko/en search with synonym expansion, filters, symbol lookup, ripgrep
- [x] Skills `/ios-*`, update pipeline, change reports, export, dedupe, prune, policy enforcement
- [x] Deep feature analysis: 204 projects with feature records, 58 with ≥3 (target 50+). Record count: see PROGRESS.md (target 500)
- [x] Templates & components: 14/15 templates + 13 components build_verified (roothide pending), see TEST_REPORT.md
- [x] Compatibility DB: 145 records, evidence levels kept separate, see COMPATIBILITY.md
- [x] Independent cross-validation + fixes (TEST_REPORT.md §3)
- [ ] Curated valuable projects 200 (now 163), device-test evidence (0)

## Phase 2 — depth & quality
- Version-aware header index: per-iOS-version class lists (theos/headers + additional dumps, e.g. per-version runtime header repos) → automatic "class exists on iOS X?" answers
- Call-graph extraction inside hooks (which system APIs each hook calls) for better feature mining
- Re-rank with learned weights from eval results; add more Korean synonym groups from real requests
- Package repo metadata (Packages files from public Sileo/Zebra repos) → package-id ↔ source repo mapping
- Device-test records workflow (user reports → `device_test` evidence)

## Phase 3 — Personal Dev Library
- Plugins: `android` (Xposed/LSPosed/Magisk/KernelSU modules), `macos` (SIMBL/ammonia/dylib injection, menu bar apps), `windows`, `linux`, `browser-ext`
- Shared vocabulary in `knowledge/common/` (gesture, overlay, settings UI, automation …) mapped per platform
- Cross-platform search: "same feature on Android/iOS" via shared category ids
