"""Paths and platform-plugin registry. Platform-agnostic.

Layout (see docs/DATA_FORMAT.md):
  sources/repos/<owner>__<repo>/      raw upstream clones (never edited, gitignored)
  catalog/<platform>/projects/*.json  curated per-project metadata (source of truth)
  catalog/<platform>/candidates.jsonl auto-discovered candidates
  knowledge/<platform>/features/*.json deep feature-implementation records
  knowledge/common/                   cross-platform vocab (synonyms, taxonomy roots)
  compatibility/<platform>/           version/ABI/packaging knowledge
  state/                              resumable collector state (JSON)
  data/devlib.sqlite                  generated index (rebuildable, never hand-edit)
"""
import importlib
import os
from pathlib import Path

ROOT = Path(os.environ.get("DEVLIB_ROOT", Path(__file__).resolve().parents[2]))
SOURCES = ROOT / "sources" / "repos"
CATALOG = ROOT / "catalog"
KNOWLEDGE = ROOT / "knowledge"
COMPAT = ROOT / "compatibility"
STATE = ROOT / "state"
DATA = ROOT / "data"
DB_PATH = DATA / "devlib.sqlite"
EXPORT = ROOT / "export"

# Platform plugins live in tools/platforms/<name>/__init__.py and expose PLUGIN (dict).
PLATFORMS = ["ios"]


def load_platform(name):
    return importlib.import_module(f"platforms.{name}").PLUGIN


def repo_dir(repo_id):
    """'owner/name' -> sources/repos/owner__name"""
    return SOURCES / repo_id.replace("/", "__")


def repo_id_from_dir(d):
    return Path(d).name.replace("__", "/", 1)
