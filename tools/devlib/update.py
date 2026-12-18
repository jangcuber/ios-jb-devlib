"""Update pipeline + change reports + dedupe/fork tracking + export. Platform-agnostic.

  select_for_clone()  pick promising candidates within a disk budget
  sync()              clone new / update existing repos, detect gone repos, releases
  dedupe()            forks, same-package-id groups, same-name groups
  report()            reports/changes-<date>.md
  export()            export/<platform>/*.jsonl (portable dump of everything analysed)
"""
import json
import time
from collections import defaultdict

from . import analyze, collect, config, discover, gh, store


def select_for_clone(platform, max_new=200, max_repo_kb=60_000, budget_kb=8_000_000, min_score=25):
    cands = store.read_jsonl(config.CATALOG / platform / "candidates.jsonl")
    st = collect.load_state()
    used = sum(v.get("local_size_kb", 0) for v in st.values())
    picked = []
    for c in sorted((c for c in cands if c.get("keep")), key=lambda c: -discover.score(c)):
        if c["id"] in st or (c.get("fork") and not c.get("stars")):
            continue
        if discover.score(c) < min_score:
            continue
        if (c.get("size_kb") or 0) > max_repo_kb:
            continue
        if used + (c.get("size_kb") or 0) > budget_kb:
            break
        used += c.get("size_kb") or 0
        picked.append(c)
        if len(picked) >= max_new:
            break
    return picked


def sync(platform, repo_ids=None, new=0, verbose=True):
    """Update known repos; optionally clone `new` best candidates. Returns change log dict."""
    st = collect.load_state()
    log = {"at": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()), "cloned": [], "updated": [], "gone": [],
           "errors": [], "skipped": [], "changed_files": {}}
    ids = repo_ids or [r for r, v in st.items() if v.get("status") == "ok"]
    todo = [(r, None) for r in ids] + [(c["id"], c.get("size_kb")) for c in (select_for_clone(platform, max_new=new) if new else [])]
    for rid, size in todo:
        status, changed = collect.clone_or_update(rid, size_kb=size)
        if verbose:
            print(f"[sync] {rid}: {status}", flush=True)
        if status in ("cloned", "updated"):
            log[status].append(rid)
            log["changed_files"][rid] = len(changed or [])
        elif status == "gone":
            log["gone"].append(rid)
        elif status == "error":
            log["errors"].append(rid)
        elif status == "skipped":
            log["skipped"].append(rid)
    store.write_json(config.STATE / "last_sync.json", log)
    hist = store.read_jsonl(config.STATE / "sync_history.jsonl")
    hist.append({k: (v if not isinstance(v, dict) else len(v)) for k, v in log.items()})
    store.write_jsonl(config.STATE / "sync_history.jsonl", hist[-200:])
    return log


def releases(platform, tiers=("core",), limit=300):
    """Detect new releases for selected projects; stores state/releases.json."""
    prev = store.read_json(config.STATE / "releases.json", {})
    new = []
    recs = store.load_dir(config.CATALOG / platform / "projects")
    for rec in recs[:limit]:
        if (rec.get("curated") or {}).get("tier", "valuable") not in tiers:
            continue
        r = gh.api(f"repos/{rec['id']}/releases/latest")
        tag = (r or {}).get("tag_name")
        if tag and prev.get(rec["id"], {}).get("tag") != tag:
            new.append({"id": rec["id"], "tag": tag, "published_at": r.get("published_at")})
        if tag:
            prev[rec["id"]] = {"tag": tag, "published_at": r.get("published_at")}
    store.write_json(config.STATE / "releases.json", prev)
    return new


def dedupe(platform):
    cands = {c["id"]: c for c in store.read_jsonl(config.CATALOG / platform / "candidates.jsonl")}
    by_pkg, by_name = defaultdict(set), defaultdict(set)
    for p in sorted((config.STATE / "extract").glob("*.json")):
        ex = store.read_json(p)
        for pk in ex["facts"]["derived"].get("package_ids", []):
            by_pkg[pk].add(ex["repo"])
    for cid in cands:
        by_name[cid.split("/")[-1].lower()].add(cid)
    forks = {cid: c.get("parent") for cid, c in cands.items() if c.get("fork")}
    out = {"same_package_id": {k: sorted(v) for k, v in by_pkg.items() if len(v) > 1},
           "same_repo_name": {k: sorted(v) for k, v in by_name.items() if len(v) > 1},
           "forks": forks}
    store.write_json(config.CATALOG / platform / "duplicates.json", out)
    return out


def report(platform, log=None, new_releases=None, path=None):
    log = log or store.read_json(config.STATE / "last_sync.json", {})
    st = collect.load_state()
    cands = store.read_jsonl(config.CATALOG / platform / "candidates.jsonl")
    day = time.strftime("%Y-%m-%d")
    path = path or config.ROOT / "reports" / f"changes-{day}.md"
    L = [f"# Change report {day} ({platform})", "",
         f"- candidates: {len(cands)} (kept {sum(1 for c in cands if c.get('keep'))})",
         f"- cloned repos: {sum(1 for v in st.values() if v.get('status') == 'ok')}",
         f"- source disk usage: {sum(v.get('local_size_kb', 0) for v in st.values()) / 1024:.0f} MB", ""]
    for k in ("cloned", "updated", "gone", "errors", "skipped"):
        items = log.get(k, [])
        L.append(f"## {k} ({len(items)})")
        for r in items[:200]:
            extra = f" — {log.get('changed_files', {}).get(r, '')} files changed" if k in ("updated",) else ""
            L.append(f"- {r}{extra}")
        L.append("")
    if new_releases:
        L.append(f"## new releases ({len(new_releases)})")
        L += [f"- {r['id']} {r['tag']} ({(r.get('published_at') or '')[:10]})" for r in new_releases]
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text("\n".join(L) + "\n", encoding="utf-8")
    return path


def export(platform):
    """Portable JSONL dump: projects(merged), features, compat, symbols (hook-relevant), candidates."""
    out = config.EXPORT / platform
    out.mkdir(parents=True, exist_ok=True)
    recs = store.load_dir(config.CATALOG / platform / "projects")
    store.write_jsonl(out / "projects.jsonl", [{**analyze.merged(r), "auto": r.get("auto"), "curated": r.get("curated")} for r in recs])
    store.write_jsonl(out / "features.jsonl", [{k: v for k, v in f.items() if k != "_file"} for f in store.load_dir(config.KNOWLEDGE / platform / "features")])
    comp = []
    for p in sorted((config.COMPAT / platform).glob("*.json")):
        d = store.read_json(p, [])
        comp += d if isinstance(d, list) else d.get("records", [])
    store.write_jsonl(out / "compatibility.jsonl", comp)
    store.write_jsonl(out / "candidates.jsonl", store.read_jsonl(config.CATALOG / platform / "candidates.jsonl"))
    n = 0
    with (out / "symbols.jsonl").open("w", encoding="utf-8") as f:
        for p in sorted((config.STATE / "extract").glob("*.json")):
            ex = store.read_json(p)
            for s in ex["symbols"]:
                if s["kind"].startswith("header_"):
                    continue
                f.write(json.dumps({"project": ex["repo"], "commit": ex["commit"], **s}, ensure_ascii=False) + "\n")
                n += 1
    meta = {"platform": platform, "exported_at": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()), "projects": len(recs),
            "symbols": n, "format": "see docs/DATA_FORMAT.md"}
    store.write_json(out / "manifest.json", meta)
    return meta


def prune(platform, min_relevance=1, keep=(), dry_run=False):
    """Delete local clones judged unrelated (auto.relevance_auto < min_relevance) unless curated.
    Records status 'pruned' so they are not re-cloned; metadata stays in candidates."""
    import shutil
    seed = config.STATE / f"seed_{platform}.txt"
    keep = set(keep) | (set(seed.read_text().split()) if seed.exists() else set())
    pruned = []
    for rec in store.load_dir(config.CATALOG / platform / "projects"):
        a, c = rec.get("auto", {}), rec.get("curated", {})
        if c or rec["id"] in keep or a.get("relevance_auto", 1) >= min_relevance:
            continue
        pruned.append(rec["id"])
        if dry_run:
            continue
        d = config.repo_dir(rec["id"])
        if d.exists():
            shutil.rmtree(d)
        st = collect.load_state().get(rec["id"], {})
        st["status"] = "pruned"
        collect._put(rec["id"], st)
        (config.STATE / "extract" / f"{d.name}.json").unlink(missing_ok=True)
        rec_path = rec.get("_file")
        if rec_path:
            from pathlib import Path
            Path(rec_path).unlink(missing_ok=True)
    return pruned


def enforce_policy(platform, dry_run=False):
    """Re-apply the plugin's candidate_filter to every cloned project; delete clones that are now
    excluded (policy / off-topic). Their candidate metadata stays, flagged keep=False."""
    import shutil
    from pathlib import Path
    plugin = config.load_platform(platform)
    seed = config.STATE / f"seed_{platform}.txt"
    seeds = set(seed.read_text().split()) if seed.exists() else set()
    out = []
    for rec in store.load_dir(config.CATALOG / platform / "projects"):
        if rec["id"] in seeds:
            continue
        g = dict((rec.get("auto") or {}).get("github") or {})
        g["id"] = rec["id"]
        keep, why = plugin["candidate_filter"](g)
        cur = rec.get("curated") or {}
        if cur.get("tier") == "excluded":
            # Human/agent review decision: drop the source, keep the catalog record (and its reason).
            keep, why = False, "excluded:curated(" + (cur.get("notes") or cur.get("policy_reason") or "review")[:120] + ")"
            d = config.repo_dir(rec["id"])
            if d.exists() and not dry_run:
                shutil.rmtree(d)
                st = collect.load_state().get(rec["id"], {})
                st.update(status="excluded", excluded_reason=why)
                collect._put(rec["id"], st)
            if d.exists() or dry_run:
                out.append((rec["id"], why))
            continue
        if keep:
            continue
        out.append((rec["id"], why))
        if dry_run:
            continue
        d = config.repo_dir(rec["id"])
        if d.exists():
            shutil.rmtree(d)
        st = collect.load_state().get(rec["id"], {})
        st.update(status="excluded", excluded_reason=why)
        collect._put(rec["id"], st)
        (config.STATE / "extract" / f"{d.name}.json").unlink(missing_ok=True)
        Path(rec["_file"]).unlink(missing_ok=True)
    return out
