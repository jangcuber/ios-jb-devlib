"""Automatic search-quality evaluation over tests/<platform>/eval_queries.json.

Relevance is judged mechanically (category / class-regex / keyword match) — a cheap proxy.
Independent agent review (tests/<platform>/crossval_*.json) complements it.
"""
import json
import re
import time

from . import config, search, store


def _rel_feature(f, q):
    if f.get("category") in q["expect_categories"]:
        return True
    return any(re.search(p, c) for p in q["expect_class_re"] for c in f.get("classes") or [])


def _rel_symbol(s, q):
    if any(re.search(p, s.get("class") or "") for p in q["expect_class_re"]):
        return True
    blob = " ".join([s.get("class") or "", " ".join(s.get("methods") or []), s.get("path") or ""]).lower()
    return bool(q["expect_keywords"]) and all(k.lower().split()[0] in blob for k in q["expect_keywords"][:1])


def _rel_project(p, q, cats):
    if set(cats.get(p["id"], [])) & set(q["expect_categories"]):
        return True
    d = (p.get("description") or "").lower() + " " + p["id"].lower()
    return any(k.lower() in d for k in q["expect_keywords"])


def run(platform="ios", k=5, out=None):
    qs = store.read_json(config.ROOT / "tests" / platform / "eval_queries.json")["queries"]
    from . import db
    con = db.connect()
    cats = {r[0]: json.loads(r[1] or "[]") for r in con.execute("SELECT id, categories FROM projects")}
    con.close()
    rows, agg = [], {"hit@k_any": 0, "hit@k_feature": 0, "hit@k_symbol": 0, "hit@k_project": 0, "mrr_any": 0.0}
    for q in qs:
        r = search.search(q["query"], platform, limit=k)
        fr = [_rel_feature(f, q) for f in r["features"][:k]]
        sr = [_rel_symbol(s, q) for s in r["symbols"][:k]]
        pr = [_rel_project(p, q, cats) for p in r["projects"][:k]]
        merged = []
        for i in range(k):  # interleave the way the CLI presents results: features first
            for lst in (fr, sr, pr):
                if i < len(lst):
                    merged.append(lst[i])
        first = next((i + 1 for i, v in enumerate(merged) if v), None)
        row = {"id": q["id"], "query": q["query"], "feature_hits": sum(fr), "symbol_hits": sum(sr), "project_hits": sum(pr),
               "n_features": len(fr), "n_symbols": len(sr), "n_projects": len(pr), "first_relevant_rank": first,
               "top_feature": r["features"][0]["id"] if r["features"] else None,
               "top_symbol": f"{r['symbols'][0]['project']}:{r['symbols'][0]['class']}" if r["symbols"] else None,
               "top_project": r["projects"][0]["id"] if r["projects"] else None,
               "expanded": len(r["expanded_groups"])}
        rows.append(row)
        agg["hit@k_any"] += 1 if first else 0
        agg["hit@k_feature"] += 1 if any(fr) else 0
        agg["hit@k_symbol"] += 1 if any(sr) else 0
        agg["hit@k_project"] += 1 if any(pr) else 0
        agg["mrr_any"] += 1 / first if first else 0
    n = len(qs)
    summary = {k2: round(v / n, 3) for k2, v in agg.items()}
    summary.update(n=n, k=k, at=time.strftime("%Y-%m-%dT%H:%M"))
    res = {"summary": summary, "rows": rows}
    store.write_json(out or config.ROOT / "tests" / platform / "eval_results.json", res)
    return res
