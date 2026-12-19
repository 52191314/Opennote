"""Builds appstore_metadata_10_locales.json from the per-locale *.txt files and
verifies every App Store Connect field limit.

Usage (from repo root):  python docs/aso/appstore/build_and_verify_metadata.py
Keywords are checked in characters AND UTF-8 bytes (App Store Connect documents a 100-byte cap).
Exit code 0 = all locales pass, 1 = at least one violation.

Generated with Google Antigravity.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
LOCALES = ["en-US", "ja", "zh-Hans", "zh-Hant", "de", "fr", "es-ES", "ko", "vi", "ar"]
ASC_CODES = {
    "en-US": "en-US", "ja": "ja", "zh-Hans": "zh-Hans", "zh-Hant": "zh-Hant",
    "de": "de-DE", "fr": "fr-FR", "es-ES": "es-ES", "ko": "ko", "vi": "vi", "ar": "ar-SA",
}
LIMITS = {"name": 30, "subtitle": 30, "promotionalText": 170, "keywords": 100,
          "description": 4000, "whatsNew": 4000}
FIELD_MAP = {"NAME": "name", "SUBTITLE": "subtitle", "PROMOTIONAL_TEXT": "promotionalText",
             "KEYWORDS": "keywords", "DESCRIPTION": "description", "WHATS_NEW": "whatsNew"}
FORBIDDEN = ["android", "google play", "play store", "saber", "#1", "number one", "best app",
             "samsung", "goodnotes", "notability"]
REQUIRED_IN_DESCRIPTION = ["apple pencil", "study tape", "promotion", "icloud", "24",
                           "terms.html", "privacy-policy.html", "stdeula"]
REQUIRED_PRICE_PATTERNS = [r"9[.,]99", r"1[.,]69", r"4[.,]99", r"23[.,]99"]
URLS = {
    "supportUrl": "https://52191314.github.io/Opennote/",
    "marketingUrl": "https://52191314.github.io/Opennote/",
    "privacyPolicyUrl": "https://52191314.github.io/Opennote/privacy-policy.html",
    "termsOfUseUrl": "https://52191314.github.io/Opennote/terms.html",
    "appleStandardEulaUrl": "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/",
}


def parse(path: Path) -> dict:
    text = path.read_text(encoding="utf-8").replace("\r\n", "\n")
    parts = re.split(r"^=== ([A-Z_]+) ===\n", text, flags=re.M)
    out = {}
    for key, value in zip(parts[1::2], parts[2::2]):
        out[FIELD_MAP[key]] = value.strip("\n")
    return out


def tokens(s: str) -> set:
    return {t for t in re.split(r"[\s,:;·&/|()\-]+", s.casefold()) if t}


def check(loc: str, f: dict) -> list:
    errs = []
    for field, limit in LIMITS.items():
        if field not in f or not f[field].strip():
            errs.append(f"{field} missing")
            continue
        n = len(f[field])
        if n > limit:
            errs.append(f"{field} {n}>{limit}")
    kw = f.get("keywords", "")
    if len(kw.encode("utf-8")) > 100:
        errs.append(f"keywords {len(kw.encode('utf-8'))} UTF-8 bytes > 100")
    if " , " in kw or ", " in kw or kw != kw.strip():
        errs.append("keywords contain spaces around commas")
    words = [w for w in kw.split(",") if w]
    if len(words) != len(set(w.casefold() for w in words)):
        errs.append("duplicate keywords")
    haystack = (f.get("name", "") + " " + f.get("subtitle", "")).casefold()
    htokens = tokens(haystack)
    for w in words:
        if w.casefold() in htokens or (not w.isascii() and w.casefold() in haystack):
            errs.append(f"keyword '{w}' duplicates name/subtitle")
    blob = " ".join(f.values()).casefold()
    for bad in FORBIDDEN:
        if bad in blob:
            errs.append(f"forbidden phrase '{bad}'")
    if "free" in f.get("name", "").casefold() or "free" in f.get("subtitle", "").casefold():
        errs.append("'free' in name/subtitle")
    desc = f.get("description", "").casefold()
    for req in REQUIRED_IN_DESCRIPTION:
        if req not in desc:
            errs.append(f"description missing '{req}'")
    for pat in REQUIRED_PRICE_PATTERNS:
        if not re.search(pat, desc):
            errs.append(f"description missing price /{pat}/")
    return errs


def verify_iap_localizations() -> bool:
    data = json.loads((HERE / "appstore_iap_localizations.json").read_text(encoding="utf-8"))
    ok = True
    if sorted(data["locales"]) != sorted(LOCALES):
        print("IAP localizations: locale set mismatch")
        ok = False
    for loc, row in data["locales"].items():
        for key, value in row.items():
            limit = 45 if key == "description" else 30
            if len(value) > limit:
                print(f"IAP {loc}.{key}: {len(value)}>{limit}")
                ok = False
    print("IAP localizations OK" if ok else "IAP localizations FAIL")
    return ok


def main() -> int:
    result = {"schemaVersion": "1.0.0", "app": "Opennote", "bundleId": "com.opennote.app",
              "primaryLocale": "en-US", "urls": URLS, "locales": {}}
    failed = False
    print(f"{'locale':8} {'name':>5} {'sub':>5} {'promo':>6} {'kw':>4} {'desc':>5} {'new':>5}  status")
    for loc in LOCALES:
        path = HERE / f"{loc}.txt"
        if not path.exists():
            print(f"{loc:8} MISSING FILE")
            failed = True
            continue
        f = parse(path)
        errs = check(loc, f)
        failed |= bool(errs)
        lens = [len(f.get(k, "")) for k in LIMITS]
        print(f"{loc:8} {lens[0]:>5} {lens[1]:>5} {lens[2]:>6} {lens[3]:>4} {lens[4]:>5} {lens[5]:>5}  "
              f"{'OK' if not errs else 'FAIL: ' + '; '.join(errs)}")
        result["locales"][loc] = {"appStoreConnectLocale": ASC_CODES[loc], **f,
                                  "characterCounts": dict(zip(LIMITS, lens))}
    (HERE / "appstore_metadata_10_locales.json").write_text(
        json.dumps(result, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    failed |= not verify_iap_localizations()
    print("ALL PASS" if not failed else "VIOLATIONS FOUND")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
