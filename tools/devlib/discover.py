"""Candidate discovery via GitHub search. Platform-agnostic; queries come from the plugin.

Plugin supplies PLUGIN["discovery"] = list of
  {"type": "repo", "q": "<search query>", "pages": N}
  {"type": "code", "q": "<code search query>", "pages": N}      (10 req/min bucket)
  {"type": "user", "login": "<user or org>"}
and PLUGIN["candidate_filter"](meta) -> (keep: bool, reason: str).

Resumable: completed query keys are stored in state/discover_<platform>.json.
Output: catalog/<platform>/candidates.jsonl (merged, de-duplicated by repo id).
"""
import hashlib
import json
import time

from . import config, gh, store


def _key(q):
    return hashlib.sha1(json.dumps(q, sort_keys=True).encode()).hexdigest()[:12]


def run(platform, refresh=False, limit_queries=None):
    plugin = config.load_platform(platform)
    cand_path = config.CATALOG / platform / "candidates.jsonl"
    state_path = config.STATE / f"discover_{platform}.json"
    state = {} if refresh else store.read_json(state_path, {})
    cands = {c["id"]: c for c in store.read_jsonl(cand_path)}
    queries = plugin["discovery"][: limit_queries or None]
    for q in queries:
        k = _key(q)
        if state.get(k, {}).get("done"):
            continue
        found = 0
        for meta, via in _iter_query(q):
            keep, reason = plugin["candidate_filter"](meta)
            c = cands.get(meta["id"], {})
            vias = set(c.get("discovered_via", []))
            vias.add(via)
            c.update(meta)
            c["discovered_via"] = sorted(vias)
            c["keep"] = keep
            c["filter_reason"] = reason
            c.setdefault("first_seen", time.strftime("%Y-%m-%d"))
            c["last_seen"] = time.strftime("%Y-%m-%d")
            cands[meta["id"]] = c
            found += 1
        state[k] = {"q": q, "done": True, "found": found, "at": time.strftime("%Y-%m-%dT%H:%M")}
        store.write_json(state_path, state)
        store.write_jsonl(cand_path, sorted(cands.values(), key=lambda c: c["id"].lower()))
        print(f"[discover] {via_label(q)} -> {found} (total {len(cands)})", flush=True)
    return cands


def via_label(q):
    return f"{q['type']}:{q.get('q') or q.get('login')}"


def _iter_query(q):
    label = via_label(q)
    if q["type"] == "repo":
        for page in range(1, q.get("pages", 3) + 1):
            r = gh.api("search/repositories", {"q": q["q"], "per_page": 100, "page": page,
                                               "sort": q.get("sort", "stars")}, search=True)
            items = (r or {}).get("items", [])
            for it in items:
                yield gh.normalize(it), label
            if len(items) < 100:
                break
    elif q["type"] == "code":
        seen = set()
        for page in range(1, q.get("pages", 3) + 1):
            time.sleep(4.5)  # code search bucket is 10/min
            r = gh.api("search/code", {"q": q["q"], "per_page": 100, "page": page}, search=True)
            items = (r or {}).get("items", [])
            for it in items:
                rid = it["repository"]["full_name"]
                if rid in seen:
                    continue
                seen.add(rid)
                meta = gh.repo_meta(rid)
                if meta.get("status") == "ok":
                    yield meta, label
            if len(items) < 100:
                break
    elif q["type"] == "user":
        for page in range(1, 11):
            r = gh.api(f"users/{q['login']}/repos", {"per_page": 100, "page": page, "type": "owner"})
            if not r:
                break
            for it in r:
                yield gh.normalize(it), label
            if len(r) < 100:
                break


def score(c):
    """Triage score 0-100 for ordering candidates (not a quality verdict)."""
    s = min(40, (c.get("stars") or 0) ** 0.5 * 3)
    if c.get("license") not in (None, "NONE", "NOASSERTION"):
        s += 20
    elif c.get("license") == "NOASSERTION":
        s += 8
    y = (c.get("pushed_at") or "2000")[:4]
    s += {"2026": 20, "2025": 18, "2024": 15, "2023": 12, "2022": 8}.get(y, 4)
    if c.get("fork"):
        s -= 15
    if c.get("archived"):
        s -= 3
    s += min(15, 5 * len(c.get("discovered_via", [])))
    return round(max(0, min(100, s)), 1)
