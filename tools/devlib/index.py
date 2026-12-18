"""Build data/devlib.sqlite from portable JSON. Platform-agnostic.

Full rebuild into a temp file then atomic rename (a crashed build never corrupts the
live index).  Sources read:
  catalog/<p>/projects/*.json, catalog/<p>/candidates.jsonl
  knowledge/<p>/features/*.json      (one record or a list per file)
  compatibility/<p>/*.json           (lists of compat records)
  components/*/component.json, templates/*/template.json
  state/extract/*.json               (symbols)
"""
import json
import os
from pathlib import Path

from . import analyze, config, db, store
from .db import license_class, split_ident

SYMBOL_KINDS_SKIP = {"interface"}  # plain @interface in tweak sources: noise


def _j(x):
    return json.dumps(x, ensure_ascii=False) if x is not None else None


def _b(x):
    return None if x is None else (1 if x else 0)


def build(platforms=None, verbose=True):
    platforms = platforms or config.PLATFORMS
    tmp = config.DATA / "devlib.sqlite.tmp"
    if tmp.exists():
        tmp.unlink()
    con = db.connect(tmp)
    db.create(con)
    stats = {}
    for plat in platforms:
        s = stats.setdefault(plat, {})
        # --- projects (curated catalog) ---
        seen = set()
        for rec in store.load_dir(config.CATALOG / plat / "projects"):
            m = analyze.merged(rec)
            seen.add(m["id"])
            _ins_project(con, plat, m, rec)
        # --- candidates not yet promoted ---
        nc = 0
        for c in store.read_jsonl(config.CATALOG / plat / "candidates.jsonl"):
            if c["id"] in seen or not c.get("keep"):
                continue
            m = {"id": c["id"], "url": c.get("url"), "owner": c.get("owner"), "description": c.get("description"),
                 "language": c.get("language"), "license": c.get("license"), "stars": c.get("stars"),
                 "pushed_at": c.get("pushed_at"), "archived": c.get("archived"), "fork": c.get("fork"),
                 "parent": c.get("parent"), "tier": "candidate", "reuse_value": None, "maintenance": None,
                 "buildable": "unknown", "verification": "metadata_only", "categories": [], "package_ids": [],
                 "commit": None, "remote_status": c.get("status")}
            _ins_project(con, plat, m, {"auto": {"github": c}})
            nc += 1
        s["projects"], s["candidates"] = len(seen), nc
        # --- symbols ---
        ns = 0
        for p in sorted((config.STATE / "extract").glob("*.json")):
            ex = store.read_json(p)
            if ex.get("platform", plat) != plat:
                continue
            rows = [(plat, ex["repo"], ex["commit"], sy["path"], sy["line"], sy["kind"], sy.get("cls"), sy.get("sel"),
                     _j(sy.get("extra"))) for sy in ex["symbols"] if sy["kind"] not in SYMBOL_KINDS_SKIP]
            con.executemany("INSERT INTO symbols(platform,project_id,commit_sha,path,line,kind,cls,sel,extra) VALUES(?,?,?,?,?,?,?,?,?)", rows)
            con.executemany("INSERT OR IGNORE INTO files VALUES(?,?,?)", [(ex["repo"], f, ex["commit"]) for f in ex["files"]])
            for dch in ex["facts"].get("docs", []):
                did = f"{ex['repo']}:{dch['path']}:{dch['line']}"
                con.execute("INSERT INTO fts_misc VALUES(?,?,?)", ("doc", did, (dch.get("heading") or "") + " " + dch["text"]))
            ns += len(rows)
        s["symbols"] = ns
        # --- features ---
        nf = 0
        for f in store.load_dir(config.KNOWLEDGE / plat / "features"):
            if not f.get("id"):
                continue
            iv = f.get("ios_versions") or {}
            con.execute("INSERT OR REPLACE INTO features VALUES(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)", (
                f["id"], plat, f.get("project"), f.get("category"), f.get("name_ko"), f.get("name_en"),
                f.get("summary"), f.get("license"), f.get("reuse"), f.get("evidence"), f.get("reuse_value"),
                iv.get("min"), iv.get("max"), _b((f.get("schemes") or {}).get("rootless")), f.get("commit"), _j(f)))
            code = " ".join(split_ident(x) for x in (f.get("classes") or []) + (f.get("methods") or []) + (f.get("functions") or []))
            files = " ".join(x.get("path", "") if isinstance(x, dict) else str(x) for x in f.get("files") or [])
            con.execute("INSERT INTO fts_features VALUES(?,?,?,?,?)", (
                f["id"], " ".join(filter(None, [f.get("name_ko"), f.get("name_en"), f.get("category")])),
                " ".join(f.get("keywords") or []),
                " ".join(filter(None, [f.get("summary"), f.get("call_flow"), f.get("project"), f.get("version_differences"),
                                       f.get("known_issues"), " ".join(f.get("frameworks") or []), " ".join(f.get("target_processes") or [])])),
                code + " " + split_ident(files)))
            nf += 1
        s["features"] = nf
        # --- compatibility ---
        nk = 0
        for p in sorted((config.COMPAT / plat).glob("*.json")) if (config.COMPAT / plat).exists() else []:
            data = store.read_json(p, [])
            for r in data if isinstance(data, list) else data.get("records", []):
                cid = r.get("id")
                if not cid:
                    continue
                con.execute("INSERT OR REPLACE INTO compat VALUES(?,?,?,?,?,?,?,?)", (
                    cid, plat, r.get("topic"), r.get("subject"), _j(r.get("versions")), r.get("evidence"), r.get("summary"), _j(r)))
                con.execute("INSERT INTO fts_compat VALUES(?,?)", (cid, " ".join(filter(None, [
                    r.get("topic"), r.get("subject"), split_ident(r.get("subject") or ""), r.get("summary"),
                    " ".join(r.get("keywords") or []), r.get("details") or "", " ".join(split_ident(x) for x in r.get("symbols") or [])]))))
                nk += 1
        s["compat"] = nk
        npk = 0
        for r in store.read_jsonl(config.CATALOG / plat / "packages.jsonl"):
            con.execute("INSERT OR REPLACE INTO packages VALUES(?,?,?,?,?,?)", (r["package"], r["repo"], r.get("name"), r.get("github"), r.get("scheme"), _j(r)))
            con.execute("INSERT INTO fts_misc VALUES(?,?,?)", ("package", f"{r['package']}@{r['repo']}", " ".join(filter(None, [
                r["package"], r.get("name"), r.get("description"), r.get("section"), r.get("author"), split_ident(r.get("name") or "")]))))
            npk += 1
        s["packages"] = npk
    # --- components & templates (cross-platform folders, platform field inside) ---
    for kind, base, fname, table in (("component", config.ROOT / "components", "component.json", "components"),
                                     ("template", config.ROOT / "templates", "template.json", "templates")):
        for p in sorted(base.glob(f"*/{fname}")):
            r = store.read_json(p)
            rid = r.get("id") or p.parent.name
            if table == "components":
                con.execute("INSERT OR REPLACE INTO components VALUES(?,?,?,?,?,?)", (rid, r.get("platform"), str(p.parent.relative_to(config.ROOT)), r.get("summary"), r.get("license"), _j(r)))
            else:
                con.execute("INSERT OR REPLACE INTO templates VALUES(?,?,?,?,?,?)", (rid, r.get("platform"), str(p.parent.relative_to(config.ROOT)), r.get("summary"), r.get("build_status"), _j(r)))
            con.execute("INSERT INTO fts_misc VALUES(?,?,?)", (kind, rid, " ".join(filter(None, [
                rid, r.get("name"), r.get("summary"), " ".join(r.get("keywords") or []), r.get("name_ko") or ""]))))
    # FTS over symbols with camelCase-split text
    cur = con.execute("SELECT rowid, cls, sel, path FROM symbols")
    batch = []
    for row in cur.fetchall():
        batch.append((row[0], split_ident(row[1]), split_ident(row[2]), split_ident(row[3])))
        if len(batch) >= 20000:
            con.executemany("INSERT INTO fts_symbols(rowid, cls, sel, path) VALUES(?,?,?,?)", batch)
            batch = []
    if batch:
        con.executemany("INSERT INTO fts_symbols(rowid, cls, sel, path) VALUES(?,?,?,?)", batch)
    con.execute("INSERT OR REPLACE INTO meta VALUES('stats', ?)", (json.dumps(stats),))
    con.commit()
    con.execute("PRAGMA wal_checkpoint(TRUNCATE)")
    con.close()
    for ext in ("-wal", "-shm"):
        q = Path(str(tmp) + ext)
        if q.exists():
            q.unlink()
    os.replace(tmp, config.DB_PATH)
    if verbose:
        print("[index]", json.dumps(stats))
    return stats


def _ins_project(con, plat, m, rec):
    cur = rec.get("curated", {}) if isinstance(rec, dict) else {}
    auto = rec.get("auto", {}) if isinstance(rec, dict) else {}
    lic = m.get("license")
    gh = auto.get("github") or {}
    restricted = cur.get("restricted") or (gh.get("filter_reason", "").split("restricted(", 1)[1].rstrip(")")
                                            if "restricted(" in (gh.get("filter_reason") or "") else None)
    if restricted and not (m.get("description") or "").startswith("[RESTRICTED"):
        # Restricted reference material (policy 2026-12-18): shown, flagged, never auto-executed.
        m = dict(m, description=f"[RESTRICTED: {restricted}] " + (m.get("description") or ""))
    con.execute("INSERT OR REPLACE INTO projects VALUES(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)", (
        m["id"], plat, m["id"].split("/")[-1], m.get("url"), m.get("owner"), m.get("description"), m.get("language"),
        lic, license_class(lic), 1 if m.get("tier") != "reference-only" else 0, m.get("stars"), m.get("pushed_at"),
        _b(m.get("archived")), _b(m.get("fork")), m.get("parent"), m.get("tier"), m.get("reuse_value"),
        m.get("maintenance"), m.get("buildable"), m.get("verification"), _b(m.get("rootful")), _b(m.get("rootless")),
        _b(m.get("roothide")), m.get("ios_min"), m.get("ios_max"), _j(m.get("categories")), _j(m.get("package_ids")),
        m.get("commit"), m.get("remote_status"), _j({"auto": auto, "curated": cur})))
    body = " ".join(filter(None, [
        m.get("description"), " ".join(m.get("categories") or []), " ".join(m.get("package_ids") or []),
        cur.get("summary_ko"), cur.get("summary"), " ".join(cur.get("features") or []), " ".join(cur.get("keywords") or []),
        " ".join((auto.get("github") or {}).get("topics") or []),
        split_ident(" ".join(auto.get("hooked_classes", [])[:150]))]))
    con.execute("INSERT INTO fts_projects VALUES(?,?,?)", (m["id"], split_ident(m["id"]) + " " + (cur.get("name") or ""), body))
