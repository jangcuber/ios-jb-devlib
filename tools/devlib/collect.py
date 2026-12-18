"""Source collector: shallow clone / update / liveness check. Platform-agnostic.

Safety: clones only (git never runs hooks of a cloned repo; we also null hooksPath and
skip LFS smudge). Nothing inside a cloned repo is ever executed by these tools.

State: state/repos.json  {repo_id: {...}} -- written after every repo, so a run can be
interrupted and resumed. Per-repo file manifests (path -> blob sha) live in
state/manifests/<owner>__<repo>.json and drive incremental re-analysis.
"""
import os
import shutil
import threading
import subprocess
import time
from pathlib import Path

from . import config, store

STATE_FILE = config.STATE / "repos.json"
MANIFESTS = config.STATE / "manifests"
GIT_ENV = dict(os.environ, GIT_TERMINAL_PROMPT="0", GIT_LFS_SKIP_SMUDGE="1")
GIT_SAFE = ["-c", "core.hooksPath=/dev/null", "-c", "protocol.file.allow=never"]
DEFAULT_MAX_KB = 400_000  # skip repos > ~400MB unless forced


_LOCK = threading.RLock()


def load_state():
    with _LOCK:
        return store.read_json(STATE_FILE, {})


def save_state(st):
    with _LOCK:
        store.write_json(STATE_FILE, st)


def _put(repo_id, rec):
    """Thread-safe read-modify-write of one repo's state entry."""
    with _LOCK:
        st = store.read_json(STATE_FILE, {})
        st[repo_id] = rec
        store.write_json(STATE_FILE, st)


def git(args, cwd=None, timeout=600):
    return subprocess.run(["git", *GIT_SAFE, *args], cwd=cwd, env=GIT_ENV,
                          capture_output=True, text=True, timeout=timeout)


def head_commit(d):
    p = git(["rev-parse", "HEAD"], cwd=d)
    return p.stdout.strip() if p.returncode == 0 else None


def manifest(d):
    p = git(["ls-tree", "-r", "HEAD"], cwd=d, timeout=300)
    out = {}
    for line in p.stdout.splitlines():
        meta, _, path = line.partition("\t")
        parts = meta.split()
        if len(parts) == 3 and parts[1] == "blob":
            out[path] = parts[2]
    return out


def dir_size_kb(d):
    total = 0
    for root, _, files in os.walk(d):
        for f in files:
            try:
                total += os.lstat(os.path.join(root, f)).st_size
            except OSError:
                pass
    return total // 1024


def remote_head(repo_id):
    p = git(["ls-remote", f"https://github.com/{repo_id}.git", "HEAD"], timeout=60)
    if p.returncode != 0:
        return None, (p.stderr or "").strip()[:200]
    return (p.stdout.split() or [None])[0], None


def clone_or_update(repo_id, size_kb=None, force=False, max_kb=DEFAULT_MAX_KB):
    """Returns (status, changed_paths|None). status: cloned|updated|unchanged|skipped|gone|error"""
    rec = dict(load_state().get(repo_id, {}))
    d = config.repo_dir(repo_id)
    if size_kb and size_kb > max_kb and not force:
        rec.update(status="skipped_large", size_kb_remote=size_kb, checked_at=_now())
        _put(repo_id, rec)
        return "skipped", None
    rh, err = remote_head(repo_id)
    if rh is None:
        # Deleted / private / renamed. Keep any local copy (lawful preservation of
        # previously public source) and flag it.
        rec.update(remote_status="gone", remote_error=err, checked_at=_now())
        _put(repo_id, rec)
        return "gone", None
    rec["remote_status"] = "ok"
    old_manifest = store.read_json(MANIFESTS / f"{d.name}.json", {})
    if (d / ".git").exists():
        if head_commit(d) == rh:
            rec.update(checked_at=_now(), status="ok")
            _put(repo_id, rec)
            return "unchanged", []
        p = git(["fetch", "--depth", "1", "--no-tags", "origin", rh], cwd=d)
        if p.returncode != 0:
            p = git(["fetch", "--depth", "1", "--no-tags", "origin"], cwd=d)
        if p.returncode == 0:
            git(["reset", "--hard", "FETCH_HEAD"], cwd=d)
            status = "updated"
        else:
            rec.update(status="error", error=p.stderr[-300:], checked_at=_now())
            _put(repo_id, rec)
            return "error", None
    else:
        if d.exists():
            shutil.rmtree(d)
        d.parent.mkdir(parents=True, exist_ok=True)
        p = git(["clone", "--depth", "1", "--no-tags", "--single-branch",
                 f"https://github.com/{repo_id}.git", str(d)], timeout=1800)
        if p.returncode != 0:
            rec.update(status="error", error=p.stderr[-300:], checked_at=_now())
            _put(repo_id, rec)
            return "error", None
        status = "cloned"
    new_manifest = manifest(d)
    changed = sorted(k for k, v in new_manifest.items() if old_manifest.get(k) != v)
    removed = sorted(set(old_manifest) - set(new_manifest))
    store.write_json(MANIFESTS / f"{d.name}.json", new_manifest)
    prev = rec.get("commit")
    rec.update(status="ok", commit=head_commit(d), prev_commit=prev, fetched_at=_now(),
               checked_at=_now(), local_size_kb=dir_size_kb(d),
               changed_files=len(changed), removed_files=len(removed))
    _put(repo_id, rec)
    return status, changed + removed


def _now():
    return time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime())


def disk_usage_kb():
    return dir_size_kb(config.SOURCES) if config.SOURCES.exists() else 0


def clone_many(items, workers=6, verbose=True):
    """items: [(repo_id, size_kb)] -> {repo_id: status}. Parallel, resumable (state per repo)."""
    from concurrent.futures import ThreadPoolExecutor, as_completed
    out = {}
    with ThreadPoolExecutor(max_workers=workers) as ex:
        futs = {ex.submit(clone_or_update, rid, size): rid for rid, size in items}
        for f in as_completed(futs):
            rid = futs[f]
            try:
                out[rid] = f.result()[0]
            except Exception as e:  # keep going; record error
                out[rid] = f"error:{e}"
            if verbose:
                print(f"[clone] {rid}: {out[rid]}", flush=True)
    return out
