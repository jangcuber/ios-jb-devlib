"""Command line for the dev library.  python3 -I tools/kb.py <cmd> -h"""
import argparse
import json
import sys

from . import analyze, collect, config, db, discover, evaluate, gendocs, index, search, store, update, validate


def main(argv=None):
    ap = argparse.ArgumentParser(prog="kb", description="Personal Dev Library (iOS jailbreak first)")
    ap.add_argument("--platform", default="ios")
    sub = ap.add_subparsers(dest="cmd", required=True)

    s = sub.add_parser("search", help="natural-language / keyword search (ko/en)")
    s.add_argument("query", nargs="+")
    s.add_argument("-n", "--limit", type=int, default=8)
    s.add_argument("--ios", help="target iOS version, e.g. 16.5")
    s.add_argument("--scheme", choices=["rootless", "rootful", "roothide"])
    s.add_argument("--license", help="permissive|copyleft|none|unknown|<SPDX>")
    s.add_argument("--reusable", action="store_true", help="only sources with a usable license")
    s.add_argument("--buildable", action="store_true")
    s.add_argument("--verified", nargs="?", const="source_analysis", help="min evidence: static_analysis|source_analysis|build_verified|device_test")
    s.add_argument("--category")
    s.add_argument("--only", help="comma list: feature,symbol,project,compat,misc")
    s.add_argument("--json", action="store_true")
    s.add_argument("-v", "--verbose", action="store_true")

    s = sub.add_parser("sym", help="class / selector lookup (incl. SDK headers)")
    s.add_argument("name")
    s.add_argument("-n", "--limit", type=int, default=30)

    s = sub.add_parser("grep", help="ripgrep raw sources")
    s.add_argument("pattern")
    s.add_argument("--repo")
    s.add_argument("--glob")
    s.add_argument("-n", "--limit", type=int, default=40)

    s = sub.add_parser("show", help="show project or feature record (JSON)")
    s.add_argument("id")

    sub.add_parser("stats", help="DB statistics")

    s = sub.add_parser("discover", help="find candidate repos on GitHub")
    s.add_argument("--refresh", action="store_true")

    s = sub.add_parser("sync", help="update cloned repos (+ clone N new best candidates)")
    s.add_argument("--new", type=int, default=0)
    s.add_argument("--repo", action="append")

    s = sub.add_parser("add", help="clone + analyse specific repos (owner/name ...)")
    s.add_argument("repos", nargs="+")
    s.add_argument("--force", action="store_true", help="ignore size limit")

    s = sub.add_parser("extract", help="static extraction (cached by commit)")
    s.add_argument("--repo", action="append")
    s.add_argument("--force", action="store_true")

    s = sub.add_parser("refresh", help="regenerate catalog 'auto' sections")
    s.add_argument("--no-meta", action="store_true")

    sub.add_parser("index", help="rebuild SQLite index from JSON")
    sub.add_parser("dedupe", help="fork / duplicate detection")
    sub.add_parser("docs", help="regenerate SOURCES.md, INDEX.md, THIRD_PARTY_NOTICES.md")
    sub.add_parser("pkgrepos", help="(ios) fetch public APT repo Packages metadata (text only)")
    s = sub.add_parser("pkg", help="package identifier lookup (APT metadata + analysed projects)")
    s.add_argument("ident")
    s = sub.add_parser("policy", help="re-apply policy/off-topic filter to cloned repos; delete excluded clones")
    s.add_argument("--dry-run", action="store_true")
    s = sub.add_parser("prune", help="delete clones judged unrelated (relevance 0)")
    s.add_argument("--dry-run", action="store_true")
    sub.add_parser("validate", help="validate feature/compat JSON records")
    sub.add_parser("export", help="portable JSONL export to export/<platform>/")
    s = sub.add_parser("eval", help="search-quality evaluation (tests/<platform>/eval_queries.json)")
    s.add_argument("-k", type=int, default=5)
    s.add_argument("--show-misses", action="store_true")

    s = sub.add_parser("update", help="full pipeline: discover -> sync -> extract -> refresh -> dedupe -> index -> report")
    s.add_argument("--new", type=int, default=20)
    s.add_argument("--no-discover", action="store_true")
    s.add_argument("--releases", action="store_true")

    a = ap.parse_args(argv)
    P = a.platform

    if a.cmd == "search":
        filters = {k: getattr(a, k) for k in ("ios", "scheme", "license", "reusable", "buildable", "verified", "category") if getattr(a, k)}
        kinds = tuple(a.only.split(",")) if a.only else ("feature", "symbol", "project", "compat", "misc")
        res = search.search(" ".join(a.query), P, a.limit, filters, kinds)
        print(json.dumps(res, ensure_ascii=False, indent=1) if a.json else search.format_text(res, a.verbose))
    elif a.cmd == "sym":
        for r in search.symbol_lookup(a.name, P, a.limit):
            print(f"{r['kind']:18} {r['cls'] or ''} {r['sel'] or ''}  sources/repos/{r['project_id'].replace('/', '__')}/{r['path']}:{r['line']}  @{(r['commit_sha'] or '')[:8]}")
    elif a.cmd == "grep":
        print("\n".join(search.code_grep(a.pattern, a.repo, a.glob, a.limit)))
    elif a.cmd == "show":
        con = db.connect()
        for t in ("features", "projects", "compat", "components", "templates"):
            r = con.execute(f"SELECT data FROM {t} WHERE id=?", (a.id,)).fetchone()
            if r:
                print(json.dumps(json.loads(r[0]), ensure_ascii=False, indent=1))
                break
        else:
            print("not found", file=sys.stderr)
            return 1
    elif a.cmd == "stats":
        con = db.connect()
        q = lambda s: con.execute(s).fetchone()[0]
        print(json.dumps({
            "projects_total": q("SELECT count(*) FROM projects"),
            "by_tier": dict(con.execute("SELECT tier, count(*) FROM projects GROUP BY tier").fetchall()),
            "features": q("SELECT count(*) FROM features"),
            "features_by_evidence": dict(con.execute("SELECT evidence, count(*) FROM features GROUP BY evidence").fetchall()),
            "features_by_category": dict(con.execute("SELECT category, count(*) FROM features GROUP BY category ORDER BY 2 DESC").fetchall()),
            "symbols": q("SELECT count(*) FROM symbols"),
            "hook_methods": q("SELECT count(*) FROM symbols WHERE kind='hook_method'"),
            "hooked_classes": q("SELECT count(DISTINCT cls) FROM symbols WHERE kind IN ('logos_hook','orion_classhook','mshook_message')"),
            "compat_records": q("SELECT count(*) FROM compat"),
            "components": q("SELECT count(*) FROM components"), "templates": q("SELECT count(*) FROM templates"),
            "source_disk_mb": round(collect.disk_usage_kb() / 1024),
        }, ensure_ascii=False, indent=1))
    elif a.cmd == "discover":
        c = discover.run(P, refresh=a.refresh)
        print(f"candidates={len(c)} keep={sum(1 for x in c.values() if x.get('keep'))}")
    elif a.cmd == "sync":
        print(json.dumps({k: (v if not isinstance(v, dict) else len(v)) for k, v in update.sync(P, a.repo, a.new).items()}))
    elif a.cmd == "add":
        for r in a.repos:
            print(r, collect.clone_or_update(r, max_kb=10**9 if a.force else collect.DEFAULT_MAX_KB)[0])
        analyze.extract(P, a.repos)
        analyze.refresh_projects(P)
        index.build()
    elif a.cmd == "extract":
        print("extracted", analyze.extract(P, a.repo, a.force))
    elif a.cmd == "refresh":
        print("projects", analyze.refresh_projects(P, fetch_meta=not a.no_meta))
    elif a.cmd == "index":
        index.build()
    elif a.cmd == "dedupe":
        d = update.dedupe(P)
        print(json.dumps({k: len(v) for k, v in d.items()}))
    elif a.cmd == "pkgrepos":
        from platforms.ios import pkgrepos
        pk, status = pkgrepos.collect()
        store.write_jsonl(config.CATALOG / P / "packages.jsonl", sorted(pk, key=lambda r: (r["package"], r["repo"])))
        store.write_json(config.STATE / "pkgrepos.json", status)
        gh_links = sorted({r["github"] for r in pk if r["github"]})
        store.write_json(config.CATALOG / P / "packages_github_links.json", gh_links)
        print(f"packages={len(pk)} repos_ok={sum(1 for v in status.values() if v['ok'])}/{len(status)} github_links={len(gh_links)}")
    elif a.cmd == "pkg":
        con = db.connect()
        rows = con.execute("SELECT data FROM packages WHERE package LIKE ? OR name LIKE ? LIMIT 30", (f"%{a.ident}%", f"%{a.ident}%")).fetchall()
        for r in rows:
            d = json.loads(r[0])
            print(f"{d['package']:40} {d.get('version') or '':12} {d['repo']:10} {d.get('scheme') or '?':8} {d.get('github') or '-':35} {d.get('name') or ''}")
        for r in con.execute("SELECT id FROM projects WHERE package_ids LIKE ?", (f"%{a.ident}%",)).fetchall():
            print("source project:", r[0])
    elif a.cmd == "docs":
        print(json.dumps(gendocs.run(P), ensure_ascii=False, indent=1))
    elif a.cmd == "policy":
        r = update.enforce_policy(P, dry_run=a.dry_run)
        for rid, why in r:
            print(("would exclude " if a.dry_run else "excluded ") + rid + "  " + why)
        print(len(r))
    elif a.cmd == "prune":
        r = update.prune(P, dry_run=a.dry_run)
        print(len(r), "pruned" if not a.dry_run else "would prune", r[:50])
    elif a.cmd == "validate":
        return validate.run(P)
    elif a.cmd == "export":
        print(json.dumps(update.export(P)))
    elif a.cmd == "eval":
        r = evaluate.run(P, a.k)
        print(json.dumps(r["summary"], indent=1))
        if a.show_misses:
            for row in r["rows"]:
                if not row["first_relevant_rank"] or not row["feature_hits"]:
                    print(f"  {row['id']} rank={row['first_relevant_rank']} f={row['feature_hits']} s={row['symbol_hits']} p={row['project_hits']}  {row['query']}")
    elif a.cmd == "update":
        if not a.no_discover:
            discover.run(P)
        log = update.sync(P, new=a.new)
        analyze.extract(P)
        analyze.refresh_projects(P)
        update.enforce_policy(P)
        update.prune(P)
        update.dedupe(P)
        rel = update.releases(P) if a.releases else None
        index.build()
        gendocs.run(P)
        print("report:", update.report(P, log, rel))
    return 0
