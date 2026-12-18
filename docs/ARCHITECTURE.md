# Architecture

```
            ┌──────────────── platform plugin (tools/platforms/<p>/) ────────────────┐
            │ discovery queries · policy filter · extractors · categorize · taxonomy │
            └───────────────┬───────────────────────────────┬────────────────────────┘
                            │                               │
 GitHub API (gh) ──► discover.py ──► catalog/<p>/candidates.jsonl
                            │
 git (shallow, no hooks) ◄─ collect.py ──► sources/repos/<o>__<r>/   (raw, read-only)
                            │                state/repos.json, state/manifests/ (incremental)
                            ▼
                     analyze.py (extract, cached by commit) ──► state/extract/*.json
                            │ refresh_projects
                            ▼
      catalog/<p>/projects/*.json {auto, curated}      knowledge/<p>/features/*.json (agents/humans)
      compatibility/<p>/*.json   components/*/component.json   templates/*/template.json
                            │
                            ▼
                     index.py ──► data/devlib.sqlite (FTS5)   (generated, disposable)
                            │
            search.py (synonym expansion ko/en/API → bm25 → coverage re-rank → filters)
                            │
          kb.py CLI  ·  .claude/skills/ios-*  ·  evaluate.py  ·  update.py (report/export)
```

## Generic vs platform-specific
| generic (`tools/devlib/`) | iOS plugin (`tools/platforms/ios/`, `knowledge/ios/`) |
|---|---|
| GitHub client w/ rate limiting (`gh.py`) | discovery topics/keywords/code queries/developers |
| clone/update/liveness/manifests (`collect.py`) | policy filter (exploits, bypass, piracy excluded) |
| candidate discovery runner (`discover.py`) | Logos/Orion/MSHook/CaptainHook/ZKSwizzle extractors |
| extraction cache, catalog merge (`analyze.py`) | Theos Makefile / control / filter-plist parsers |
| SQLite schema + FTS5 index (`db.py`, `index.py`) | taxonomy (45 categories, class regexes) |
| hybrid search, ripgrep, symbol lookup (`search.py`) | ko/en/API synonym groups |
| evaluation, validation, export, reports | compatibility records, components, templates |

Adding Android/macOS/Windows/Linux/browser-extension = new plugin + taxonomy + synonyms;
no core changes (see docs/DATA_FORMAT.md → "Adding a platform").

## Design choices
- **JSON is the source of truth**, SQLite is a cache → git-friendly, portable, mergeable across platforms.
- **auto vs curated** split so tools can re-run forever without clobbering human/agent analysis.
- **Commit-keyed extraction cache** → the same commit is never re-analysed; `state/manifests` give
  changed-file lists for incremental re-review.
- **Search = synonym expansion + FTS5 + coverage re-rank**: Korean requests map to English/API
  identifiers via curated synonym groups (no ML model, no paid API); results that cover more of
  the request's concepts rank first; curated features outrank auto-extracted hook sites.
- **Evidence levels** are first-class fields so "claimed" never becomes "verified" silently.
