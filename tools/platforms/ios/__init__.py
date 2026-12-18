"""iOS / iPadOS jailbreak platform plugin.

A platform plugin is a dict PLUGIN with:
  name, discovery (queries), candidate_filter(meta), extract_repo(repo_dir) -> dict,
  categorize(text) -> [category ids], code_globs (files worth indexing).
Everything platform-specific lives here; tools/devlib stays generic.
"""
import re

from . import extract

KEEP_LANGS = {"Objective-C", "Logos", "Swift", "C", "C++", "Objective-C++", "Makefile",
              "Perl", "Shell", None}

# Out of scope per project policy: jailbreak exploits, security/auth bypass, piracy,
# paid-feature unlocking, data theft, anti-detection for cheating.
# Policy (revised 2026-12-18 at the user's request: "유용한 자료는 많을수록 좋다").
# HARD = still excluded: harms third parties (piracy / paid-feature unlock, fraud / attestation bypass,
#        other people's privacy, malware, online-game cheating, stolen-device enablers).
# RESTRICTED = collected as reference (tier reference-only, flagged), never auto-executed:
#        public jailbreak exploits/tools, jailbreak-detection hiding, SSL-pinning bypass (research),
#        ad blocking, own-device location spoofing, confirmation skipping on the user's own device.
EXCLUDE_RE = re.compile(
    r"\b(piracy|pirat|crack(ed)?|keygen|"
    r"unlock(s|ed)?\s+(premium|pro|paid)|premium\s+unlock|bypass(es)?\s+(activation|icloud|mdm|paywall|subscription|iap|in-app)|"
    r"icloud\s*bypass|activation\s*lock|in-app\s*purchase\s*(crack|free|unlock)|iap\s*(crack|cracker|free)|"
    r"stealer|keylogger|spyware|rat\b|cheat|aimbot|hack\s+for)\b", re.I)

IOS_HINT_RE = re.compile(
    r"(tweak|theos|logos|jailbreak|jailbroken|substrate|substitute|ellekit|springboard|cydia|sileo|"
    r"zebra|rootless|roothide|dopamine|palera1n|unc0ver|checkra1n|chimera|odyssey|taurine|xina|"
    r"preferencebundle|preference loader|control center module|ccsupport|altlist|cephei|libactivator|"
    r"orion|%hook|dylib|ios\s*1[0-9]|ipados|trollstore)", re.I)


STRONG_RE = re.compile(
    r"(theos|jailbr|substrate|substitute|ellekit|libhooker|springboard|cydia|sileo|zebra|rootless|roothide|"
    r"dopamine|palera1n|unc0ver|checkra1n|\bios\b|ios\d|iphone|ipad|trollstore|%hook|preferenceloader|altlist|"
    r"cephei|libactivator|orion|\bcc module|control center|lockscreen|lock screen|statusbar|status bar|haptic|"
    r"ios-tweak|tweak-ios|\bsb[A-Z])", re.I)
# Additional policy patterns found during review of cloned repos (2026-12-18).
EXCLUDE2_RE = re.compile(
    r"(spotify premium|youtube premium|\bpremium\b.*(free|unlock)|spoof(ing)? identif|identifier spoof|"
    r"memory (dump|patch|scan)|binary (dump|decrypt)|\bdecrypt|"
    r"\bcheat|game ?hack|freeze value|pointer scan|appsync|unsigned ipa|app ?attest|fraud)", re.I)
RESTRICTED_RE = re.compile(
    r"(exploit|\bkfd\b|cve-\d|kernel\s*r/?w|0day|tfp0|sandbox escape|darksword|macdirtycow|\bmdc\b|"
    r"jailbreak\s+detection|jb\s*detection|detection bypass|stealth[- ]jailbreak|hide jailbreak|"
    r"ssl\s*(pinning)?\s*bypass|pinning bypass|ssl\s*kill|(no|block) ads|ad ?block|adblock|ad-?free|"
    r"location spoof|fake ?gps|fake location)", re.I)
POLICY_DENY = {  # reviewed by hand: paid-feature unlock / security bypass / exploit
    "dayanch96/YTLite": "paid-feature (YouTube Premium features)",
    "YTLitePlus/YTLitePlus": "paid-feature (YouTube Premium features)",
    "Tonwalter888/YouMod": "paid-feature (YouTube Premium features)",
    "zbzxbg/EeveeSpotifyEvolved": "paid-feature (Spotify Premium, EeveeSpotify fork)",
    "w3ltyyy/EeveeSpotifyNext": "paid-feature (Spotify Premium)",
    "akemin-dayo/AppSync": "security bypass (disables installd code-signature checks; piracy enabler)",
    "O-Kami0/AppSyncraised": "security bypass (AppSync fork)",
    "waruhachi/ProjectX": "identifier/location spoofing for apps",
}
# Repo names of curated hard-excluded projects: forks / re-uploads under other owners are excluded too.
HARD_EXCLUDED_NAMES = ['aaoracled', 'airtroller', 'appsflyershim', 'benefitpay-tweak', 'betterw', 'chatgbefree', 'dingtalkgpsfaker', 'dlipa', 'downloadally', 'eggshell', 'facebook-plus', 'fanqiehehe', 'immortal', 'ismuted', 'libsupport', 'libtranslock', 'morphkit-ios', 'psinstagram', 'radarsdkfraudshim', 'scinsta', 'secretshot', 'surge4advanced', 'tiktok-sideload-login-fix-kfc', 'tiktokvirtualcam', 'trial-ios-app', 'unsigned-ipa-cn', 'waimmortal', 'wechatenvelope', 'youmusicpip', 'youpip', 'youpiplite', 'youtubetweak-downloads', 'ytbackgroundonly']
# Manual overrides after human review (defensive / reference value; not exploit code).
POLICY_ALLOW = {"hack-different/apple-knowledge", "Galactic-Dev/iSponsorBlock", "EolnMsuk/AntiDarkSword", "EolnMsuk/AntiDarkSword-rootful"}


OFFTOPIC_RE = re.compile(
    r"(\bprompts?\b|\bllm|chatgpt|\bgpt|claude|gemini|openai|\bai\b|jailbreak prompt|android|windows|\bpc\b|"
    r"minecraft|ps4|ps5|playstation|xbox|switch homebrew|nintendo|kindle|router|firestick|smart ?tv|tesla|"
    r"chromebook|steam deck|macos only)", re.I)


def candidate_filter(m):
    text = " ".join([m.get("id", ""), m.get("description") or "", " ".join(m.get("topics", []))])
    ios_specific = re.search(r"(theos|logos|springboard|cydia|sileo|rootless|roothide|dopamine|palera1n|\bios\b|ios\d|iphone|ipad|%hook|ellekit|substrate|trollstore)", text, re.I)
    if OFFTOPIC_RE.search(text) and not ios_specific:
        return False, "excluded:off-topic"
    if m.get("id", "").split("/")[-1].lower() in HARD_EXCLUDED_NAMES and m.get("id") not in POLICY_ALLOW:
        return False, "excluded:policy(fork/copy of a hard-excluded project)"
    if m.get("id") in POLICY_DENY:
        return False, f"excluded:policy({POLICY_DENY[m['id']]})"
    if (EXCLUDE_RE.search(text) or EXCLUDE2_RE.search(text)) and m.get("id") not in POLICY_ALLOW:
        return False, "excluded:policy(piracy/paid-unlock/fraud/malware/cheat/others-privacy)"
    rm = RESTRICTED_RE.search(text)
    restricted = f"restricted({rm.group(0).lower()})" if rm else ""
    lang = m.get("language")
    if lang not in KEEP_LANGS:
        return False, f"excluded:language({lang})"
    if lang == "Logos":
        return True, "ok:" + restricted if restricted else "ok"
    if lang is None and not ios_specific:
        return False, "excluded:no-language-no-ios-signal"
    trusted = m.get("owner") in TRUSTED and lang in ("Objective-C", "Swift", "C", "Objective-C++", "C++", "Makefile")
    if trusted or STRONG_RE.search(text):
        if restricted:
            return True, "ok:" + restricted
        return True, "ok" if not trusted or STRONG_RE.search(text) else "ok:trusted-dev"
    return False, "excluded:no-ios-jailbreak-signal"


_TOPIC_Q = ["jailbreak-tweak", "ios-tweak", "theos", "theos-tweak", "tweak", "jailbreak",
            "rootless", "roothide", "logos", "cydia-tweak", "springboard", "dopamine",
            "palera1n", "jailbreak-ios", "ios-jailbreak", "tweaks", "cydia", "sileo",
            "orion", "ellekit", "trollstore"]
_TEXT_Q = ["theos tweak", "springboard tweak", "rootless tweak", "jailbreak tweak ios 16",
           "jailbreak tweak ios 15", "jailbreak tweak ios 14", "jailbreak tweak ios 13",
           "tweak control center module", "tweak lockscreen", "tweak status bar",
           "tweak notification", "tweak keyboard ios", "tweak volume button", "tweak dock",
           "tweak homescreen", "tweak preferences theos", "tweak ipad", "tweak camera ios",
           "tweak safari ios", "tweak battery ios", "tweak gestures ios", "logos hook ios",
           "orion swift tweak", "tweak music app", "tweak photos app", "theos preference bundle",
           "tweak dynamic island", "tweak app switcher", "tweak folder ios", "tweak animation ios",
           "tweak haptic", "tweak wallpaper ios", "tweak siri", "tweak multitasking ipad",
           "tweak floating window", "tweak always on display", "flex ios runtime",
           "tweak settings app ios", "tweak messages ios", "tweak phone app ios"]
_USERS = ["PoomSmart", "opa334", "MTACS", "udevsharold", "hbang", "Galactic-Dev", "LacertosusRepo",
          "ryannair05", "NoisyFlake", "julioverne", "CreatureSurvive", "jacobcxdev", "leftyfl1p",
          "ichitaso", "level3tjg", "Skittyblock", "dayanch96", "Lessica", "roothide", "elihwyma",
          "Baw-Appie", "TheRealKeto", "Muirey03", "SparkDev97", "conradev", "akemin-dayo",
          "Cryptiiiic", "p0358", "Tr1Fecta", "nahtedetihw", "Randy420Marsh", "s1ri4n",
          "Nightwind", "thatmarcel", "uroboro", "ETHN", "arm64e", "coolstar", "sbingner",
          "Jond-ie", "kolbicz", "qnblackcat", "dgh0st", "joshuaseltzer", "tomt000", "Kc57",
          "brendonjkding", "gilshahar7", "phantomdevxyz", "AnthoPakPak", "Paisseon", "NightwindDev",
          "Shiny-Hunter", "MrGcGamer", "Lrdsnow", "ElleKit", "evelyneee", "chr1sdev", "acquitelol",
          "rpetrich", "rweichler", "kirb", "Zachary7829", "AzzouDuGhetto", "itsnebulalol"]

TRUSTED = set(_USERS)

DISCOVERY = (
    [{"type": "repo", "q": f"topic:{t}", "pages": 5} for t in _TOPIC_Q]
    + [{"type": "repo", "q": t, "pages": 2} for t in _TEXT_Q]
    + [{"type": "code", "q": 'filename:Makefile "tweak.mk"', "pages": 5},
       {"type": "code", "q": 'filename:Makefile "THEOS_PACKAGE_SCHEME = rootless"', "pages": 3},
       {"type": "code", "q": 'extension:x "%hook SBIconView"', "pages": 2},
       {"type": "code", "q": 'extension:x "%hook _UIStatusBar"', "pages": 2},
       {"type": "code", "q": 'extension:xm "%hook SpringBoard"', "pages": 2},
       {"type": "code", "q": '"ClassHook<" "import Orion"', "pages": 2},
       {"type": "code", "q": 'extension:x "%hook CCUIModularControlCenter"', "pages": 1},
       {"type": "code", "q": 'extension:x "%hook SBVolumeControl"', "pages": 1},
       {"type": "code", "q": 'extension:x "%hook CSCoverSheetViewController"', "pages": 1},
       {"type": "code", "q": 'extension:xm "%hook UIKeyboardImpl"', "pages": 1},
       {"type": "code", "q": 'extension:x "%hook NCNotificationShortLookView"', "pages": 1},
       {"type": "code", "q": 'extension:x "%hook SBFloatingDockController"', "pages": 1}]
    + [{"type": "user", "login": u} for u in _USERS]
)

def relevance(facts, n_hooks, meta):
    """0 = unrelated to iOS jailbreak/app dev, 1 = iOS app/lib, 2 = jailbreak-related, 3 = tweak with hooks."""
    d = facts.get("derived", {})
    if n_hooks or d.get("uses_orion"):
        return 3
    txt = (facts.get("readme", "") + " " + (meta.get("description") or "")).lower()
    if d.get("builds_with") == "theos" or facts.get("controls") or re.search(r"jailbr|theos|cydia|sileo|substrate|ellekit|rootless|roothide|tweak", txt):
        return 2
    if facts.get("languages", {}).get("Swift") or facts.get("languages", {}).get("Objective-C"):
        return 1
    return 0


PLUGIN = {
    "relevance": relevance,
    "name": "ios",
    "title": "iOS / iPadOS jailbreak",
    "discovery": DISCOVERY,
    "trusted_users": set(_USERS),
    "candidate_filter": candidate_filter,
    "extract_repo": extract.extract_repo,
    "extractor_version": 3,
    "categorize": extract.categorize,
    "code_exts": extract.CODE_EXTS,
}
