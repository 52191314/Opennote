# Google Play Store IAP & Monetization Setup Checklist

Opennote's Android codebase is wired end-to-end with **Google Play Billing Library `8.0.0`** via `PlayBillingManager.kt` on MethodChannel `com.opennote.app/monetization`.

Before releasing to Google Play, complete the console-side product configuration below so the live Play Billing catalog matches the app's canonical IDs.

---

## 1. Upload an AAB Containing `com.android.vending.BILLING`

Google Play Console unlocks the **Monetize -> Products** screens only after at least one signed `.aab` containing the `BILLING` permission is uploaded to **Internal Testing** or **Closed Testing**.

- Package ID (`applicationId`): `com.woaiyj1314.opennote`
- Permission declared: `com.android.vending.BILLING` (`android/app/src/main/AndroidManifest.xml`)
- Billing SDK: `com.android.billingclient:billing-ktx:8.0.0` (`android/app/build.gradle.kts`)

---

## 2. Create Subscriptions in Google Play Console

Navigate to **Monetize -> Products -> Subscriptions** and create **one unified subscription**:

- **Subscription Product ID:** `opennote_pro`
- **Name:** `Opennote Pro`

Create these **3 Base Plans** under `opennote_pro` (and click **Activate** on every base plan and offer):

| Opennote Canonical SKU | Base Plan ID | Billing Period | Default Price (USD) | Offer ID (7-Day Free Trial) | Eligibility |
| :--- | :--- | :--- | :---: | :--- | :--- |
| `com.opennote.pro.annual` | `pro-annual` | 1 Year (Auto-renewing) | `$9.99` | `pro-annual-7d-trial` (`P7D` Free) | New customer acquisition |
| `com.opennote.pro.monthly` | `pro-monthly` | 1 Month (Auto-renewing) | `$1.69` | *(none)* | — |
| `com.opennote.pro.student.annual` | `pro-student-annual` | 1 Year (Auto-renewing) | `$4.99` | `pro-student-7d-trial` (`P7D` Free) | New customer acquisition |

> **Alternative Configuration Supported:** If you prefer separate standalone subscriptions instead of base plans, `PlayBillingManager.kt` also automatically falls back to standalone subscription IDs `com.opennote.pro.annual`, `com.opennote.pro.monthly`, and `com.opennote.pro.student.annual`.

---

## 3. Create One-Time Lifetime Product (Non-Consumable IAP)

Navigate to **Monetize -> Products -> One-time products** (In-app products) and create:

- **Product ID:** `com.opennote.pro.lifetime`
- **Name:** `Opennote Pro Lifetime`
- **Description:** `One-time purchase that permanently unlocks all Opennote Pro templates, Infinite Canvas, layers, precision drafting tools, and vector SVG export.`
- **Default Price:** `$23.99`
- **Status:** **Active**

---

## 4. Configure License Testers & Sandbox Verification

1. In Play Console, go to **Setup -> License testing** and add your Google test account(s).
2. Set **License response** to `RESPOND_NORMALLY`.
3. Install the signed build from the **Internal Testing** opt-in link on a physical Android device with Play Services.
4. Verify all 6 test scenarios using Play's test payment cards:
   - **Localized Prices:** Open Paywall -> confirm local currency price from Play Console replaces USD fallback.
   - **Test card, always approves:** Purchase `pro-annual` -> verify 7-day trial activates, `PRO` badges disappear live across Home & Editor, and subscription auto-acknowledges (no refund after 5 min test renewal).
   - **User cancellation:** Back out of Play checkout sheet -> verify paywall returns cleanly to idle with no error banner.
   - **Test card, slow approval (Pending):** Verify pending notice displays without prematurely unlocking Pro, then Pro unlocks automatically upon approval / app resume.
   - **Restore Purchases:** Clear app storage or reinstall -> tap **Settings -> Restore Purchases** -> verify Pro entitlement restores.
   - **Manage Subscriptions:** Tap active Pro banner / Settings card -> verify Play Store subscription screen opens for `com.woaiyj1314.opennote`.

---

## 5. Play Store Policy & Data Safety Declarations

- **Privacy Policy URL:** `https://52191314.github.io/Opennote/privacy-policy.html` *(live HTTP 200; push updated `docs/privacy-policy.html` so Play Billing disclosures match)*
- **Terms of Use URL:** `https://52191314.github.io/Opennote/terms.html` *(currently returns HTTP 404 until `docs/terms.html` is pushed to GitHub Pages — deploy before final Play Console submission)*
- **Data Safety Form:**
  - **App activity / Analytics (PII-free):** Declared for **Firebase Analytics** (exported to Opennote's private BigQuery dataset) capturing pseudonymous app lifecycle, onboarding, and paywall/purchase funnel events (plus `build_code` version property). Zero note content, handwriting, filenames, names, or emails are collected.
  - **Advertising ID:** Select **No** (`com.google.android.gms.permission.AD_ID`, `ACCESS_ADSERVICES_ATTRIBUTION`, and `ACCESS_ADSERVICES_AD_ID` are explicitly stripped via `tools:node="remove"` in `AndroidManifest.xml`).
  - **Purchase history:** Declared for Google Play Billing (`com.android.billingclient:billing-ktx:8.0.0`), processed by Google Play to verify/restore Opennote Pro entitlements.
  - **Diagnostics / Crash logs:** Optional & **disabled by default** (opt-in Sentry crash reporting only when user consents in Settings).
  - **Cloud Sync (optional):** User-configured Nextcloud / WebDAV server with client-side AES encryption; zero Opennote developer note servers.
  - **Ads / Third-party sharing:** Zero ads, zero third-party ad SDKs, zero data selling.
- **Merchant / Payments Profile:** Ensure your Google Play Payments profile and tax/bank verification are completed before activating paid products.

---

## 6. Local Verification & Google Play Developer API Sync

Use `scripts/play_console_sync.py` to validate catalog/metadata parity offline and automate Play Console setup once a service account JSON is provisioned:

```bash
# 1. Verify Dart/Kotlin/JSON SKU parity + metadata/ limits + live policy URLs
python scripts/play_console_sync.py --verify-local --check-urls

# 2. Preview Play Developer API v3 payloads without credentials
python scripts/play_console_sync.py --sync-catalog --dry-run

# 3. Sync subscriptions/offers/lifetime IAP and upload AAB (requires service account JSON)
# pip install google-api-python-client google-auth
python scripts/play_console_sync.py --service-account path/to/play-sa.json --sync-catalog --upload-aab build/app/outputs/bundle/release/Opennote-release.aab --track internal --release-status draft
```

> **CI Note:** `.github/workflows/android.yml` currently references `packageName: com.adilhanney.saber` and expects a `PLAY_STORE_JSON` repository secret (not yet configured). Update that workflow's `packageName` to `com.woaiyj1314.opennote` and add `PLAY_STORE_JSON` before relying on tag-triggered CI uploads.
