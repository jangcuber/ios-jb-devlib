---
name: ios-analyze
description: Analyse a new open-source iOS tweak/app repository and register it in the local dev library (clone, static extraction, curated metadata, feature-implementation records with file/line/commit and license).
---
# /ios-analyze — 새 저장소 분석·등록

Input: `owner/repo` (GitHub) — or several.

1. Policy gate (see CLAUDE.md): hard-excluded (piracy/paid unlock, fraud/attestation bypass, others' privacy, malware, cheats) → record nothing. Restricted reference (public exploits, jailbreak-detection hiding, SSL-pinning bypass, ad blocking, own-device location spoofing) → `restricted` + reference-only; never run its code.
2. Clone + extract + index (shallow, hooks disabled, nothing executed):
   ```bash
   python3 -I tools/kb.py add owner/repo        # clone → extract (cached by commit) → refresh catalog → index
   python3 -I tools/kb.py show owner/repo         # auto metadata: license, schemes, targets, hooked classes
   ```
3. License: open `sources/repos/<owner>__<repo>/LICENSE*`. No license / unclear ⇒ `curated.tier = "reference-only"`, never reusable.
4. Read the actual code (start from files with the most hook sites: `python3 -I tools/kb.py sym <Class>` or `sqlite3 data/devlib.sqlite "select path,count(*) from symbols where project_id='owner/repo' and kind='hook_method' group by path order by 2 desc"`).
5. Fill `catalog/ios/projects/<owner>__<repo>.json` → `curated` (never touch `auto`): summary/summary_ko, tier, reuse_value, code_quality, ios_support with evidence, rootful/rootless/roothide (null if unknown), dependencies, toolchain, risk, known_conflicts, related/alternatives, features[].
6. For each distinct feature write a record in `knowledge/ios/features/<owner>__<repo>.json` (list) following `docs/DATA_FORMAT.md` — real file paths + line ranges + full commit sha, classes, methods, call_flow, api_visibility, target_processes, prefs, version_differences, disable_method, test_method, reuse level by license.
7. `python3 -I tools/kb.py validate && python3 -I tools/kb.py index`, then test with 2–3 `kb.py search` queries a user would type (ko + en).
