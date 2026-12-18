#!/usr/bin/env python3
"""Instantiate a template into a new project directory.

  python3 -I tools/new_project.py <template-id> <dest-dir> --name MyTweak [--bundle-id com.me.mytweak] [--author Me]
  python3 -I tools/new_project.py --list

Template layout:  templates/<id>/template.json + templates/<id>/files/**
Placeholders (in file contents AND file/dir names):
  __NAME__       CamelCase project name           (MyTweak)
  __LOWER__      lowercase name                   (mytweak)
  __BUNDLE_ID__  package / bundle identifier      (com.me.mytweak)
  __AUTHOR__     author string
template.json "components": [ids] -> copied from components/<id>/src into <dest>/devlib/<id>/
"""
import argparse
import json
import re
import shutil
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
TEXT_EXTS = {".x", ".xm", ".xi", ".m", ".mm", ".h", ".c", ".swift", ".plist", ".strings", ".json", ".md", ".txt",
             ".mk", ".sh", ".yml", ".yaml", ".entitlements", ".xcconfig", ".pbxproj", ".modulemap"}
TEXT_NAMES = {"Makefile", "control", "Package.swift", "layout", ".gitignore"}


def subst(s, m):
    for k, v in m.items():
        s = s.replace(k, v)
    return s


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("template", nargs="?")
    ap.add_argument("dest", nargs="?")
    ap.add_argument("--name")
    ap.add_argument("--bundle-id")
    ap.add_argument("--author", default="devlib")
    ap.add_argument("--list", action="store_true")
    a = ap.parse_args()
    if a.list or not a.template:
        for p in sorted((ROOT / "templates").glob("*/template.json")):
            t = json.loads(p.read_text())
            print(f"{t.get('id', p.parent.name):32} [{t.get('build_status', '?'):14}] {t.get('summary', '')}")
        return 0
    if not (a.dest and a.name):
        ap.error("dest and --name are required")
    if not re.fullmatch(r"[A-Za-z][A-Za-z0-9]*", a.name):
        ap.error("--name must be alphanumeric CamelCase")
    tdir = ROOT / "templates" / a.template
    meta = json.loads((tdir / "template.json").read_text())
    dest = Path(a.dest)
    if dest.exists() and any(dest.iterdir()):
        ap.error(f"{dest} is not empty")
    m = {"__NAME__": a.name, "__LOWER__": a.name.lower(),
         "__BUNDLE_ID__": a.bundle_id or f"com.{re.sub(r'[^a-z0-9]', '', a.author.lower()) or 'devlib'}.{a.name.lower()}",
         "__AUTHOR__": a.author}
    src = tdir / "files"
    for p in sorted(src.rglob("*")):
        rel = Path(subst(str(p.relative_to(src)), m))
        out = dest / rel
        if p.is_dir():
            out.mkdir(parents=True, exist_ok=True)
            continue
        out.parent.mkdir(parents=True, exist_ok=True)
        if p.suffix in TEXT_EXTS or p.name in TEXT_NAMES:
            out.write_text(subst(p.read_text(encoding="utf-8"), m), encoding="utf-8")
            shutil.copymode(p, out)  # keep +x on scripts
        else:
            shutil.copy2(p, out)
    for cid in meta.get("components", []):
        csrc = ROOT / "components" / cid / "src"
        if csrc.exists():
            shutil.copytree(csrc, dest / "devlib" / cid, dirs_exist_ok=True)
    print(f"created {dest} from {a.template} ({meta.get('build_status', '?')})")
    if meta.get("next_steps"):
        print("next:", meta["next_steps"])
    return 0


if __name__ == "__main__":
    sys.exit(main())
