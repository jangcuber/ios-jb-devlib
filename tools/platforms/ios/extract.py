"""Static extractors for iOS jailbreak sources (Logos, Orion, ObjC runtime, Theos build files).

Pure text analysis: reads files, never executes anything from a repo.
Output of extract_repo(): see docs/DATA_FORMAT.md  ("repo facts" + "symbols").
"""
import json
import os
import re
from functools import lru_cache
from pathlib import Path

CODE_EXTS = {".x", ".xm", ".xi", ".xmi", ".m", ".mm", ".h", ".swift", ".c", ".cpp", ".cc",
             ".hpp", ".s", ".plist", ".strings", ".mk"}
DOC_EXTS = {".md", ".markdown"}
MAX_DOC_CHUNKS = 400
LOGOS_EXTS = {".x", ".xm", ".xi", ".xmi"}
SKIP_DIRS = {".git", ".theos", "packages", "node_modules", "Pods", "build", "DerivedData",
             ".build", "Carthage", "__MACOSX", "obj"}
MAX_FILE = 600_000
HEADER_REPOS = {"theos/headers", "nst/iOS-Runtime-Headers"}

RE_HOOK = re.compile(r"^\s*%hook\s+([A-Za-z_][\w]*)", re.M)
RE_SUBCLASS = re.compile(r"^\s*%subclass\s+(\w+)\s*:\s*(\w+)", re.M)
RE_HOOKF = re.compile(r"^\s*%hookf\s*\(\s*[^,]+,\s*\"?([\w$]+)", re.M)
RE_GROUP = re.compile(r"^\s*%group\s+(\w+)", re.M)
RE_METHOD = re.compile(r"^\s*([-+])\s*\(([^)]*)\)\s*([^{;]+?)\s*(\{|$)", re.M)
RE_MSHOOK = re.compile(r"MSHookMessageEx\s*\(\s*(?:objc_getClass\(\"(\w+)\"\)|\[?\s*(\w+)\s+class\]?|%c\((\w+)\)|NSClassFromString\(@\"(\w+)\"\)|(\w+))\s*,\s*@selector\(([^)]+)\)")
RE_MSHOOKF = re.compile(r"MSHookFunction\s*\(\s*(?:\(void\s*\*\)\s*)?&?\s*([\w]+)")
RE_SWIZZLE = re.compile(r"(method_exchangeImplementations|class_replaceMethod|method_setImplementation|class_addMethod)\s*\(")
RE_SEL = re.compile(r"@selector\(([^)]+)\)")
RE_CLASSREF = re.compile(r"(?:%c\((\w+)\)|objc_getClass\(\"(\w+)\"\)|NSClassFromString\(@\"(\w+)\"\))")
RE_ORION = re.compile(r"class\s+(\w+)\s*:\s*(ClassHook|FunctionHook|PropertyHook)\s*<\s*([\w.]+)\s*>")
RE_ORION_TARGETNAME = re.compile(r"static\s+(?:let|var)\s+targetName\s*(?::\s*String)?\s*=\s*\"([\w.]+)\"")
RE_SWIFT_FUNC = re.compile(r"^\s*(?:@objc\([^)]*\)\s*)?(?:override\s+)?(?:static\s+)?func\s+(\w+)\s*\(", re.M)
RE_CH_CLASS = re.compile(r"CHDeclareClass\((\w+)\)")
RE_CH_METHOD = re.compile(r"CHOptimizedMethod\d*\(\s*\d+\s*,\s*\w+\s*,\s*[^,]+,\s*(\w+)\s*,\s*(\w+)")
RE_ZK = re.compile(r"ZKSwizzleInterface\s*\(\s*\w+\s*,\s*(\w+)")
RE_VERSION = re.compile(r"(@available\s*\(\s*iOS\s*[\d.]+|#available\s*\(\s*iOS\s*[\d.]+|kCFCoreFoundationVersionNumber\s*[<>=!]+\s*[\w.]+|SYSTEM_VERSION_\w+\s*\(\s*@?\"[\d.]+\"|IS_IOS_OR_NEWER\s*\(\s*\w+\s*\)|systemVersion\]?\s*(?:floatValue|compare)[^;]{0,40}|operatingSystemVersion)")
RE_PREFS = re.compile(r"(?:initWithSuiteName:\s*@\"([\w.\-]+)\"|preferencesForIdentifier:\s*@\"([\w.\-]+)\"|CFPreferences\w+\([^;]*CFSTR\(\"([\w.\-]+)\"\)\s*\)|/var/mobile/Library/Preferences/([\w.\-]+)\.plist|ROOT_PATH_NS\(@\"/var/mobile/Library/Preferences/([\w.\-]+)\.plist)")
RE_NOTIFY = re.compile(r"(?:CFNotificationCenterAddObserver|CFNotificationCenterPostNotification|notify_register_\w+|notify_post)\s*\([^;]*?(?:CFSTR\(\"([\w.\-/]+)\"\)|\"([\w.\-/]+)\")")
RE_IMPORT_FW = re.compile(r"#(?:import|include)\s*<(\w+)/")
RE_SWIFT_IMPORT = re.compile(r"^\s*import\s+(\w+)", re.M)
RE_ROOTLESS = re.compile(r"(rootless\.h|ROOT_PATH(?:_NS)?\(|jbroot\(|/var/jb\b|libroot|JBROOT_PATH|roothide)")

MK_VAR = re.compile(r"^\s*([A-Za-z0-9_]+)\s*[:+?]?=\s*(.*?)\s*$", re.M)
MK_INCLUDE = re.compile(r"include\s+\$\(THEOS_MAKE_PATH\)/(\w+)\.mk")
CONTROL_FIELD = re.compile(r"^([A-Za-z-]+):\s*(.*)$", re.M)
FILTER_BUNDLES = re.compile(r"Bundles\s*=\s*\(([^)]*)\)|<key>Bundles</key>\s*<array>(.*?)</array>", re.S)
FILTER_EXEC = re.compile(r"Executables\s*=\s*\(([^)]*)\)|<key>Executables</key>\s*<array>(.*?)</array>", re.S)
STRINGS = re.compile(r"\"([^\"]+)\"|<string>([^<]+)</string>|([\w.\-]+)")


def _norm_sel(raw):
    """'(void)foo:(id)a bar:(BOOL)b' tail -> 'foo:bar:'"""
    raw = re.sub(r"\([^)]*\)", " ", raw)
    parts = re.findall(r"(\w+)\s*:", raw)
    if parts:
        return "".join(p + ":" for p in parts)
    m = re.match(r"\s*(\w+)", raw)
    return m.group(1) if m else raw.strip()


def _line_of(text, pos):
    return text.count("\n", 0, pos) + 1


def _read(p):
    try:
        if p.stat().st_size > MAX_FILE:
            return None
        b = p.read_bytes()
        if b"\0" in b[:4096]:
            return None
        return b.decode("utf-8", errors="replace")
    except OSError:
        return None


def iter_files(root):
    for dp, dns, fns in os.walk(root):
        dns[:] = [d for d in dns if d not in SKIP_DIRS and not d.endswith(".xcassets")]
        for f in fns:
            p = Path(dp) / f
            ext = p.suffix.lower()
            if ext in CODE_EXTS or ext in DOC_EXTS or f in ("Makefile", "control", "Package.swift", "layout") or f.upper().startswith(("README", "LICENSE", "COPYING")):
                yield p
            elif ext in (".yml", ".yaml") and "workflows" in Path(dp).parts:
                yield p


def extract_logos(text, rel):
    syms = []
    # Walk hook blocks to attribute methods to their %hook class
    blocks = []
    for m in re.finditer(r"^\s*%(hook|subclass)\s+(\w+)(?:\s*:\s*(\w+))?|^\s*%end\b|^\s*%group\s+(\w+)", text, re.M):
        blocks.append(m)
    cur_cls, cur_group, cur_kind = None, None, None
    spans = []
    start = None
    for m in blocks:
        tok = m.group(0).strip()
        if tok.startswith("%group"):
            cur_group = m.group(4)
            syms.append(dict(path=rel, line=_line_of(text, m.start()), kind="logos_group", cls=None, sel=cur_group))
        elif tok.startswith("%end"):
            if cur_cls:
                spans.append((start, m.start(), cur_cls, cur_group, cur_kind))
                cur_cls = None
            else:
                cur_group = None
        else:
            cur_kind, cur_cls, start = m.group(1), m.group(2), m.end()
            syms.append(dict(path=rel, line=_line_of(text, m.start()),
                             kind="logos_" + cur_kind, cls=cur_cls, sel=None,
                             extra={"group": cur_group, "super": m.group(3)} if (cur_group or m.group(3)) else None))
    for s, e, cls, grp, _k in spans:
        body = text[s:e]
        for mm in RE_METHOD.finditer(body):
            pre = body[max(0, mm.start() - 40):mm.start()]
            syms.append(dict(path=rel, line=_line_of(text, s + mm.start()), kind="hook_method",
                             cls=cls, sel=mm.group(1) + _norm_sel(mm.group(3)),
                             extra={"new": "%new" in pre, "group": grp} if ("%new" in pre or grp) else None))
    for m in RE_HOOKF.finditer(text):
        syms.append(dict(path=rel, line=_line_of(text, m.start()), kind="hook_function", cls=None, sel=m.group(1)))
    return syms


def extract_common(text, rel, ext):
    syms = []
    if ext in LOGOS_EXTS:
        syms += extract_logos(text, rel)
    for m in RE_MSHOOK.finditer(text):
        cls = next((g for g in m.groups()[:5] if g), None)
        syms.append(dict(path=rel, line=_line_of(text, m.start()), kind="mshook_message", cls=cls, sel=m.group(6)))
    for m in RE_MSHOOKF.finditer(text):
        syms.append(dict(path=rel, line=_line_of(text, m.start()), kind="hook_function", cls=None, sel=m.group(1)))
    for m in RE_SWIZZLE.finditer(text):
        seg = text[m.start(): m.start() + 300]
        sel = RE_SEL.search(seg)
        syms.append(dict(path=rel, line=_line_of(text, m.start()), kind="swizzle", cls=None,
                         sel=sel.group(1) if sel else None, extra={"api": m.group(1)}))
    for m in RE_CH_CLASS.finditer(text):
        syms.append(dict(path=rel, line=_line_of(text, m.start()), kind="captainhook_class", cls=m.group(1), sel=None))
    for m in RE_CH_METHOD.finditer(text):
        syms.append(dict(path=rel, line=_line_of(text, m.start()), kind="hook_method", cls=m.group(1), sel=m.group(2)))
    for m in RE_ZK.finditer(text):
        syms.append(dict(path=rel, line=_line_of(text, m.start()), kind="zkswizzle_class", cls=m.group(1), sel=None))
    if ext == ".swift":
        hooks = list(RE_ORION.finditer(text))
        for i, m in enumerate(hooks):
            target = m.group(3)
            end = hooks[i + 1].start() if i + 1 < len(hooks) else len(text)
            body = text[m.end():end]
            tn = RE_ORION_TARGETNAME.search(body)
            if tn:
                target = tn.group(1)
            syms.append(dict(path=rel, line=_line_of(text, m.start()), kind="orion_" + m.group(2).lower(),
                             cls=target, sel=None, extra={"hook": m.group(1)}))
            for f in RE_SWIFT_FUNC.finditer(body):
                syms.append(dict(path=rel, line=_line_of(text, m.end() + f.start()), kind="hook_method",
                                 cls=target, sel=f.group(1), extra={"orion": True}))
    if ext in (".h", ".m", ".mm", ".x", ".xm", ".swift"):
        for m in re.finditer(r"^\s*@interface\s+(\w+)\s*(?::\s*(\w+))?", text, re.M):
            syms.append(dict(path=rel, line=_line_of(text, m.start()), kind="interface", cls=m.group(1),
                             sel=None, extra={"super": m.group(2)} if m.group(2) else None))
    for m in RE_VERSION.finditer(text):
        syms.append(dict(path=rel, line=_line_of(text, m.start()), kind="version_gate", cls=None, sel=m.group(1)[:80]))
    for m in RE_PREFS.finditer(text):
        dom = next((g for g in m.groups() if g), None)
        syms.append(dict(path=rel, line=_line_of(text, m.start()), kind="prefs_domain", cls=None, sel=dom))
    for m in RE_NOTIFY.finditer(text):
        name = m.group(1) or m.group(2)
        if name and "." in name:
            syms.append(dict(path=rel, line=_line_of(text, m.start()), kind="darwin_notification", cls=None, sel=name))
    return syms


def _strings(s):
    return [next(g for g in t if g) for t in STRINGS.findall(s or "") if any(t)]


def parse_makefile(text):
    vars_ = {}
    for m in MK_VAR.finditer(text):
        vars_.setdefault(m.group(1), []).append(m.group(2))
    out = {"includes": sorted(set(MK_INCLUDE.findall(text)))}
    for k, v in vars_.items():
        val = " ".join(v)
        if k in ("TARGET", "ARCHS", "THEOS_PACKAGE_SCHEME", "SUBPROJECTS", "INSTALL_TARGET_PROCESSES",
                 "THEOS_DEVICE_IP", "SDKVERSION", "SYSROOT"):
            out[k] = val
        elif k.endswith(("_PRIVATE_FRAMEWORKS", "_EXTRA_FRAMEWORKS", "_FRAMEWORKS", "_LIBRARIES")):
            key = k.rsplit("_", 2)
            kind = "_".join(k.split("_")[-2:]) if k.endswith(("PRIVATE_FRAMEWORKS", "EXTRA_FRAMEWORKS")) else k.split("_")[-1]
            out.setdefault(kind, set()).update(val.split())
        elif k.endswith("_INSTALL_PATH") or k.endswith("_FILES"):
            out.setdefault("vars", {})[k] = val[:200]
    for k in list(out):
        if isinstance(out[k], set):
            out[k] = sorted(out[k])
    return out


def parse_control(text):
    return {m.group(1): m.group(2).strip() for m in CONTROL_FIELD.finditer(text)}


def guess_license(text):
    t = text[:4000].lower()
    rules = [("GPL-3.0", ["gnu general public license", "version 3"]), ("GPL-2.0", ["gnu general public license", "version 2"]),
             ("LGPL", ["lesser general public"]), ("AGPL-3.0", ["affero"]), ("MPL-2.0", ["mozilla public license"]),
             ("Apache-2.0", ["apache license", "version 2.0"]), ("MIT", ["permission is hereby granted, free of charge"]),
             ("BSD-3-Clause", ["redistribution and use", "neither the name"]), ("BSD-2-Clause", ["redistribution and use"]),
             ("Unlicense", ["this is free and unencumbered"]), ("ISC", ["permission to use, copy, modify, and/or distribute"]),
             ("WTFPL", ["do what the fuck you want"]), ("CC0-1.0", ["cc0"])]
    for spdx, needles in rules:
        if all(n in t for n in needles):
            return spdx
    return "UNKNOWN"


def extract_repo(root, repo_id=None):
    root = Path(root)
    facts = {"controls": [], "makefiles": [], "filters": [], "frameworks": set(), "swift_imports": set(),
             "rootless_markers": 0, "languages": {}, "readme": "", "license_files": {}, "package_swift": False,
             "file_count": 0, "orion": False, "docs": []}
    symbols, files = [], []
    header_only = repo_id in HEADER_REPOS
    for p in iter_files(root):
        rel = str(p.relative_to(root))
        name = p.name
        ext = p.suffix.lower()
        text = _read(p)
        if text is None:
            continue
        facts["file_count"] += 1
        if header_only:
            if ext == ".h":
                for m in re.finditer(r"^\s*@interface\s+(\w+)\s*(?::\s*(\w+))?", text, re.M):
                    symbols.append(dict(path=rel, line=_line_of(text, m.start()), kind="header_interface",
                                        cls=m.group(1), sel=None, extra={"super": m.group(2)} if m.group(2) else None))
                for m in re.finditer(r"^\s*@protocol\s+(\w+)\s*[<\n]", text, re.M):
                    symbols.append(dict(path=rel, line=_line_of(text, m.start()), kind="header_protocol", cls=m.group(1), sel=None))
            elif name.upper().startswith(("README", "LICENSE")):
                if name.upper().startswith("README") and not facts["readme"]:
                    facts["readme"] = text[:3000]
                elif name.upper().startswith("LICENSE"):
                    facts["license_files"][rel] = guess_license(text)
            continue
        if ext in (".yml", ".yaml"):
            # CI workflow: which package schemes does upstream CI build? (static, not build-verified)
            for ln in text.splitlines():
                if ln.lstrip().startswith("#"):
                    continue
                for m in re.finditer(r"THEOS_PACKAGE_SCHEME\s*[=:]\s*['\"]?(rootless|roothide|rootful)", ln):
                    facts.setdefault("ci_schemes", set()).add(m.group(1))
                for m in re.finditer(r"\b(rootless|roothide|rootful)\b", ln):
                    if re.search(r"scheme|matrix|\[", ln, re.I):
                        facts.setdefault("ci_schemes", set()).add(m.group(1))
            continue
        if ext in DOC_EXTS:
            if len(facts["docs"]) < MAX_DOC_CHUNKS:
                facts["docs"].extend(doc_chunks(text, rel)[: MAX_DOC_CHUNKS - len(facts["docs"])])
            if not name.upper().startswith("README"):
                continue
        lang = {".x": "Logos", ".xm": "Logos", ".xi": "Logos", ".xmi": "Logos", ".m": "Objective-C",
                ".mm": "Objective-C++", ".swift": "Swift", ".c": "C", ".cpp": "C++", ".h": "Header"}.get(ext)
        if lang:
            facts["languages"][lang] = facts["languages"].get(lang, 0) + text.count("\n") + 1
        if name == "Makefile" or ext == ".mk":
            facts["makefiles"].append({"path": rel, **parse_makefile(text)})
        elif name == "control":
            facts["controls"].append({"path": rel, **parse_control(text)})
        elif name == "Package.swift":
            facts["package_swift"] = True
            if "orion" in text.lower():
                facts["orion"] = True
        elif name.upper().startswith("README") and not facts["readme"]:
            facts["readme"] = text[:3000]
        elif name.upper().startswith(("LICENSE", "COPYING")):
            facts["license_files"][rel] = guess_license(text)
        elif ext == ".plist" and ("Filter" in text and ("Bundles" in text or "Executables" in text)):
            b = FILTER_BUNDLES.search(text)
            e = FILTER_EXEC.search(text)
            facts["filters"].append({"path": rel,
                                     "bundles": _strings((b.group(1) or b.group(2)) if b else ""),
                                     "executables": _strings((e.group(1) or e.group(2)) if e else "")})
        if ext in CODE_EXTS and ext not in (".plist", ".strings"):
            files.append(rel)
            facts["frameworks"].update(RE_IMPORT_FW.findall(text))
            if ext == ".swift":
                facts["swift_imports"].update(RE_SWIFT_IMPORT.findall(text))
                if "import Orion" in text:
                    facts["orion"] = True
            if RE_ROOTLESS.search(text):
                facts["rootless_markers"] += 1
            symbols.extend(extract_common(text, rel, ext))
    facts["frameworks"] = sorted(facts["frameworks"] - {"Foundation"})
    if header_only:
        facts["docs"] = facts["docs"][:20]
    facts["swift_imports"] = sorted(facts["swift_imports"])
    facts["ci_schemes"] = sorted(facts.get("ci_schemes") or [])
    facts["derived"] = derive(facts)
    return {"facts": facts, "symbols": symbols, "files": files}


def doc_chunks(text, rel):
    """Split markdown by headings -> [{path,line,heading,text}] (text capped)."""
    out, cur, start, buf = [], "", 1, []
    for i, ln in enumerate(text.splitlines(), 1):
        if re.match(r"^#{1,4}\s", ln):
            if "".join(buf).strip():
                out.append({"path": rel, "line": start, "heading": cur, "text": "\n".join(buf)[:2000]})
            cur, start, buf = ln.lstrip("#").strip(), i, []
        else:
            buf.append(ln)
    if "".join(buf).strip():
        out.append({"path": rel, "line": start, "heading": cur, "text": "\n".join(buf)[:2000]})
    return out


def derive(f):
    """Derived, evidence-labelled build/compat facts. evidence='static_analysis'."""
    d = {"evidence": "static_analysis"}
    schemes, targets, archs, kinds, deps, pkgs, archs_ctl = set(), set(), set(), set(), set(), set(), set()
    for mk in f["makefiles"]:
        if mk.get("THEOS_PACKAGE_SCHEME"):
            schemes.add(mk["THEOS_PACKAGE_SCHEME"].split()[0])
        if mk.get("TARGET"):
            targets.add(mk["TARGET"])
        if mk.get("ARCHS"):
            archs.update(mk["ARCHS"].split())
        kinds.update(mk.get("includes", []))
        for k in ("EXTRA_FRAMEWORKS", "LIBRARIES"):
            deps.update(mk.get(k, []))
    for c in f["controls"]:
        if c.get("Package"):
            pkgs.add(c["Package"])
        if c.get("Architecture"):
            archs_ctl.add(c["Architecture"])
        for dep in re.split(r"[,|]", c.get("Depends", "")):
            dep = re.sub(r"\(.*?\)", "", dep).strip()
            if dep:
                deps.add(dep)
    d["package_ids"] = sorted(p for p in pkgs if not p.startswith("@"))
    d["theos_targets"] = sorted(targets)
    d["min_ios_from_target"] = sorted({t.split(":")[3] for t in targets if t.count(":") >= 3 and t.split(":")[3]})
    d["sdk_from_target"] = sorted({t.split(":")[2] for t in targets if t.count(":") >= 2 and t.split(":")[2]})
    d["archs"] = sorted(archs)
    d["control_architectures"] = sorted(archs_ctl)
    d["package_schemes"] = sorted(schemes)
    d["ci_package_schemes"] = sorted(f.get("ci_schemes") or [])
    d["theos_project_kinds"] = sorted(kinds)
    d["dependencies"] = sorted(deps)
    d["target_bundles"] = sorted({b for flt in f["filters"] for b in flt["bundles"]})
    d["target_executables"] = sorted({b for flt in f["filters"] for b in flt["executables"]})
    # Rootless support signal (static): scheme=rootless, control arch iphoneos-arm64, or path helpers.
    schemes = schemes | set(f.get("ci_schemes") or [])
    d["rootless_signal"] = bool("rootless" in schemes or "iphoneos-arm64" in archs_ctl or f["rootless_markers"])
    d["roothide_signal"] = bool("roothide" in schemes or "iphoneos-arm64e" in archs_ctl)
    d["rootful_signal"] = bool("iphoneos-arm" in archs_ctl or (f["makefiles"] and not schemes))
    d["uses_orion"] = f["orion"]
    d["builds_with"] = "theos" if f["makefiles"] and kinds else ("swiftpm" if f["package_swift"] else "unknown")
    return d


@lru_cache(maxsize=1)
def _taxonomy():
    p = Path(__file__).resolve().parents[3] / "knowledge" / "ios" / "taxonomy.json"
    try:
        tax = json.loads(p.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError):
        return []
    out = []
    for c in tax.get("categories", []):
        pats = [re.compile(x) for x in c.get("class_patterns", [])]
        kws = [k.lower() for k in c.get("keywords_en", []) + c.get("keywords_ko", [])]
        out.append((c["id"], pats, kws))
    return out


def categorize(class_names=(), text=""):
    """Return {category_id: score} from hooked class names + free text."""
    scores = {}
    low = (text or "").lower()
    for cid, pats, kws in _taxonomy():
        s = 0
        for cls in class_names:
            if cls and any(p.search(cls) for p in pats):
                s += 2
        for k in kws:
            if len(k) > 3 and k in low:
                s += 1
        if s:
            scores[cid] = s
    return scores
