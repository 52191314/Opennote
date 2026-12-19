# Opennote — App Store Connect Listing Pack (10 locales)

Ready-to-paste metadata for App Store Connect. Bundle ID: `com.opennote.app`.

| File | Purpose |
| :--- | :--- |
| `<locale>.txt` | Human-readable, paste-ready fields (`NAME`, `SUBTITLE`, `PROMOTIONAL_TEXT`, `KEYWORDS`, `DESCRIPTION`, `WHATS_NEW`) |
| `appstore_metadata_10_locales.json` | Structured export of the same data plus character counts (generated) |
| `appstore_iap_localizations.json` | Localized subscription / IAP display names (<=30) and descriptions (<=45) |
| `build_and_verify_metadata.py` | Rebuilds the JSON and fails if any Apple limit or policy rule is violated |

## Locales

| Pack ID | App Store Connect locale | Name | Subtitle |
| :--- | :--- | :--- | :--- |
| `en-US` | English (U.S.) — primary | Opennote: Handwriting Notes | PDF, Pencil & Infinite Canvas |
| `ja` | Japanese | Opennote：手書きノート | PDF注釈・無限キャンバス |
| `zh-Hans` | Chinese (Simplified) | Opennote：手写笔记 | PDF批注与无限画布 |
| `zh-Hant` | Chinese (Traditional) | Opennote：手寫筆記 | PDF註記與無限畫布 |
| `de` | German (`de-DE`) | Opennote: Handschrift-Notizen | PDF, Pencil & Endlos-Canvas |
| `fr` | French (`fr-FR`) | Opennote : Notes manuscrites | PDF, Pencil et toile infinie |
| `es-ES` | Spanish (Spain) | Opennote: Notas a mano | PDF, Pencil y lienzo infinito |
| `ko` | Korean | Opennote: 손글씨 노트 | PDF 필기와 무한 캔버스 |
| `vi` | Vietnamese | Opennote: Ghi chú viết tay | Chú thích PDF, canvas vô hạn |
| `ar` | Arabic (`ar-SA`) | Opennote: ملاحظات بخط اليد | تعليق على PDF ولوحة لا نهائية |

## Apple limits enforced by the script

Name <= 30, Subtitle <= 30, Promotional Text <= 170, Keywords <= 100 characters and <= 100 UTF-8 bytes (App Store Connect documents a byte cap; comma-separated, no spaces after commas, no duplicates, no word already in Name/Subtitle), Description <= 4000, What's New <= 4000. It also rejects `Android`, `Google Play`, `Play Store`, `Saber`, `#1`, competitor names, and "free" in Name/Subtitle, and requires Apple Pencil, Study Tape, ProMotion, iCloud, all four prices, the 24-hour auto-renew sentence, and Terms / EULA / Privacy links in every description.

```
python docs/aso/appstore/build_and_verify_metadata.py
```

## Shared fields (all locales)

| Field | Value |
| :--- | :--- |
| Support URL / Marketing URL | https://52191314.github.io/Opennote/ |
| Privacy Policy URL | https://52191314.github.io/Opennote/privacy-policy.html |
| Terms of Use (custom EULA) URL | https://52191314.github.io/Opennote/terms.html (or keep Apple Standard EULA) |
| Primary / Secondary category | Productivity / Education |
| Age rating | 4+ (no objectionable content, no unrestricted web access) |
| Copyright | 2026 Opennote Project |

## Notes

- Prices in descriptions follow `docs/monetization/iap_product_catalog.json` (Annual $9.99, Monthly $1.69, Student Annual $4.99, Lifetime $23.99, 7-day trial on Annual and Student Annual). If the catalog changes, update the `*.txt` files and re-run the script; `PRICE` patterns in the script must be updated as well.
- Descriptions use USD figures with "may vary by region and taxes". App Store Connect shows the localized storefront price on the purchase sheet, which is the legal source of truth.
- Keywords never repeat words from Name/Subtitle because Apple indexes the union. Brand names of other apps are never used.
- Screenshots: see `docs/aso/appstore_screenshot_storyboard.md` (rendered assets in `docs/aso/appstore/screenshots/`). IAP setup, Xcode capabilities (`iCloud` + `In-App Purchase`), and Review Notes: see `docs/monetization/APP_STORE_IAP_CHECKLIST.md`. Editorial nomination & launch kit: see `docs/aso/APPLE_LAUNCH_PLAYBOOK.md`.
