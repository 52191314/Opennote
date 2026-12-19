#!/usr/bin/env python3
"""Google Play Console verification, metadata audit, and Android Publisher API v3 sync.

Supports:
  1. Offline verification (--verify-local):
     - Cross-checks `docs/monetization/iap_product_catalog.json` against
       `lib/data/monetization/subscription_plan.dart` and
       `android/app/src/main/kotlin/com/woaiyj1314/opennote/PlayBillingManager.kt`.
     - Validates `metadata/<locale>/` store listings against Play Console limits
       (title <= 30, short_description <= 80, full_description <= 4000,
       changelog <= 500, icon 512x512, featureGraphic 1024x500, screenshot count).
     - Optionally verifies live Privacy Policy & Terms URLs (--check-urls).
  2. Live Android Publisher API v3 automation (requires a Play Console service
     account JSON and `google-api-python-client` + `google-auth`):
     - --sync-catalog: creates/patches `opennote_pro` subscription, base plans,
       free-trial offers, and `com.opennote.pro.lifetime` one-time product.
     - --upload-aab <path>: uploads a signed release `.aab`, updates track
       (`internal` by default), and optionally updates store listings (--sync-listings).

🤖 Generated wholely or partially with Gemini 4 Neon (High); Google Antigravity
"""

from __future__ import annotations

import argparse
import json
import os
import re
import sys
import urllib.error
import urllib.request
from pathlib import Path
from typing import Any

REPO_ROOT = Path(__file__).resolve().parents[1]
PACKAGE_NAME = "com.woaiyj1314.opennote"
CATALOG_PATH = REPO_ROOT / "docs" / "monetization" / "iap_product_catalog.json"
DART_PLANS_PATH = REPO_ROOT / "lib" / "data" / "monetization" / "subscription_plan.dart"
KOTLIN_BILLING_PATH = (
    REPO_ROOT
    / "android"
    / "app"
    / "src"
    / "main"
    / "kotlin"
    / "com"
    / "woaiyj1314"
    / "opennote"
    / "PlayBillingManager.kt"
)
VERSION_DART_PATH = REPO_ROOT / "lib" / "data" / "version.dart"
METADATA_DIR = REPO_ROOT / "metadata"

POLICY_URLS = {
    "privacy_policy": "https://52191314.github.io/Opennote/privacy-policy.html",
    "terms_of_use": "https://52191314.github.io/Opennote/terms.html",
}

PLAY_LIMITS = {
    "title.txt": 30,
    "short_description.txt": 80,
    "full_description.txt": 4000,
}

# Mapping from repository metadata/<dir> to Play Console BCP-47 listing language codes.
PLAY_LOCALE_MAP = {
    "cs": "cs-CZ",
    "de": "de-DE",
    "en-US": "en-US",
    "es": "es-ES",
    "fr": "fr-FR",
    "he": "iw-IL",
    "it": "it-IT",
    "ja": "ja-JP",
    "nl": "nl-NL",
    "nl-NL": "nl-NL",
    "pl": "pl-PL",
    "pt-BR": "pt-BR",
    "ru": "ru-RU",
    "uk": "uk",
    "vi": "vi",
    "zh-Hans-CN": "zh-CN",
    "zh-Hant-TW": "zh-TW",
}


def read_build_number() -> int | None:
    """Extracts `buildNumber` from `lib/data/version.dart`."""
    if not VERSION_DART_PATH.exists():
        return None
    text = VERSION_DART_PATH.read_text(encoding="utf-8")
    match = re.search(r"const\s+buildNumber\s*=\s*(\d+)\s*;", text)
    return int(match.group(1)) if match else None


def verify_catalog_consistency() -> tuple[list[str], list[str]]:
    """Verifies SKUs, base plans, offers, and channel contract across docs, Dart, and Kotlin."""
    errors: list[str] = []
    warnings: list[str] = []

    if not CATALOG_PATH.exists():
        return [f"Missing catalog file: {CATALOG_PATH}"], warnings

    catalog = json.loads(CATALOG_PATH.read_text(encoding="utf-8"))
    dart_text = DART_PLANS_PATH.read_text(encoding="utf-8") if DART_PLANS_PATH.exists() else ""
    kotlin_text = (
        KOTLIN_BILLING_PATH.read_text(encoding="utf-8") if KOTLIN_BILLING_PATH.exists() else ""
    )

    if not dart_text:
        errors.append(f"Missing Dart catalog file: {DART_PLANS_PATH}")
    if not kotlin_text:
        errors.append(f"Missing Kotlin billing manager: {KOTLIN_BILLING_PATH}")
    if errors:
        return errors, warnings

    channel = catalog.get("nativeMethodChannel", {})
    channel_name = channel.get("channelName")
    if channel_name and channel_name not in kotlin_text:
        errors.append(f"MethodChannel '{channel_name}' missing from PlayBillingManager.kt")
    for method in channel.get("methods", []):
        if f'"{method}"' not in kotlin_text:
            errors.append(f"MethodChannel method '{method}' missing from PlayBillingManager.kt")

    sub_group = catalog.get("subscriptionGroup", {})
    play_sub_id = sub_group.get("googlePlaySubscriptionId")
    if play_sub_id and f'"{play_sub_id}"' not in kotlin_text:
        errors.append(f"Unified subscriptionId '{play_sub_id}' missing from PlayBillingManager.kt")

    for product in catalog.get("products", []):
        sku = product["skuId"]
        if sku not in dart_text:
            errors.append(f"SKU '{sku}' missing from subscription_plan.dart")
        if sku not in kotlin_text:
            errors.append(f"SKU '{sku}' missing from PlayBillingManager.kt")

        gp = product.get("googlePlayConsole", {})
        if product["type"] == "auto_renewable_subscription":
            base_plan_id = gp.get("basePlanId")
            offer_id = gp.get("offerId")
            if base_plan_id and f'"{base_plan_id}"' not in kotlin_text:
                errors.append(
                    f"Base plan ID '{base_plan_id}' for '{sku}' missing from PlayBillingManager.kt"
                )
            if offer_id and f'"{offer_id}"' not in kotlin_text:
                errors.append(
                    f"Offer ID '{offer_id}' for '{sku}' missing from PlayBillingManager.kt"
                )
        elif product["type"] == "non_consumable_iap":
            gp_product_id = gp.get("productId")
            if gp_product_id and gp_product_id not in kotlin_text:
                errors.append(
                    f"Lifetime productId '{gp_product_id}' missing from PlayBillingManager.kt"
                )

    return errors, warnings


def verify_metadata(build_number: int | None) -> tuple[list[str], list[str]]:
    """Validates `metadata/` text lengths, changelogs, and graphic dimensions."""
    errors: list[str] = []
    warnings: list[str] = []

    if not METADATA_DIR.exists():
        return [f"Missing metadata directory: {METADATA_DIR}"], warnings

    for locale_dir in sorted(p for p in METADATA_DIR.iterdir() if p.is_dir()):
        locale = locale_dir.name
        has_listing = (locale_dir / "title.txt").exists()
        if not has_listing:
            continue

        for filename, max_chars in PLAY_LIMITS.items():
            path = locale_dir / filename
            if not path.exists():
                errors.append(f"{locale}: missing {filename}")
                continue
            content = path.read_text(encoding="utf-8").strip()
            if not content:
                errors.append(f"{locale}: empty {filename}")
            elif len(content) > max_chars:
                errors.append(
                    f"{locale}: {filename} exceeds Play Store limit ({len(content)}/{max_chars})"
                )

        if build_number is not None:
            changelog_path = locale_dir / "changelogs" / f"{build_number}.txt"
            if not changelog_path.exists():
                errors.append(
                    f"{locale}: missing changelogs/{build_number}.txt for buildNumber={build_number}"
                )
            else:
                notes = changelog_path.read_text(encoding="utf-8").strip()
                if len(notes) > 500:
                    errors.append(
                        f"{locale}: changelogs/{build_number}.txt exceeds 500 chars ({len(notes)}/500)"
                    )

        phone_dir = locale_dir / "images" / "phoneScreenshots"
        if phone_dir.exists():
            pngs = sorted(phone_dir.glob("*.png"))
            if len(pngs) > 8:
                warnings.append(
                    f"{locale}: phoneScreenshots has {len(pngs)} PNGs (Play Console max is 8 per form factor)"
                )

    try:
        from PIL import Image

        en_images = METADATA_DIR / "en-US" / "images"
        expected_dims = {
            en_images / "icon.png": (512, 512),
            en_images / "featureGraphic.png": (1024, 500),
        }
        for img_path, expected_size in expected_dims.items():
            if not img_path.exists():
                errors.append(f"Missing graphic: {img_path.relative_to(REPO_ROOT)}")
                continue
            with Image.open(img_path) as img:
                if img.size != expected_size:
                    errors.append(
                        f"{img_path.relative_to(REPO_ROOT)} size {img.size} != expected {expected_size}"
                    )
    except ImportError:
        warnings.append("Pillow not installed; skipped PNG dimension checks.")

    return errors, warnings


def check_live_urls() -> tuple[list[str], list[str]]:
    """Verifies HTTP reachability of Privacy Policy and Terms of Use URLs."""
    errors: list[str] = []
    warnings: list[str] = []
    for label, url in POLICY_URLS.items():
        req = urllib.request.Request(url, method="HEAD", headers={"User-Agent": "Opennote-CI/1.0"})
        try:
            with urllib.request.urlopen(req, timeout=10) as resp:
                if resp.status >= 400:
                    errors.append(f"{label} URL returned HTTP {resp.status}: {url}")
        except urllib.error.HTTPError as exc:
            errors.append(f"{label} URL returned HTTP {exc.code}: {url}")
        except urllib.error.URLError as exc:
            warnings.append(f"Could not reach {label} URL ({exc.reason}): {url}")
    return errors, warnings


def build_subscription_payload(catalog: dict[str, Any]) -> dict[str, Any]:
    """Builds the Android Publisher API v3 `Subscription` resource for `opennote_pro`."""
    sub_id = catalog["subscriptionGroup"]["googlePlaySubscriptionId"]
    base_plans: list[dict[str, Any]] = []
    offers_by_base_plan: dict[str, dict[str, Any]] = {}

    for product in catalog["products"]:
        if product["type"] != "auto_renewable_subscription":
            continue
        gp = product["googlePlayConsole"]
        base_plan_id = gp["basePlanId"]
        units = int(product["priceUsd"])
        nanos = int(round((product["priceUsd"] - units) * 1_000_000_000))
        usd_money = {"currencyCode": "USD", "units": str(units), "nanos": nanos}
        eur_money = {"currencyCode": "EUR", "units": str(units), "nanos": nanos}

        base_plans.append(
            {
                "basePlanId": base_plan_id,
                "autoRenewingBasePlanType": {
                    "billingPeriodDuration": product["billingPeriod"],
                    "gracePeriodDuration": f"P{catalog['subscriptionGroup'].get('gracePeriodDays', 16)}D",
                    "resubscribeState": (
                        "RESUBSCRIBE_STATE_ACTIVE"
                        if gp.get("resubscribeEnabled", True)
                        else "RESUBSCRIBE_STATE_INACTIVE"
                    ),
                    "prorationMode": "SUBSCRIPTION_PRORATION_MODE_CHARGE_ON_NEXT_BILLING_DATE",
                },
                "otherRegionsConfig": {
                    "usdPrice": usd_money,
                    "eurPrice": eur_money,
                    "newSubscriberAvailability": True,
                },
            }
        )

        intro = product.get("introductoryOffer")
        offer_id = gp.get("offerId")
        if intro and offer_id:
            offers_by_base_plan[base_plan_id] = {
                "packageName": PACKAGE_NAME,
                "productId": sub_id,
                "basePlanId": base_plan_id,
                "offerId": offer_id,
                "targeting": {"acquisitionRule": {"scope": {"thisSubscription": {}}}},
                "phases": [
                    {
                        "duration": intro["durationIso8601"],
                        "recurrenceCount": 1,
                        "free": {},
                    }
                ],
                "otherRegionsConfig": {"otherRegionsPrices": {}},
            }

    return {
        "subscription": {
            "packageName": PACKAGE_NAME,
            "productId": sub_id,
            "listings": [
                {
                    "languageCode": "en-US",
                    "title": "Opennote Pro",
                    "benefits": [
                        "Unlimited notebooks and nested folders",
                        "Infinite Canvas & Precision Drafting Pack",
                        "Study Tape active recall & vector SVG export",
                        "Zero-knowledge encrypted cloud sync",
                    ],
                }
            ],
            "basePlans": base_plans,
        },
        "offers": offers_by_base_plan,
    }


def build_lifetime_inapp_payload(catalog: dict[str, Any]) -> dict[str, Any]:
    """Builds the Android Publisher API v3 `InAppProduct` resource for Lifetime Pro."""
    lifetime = next(
        p for p in catalog["products"] if p["type"] == "non_consumable_iap"
    )
    price_micros = str(int(round(lifetime["priceUsd"] * 1_000_000)))
    return {
        "packageName": PACKAGE_NAME,
        "sku": lifetime["googlePlayConsole"]["productId"],
        "status": "active",
        "purchaseType": "managedUser",
        "defaultLanguage": "en-US",
        "defaultPrice": {
            "priceMicros": price_micros,
            "currency": "USD",
        },
        "listings": {
            "en-US": {
                "title": "Opennote Pro Lifetime",
                "description": (
                    "One-time purchase that permanently unlocks all Opennote Pro templates, "
                    "Infinite Canvas, precision drafting tools, Study Tape, and vector SVG export."
                ),
            }
        },
    }


def get_publisher_service(service_account_path: str | None) -> Any:
    """Initializes the authenticated Google Play Android Publisher v3 service."""
    sa_path = service_account_path or os.environ.get("GOOGLE_APPLICATION_CREDENTIALS")
    if not sa_path or not Path(sa_path).exists():
        raise RuntimeError(
            "Google Play service account JSON not found. Pass --service-account <path> "
            "or set GOOGLE_APPLICATION_CREDENTIALS."
        )
    try:
        from google.oauth2 import service_account
        from googleapiclient.discovery import build
    except ImportError as exc:
        raise RuntimeError(
            "Missing Google API libraries. Install with: "
            "pip install google-api-python-client google-auth"
        ) from exc

    creds = service_account.Credentials.from_service_account_file(
        sa_path,
        scopes=["https://www.googleapis.com/auth/androidpublisher"],
    )
    return build("androidpublisher", "v3", credentials=creds, cache_discovery=False)


def sync_catalog_live(service: Any, catalog: dict[str, Any]) -> None:
    """Creates/updates the Play Console subscription, base plans, offers, and lifetime IAP."""
    from googleapiclient.errors import HttpError

    sub_bundle = build_subscription_payload(catalog)
    sub_body = sub_bundle["subscription"]
    sub_id = sub_body["productId"]

    subs_api = service.monetization().subscriptions()
    try:
        subs_api.get(packageName=PACKAGE_NAME, productId=sub_id).execute()
        subs_api.patch(
            packageName=PACKAGE_NAME,
            productId=sub_id,
            body=sub_body,
            updateMask="listings,basePlans",
            regionsVersion_version="2022/02",
        ).execute()
        print(f"Patched subscription: {sub_id}")
    except HttpError as err:
        if err.resp.status != 404:
            raise
        subs_api.create(
            packageName=PACKAGE_NAME,
            productId=sub_id,
            body=sub_body,
            regionsVersion_version="2022/02",
        ).execute()
        print(f"Created subscription: {sub_id}")

    base_plans_api = subs_api.basePlans()
    offers_api = base_plans_api.offers()
    for bp in sub_body["basePlans"]:
        bp_id = bp["basePlanId"]
        base_plans_api.activate(
            packageName=PACKAGE_NAME,
            productId=sub_id,
            basePlanId=bp_id,
            body={},
        ).execute()
        print(f"Activated base plan: {bp_id}")

        offer_body = sub_bundle["offers"].get(bp_id)
        if not offer_body:
            continue
        offer_id = offer_body["offerId"]
        try:
            offers_api.get(
                packageName=PACKAGE_NAME,
                productId=sub_id,
                basePlanId=bp_id,
                offerId=offer_id,
            ).execute()
            offers_api.patch(
                packageName=PACKAGE_NAME,
                productId=sub_id,
                basePlanId=bp_id,
                offerId=offer_id,
                body=offer_body,
                updateMask="phases,targeting",
                regionsVersion_version="2022/02",
            ).execute()
            print(f"Patched offer: {offer_id}")
        except HttpError as err:
            if err.resp.status != 404:
                raise
            offers_api.create(
                packageName=PACKAGE_NAME,
                productId=sub_id,
                basePlanId=bp_id,
                offerId=offer_id,
                body=offer_body,
                regionsVersion_version="2022/02",
            ).execute()
            print(f"Created offer: {offer_id}")
        offers_api.activate(
            packageName=PACKAGE_NAME,
            productId=sub_id,
            basePlanId=bp_id,
            offerId=offer_id,
            body={},
        ).execute()
        print(f"Activated offer: {offer_id}")

    inapp_body = build_lifetime_inapp_payload(catalog)
    sku = inapp_body["sku"]
    inapp_api = service.inappproducts()
    try:
        inapp_api.get(packageName=PACKAGE_NAME, sku=sku).execute()
        inapp_api.update(
            packageName=PACKAGE_NAME,
            sku=sku,
            body=inapp_body,
            autoConvertMissingPrices=True,
        ).execute()
        print(f"Updated lifetime IAP: {sku}")
    except HttpError as err:
        if err.resp.status != 404:
            raise
        inapp_api.insert(
            packageName=PACKAGE_NAME,
            body=inapp_body,
            autoConvertMissingPrices=True,
        ).execute()
        print(f"Inserted lifetime IAP: {sku}")


def upload_aab_live(
    service: Any,
    aab_path: Path,
    track: str,
    release_status: str,
    sync_listings: bool,
) -> None:
    """Uploads a signed `.aab` bundle and optionally syncs localized Play Store listings."""
    from googleapiclient.http import MediaFileUpload

    if not aab_path.exists():
        raise FileNotFoundError(f"AAB not found: {aab_path}")

    edits = service.edits()
    edit = edits.insert(packageName=PACKAGE_NAME, body={}).execute()
    edit_id = edit["id"]

    media = MediaFileUpload(str(aab_path), mimetype="application/octet-stream", resumable=True)
    bundle = edits.bundles().upload(
        packageName=PACKAGE_NAME,
        editId=edit_id,
        media_body=media,
    ).execute()
    version_code = bundle["versionCode"]
    print(f"Uploaded AAB versionCode={version_code} (editId={edit_id})")

    release_notes = []
    for repo_locale, play_locale in PLAY_LOCALE_MAP.items():
        if repo_locale == "nl":
            continue
        notes_file = METADATA_DIR / repo_locale / "changelogs" / f"{version_code}.txt"
        if notes_file.exists():
            release_notes.append(
                {
                    "language": play_locale,
                    "text": notes_file.read_text(encoding="utf-8").strip()[:500],
                }
            )

    edits.tracks().update(
        packageName=PACKAGE_NAME,
        editId=edit_id,
        track=track,
        body={
            "track": track,
            "releases": [
                {
                    "versionCodes": [str(version_code)],
                    "status": release_status,
                    "releaseNotes": release_notes,
                }
            ],
        },
    ).execute()
    print(f"Updated track '{track}' ({release_status}) with {len(release_notes)} release notes")

    if sync_listings:
        for repo_locale, play_locale in PLAY_LOCALE_MAP.items():
            if repo_locale == "nl":
                continue
            locale_dir = METADATA_DIR / repo_locale
            if not (locale_dir / "title.txt").exists():
                continue
            edits.listings().update(
                packageName=PACKAGE_NAME,
                editId=edit_id,
                language=play_locale,
                body={
                    "title": (locale_dir / "title.txt").read_text(encoding="utf-8").strip(),
                    "shortDescription": (locale_dir / "short_description.txt")
                    .read_text(encoding="utf-8")
                    .strip(),
                    "fullDescription": (locale_dir / "full_description.txt")
                    .read_text(encoding="utf-8")
                    .strip(),
                },
            ).execute()
        print("Synced localized store listings into edit")

    edits.commit(packageName=PACKAGE_NAME, editId=edit_id).execute()
    print(f"Committed Play Console edit {edit_id}")


def parse_args(argv: list[str]) -> argparse.Namespace:
    """Parses CLI arguments."""
    parser = argparse.ArgumentParser(
        description="Verify and sync Opennote Play Store metadata, IAP catalog, and AAB releases."
    )
    parser.add_argument(
        "--verify-local",
        action="store_true",
        help="Verify catalog parity across Dart/Kotlin/JSON and validate metadata/ limits.",
    )
    parser.add_argument(
        "--check-urls",
        action="store_true",
        help="Check HTTP reachability of Privacy Policy and Terms of Use URLs.",
    )
    parser.add_argument(
        "--sync-catalog",
        action="store_true",
        help="Create/update opennote_pro subscription, base plans, offers, and lifetime IAP.",
    )
    parser.add_argument(
        "--upload-aab",
        type=Path,
        default=None,
        help="Path to signed release .aab to upload to Google Play Console.",
    )
    parser.add_argument(
        "--sync-listings",
        action="store_true",
        help="Also push localized title/short/full descriptions when uploading an AAB.",
    )
    parser.add_argument(
        "--track",
        default="internal",
        choices=["internal", "alpha", "beta", "production"],
        help="Release track for --upload-aab (default: internal).",
    )
    parser.add_argument(
        "--release-status",
        default="draft",
        choices=["draft", "completed", "halted", "inProgress"],
        help="Play Console release status (default: draft).",
    )
    parser.add_argument(
        "--service-account",
        default=None,
        help="Path to Google Play Console service account JSON (or set GOOGLE_APPLICATION_CREDENTIALS).",
    )
    parser.add_argument(
        "--dry-run",
        action="store_true",
        help="Print planned Play Console API payloads without authenticating or mutating.",
    )
    return parser.parse_args(argv)


def main(argv: list[str] | None = None) -> int:
    """CLI entrypoint."""
    args = parse_args(sys.argv[1:] if argv is None else argv)

    if not any([args.verify_local, args.check_urls, args.sync_catalog, args.upload_aab]):
        args.verify_local = True

    errors: list[str] = []
    warnings: list[str] = []
    build_number = read_build_number()

    if args.verify_local:
        cat_err, cat_warn = verify_catalog_consistency()
        meta_err, meta_warn = verify_metadata(build_number)
        errors.extend(cat_err + meta_err)
        warnings.extend(cat_warn + meta_warn)
        print(
            f"[verify-local] package={PACKAGE_NAME} buildNumber={build_number} "
            f"errors={len(errors)} warnings={len(warnings)}"
        )

    if args.check_urls:
        url_err, url_warn = check_live_urls()
        errors.extend(url_err)
        warnings.extend(url_warn)
        print(f"[check-urls] url_errors={len(url_err)} url_warnings={len(url_warn)}")

    for w in warnings:
        print(f"WARNING: {w}")
    for e in errors:
        print(f"ERROR: {e}", file=sys.stderr)

    if errors:
        return 1

    if args.sync_catalog or args.upload_aab:
        catalog = json.loads(CATALOG_PATH.read_text(encoding="utf-8"))
        if args.dry_run:
            if args.sync_catalog:
                print("[dry-run] Subscription payload:")
                print(json.dumps(build_subscription_payload(catalog), indent=2))
                print("[dry-run] Lifetime IAP payload:")
                print(json.dumps(build_lifetime_inapp_payload(catalog), indent=2))
            if args.upload_aab:
                print(
                    f"[dry-run] Would upload {args.upload_aab} to track={args.track} "
                    f"status={args.release_status} sync_listings={args.sync_listings}"
                )
            return 0

        try:
            service = get_publisher_service(args.service_account)
            if args.sync_catalog:
                sync_catalog_live(service, catalog)
            if args.upload_aab:
                upload_aab_live(
                    service,
                    args.upload_aab,
                    track=args.track,
                    release_status=args.release_status,
                    sync_listings=args.sync_listings,
                )
        except Exception as exc:
            print(f"PLAY CONSOLE SYNC ERROR: {exc}", file=sys.stderr)
            return 2

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
