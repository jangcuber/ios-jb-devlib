"""Validate feature / compatibility records against the documented format (docs/DATA_FORMAT.md)."""
import re

from . import config, store

FEATURE_REQUIRED = ["id", "name_ko", "name_en", "category", "keywords", "summary", "project", "commit", "files",
                    "classes", "methods", "api_visibility", "license", "reuse", "evidence"]
REUSE = {"full", "adapt", "snippet", "reference-only", "none"}
EVIDENCE = {"source_analysis", "static_analysis", "build_verified", "device_test", "developer_claim", "community_report"}
API_VIS = {"public", "private", "mixed"}
COMPAT_REQUIRED = ["id", "topic", "subject", "summary", "evidence"]


def check_feature(f, known_cats, cloned):
    errs = []
    for k in FEATURE_REQUIRED:
        if k not in f or f[k] in (None, "", []):
            errs.append(f"missing {k}")
    if f.get("reuse") and f["reuse"] not in REUSE:
        errs.append(f"bad reuse {f['reuse']}")
    if f.get("evidence") and f["evidence"] not in EVIDENCE:
        errs.append(f"bad evidence {f['evidence']}")
    for k in ("ios_versions", "schemes", "devices"):
        v = f.get(k)
        if isinstance(v, dict):
            if v.get("evidence") is not None and v["evidence"] not in EVIDENCE:
                errs.append(f"{k}.evidence must be one level (never merged): {v['evidence']}")
            for o in v.get("other_evidence") or []:
                if o.get("level") not in EVIDENCE:
                    errs.append(f"{k}.other_evidence bad level {o.get('level')}")
    if f.get("api_visibility") and f["api_visibility"] not in API_VIS:
        errs.append(f"bad api_visibility {f['api_visibility']}")
    if f.get("category") and f["category"] not in known_cats:
        errs.append(f"unknown category {f['category']}")
    if f.get("commit") and not re.fullmatch(r"[0-9a-f]{7,40}", f["commit"]):
        errs.append("bad commit")
    proj = f.get("project")
    if proj and proj in cloned:
        root = config.repo_dir(proj)
        for x in f.get("files") or []:
            p = x.get("path") if isinstance(x, dict) else x
            if p and not (root / p).exists():
                errs.append(f"file not found in clone: {p}")
            elif p and isinstance(x, dict) and x.get("lines") and (root / p).is_file():
                nums = [int(n) for n in re.findall(r"\d+", str(x["lines"]))]
                if nums:
                    try:
                        n_lines = sum(1 for _ in open(root / p, "rb"))
                    except OSError:
                        n_lines = None
                    if n_lines is not None and max(nums) > n_lines + 1:
                        errs.append(f"line range past EOF: {p}:{x['lines']} (file has {n_lines} lines)")
    return errs


def run(platform):
    tax = store.read_json(config.KNOWLEDGE / platform / "taxonomy.json", {})
    cats = {c["id"] for c in tax.get("categories", [])}
    cloned = {p.name.replace("__", "/", 1) for p in config.SOURCES.iterdir()} if config.SOURCES.exists() else set()
    bad = 0
    ids = {}
    feats = store.load_dir(config.KNOWLEDGE / platform / "features")
    for f in feats:
        errs = check_feature(f, cats, cloned)
        if f.get("id") in ids:
            errs.append(f"duplicate id (also in {ids[f['id']]})")
        ids[f.get("id")] = f.get("_file")
        if errs:
            bad += 1
            print(f"[feature] {f.get('id')} ({f.get('_file', '')}): " + "; ".join(errs))
    comp = 0
    for p in sorted((config.COMPAT / platform).glob("*.json")) if (config.COMPAT / platform).exists() else []:
        d = store.read_json(p, [])
        for r in d if isinstance(d, list) else d.get("records", []):
            comp += 1
            miss = [k for k in COMPAT_REQUIRED if not r.get(k)]
            if miss:
                bad += 1
                print(f"[compat] {r.get('id')} ({p.name}): missing {miss}")
    print(f"features={len(feats)} compat={comp} invalid={bad}")
    return 1 if bad else 0
