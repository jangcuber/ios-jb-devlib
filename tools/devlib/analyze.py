"""Static analysis driver + project catalog refresh. Platform-agnostic.

- extract(): runs the platform extractor on each cloned repo, cached by commit in
  state/extract/<owner>__<repo>.json. Same commit => skipped (no repeated analysis).
- refresh_projects(): writes catalog/<platform>/projects/<owner>__<repo>.json.
  The file has two parts:  "auto" (regenerated every run) and "curated" (hand/agent
  written, NEVER overwritten by tools). Readers merge curated over auto.
"""
import time

from . import collect, config, gh, store
from .db import license_class

EXTRACT_DIR = config.STATE / "extract"


def extract(platform, repo_ids=None, force=False, verbose=True):
    plugin = config.load_platform(platform)
    st = collect.load_state()
    ids = repo_ids or sorted(r for r, v in st.items() if v.get("status") == "ok" and config.repo_dir(r).exists())
    done = 0
    for rid in ids:
        d = config.repo_dir(rid)
        if not d.exists():
            continue
        commit = collect.head_commit(d)
        out = EXTRACT_DIR / f"{d.name}.json"
        old = store.read_json(out, {})
        if not force and old.get("commit") == commit and old.get("extractor_version") == plugin.get("extractor_version", 1):
            continue
        res = plugin["extract_repo"](d, rid)
        res.update(repo=rid, commit=commit, extracted_at=time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()),
                   extractor_version=plugin.get("extractor_version", 1), platform=platform)
        store.write_json(out, res)
        done += 1
        if verbose:
            n_hooks = sum(1 for s in res["symbols"] if s["kind"] in ("hook_method", "logos_hook", "orion_classhook"))
            print(f"[extract] {rid}@{(commit or '')[:8]} files={len(res['files'])} symbols={len(res['symbols'])} hooks={n_hooks}", flush=True)
    return done


def _auto_reuse(meta, derived, n_hooks):
    v = 0
    lc = license_class(meta.get("license"))
    v += {"permissive": 2, "permissive-attribution": 2, "copyleft": 1}.get(lc, 0)
    v += 1 if n_hooks else 0
    v += 1 if derived.get("rootless_signal") else 0
    v += 1 if (meta.get("pushed_at") or "")[:4] >= "2023" else 0
    return min(5, v)


def refresh_projects(platform, fetch_meta=True):
    plugin = config.load_platform(platform)
    st = collect.load_state()
    cands = {c["id"]: c for c in store.read_jsonl(config.CATALOG / platform / "candidates.jsonl")}
    pdir = config.CATALOG / platform / "projects"
    n = 0
    for p in sorted(EXTRACT_DIR.glob("*.json")):
        ex = store.read_json(p)
        if ex.get("platform", platform) != platform:
            continue
        rid = ex["repo"]
        f = pdir / f"{rid.replace('/', '__')}.json"
        rec = store.read_json(f, {"id": rid, "platform": platform, "curated": {}})
        meta = cands.get(rid) or rec.get("auto", {}).get("github")
        if (not meta or meta.get("status") == "gone") and fetch_meta:
            meta = gh.repo_meta(rid)
        meta = meta or {}
        facts, derived = ex["facts"], ex["facts"]["derived"]
        hooked = sorted({s["cls"] for s in ex["symbols"] if s["kind"] in ("logos_hook", "hook_method", "orion_classhook", "mshook_message", "captainhook_class", "zkswizzle_class") and s.get("cls")})
        n_hooks = sum(1 for s in ex["symbols"] if s["kind"] == "hook_method")
        cats = plugin["categorize"](hooked, " ".join([meta.get("description") or "", facts.get("readme", "")[:1500], rid]))
        lic_files = facts.get("license_files", {})
        lic = meta.get("license")
        if lic in (None, "NONE", "NOASSERTION") and lic_files:
            guessed = sorted(set(lic_files.values()) - {"UNKNOWN"})
            lic = guessed[0] if guessed else ("NOASSERTION" if lic == "NOASSERTION" else "UNKNOWN-FILE")
        srec = st.get(rid, {})
        rec["auto"] = {
            "github": {k: meta.get(k) for k in ("url", "owner", "description", "language", "license", "stars", "forks",
                                                "fork", "parent", "archived", "pushed_at", "created_at", "default_branch",
                                                "size_kb", "topics", "status")},
            "license_effective": lic,
            "license_class": license_class(lic),
            "license_files": lic_files,
            "source_available": True,
            "analyzed_commit": ex["commit"],
            "remote_status": srec.get("remote_status", "ok"),
            "languages_loc": facts.get("languages", {}),
            "build": derived,
            "frameworks": facts.get("frameworks", []),
            "hooked_classes": hooked[:400],
            "hooked_class_count": len(hooked),
            "hook_method_count": n_hooks,
            "categories_auto": sorted(cats, key=lambda k: -cats[k])[:6],
            "category_scores": cats,
            "reuse_value_auto": _auto_reuse(meta, derived, n_hooks),
            "relevance_auto": plugin.get("relevance", lambda *a: 1)(facts, n_hooks, meta),
            "maintenance_auto": _maint(meta),
            "updated_at": time.strftime("%Y-%m-%d"),
        }
        rec.setdefault("curated", {})
        store.write_json(f, rec)
        n += 1
    return n


def _maint(meta):
    if meta.get("archived"):
        return "archived"
    y = (meta.get("pushed_at") or "")[:4]
    if y >= "2025":
        return "active"
    if y >= "2023":
        return "slow"
    return "stale" if y else "unknown"


def merged(rec):
    """Curated fields override auto. Returns a flat dict used by the indexer."""
    a, c = rec.get("auto", {}), rec.get("curated", {})
    g = a.get("github", {})
    b = a.get("build", {})
    out = {
        "id": rec["id"], "platform": rec.get("platform"), "url": g.get("url") or f"https://github.com/{rec['id']}",
        "owner": g.get("owner"), "description": c.get("description") or g.get("description"),
        "language": g.get("language"), "license": c.get("license") or a.get("license_effective") or g.get("license"),
        "stars": g.get("stars"), "pushed_at": g.get("pushed_at"), "archived": g.get("archived"), "fork": g.get("fork"),
        "parent": g.get("parent"),
        "tier": c.get("tier") or "valuable",
        "reuse_value": c.get("reuse_value", a.get("reuse_value_auto")),
        "maintenance": c.get("maintenance") or a.get("maintenance_auto"),
        "buildable": c.get("buildable", "unknown"),
        "verification": c.get("verification", "static_analysis"),
        "rootful": c.get("rootful", b.get("rootful_signal")),
        "rootless": c.get("rootless", b.get("rootless_signal")),
        "roothide": c.get("roothide", b.get("roothide_signal")),
        "ios_min": c.get("ios_min") or (b.get("min_ios_from_target") or [None])[0],
        "ios_max": c.get("ios_max"),
        "categories": c.get("categories") or a.get("categories_auto", []),
        "package_ids": c.get("package_ids") or b.get("package_ids", []),
        "commit": a.get("analyzed_commit"),
        "remote_status": a.get("remote_status"),
    }
    return out
