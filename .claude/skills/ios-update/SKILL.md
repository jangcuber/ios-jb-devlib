---
name: ios-update
description: Update the local iOS dev library — discover new open-source repos, pull updates for tracked repos, detect new releases and deleted/private repos, incrementally re-analyse changed commits, rebuild the index and write a change report.
---
# /ios-update — 소스 및 지식베이스 업데이트

```bash
python3 -I tools/kb.py update --new 20 [--releases] [--no-discover]
```
Pipeline (resumable; safe to interrupt and re-run):
1. `discover` — GitHub search (topics, keywords, code search, tracked developers). Paced for API limits; finished queries are remembered in `state/discover_ios.json` (`--refresh` to redo).
2. `sync` — `git ls-remote` per tracked repo; only changed HEADs are fetched (shallow). Gone/private repos are flagged `remote_status: gone` and the local copy is kept. Optionally clones N best new candidates within the disk budget (`select_for_clone`: ≤60 MB/repo, ≤8 GB total).
3. `extract` — static extraction only for repos whose commit changed (cache: `state/extract/`).
4. `refresh` → `dedupe` (forks / same package id / same name) → `index`.
5. Report: `reports/changes-YYYY-MM-DD.md`.

Afterwards:
- Read the report; for repos updated with many changed files whose features are curated, re-check the feature records (`commit` field) and update line numbers (`/ios-analyze` steps 4–6).
- Append a line to `PROGRESS.md`.
- Check disk: `python3 -I tools/kb.py stats` (`source_disk_mb`). Target < 10 GB.
