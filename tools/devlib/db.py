"""SQLite schema (generated index). Platform-agnostic. Documented in docs/DB_SCHEMA.md.

The DB is a *derived* artifact: delete data/devlib.sqlite and run `kb.py index` to rebuild
it from JSON (catalog/, knowledge/, compatibility/) + extraction cache (state/extract/).
"""
import re
import sqlite3

from . import config

SCHEMA_VERSION = 1

SCHEMA = """
PRAGMA journal_mode=WAL;
CREATE TABLE IF NOT EXISTS meta(key TEXT PRIMARY KEY, value TEXT);
CREATE TABLE IF NOT EXISTS projects(
  id TEXT PRIMARY KEY, platform TEXT, name TEXT, url TEXT, owner TEXT, description TEXT,
  language TEXT, license TEXT, license_class TEXT, source_available INTEGER,
  stars INTEGER, pushed_at TEXT, archived INTEGER, fork INTEGER, parent TEXT,
  tier TEXT, reuse_value INTEGER, maintenance TEXT, buildable TEXT, verification TEXT,
  rootful INTEGER, rootless INTEGER, roothide INTEGER, ios_min TEXT, ios_max TEXT,
  categories TEXT, package_ids TEXT, commit_sha TEXT, remote_status TEXT, data TEXT);
CREATE TABLE IF NOT EXISTS features(
  id TEXT PRIMARY KEY, platform TEXT, project_id TEXT, category TEXT, name_ko TEXT, name_en TEXT,
  summary TEXT, license TEXT, reuse TEXT, evidence TEXT, reuse_value INTEGER,
  ios_min TEXT, ios_max TEXT, rootless INTEGER, commit_sha TEXT, data TEXT);
CREATE TABLE IF NOT EXISTS symbols(
  rowid INTEGER PRIMARY KEY, platform TEXT, project_id TEXT, commit_sha TEXT, path TEXT, line INTEGER,
  kind TEXT, cls TEXT, sel TEXT, extra TEXT);
CREATE INDEX IF NOT EXISTS symbols_cls ON symbols(cls);
CREATE INDEX IF NOT EXISTS symbols_proj ON symbols(project_id);
CREATE INDEX IF NOT EXISTS symbols_kind ON symbols(kind);
CREATE TABLE IF NOT EXISTS files(project_id TEXT, path TEXT, commit_sha TEXT, PRIMARY KEY(project_id, path));
CREATE TABLE IF NOT EXISTS compat(
  id TEXT PRIMARY KEY, platform TEXT, topic TEXT, subject TEXT, versions TEXT, evidence TEXT, summary TEXT, data TEXT);
CREATE TABLE IF NOT EXISTS components(id TEXT PRIMARY KEY, platform TEXT, path TEXT, summary TEXT, license TEXT, data TEXT);
CREATE TABLE IF NOT EXISTS packages(package TEXT, repo TEXT, name TEXT, github TEXT, scheme TEXT, data TEXT, PRIMARY KEY(package, repo));
CREATE INDEX IF NOT EXISTS packages_gh ON packages(github);
CREATE TABLE IF NOT EXISTS templates(id TEXT PRIMARY KEY, platform TEXT, path TEXT, summary TEXT, build_status TEXT, data TEXT);
CREATE VIRTUAL TABLE IF NOT EXISTS fts_projects USING fts5(id UNINDEXED, name, body, tokenize='unicode61 remove_diacritics 2');
CREATE VIRTUAL TABLE IF NOT EXISTS fts_features USING fts5(id UNINDEXED, names, keywords, body, code, tokenize='unicode61 remove_diacritics 2');
CREATE VIRTUAL TABLE IF NOT EXISTS fts_symbols USING fts5(cls, sel, path, tokenize='unicode61 remove_diacritics 2', content='symbols', content_rowid='rowid');
CREATE VIRTUAL TABLE IF NOT EXISTS fts_compat USING fts5(id UNINDEXED, body, tokenize='unicode61 remove_diacritics 2');
CREATE VIRTUAL TABLE IF NOT EXISTS fts_misc USING fts5(kind UNINDEXED, id UNINDEXED, body, tokenize='unicode61 remove_diacritics 2');
"""

_CAMEL = re.compile(r"[A-Z]+(?=[A-Z][a-z])|[A-Z]?[a-z]+|[A-Z]+|\d+")


def split_ident(s):
    """'_UIStatusBarForegroundView handleTap:' -> '_UIStatusBarForegroundView UI Status Bar Foreground View handle Tap'"""
    if not s:
        return ""
    words = []
    for tok in re.split(r"[^A-Za-z0-9_]+", s):
        if not tok:
            continue
        parts = _CAMEL.findall(tok)
        words.append(tok)
        if len(parts) > 1:
            words.extend(parts)
    return " ".join(words)


def license_class(spdx):
    s = (spdx or "").upper()
    if s in ("MIT", "BSD-2-CLAUSE", "BSD-3-CLAUSE", "APACHE-2.0", "ISC", "UNLICENSE", "ZLIB", "WTFPL", "CC0-1.0", "0BSD", "BSL-1.0"):
        return "permissive"
    if s.startswith(("GPL", "AGPL", "LGPL", "MPL", "EUPL", "CC-BY-SA", "OSL")):
        return "copyleft"
    if s.startswith("BSD-4") or s.startswith("CC-BY"):
        return "permissive-attribution"
    if s in ("", "NONE", "NO LICENSE"):
        return "none"
    return "unknown"


def connect(path=None):
    path = path or config.DB_PATH
    config.DATA.mkdir(parents=True, exist_ok=True)
    con = sqlite3.connect(str(path))
    con.row_factory = sqlite3.Row
    return con


def create(con):
    con.executescript(SCHEMA)
    con.execute("INSERT OR REPLACE INTO meta VALUES('schema_version', ?)", (str(SCHEMA_VERSION),))
