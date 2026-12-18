---
name: ios-compatibility
description: Analyse device / iOS version / jailbreak-environment compatibility of a tweak or feature (rootful, rootless, roothide, arm64/arm64e, dependencies) with evidence levels kept separate.
---
# /ios-compatibility — 기기·탈옥 환경 호환성 분석

Inputs: device model (→ chip), iOS version, jailbreak (Dopamine, palera1n rootless/rootful, roothide, …) and the tweak/feature.

1. Environment facts: `python3 -I tools/kb.py search "<jailbreak> <iOS>" --only compat` (→ `compatibility/ios/jailbreak_envs.json`, `packaging.json`).
2. Tweak facts: `python3 -I tools/kb.py show owner/repo` — `auto.build` (static: schemes, control arch, min iOS from TARGET, archs, deps) and `curated.ios_support` (with evidence).
3. Per hooked class: `kb.py search "<Class>" --only compat` for renames on the target iOS; `kb.py sym <Class>` for other repos using it.
4. Answer as a matrix with an evidence column. Use exactly: developer_claim / community_report / static_analysis / source_analysis / build_verified / device_test / unknown. Never write "supported" for unknown.
5. If the user reports a real-device result, record it: add to the project's `curated.ios_support` (`evidence: device_test`, device, iOS, jailbreak, date) and re-index.
