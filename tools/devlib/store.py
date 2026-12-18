"""JSON / JSONL helpers. All analysis data is plain JSON so it stays portable."""
import json
import os
import tempfile
from pathlib import Path


def read_json(path, default=None):
    p = Path(path)
    if not p.exists():
        return default
    with p.open(encoding="utf-8") as f:
        return json.load(f)


def write_json(path, obj):
    p = Path(path)
    p.parent.mkdir(parents=True, exist_ok=True)
    fd, tmp = tempfile.mkstemp(dir=p.parent, suffix=".tmp")
    with os.fdopen(fd, "w", encoding="utf-8") as f:
        json.dump(obj, f, ensure_ascii=False, indent=2, sort_keys=False)
        f.write("\n")
    os.replace(tmp, p)  # atomic: safe to interrupt


def read_jsonl(path):
    p = Path(path)
    if not p.exists():
        return []
    out = []
    with p.open(encoding="utf-8") as f:
        for line in f:
            line = line.strip()
            if line:
                out.append(json.loads(line))
    return out


def write_jsonl(path, rows):
    p = Path(path)
    p.parent.mkdir(parents=True, exist_ok=True)
    fd, tmp = tempfile.mkstemp(dir=p.parent, suffix=".tmp")
    with os.fdopen(fd, "w", encoding="utf-8") as f:
        for r in rows:
            f.write(json.dumps(r, ensure_ascii=False) + "\n")
    os.replace(tmp, p)


def load_dir(dirpath, pattern="*.json"):
    d = Path(dirpath)
    if not d.exists():
        return []
    out = []
    for p in sorted(d.glob(pattern)):
        try:
            obj = read_json(p)
        except json.JSONDecodeError as e:
            print(f"[warn] bad JSON {p}: {e}")
            continue
        if isinstance(obj, list):
            out.extend(obj)
        else:
            obj.setdefault("_file", str(p))
            out.append(obj)
    return out
