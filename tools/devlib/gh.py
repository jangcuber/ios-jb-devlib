"""Minimal GitHub API client over the `gh` CLI (uses the local login; no paid APIs).

Respects rate limits: on 403/429 it sleeps until the bucket resets.
Every call is synchronous and idempotent so collectors can be interrupted and resumed.
"""
import json
import subprocess
import time

_last_search = [0.0]


def _rate(bucket):
    try:
        out = subprocess.run(["gh", "api", "rate_limit"], capture_output=True, text=True, timeout=30)
        r = json.loads(out.stdout)["resources"][bucket]
        return r["remaining"], r["reset"]
    except Exception:
        return 1, time.time() + 60


def api(path, params=None, search=False, retries=3):
    """GET path -> parsed JSON, or None on 404. `search` paces to <=28 req/min."""
    args = ["gh", "api", "-X", "GET", path]
    for k, v in (params or {}).items():
        args += ["-f", f"{k}={v}"]
    for attempt in range(retries + 1):
        if search:
            wait = 2.2 - (time.time() - _last_search[0])
            if wait > 0:
                time.sleep(wait)
            _last_search[0] = time.time()
        p = subprocess.run(args, capture_output=True, text=True, timeout=120)
        if p.returncode == 0:
            try:
                return json.loads(p.stdout)
            except json.JSONDecodeError:
                return None
        err = (p.stderr or "") + (p.stdout or "")
        if "404" in err or "Not Found" in err:
            return None
        if "rate limit" in err.lower() or "403" in err or "429" in err:
            bucket = "search" if search else "core"
            rem, reset = _rate(bucket)
            sleep = max(5, min(900, reset - time.time() + 2)) if rem == 0 else 20 * (attempt + 1)
            print(f"[gh] rate limited ({bucket}); sleeping {int(sleep)}s")
            time.sleep(sleep)
            continue
        if attempt < retries:
            time.sleep(3 * (attempt + 1))
            continue
        print(f"[gh] error {path}: {err.strip()[:200]}")
        return None
    return None


def repo_meta(repo_id):
    """Normalized repo metadata dict (portable), or {'status':'gone'} if 404."""
    r = api(f"repos/{repo_id}")
    if r is None:
        return {"id": repo_id, "status": "gone"}
    return normalize(r)


def normalize(r):
    lic = (r.get("license") or {}) or {}
    return {
        "id": r["full_name"],
        "url": r["html_url"],
        "owner": r["owner"]["login"],
        "description": r.get("description") or "",
        "language": r.get("language"),
        "license": lic.get("spdx_id") or "NONE",
        "stars": r.get("stargazers_count", 0),
        "forks": r.get("forks_count", 0),
        "fork": r.get("fork", False),
        "parent": (r.get("parent") or {}).get("full_name"),
        "archived": r.get("archived", False),
        "pushed_at": r.get("pushed_at"),
        "created_at": r.get("created_at"),
        "default_branch": r.get("default_branch"),
        "size_kb": r.get("size", 0),
        "topics": r.get("topics", []),
        "status": "ok",
    }
