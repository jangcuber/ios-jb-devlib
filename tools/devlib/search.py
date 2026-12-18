"""Hybrid local search (no external APIs). Platform-agnostic.

Pipeline: query -> Korean particle stripping -> synonym-group expansion (ko/en/API ids)
-> FTS5 bm25 over features / symbols / projects / compat / components+templates
-> re-rank by synonym-group coverage, reuse value, verification, filters.
"""
import json
import math
import re
import subprocess

from . import config, db, store
from .db import split_ident

KO_PARTICLES = re.compile(r"(으로|에서|에게|하는|하기|해서|하고|하면|되는|에|을|를|이|가|은|는|의|로|와|과|도|만|으로써|기능|트윅|만들기|만들어|구현|추가)$")
STOP = {"the", "a", "an", "to", "of", "in", "on", "for", "and", "or", "with", "tweak", "ios", "app", "make", "add",
        "feature", "show", "을", "를", "기능", "트윅", "만들기", "구현", "추가", "하는", "싶다", "원함"}
EVIDENCE_RANK = {"device_test": 5, "build_verified": 4, "source_analysis": 3, "static_analysis": 2,
                 "community_report": 1, "developer_claim": 1, "metadata_only": 0}


def _load_groups(platform):
    groups = []
    for p in (config.KNOWLEDGE / "common" / "synonyms.json", config.KNOWLEDGE / platform / "synonyms.json"):
        groups += (store.read_json(p, {}) or {}).get("groups", [])
    return groups


def expand(query, platform="ios"):
    """Returns (terms:set[str], matched_groups:list[list[str]])"""
    q = query.strip()
    ql = q.lower()
    groups = _load_groups(platform)
    hits = []  # (group_index, spans)
    for gi, g in enumerate(groups):
        spans = []
        for t in g:
            tl = t.lower()
            if not tl or len(tl) < 2:
                continue
            is_ascii_word = re.fullmatch(r"[a-z0-9_%.\-]+", tl) is not None
            pat = (r"(?<![a-z0-9])" + re.escape(tl) + r"(?![a-z0-9])") if is_ascii_word else re.escape(tl)
            spans += [(m.start(), m.end()) for m in re.finditer(pat, ql)]
        if spans:
            hits.append((gi, spans))
    # drop a group if every one of its spans lies strictly inside a longer span of another group
    # (e.g. "표시" inside "상태 표시줄", "탭" inside "두 번 탭")
    all_spans = [s for _, sp in hits for s in sp]
    matched = []
    for gi, spans in hits:
        inside = all(any(o[0] <= s[0] and s[1] <= o[1] and (o[1] - o[0]) > (s[1] - s[0]) for o in all_spans) for s in spans)
        if not inside:
            matched.append(groups[gi])
    terms = set()
    for tok in re.findall(r"[\w%.\-]+", q):
        t = KO_PARTICLES.sub("", tok)
        if t and t.lower() not in STOP and len(t) > 1:
            terms.add(t)
    for g in matched:
        for t in g:
            terms.add(t)
    return terms, matched


def _fts_expr(terms):
    toks = set()
    for t in terms:
        for w in re.split(r"[^\w]+", split_ident(t)):
            if len(w) > 1 and w.lower() not in STOP:
                toks.add(w)
    if not toks:
        return None
    return " OR ".join('"%s"' % w.replace('"', '') for w in sorted(toks))


def _coverage(text, matched, weights=None):
    """Weighted count of query concepts (synonym groups / bare query words) present in text.
    weights: per-group specificity (IDF over feature texts) so generic words (표시, 변경, toggle) count less."""
    tl = (text or "").lower()
    tl_split = split_ident(text or "").lower()
    c = 0.0
    for i, g in enumerate(matched):
        if any(t.lower() in tl or t.lower() in tl_split for t in g if len(t) > 1):
            c += weights[i] if weights else 1
    return round(c, 2)


_FEATURE_TEXTS = {}


def _feature_texts(con):
    key = id(con)
    if key not in _FEATURE_TEXTS:
        rows = con.execute("SELECT name_ko, name_en, summary, data FROM features").fetchall()
        texts = []
        for r in rows:
            d = json.loads(r["data"])
            t = " ".join(filter(None, [r["name_ko"], r["name_en"], r["summary"], " ".join(d.get("keywords") or []),
                                       " ".join(d.get("classes") or [])]))
            texts.append((t.lower(), split_ident(t).lower()))
        _FEATURE_TEXTS.clear()
        _FEATURE_TEXTS[key] = texts
    return _FEATURE_TEXTS[key]


def _concepts(query, matched, con):
    """Query concepts = matched synonym groups + bare query words not covered by any group.
    Returns (groups, weights) with IDF-style weights in [0.25, 1.5]."""
    covered = {t.lower() for g in matched for t in g}
    groups = list(matched)
    for tok in re.findall(r"[\w%.\-]+", query):
        t = KO_PARTICLES.sub("", tok)
        if not t or len(t) < 2 or t.lower() in STOP:
            continue
        if any(t.lower() in c or c in t.lower() for c in covered if len(c) > 1):
            continue
        groups.append([t])
    texts = _feature_texts(con)
    n = max(len(texts), 1)
    weights = []
    for g in groups:
        terms = [t.lower() for t in g if len(t) > 1]
        df = sum(1 for a, b in texts if any(t in a or t in b for t in terms))
        w = math.log((n + 1) / (df + 1)) / math.log(n + 1) * 2.0
        weights.append(round(min(1.5, max(0.25, w)), 3))
    return groups, weights


def _ver_tuple(v):
    try:
        return tuple(int(x) for x in str(v).split(".")[:3])
    except ValueError:
        return None


def search(query, platform="ios", limit=10, filters=None, kinds=("feature", "symbol", "project", "compat", "misc")):
    filters = filters or {}
    con = db.connect()
    terms, matched = expand(query, platform)
    expr = _fts_expr(terms)
    out = {"query": query, "expanded_groups": [g[:4] for g in matched], "features": [], "symbols": [], "projects": [],
           "compat": [], "misc": []}
    if not expr:
        return out
    proj_cache = {}

    def proj(pid):
        if pid not in proj_cache:
            r = con.execute("SELECT * FROM projects WHERE id=?", (pid,)).fetchone()
            proj_cache[pid] = dict(r) if r else {}
        return proj_cache[pid]

    def passes(p, feat=None):
        if p and p.get("tier") == "excluded":
            return False
        if not p and not feat:
            return not filters
        lic = (feat or {}).get("license") or p.get("license")
        lc = db.license_class(lic)
        if filters.get("license"):
            want = filters["license"].lower()
            if want in ("permissive", "copyleft", "none", "unknown"):
                if lc != want and not (want == "permissive" and lc == "permissive-attribution"):
                    return False
            elif (lic or "").lower() != want:
                return False
        if filters.get("reusable") and lc in ("none", "unknown"):
            return False
        if filters.get("scheme"):
            s = filters["scheme"]
            v = (feat or {}).get(s) if feat and feat.get(s) is not None else p.get(s)
            if not v:
                return False
        if filters.get("buildable") and p.get("buildable") not in ("yes", "build_verified"):
            return False
        if filters.get("verified"):
            ev = (feat or {}).get("evidence") or p.get("verification")
            if EVIDENCE_RANK.get(ev, 0) < EVIDENCE_RANK.get(filters["verified"], 3):
                return False
        if filters.get("ios"):
            want = _ver_tuple(filters["ios"])
            lo = _ver_tuple((feat or {}).get("ios_min") or p.get("ios_min") or "")
            hi = _ver_tuple((feat or {}).get("ios_max") or p.get("ios_max") or "")
            if want and lo and want < lo:
                return False
            if want and hi and want > hi + (99,):
                return False
        if filters.get("category"):
            cats = (feat or {}).get("category") or ""
            cats += " " + (p.get("categories") or "")
            if filters["category"] not in cats:
                return False
        return True

    cgroups, cweights = _concepts(query, matched, con)
    if "feature" in kinds:
        rows = con.execute(
            "SELECT f.*, bm25(fts_features, 0, 6.0, 4.0, 1.0, 3.0) AS r FROM fts_features JOIN features f ON f.id=fts_features.id "
            "WHERE fts_features MATCH ? ORDER BY r LIMIT 300", (expr,)).fetchall()
        res = []
        for r in rows:
            d = json.loads(r["data"])
            p = proj(r["project_id"]) if r["project_id"] else {}
            fe = {"license": r["license"], "evidence": r["evidence"], "ios_min": r["ios_min"], "ios_max": r["ios_max"],
                  "rootless": r["rootless"], "category": r["category"]}
            if not passes(p, fe):
                continue
            text = " ".join(filter(None, [r["name_ko"], r["name_en"], " ".join(d.get("keywords") or []), r["summary"],
                                          " ".join(d.get("classes") or []), " ".join(d.get("methods") or [])]))
            cov = _coverage(text, cgroups, cweights)
            title_cov = _coverage(" ".join(filter(None, [r["name_ko"], r["name_en"]])), cgroups, cweights)
            score = cov * 10 + title_cov * 3 - r["r"] + (r["reuse_value"] or 0) * 0.6 + EVIDENCE_RANK.get(r["evidence"], 0) * 0.4
            res.append({"score": round(score, 2), "coverage": cov, "id": r["id"], "name_ko": r["name_ko"],
                        "name_en": r["name_en"], "project": r["project_id"], "commit": r["commit_sha"],
                        "category": r["category"], "license": r["license"], "reuse": r["reuse"], "evidence": r["evidence"],
                        "files": d.get("files", [])[:4], "classes": (d.get("classes") or [])[:6],
                        "methods": (d.get("methods") or [])[:6], "summary": (r["summary"] or "")[:300]})
        out["features"] = sorted(res, key=lambda x: -x["score"])[:limit]

    if "symbol" in kinds:
        rows = con.execute(
            "SELECT s.*, bm25(fts_symbols, 4.0, 2.0, 0.5) AS r FROM fts_symbols JOIN symbols s ON s.rowid=fts_symbols.rowid "
            "WHERE fts_symbols MATCH ? AND s.kind NOT IN ('header_interface','header_protocol','version_gate') ORDER BY r LIMIT 3000", (expr,)).fetchall()
        agg = {}
        for r in rows:
            key = (r["project_id"], r["cls"] or r["sel"], r["path"])
            a = agg.setdefault(key, {"project": r["project_id"], "commit": r["commit_sha"], "cls": r["cls"], "path": r["path"],
                                     "line": r["line"], "kinds": set(), "sels": [], "r": 0.0})
            a["kinds"].add(r["kind"])
            if r["sel"] and len(a["sels"]) < 8 and r["sel"] not in a["sels"]:
                a["sels"].append(r["sel"])
            a["r"] += -r["r"]
            a["line"] = min(a["line"], r["line"])
        res = []
        for a in agg.values():
            p = proj(a["project"])
            if not passes(p):
                continue
            cov = _coverage(" ".join(filter(None, [a["cls"], " ".join(a["sels"]), a["path"]])), matched)
            score = cov * 8 + min(a["r"], 30) * 0.3 + (p.get("reuse_value") or 0) * 0.5
            res.append({"score": round(score, 2), "coverage": cov, "project": a["project"], "commit": (a["commit"] or "")[:12],
                        "license": p.get("license"), "class": a["cls"], "methods": a["sels"], "path": a["path"],
                        "line": a["line"], "kinds": sorted(a["kinds"])})
        res.sort(key=lambda x: -x["score"])
        # diversity: at most 3 hits per project in the top list
        per, div = {}, []
        for x in res:
            if per.get(x["project"], 0) >= 3:
                continue
            per[x["project"]] = per.get(x["project"], 0) + 1
            div.append(x)
        out["symbols"] = div[:limit]

    if "project" in kinds:
        rows = con.execute(
            "SELECT p.*, bm25(fts_projects, 0, 5.0, 1.0) AS r FROM fts_projects JOIN projects p ON p.id=fts_projects.id "
            "WHERE fts_projects MATCH ? ORDER BY r LIMIT 400", (expr,)).fetchall()
        res = []
        tier_bonus = {"core": 4, "valuable": 2, "candidate": 0, "reference-only": -1}
        for r in rows:
            p = dict(r)
            if not passes(p):
                continue
            cov = _coverage(" ".join(filter(None, [p["id"], p["description"], p["categories"]])), matched)
            score = cov * 6 - r["r"] + tier_bonus.get(p["tier"], 0) + (p["reuse_value"] or 0) * 0.5 + min(3, (p["stars"] or 0) ** 0.3 / 2)
            res.append({"score": round(score, 2), "id": p["id"], "tier": p["tier"], "license": p["license"],
                        "stars": p["stars"], "pushed_at": (p["pushed_at"] or "")[:10], "rootless": p["rootless"],
                        "reuse_value": p["reuse_value"], "commit": (p["commit_sha"] or "")[:12],
                        "description": (p["description"] or "")[:160], "url": p["url"]})
        out["projects"] = sorted(res, key=lambda x: -x["score"])[:limit]

    if "compat" in kinds:
        rows = con.execute("SELECT c.*, bm25(fts_compat) AS r FROM fts_compat JOIN compat c ON c.id=fts_compat.id "
                           "WHERE fts_compat MATCH ? ORDER BY r LIMIT 50", (expr,)).fetchall()
        res = []
        for r in rows:
            cov = _coverage(" ".join(filter(None, [r["subject"], r["summary"], r["topic"]])), matched)
            res.append({"score": round(cov * 5 - r["r"], 2), "id": r["id"], "topic": r["topic"], "subject": r["subject"],
                        "versions": json.loads(r["versions"]) if r["versions"] else None, "evidence": r["evidence"],
                        "summary": (r["summary"] or "")[:240]})
        out["compat"] = sorted(res, key=lambda x: -x["score"])[: max(3, limit // 2)]

    if "misc" in kinds:
        rows = con.execute("SELECT kind, id, bm25(fts_misc) AS r FROM fts_misc WHERE fts_misc MATCH ? ORDER BY r LIMIT 10", (expr,)).fetchall()
        out["misc"] = [{"kind": r["kind"], "id": r["id"]} for r in rows]
    con.close()
    return out


def code_grep(pattern, repo=None, glob=None, max_count=40):
    """ripgrep over raw sources (read-only)."""
    base = config.repo_dir(repo) if repo else config.SOURCES
    cmd = ["rg", "-n", "--no-heading", "-S", "--max-columns", "220", "-m", "5", "-g", "!*.min.*"]
    if glob:
        cmd += ["-g", glob]
    else:
        for g in ("*.x", "*.xm", "*.xi", "*.m", "*.mm", "*.h", "*.swift", "*.c", "Makefile", "control", "*.plist"):
            cmd += ["-g", g]
    cmd += ["-e", pattern, str(base)]
    p = subprocess.run(cmd, capture_output=True, text=True, timeout=120)
    lines = p.stdout.splitlines()[:max_count]
    prefix = str(config.SOURCES) + "/"
    return [ln.replace(prefix, "") for ln in lines]


def symbol_lookup(name, platform="ios", limit=30):
    """Exact/prefix class or selector lookup incl. system headers."""
    con = db.connect()
    rows = con.execute(
        "SELECT project_id, commit_sha, path, line, kind, cls, sel FROM symbols WHERE cls=? OR sel=? OR cls LIKE ? OR sel LIKE ? "
        "ORDER BY CASE WHEN kind LIKE 'header%' THEN 1 ELSE 0 END, kind LIMIT ?",
        (name, name, name + "%", name + "%", limit)).fetchall()
    con.close()
    return [dict(r) for r in rows]


def format_text(res, verbose=False):
    L = []
    L.append(f"# query: {res['query']}")
    if res["expanded_groups"]:
        L.append("  expanded: " + " | ".join("/".join(g) for g in res["expanded_groups"]))
    if res["features"]:
        L.append("\n## Feature implementations (curated, source-analyzed)")
        for f in res["features"]:
            L.append(f"- [{f['id']}] {f['name_ko']} / {f['name_en']}  ({f['project']}@{(f['commit'] or '')[:8]}, {f['license']}, reuse={f['reuse']}, evidence={f['evidence']}, score={f['score']})")
            for x in f["files"]:
                if isinstance(x, dict):
                    L.append(f"    file: sources/repos/{(f['project'] or '').replace('/', '__')}/{x.get('path')}{':' + str(x['lines']) if x.get('lines') else ''}  {x.get('role', '')}")
            if f["classes"]:
                L.append(f"    classes: {', '.join(f['classes'])}")
            if f["methods"]:
                L.append(f"    methods: {', '.join(f['methods'])}")
            if verbose:
                L.append(f"    {f['summary']}")
    if res["symbols"]:
        L.append("\n## Hook sites in source (auto-extracted)")
        for s in res["symbols"]:
            L.append(f"- {s['project']} {s['class'] or ''} {' '.join(s['methods'][:5])}  -> sources/repos/{s['project'].replace('/', '__')}/{s['path']}:{s['line']}  [{s['license']}] @{s['commit'][:8]}")
    if res["projects"]:
        L.append("\n## Projects")
        for p in res["projects"]:
            L.append(f"- {p['id']} [{p['tier']}] ★{p['stars']} {p['license']} pushed={p['pushed_at']} rootless={p['rootless']} reuse={p['reuse_value']} — {p['description']}")
    if res["compat"]:
        L.append("\n## Compatibility notes")
        for c in res["compat"]:
            L.append(f"- [{c['id']}] {c['subject']} {c['versions'] or ''} ({c['evidence']}) — {c['summary']}")
    if res["misc"]:
        L.append("\n## Components / templates")
        for m in res["misc"]:
            L.append(f"- {m['kind']}: {m['id']}")
    return "\n".join(L)
