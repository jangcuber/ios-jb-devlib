"""Regenerate SOURCES.md, INDEX.md and THIRD_PARTY_NOTICES.md from the index + JSON."""
import json
import time
from collections import defaultdict

from . import config, db, store


def _md_escape(s):
    return (s or "").replace("|", "\\|").replace("\n", " ")


def run(platform="ios"):
    con = db.connect()
    day = time.strftime("%Y-%m-%d")
    tax = store.read_json(config.KNOWLEDGE / platform / "taxonomy.json", {})
    catname = {c["id"]: c["name_ko"] for c in tax.get("categories", [])}

    # SOURCES.md — every analysed project with license + commit (provenance)
    rows = con.execute("SELECT id, license, license_class, tier, commit_sha, categories, stars, pushed_at, remote_status, rootless "
                       "FROM projects WHERE platform=? AND tier!='candidate' ORDER BY tier='core' DESC, stars DESC", (platform,)).fetchall()
    n_cand = con.execute("SELECT count(*) FROM projects WHERE platform=? AND tier='candidate'", (platform,)).fetchone()[0]
    L = [f"# SOURCES ({platform}) — generated {day}", "",
         "Every analysed upstream repository with the exact commit analysed and its license. "
         f"Raw clones: `sources/repos/<owner>__<repo>/`. Plus {n_cand} metadata-only candidates in `catalog/{platform}/candidates.jsonl`.",
         "", "Regenerate: `python3 -I tools/kb.py docs`", "",
         "| project | tier | license | class | commit | rootless | categories | ★ | last push | remote |", "|---|---|---|---|---|---|---|---|---|---|"]
    for r in rows:
        cats = ", ".join(json.loads(r["categories"] or "[]")[:3])
        L.append(f"| [{r['id']}](https://github.com/{r['id']}) | {r['tier']} | {r['license']} | {r['license_class']} | "
                 f"`{(r['commit_sha'] or '')[:10]}` | {'' if r['rootless'] is None else ('✓' if r['rootless'] else '–')} | {cats} | {r['stars'] or 0} | {(r['pushed_at'] or '')[:10]} | {r['remote_status'] or ''} |")
    (config.ROOT / "SOURCES.md").write_text("\n".join(L) + "\n", encoding="utf-8")

    # INDEX.md — entry points by category
    feats = con.execute("SELECT id, category, name_ko, project_id, evidence, reuse FROM features WHERE platform=? ORDER BY category, id", (platform,)).fetchall()
    byc = defaultdict(list)
    for f in feats:
        byc[f["category"]].append(f)
    projc = defaultdict(list)
    for r in rows:
        for c in json.loads(r["categories"] or "[]")[:2]:
            projc[c].append(r["id"])
    stats = {k: con.execute(q).fetchone()[0] for k, q in {
        "projects (analysed)": f"SELECT count(*) FROM projects WHERE platform='{platform}' AND tier!='candidate'",
        "core projects": f"SELECT count(*) FROM projects WHERE platform='{platform}' AND tier='core'",
        "candidates (metadata only)": f"SELECT count(*) FROM projects WHERE platform='{platform}' AND tier='candidate'",
        "feature records": f"SELECT count(*) FROM features WHERE platform='{platform}'",
        "hook methods indexed": "SELECT count(*) FROM symbols WHERE kind='hook_method'",
        "hooked classes": "SELECT count(DISTINCT cls) FROM symbols WHERE kind IN ('logos_hook','orion_classhook','mshook_message','hook_method')",
        "SDK header classes": "SELECT count(*) FROM symbols WHERE kind='header_interface'",
        "compatibility records": f"SELECT count(*) FROM compat WHERE platform='{platform}'",
        "components": "SELECT count(*) FROM components", "templates": "SELECT count(*) FROM templates"}.items()}
    L = [f"# INDEX — generated {day}", "", "Start here: `python3 -I tools/kb.py search \"<요청>\"` or the `/ios-search` skill.", "",
         "## Totals", ""] + [f"- {k}: **{v}**" for k, v in stats.items()] + ["", "## By category", ""]
    for c in tax.get("categories", []):
        cid = c["id"]
        fs, ps = byc.get(cid, []), projc.get(cid, [])
        if not fs and not ps:
            continue
        L.append(f"### {c['name_ko']} / {c['name_en']} (`{cid}`) — {len(fs)} features")
        for f in fs[:12]:
            L.append(f"- `{f['id']}` {f['name_ko']} — {f['project_id']} ({f['evidence']}, reuse={f['reuse']})")
        if len(fs) > 12:
            L.append(f"- … {len(fs) - 12} more: `kb.py search --category {cid} ...`")
        if ps:
            L.append(f"- projects: {', '.join(ps[:10])}")
        L.append("")
    comps = con.execute("SELECT id, summary, license FROM components ORDER BY id").fetchall()
    tmps = con.execute("SELECT id, summary, build_status FROM templates ORDER BY id").fetchall()
    L += ["## Components", ""] + [f"- `{r['id']}` ({r['license']}) — {_md_escape(r['summary'])}" for r in comps]
    L += ["", "## Templates", ""] + [f"- `{r['id']}` [{r['build_status']}] — {_md_escape(r['summary'])}" for r in tmps]
    L += ["", "## Compatibility", "", "See COMPATIBILITY.md and `compatibility/ios/*.json`."]
    (config.ROOT / "INDEX.md").write_text("\n".join(L) + "\n", encoding="utf-8")

    # THIRD_PARTY_NOTICES.md — provenance of anything adapted into components/templates
    L = [f"# THIRD_PARTY_NOTICES — generated {day}", "",
         "Code in `components/` and `templates/` is original (MIT) unless listed below. Upstream sources in",
         "`sources/repos/` keep their own licenses (see SOURCES.md) and are stored for reference only.", ""]
    any_prov = False
    for p in sorted((config.ROOT / "components").glob("*/component.json")) + sorted((config.ROOT / "templates").glob("*/template.json")):
        m = store.read_json(p)
        prov = m.get("provenance") or []
        if not prov:
            continue
        any_prov = True
        L.append(f"## {p.parent.parent.name}/{p.parent.name} (license: {m.get('license', 'MIT')})")
        for x in prov:
            lic = con.execute("SELECT license FROM projects WHERE id=?", (x.get("project"),)).fetchone()
            L.append(f"- {x.get('relation', 'inspired-by')}: {x.get('project')}@{(x.get('commit') or '')[:10]} `{x.get('path', '')}` — upstream license: {lic[0] if lic else 'unknown'}")
        L.append("")
    if not any_prov:
        L.append("_No third-party code adapted yet._")
    (config.ROOT / "THIRD_PARTY_NOTICES.md").write_text("\n".join(L) + "\n", encoding="utf-8")
    con.close()
    return stats
