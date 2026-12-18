"""Public APT (Cydia/Sileo/Zebra) repo metadata collector — text `Packages` indexes only.

Never downloads .deb files. Used to (1) discover open-source projects (Homepage/Depiction/
source links pointing at GitHub), (2) map package identifiers <-> source repos, (3) know which
packages exist only as closed-source/free binaries (reference metadata only).
Output: catalog/ios/packages.jsonl, state/pkgrepos.json (per-repo fetch status).
"""
import bz2
import gzip
import lzma
import re
import time
import urllib.request

REPOS = [
    # (name, base url, layout) layout: flat => <base>/Packages*, dist => <base>/dists/<suite>/main/binary-<arch>/Packages*
    ("chariz", "https://repo.chariz.com/", "flat"),
    ("havoc", "https://havoc.app/", "flat"),
    ("twickd", "https://repo.twickd.com/", "flat"),
    ("dynastic", "https://repo.dynastic.co/", "flat"),
    ("poomsmart", "https://poomsmart.github.io/repo/", "flat"),
    ("opa334", "https://opa334.github.io/", "flat"),
    ("hbang", "https://repo.hbang.ws/", "flat"),
    ("ellekit", "https://ellekit.space/", "flat"),
    ("karen", "https://cydia.akemi.ai/", "flat"),
    ("level3tjg", "https://level3tjg.me/repo/", "flat"),
    ("mtac", "https://mtac.app/repo/", "flat"),
    ("nightwind", "https://repo.nightwind.dev/", "flat"),
    ("lightmann", "https://lightmann.github.io/repo/", "flat"),
    ("bigboss", "http://apt.thebigboss.org/repofiles/cydia/dists/stable/main/binary-iphoneos-arm/", "flat"),
]
UA = "Mozilla/5.0 (devlib metadata indexer)"  # generic client name, no personal data
_EMAIL_ANY = re.compile(r"[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}")
_EMAIL_RE = re.compile(r"\s*<[^<>@\s]+@[^<>\s]+>")


def _noemail(v):
    """Drop e-mail addresses from Author/Maintainer: keep the public name only (privacy of third parties)."""
    return _EMAIL_ANY.sub("[email]", _EMAIL_RE.sub("", v)).strip() if v else v


FIELDS = ("Package", "Name", "Version", "Author", "Maintainer", "Section", "Depends", "Conflicts", "Architecture",
          "Description", "Depiction", "SileoDepiction", "Homepage", "Icon", "Tag")
GH = re.compile(r"https?://(?:www\.)?github\.com/([\w.-]+)/([\w.-]+)", re.I)


def _get(url, timeout=40):
    req = urllib.request.Request(url, headers={"User-Agent": UA, "X-Machine": "iPhone14,2", "X-Firmware": "16.5"})
    with urllib.request.urlopen(req, timeout=timeout) as r:
        if r.status != 200:
            raise OSError(f"HTTP {r.status}")
        data = r.read(60_000_000)
    return data


def fetch_packages(base):
    errs = []
    for suffix, dec in (("Packages.xz", lzma.decompress), ("Packages.bz2", bz2.decompress), ("Packages.gz", gzip.decompress),
                        ("Packages", lambda b: b)):
        try:
            raw = dec(_get(base + suffix))
            text = raw.decode("utf-8", errors="replace")
            if "Package:" in text:
                return text, base + suffix
        except Exception as e:  # try next format
            errs.append(f"{suffix}: {type(e).__name__}")
    raise OSError("; ".join(errs))


def parse(text):
    out = []
    for stanza in re.split(r"\n\s*\n", text):
        rec, last = {}, None
        for line in stanza.splitlines():
            if line.startswith((" ", "\t")) and last:
                rec[last] += "\n" + line.strip()
                continue
            k, _, v = line.partition(":")
            if k in FIELDS:
                rec[k] = v.strip()
                last = k
            else:
                last = None
        if rec.get("Package"):
            out.append(rec)
    return out


def github_of(rec):
    blob = " ".join(rec.get(k, "") for k in ("Homepage", "Depiction", "SileoDepiction", "Description", "Author", "Maintainer"))
    m = GH.search(blob)
    if not m:
        return None
    owner, name = m.group(1), re.sub(r"\.git$", "", m.group(2))
    if owner.lower() in ("sponsors", "orgs", "settings") or name.lower() in ("issues", "releases"):
        return None
    return f"{owner}/{name}"


def collect(repos=REPOS):
    """Returns (packages list, status dict). Latest version per (repo, package)."""
    pk, status = [], {}
    for name, base, _layout in repos:
        try:
            text, url = fetch_packages(base)
            recs = parse(text)
            latest = {}
            for r in recs:
                latest[r["Package"]] = r  # last stanza wins (usually newest)
            for r in latest.values():
                pk.append({
                    "package": r["Package"], "name": r.get("Name"), "version": r.get("Version"),
                    "author": _noemail(r.get("Author")), "maintainer": _noemail(r.get("Maintainer")), "section": r.get("Section"),
                    "depends": r.get("Depends"), "architecture": r.get("Architecture"),
                    "description": (r.get("Description") or "")[:400], "depiction": r.get("SileoDepiction") or r.get("Depiction"),
                    "homepage": r.get("Homepage"), "repo": name, "repo_url": base, "github": github_of(r),
                    "scheme": {"iphoneos-arm": "rootful", "iphoneos-arm64": "rootless", "iphoneos-arm64e": "roothide"}.get(r.get("Architecture")),
                })
            status[name] = {"ok": True, "url": url, "packages": len(latest), "at": time.strftime("%Y-%m-%dT%H:%M")}
        except Exception as e:
            status[name] = {"ok": False, "error": str(e)[:300], "at": time.strftime("%Y-%m-%dT%H:%M")}
        print(f"[pkgrepos] {name}: {status[name]}", flush=True)
    return pk, status
