# Apple App Store — IAP, Subscriptions & Review Checklist

Opennote's iOS app uses **StoreKit 2** (`ios/Runner/StoreKitManager.swift`) behind the Dart `StoreKitPurchaseGateway` on MethodChannel `com.opennote.app/storekit`. Complete the App Store Connect (ASC) configuration below so live products match the canonical IDs in `docs/monetization/iap_product_catalog.json` and `ios/Runner/OpennoteProducts.storekit`.

- **App Bundle ID:** `com.opennote.app`
- **Entitlement:** `opennote_pro` (unlocked by any active Pro subscription or the Lifetime purchase)
- **Sibling doc:** `docs/monetization/PLAY_STORE_IAP_CHECKLIST.md` (same SKUs, same prices)

---

## 1. Canonical Products (must match 100%)

| Reference Name | Product ID | Type | Duration | USD Price | Intro Offer | Group Level | Family Sharing |
| :--- | :--- | :--- | :--- | :---: | :--- | :---: | :---: |
| Opennote Pro Annual | `com.opennote.pro.annual` | Auto-Renewable Subscription | 1 Year | `$9.99` | Free trial, **1 Week** (7 days), new subscribers | 1 | On |
| Opennote Pro Student Annual | `com.opennote.pro.student.annual` | Auto-Renewable Subscription | 1 Year | `$4.99` | Free trial, **1 Week** (7 days), new subscribers | 2 | Off |
| Opennote Pro Monthly | `com.opennote.pro.monthly` | Auto-Renewable Subscription | 1 Month | `$1.69` | none | 3 | On |
| Opennote Pro Lifetime | `com.opennote.pro.lifetime` | Non-Consumable | one-time | `$23.99` | none | n/a | On |

> [!NOTE]
> `ios/Runner/OpennoteProducts.storekit` and `docs/monetization/iap_product_catalog.json` match 100% on SKUs and USD prices (`$9.99`, `$1.69`, `$4.99`, `$23.99`). Re-verify anytime with `python -c "import json;d=json.load(open('ios/Runner/OpennoteProducts.storekit'));print([(p['productID'],p['displayPrice']) for p in d.get('products',[])]+[(p['productID'],p['displayPrice']) for g in d.get('subscriptionGroups',[]) for p in g['subscriptions']])"`.

> [!NOTE]
> Apple only offers specific US price points. If `$1.69` or `$23.99` is not selectable in ASC, pick the nearest point, then update `iap_product_catalog.json`, `OpennoteProducts.storekit`, the Play Console prices, and the four price patterns in `docs/aso/appstore/build_and_verify_metadata.py` / description text so every surface agrees.

---

## 2. Step-by-Step App Store Connect Setup

### 2.1 Prerequisites
1. Agreements, Tax, and Banking: accept the **Paid Applications Agreement**, add bank + tax info. IAPs stay "Missing Metadata" until this is Active.
2. Create the app record: Name `Opennote: Handwriting Notes`, Bundle ID `com.opennote.app`, primary language English (U.S.), SKU `opennote-ios`.
3. Upload at least one build (TestFlight) that includes the **In-App Purchase** and **iCloud** capabilities (below).

### 2.1.1 Xcode Signing & Capabilities (In-App Purchase + iCloud Drive)
1. **Apple Developer Portal** (`Certificates, Identifiers & Profiles`):
   - Under **Identifiers > iCloud Containers**, register `iCloud.com.opennote.app` (`Opennote iCloud Documents`).
   - Edit App ID `com.opennote.app`: enable **In-App Purchase** and **iCloud** (select **Include CloudKit support (requires Xcode 6)** / **Compatible with Xcode 5** as offered, and assign container **`iCloud.com.opennote.app`**).
   - Regenerate Development and Distribution provisioning profiles after updating capabilities.
2. **Xcode > Runner Target > Signing & Capabilities**:
   - Add **In-App Purchase**.
   - Add **iCloud** -> check **iCloud Documents** (`CloudDocuments`) -> check **`iCloud.com.opennote.app`** under Containers.
   - Confirm Build Settings (`Debug`, `Release`, `Profile`) specify `CODE_SIGN_ENTITLEMENTS = Runner/Runner.entitlements`, matching `ios/Runner/Runner.entitlements`:
     - `com.apple.developer.icloud-container-identifiers` = `["iCloud.com.opennote.app"]`
     - `com.apple.developer.icloud-services` = `["CloudDocuments"]`
     - `com.apple.developer.ubiquity-container-identifiers` = `["iCloud.com.opennote.app"]`

### 2.2 Subscription Group
1. App > **Monetization > Subscriptions > Create Subscription Group**.
2. **Reference Name:** `Opennote Pro` (matches `.storekit` group name; the local group id in the catalog is `com.opennote.pro.group`).
3. **Group Display Name / App Name Display Option:** `Opennote Pro` in every locale (brand name; see table in 2.5).

### 2.3 Auto-Renewable Subscriptions (repeat for Annual, Student Annual, Monthly)
1. In the group, **Create** a subscription with the exact **Product ID** from section 1 (Product IDs cannot be changed or reused after creation).
2. Set **Subscription Duration** (1 Year or 1 Month) and the **Group Ranking** (Annual = 1, Student Annual = 2, Monthly = 3). Higher rank means upgrade; lower rank means downgrade at next renewal.
3. **Subscription Prices:** set the US base price from section 1, let Apple auto-equalize other storefronts, and review the key markets (EUR, JPY, CNY, KRW, SAR).
4. **Family Sharing:** On for Annual and Monthly; Off for Student Annual. This cannot be turned off again once enabled.
5. **Localizations:** add all 10 locales from section 2.5.
6. **Review Information:** upload a screenshot of the in-app paywall showing price, period, trial length, and Restore Purchases; paste the matching Review Note from the catalog (`appStoreConnect.reviewNotes`).
7. **Availability:** All countries and regions (default).

### 2.4 Introductory Free Trial (Annual and Student Annual only)
1. Open the subscription > **Subscription Prices > Introductory Offers > Create**.
2. **Type:** Free. **Duration:** `1 Week` (equivalent to 7 days; StoreKit period `P1W`, catalog `P7D`).
3. **Start date:** immediately; **End date:** none. **Territories:** all.
4. **Eligibility:** new subscribers of the subscription group (Apple enforces once per Apple Account per group).
5. Verify the paywall/onboarding copy reads: "7-day free trial, then $9.99/year. Cancel anytime in Settings." and that the billing price is always visible next to the trial (Guideline 3.1.2).

> [!IMPORTANT]
> Opennote's catalog describes Student Annual as "verified students and educators". Apple provides no built-in student verification. Describe it in-app as an annual plan "for students and educators" without implying Apple-verified status, or distribute it via offer codes. Reviewers may ask how eligibility is determined; the answer below is "honor-system, same entitlements".

### 2.5 Lifetime Non-Consumable
1. Monetization > **In-App Purchases > Create > Non-Consumable**.
2. **Reference Name:** `Opennote Pro Lifetime`. **Product ID:** `com.opennote.pro.lifetime`.
3. **Price:** `$23.99` base. **Family Sharing:** On. **Availability:** all countries.
4. Add localizations (below) and a Review Screenshot of the paywall showing the Lifetime card.
5. Because it is non-consumable, **Restore Purchases** must re-grant it on a fresh install (verified via `Transaction.currentEntitlements`).

### 2.6 Localization Table (Display Name <= 30 chars, Description <= 45 chars)
Source of truth: `docs/aso/appstore/appstore_iap_localizations.json` (length-verified by `build_and_verify_metadata.py`). Group display name is `Opennote Pro` everywhere.

| Locale | Annual | Monthly | Student Annual | Lifetime | Description (all products) |
| :--- | :--- | :--- | :--- | :--- | :--- |
| en-US | Opennote Pro Annual | Opennote Pro Monthly | Opennote Pro Student Annual | Opennote Pro Lifetime | Unlock every Opennote Pro tool. |
| ja | Opennote Pro 年間 | Opennote Pro 月額 | Opennote Pro 学生年間 | Opennote Pro 買い切り | Opennote Proの全機能を解放します。 |
| zh-Hans | Opennote Pro 年度订阅 | Opennote Pro 月度订阅 | Opennote Pro 学生年度订阅 | Opennote Pro 终身版 | 解锁Opennote Pro的全部功能。 |
| zh-Hant | Opennote Pro 年度訂閱 | Opennote Pro 月度訂閱 | Opennote Pro 學生年度訂閱 | Opennote Pro 終身版 | 解鎖Opennote Pro的全部功能。 |
| de | Opennote Pro Jahresabo | Opennote Pro Monatsabo | Opennote Pro Studenten-Jahr | Opennote Pro Lifetime | Alle Opennote-Pro-Werkzeuge freischalten. |
| fr | Opennote Pro annuel | Opennote Pro mensuel | Opennote Pro étudiant annuel | Opennote Pro à vie | Débloquez tous les outils Opennote Pro. |
| es-ES | Opennote Pro anual | Opennote Pro mensual | Opennote Pro anual estudiantes | Opennote Pro de por vida | Desbloquea todas las funciones Pro. |
| ko | Opennote Pro 연간 | Opennote Pro 월간 | Opennote Pro 학생 연간 | Opennote Pro 평생 | Opennote Pro의 모든 기능을 이용하세요. |
| vi | Opennote Pro theo năm | Opennote Pro theo tháng | Opennote Pro sinh viên/năm | Opennote Pro trọn đời | Mở khóa mọi công cụ Opennote Pro. |
| ar | Opennote Pro السنوي | Opennote Pro الشهري | Opennote Pro للطلاب سنويًا | Opennote Pro مدى الحياة | افتح كل أدوات Opennote Pro. |

### 2.7 App Information Links
- **Privacy Policy URL:** https://52191314.github.io/Opennote/privacy-policy.html
- **License Agreement (EULA):** keep Apple's Standard EULA, or paste https://52191314.github.io/Opennote/terms.html as a custom EULA (the terms already state Apple EULA compatibility). Either way the full-description footer links to Terms, Apple Standard EULA, and Privacy Policy.
- **App Privacy:** complete using `docs/monetization/APP_PRIVACY_LABELS.md`.
- **Subscription management link** (optional): `https://apps.apple.com/account/subscriptions`.

### 2.8 Sandbox & TestFlight Testing
1. ASC > Users and Access > **Sandbox > Test Accounts**: create 2 sandbox Apple Accounts (one for purchase flow, one for restore on a second device).
2. On device: Settings > App Store > **Sandbox Account**, sign in with the tester. Do not use a real Apple Account for sandbox purchases.
3. Run the TestFlight build (or Xcode with the `OpennoteProducts.storekit` scheme option for local tests). Sandbox renewals are accelerated: 1 week = 3 minutes, 1 month = 5 minutes, 1 year = 1 hour; auto-renewal stops after 6 renewals.
4. Test matrix:
   - [ ] Products load with localized prices and the "7-day free trial" label on Annual and Student Annual.
   - [ ] Start free trial > entitlement active (`isInTrial = true`) > Pro features unlock immediately.
   - [ ] Buy Monthly, then upgrade to Annual > upgrade applies immediately (higher level).
   - [ ] Buy Lifetime > entitlement permanent; no renewal.
   - [ ] **Cancel** the purchase sheet > silent return, no error banner (`status: cancelled`).
   - [ ] Ask to Buy / pending > friendly "waiting for approval" state (`status: pending`).
   - [ ] **Restore Purchases** on a fresh install / second device returns `restored` with the right SKU; with no purchases returns `none_found` with calm copy.
   - [ ] Settings > **Manage Subscription** opens the system subscriptions sheet.
   - [ ] Airplane mode: app fully usable offline; paywall shows catalog default prices and a retry hint.
   - [ ] Refund / revoke (Xcode Transaction Manager) > Pro locks again at next `Transaction.updates` event, notes remain readable and exportable.
   - [ ] Offer code redemption sheet opens (Settings > Redeem Code).
   - [ ] **iCloud Drive Sync** (`iCloud.com.opennote.app`): enable in Settings > Membership & Sync on two devices signed into the same Apple Account, create/edit a note, confirm `Syncing...` -> `Synced`, and confirm simultaneous edits produce a conflict backup (`*_conflict.sbn2`) without data loss.
   - [ ] **Interactive Starter & Apple Pencil**: fresh install seeds `/Welcome to Opennote` with a working Study Tape strip; on iPad + Apple Pencil 2/Pro, confirm Hover nib preview, Double-Tap tool switch, and Squeeze palette (`iOS 17.5+`).

---

## 3. Ready-to-Paste App Review Notes

Paste into ASC > App Review > **Notes** (and keep **Sign-in required** unchecked):

```
Opennote is an offline-first handwriting notebook for iPhone and iPad. No account, login, or demo credentials are required. All core features work without an internet connection.

HOW TO REVIEW
1. Launch the app. A short onboarding appears; tap "Continue Free" (or the close button) at any time to enter the home library immediately. Nothing is blocked.
2. On first launch, an interactive "/Welcome to Opennote" starter notebook is seeded automatically (also accessible anytime from the empty-state "Try Interactive Starter Guide" button). Open it to test crisp vector ink and tap the Study Tape strip to reveal the hidden study note.
3. Draw with Apple Pencil or your finger. On supported iPad models with Apple Pencil 2 or Apple Pencil Pro, Hover shows a subtle nib ring preview, Double-Tap switches tools per iPadOS Settings, and Pencil Pro Squeeze (iOS 17.5+) opens the quick floating pen palette. Core pens, highlighter, eraser, infinite canvas, paged notebooks, and local export are free.
4. Optional Opennote Pro: open Settings > Opennote Pro (or tap a Pro feature such as an engineering template) to see the paywall.
5. Optional Personal iCloud Drive Sync: open Settings > Membership & Sync > iCloud Sync (requires an Apple Account signed into iCloud on the test device). Notes sync privately to the user's own iCloud Drive container (`iCloud.com.opennote.app`); Opennote operates no sync server, and the app remains 100% functional offline if iCloud is disabled or signed out.

IN-APP PURCHASES (StoreKit 2, one subscription group "Opennote Pro")
- com.opennote.pro.annual: $9.99 per year with a 7-day free trial for new subscribers
- com.opennote.pro.student.annual: $4.99 per year with a 7-day free trial (for students and educators; same Pro features, no verification gate)
- com.opennote.pro.monthly: $1.69 per month
- com.opennote.pro.lifetime: $23.99 non-consumable, one-time purchase
Purchases use native StoreKit 2 (Product.purchase with verified transactions); no third-party payment SDK, no external payment links, and no web checkout. Pro unlocks engineering templates, precision drafting tools, vector SVG and batch PDF export, and unlimited encrypted sync. Entitlements are checked on device via Transaction.currentEntitlements, so Pro works offline once purchased.

RESTORE PURCHASES AND MANAGE SUBSCRIPTION
- Restore Purchases: visible on the paywall, on the onboarding trial step, and in Settings > Opennote Pro > Restore Purchases.
- Manage Subscription (system sheet) and Redeem Code: Settings > Opennote Pro.
- Price, billing period, auto-renewal terms, Terms of Use, and Privacy Policy links are shown on the paywall and onboarding trial step.

PRIVACY
- No account, no ads, no tracking, no IDFA, no App Tracking Transparency prompt (we do not track).
- Notes, strokes, imported PDFs, and images stay on the device. Optional personal iCloud Drive sync uses the user's own Apple CloudDocuments container (`iCloud.com.opennote.app`), and optional end-to-end encrypted Nextcloud/WebDAV sync connects only to a server the user configures.
- Privacy manifest (PrivacyInfo.xcprivacy) is included; App Privacy answers: Data Not Linked to You, no tracking.
- Camera and Photos permissions are requested only when the user chooses to insert a photo or image into a note, or save an export to Photos.

OTHER
- Minimum iOS 15 (StoreKit 2). Supports iPad Split View and Slide Over (UIRequiresFullScreen is false).
- Open source (GPLv3): https://github.com/52191314/Opennote
- Contact: xianspired@gmail.com
```

---

## 4. Pre-Submission Checklist (Apple App Review Guidelines)

### 2.1 App Completeness
- [ ] Build is final: no placeholder text, test products, or "coming soon" Pro features advertised.
- [ ] Xcode capabilities (`In-App Purchase`, `iCloud` -> `CloudDocuments` -> `iCloud.com.opennote.app`) and `Runner.entitlements` included in the signed archive.
- [ ] All IAPs in "Ready to Submit" status and attached to the app version (first IAP/subscription submission must be added on the version page under *In-App Purchases and Subscriptions*).
- [ ] Review Notes pasted (section 3); no login required; no hidden features.
- [ ] App works without network; crash-free on iPhone and iPad (iPadOS Split View, rotation).
- [ ] Launch Screen adapts to Dark Mode; no white flash.

### 2.3 Accurate Metadata
- [ ] Description, screenshots, and promo text match real functionality; Pro-only items are footnoted (see storyboard slides 3, 4, 6).
- [ ] No mentions of Android, Google Play, or other platforms in iOS metadata (`build_and_verify_metadata.py` enforces it).
- [ ] No unverified superlatives ("#1", "best"), no competitor names, no misleading "free" claims; trial wording says "7-day free trial, then $X".
- [ ] Screenshots use real UI at 6.9" and 13" sizes (storyboard).
- [ ] Age rating questionnaire answered honestly (4+).

### 3.1.1 In-App Purchase
- [ ] All digital Pro unlocks use StoreKit only; no external purchase links, license keys, or "buy on our website" prompts.
- [ ] **Restore Purchases** is present and functional.
- [ ] Lifetime is non-consumable and restorable; subscriptions unlock the same `opennote_pro` entitlement.
- [ ] Credits/gifting not applicable; offer codes use Apple's redemption sheet.

### 3.1.2 Subscriptions
- [ ] Paywall and onboarding trial step show: price per period, trial length and what happens after, auto-renewal sentence, cancel instructions, **Terms of Use** link, **Privacy Policy** link.
- [ ] Subscription is ongoing (annual/monthly) and offers continued value (templates, drafting, export, sync).
- [ ] Free trial clearly states when charging starts; billed price is at least as prominent as the "free" label.
- [ ] Manage Subscription reachable from Settings.
- [ ] App Store description footer includes subscription terms + EULA + Privacy links (present in all 10 locales).
- [ ] Student plan described without claiming Apple verification.

### 4.0 Design
- [ ] Apple-native feel: Dark Mode, Dynamic Type-friendly sizes, safe areas, >= 44 pt touch targets, haptics, no Android ripples.
- [ ] No jarring modals interrupting mid-stroke; "Continue Free" / close button is immediately visible on the paywall and onboarding.
- [ ] iPad: Split View, Slide Over, all four orientations.

### 4.2 Minimum Functionality
- [ ] App is a full native-quality experience (not a web wrapper): handwriting, canvas, PDFs, export, Study Tape.
- [ ] No self-updater or external download prompts on iOS (Guideline 2.5.2).

### 5.1.1 Data Collection and Storage / Privacy
- [ ] Privacy Policy URL set in ASC and linked in-app; policy covers iOS, Apple IAP, and analytics (`docs/privacy-policy.html`).
- [ ] App Privacy answers match `PrivacyInfo.xcprivacy` (`docs/monetization/APP_PRIVACY_LABELS.md`).
- [ ] Usage description strings for Camera, Photo Library (read and add) explain the exact benefit in plain language.
- [ ] No account creation, so no account-deletion requirement; local data deletion steps documented in the policy.
- [ ] No tracking: no ATT prompt, `NSPrivacyTracking = false`, no tracking domains.
- [ ] `ITSAppUsesNonExemptEncryption = false` (standard HTTPS/AES only) set in `Info.plist`.

### Export Compliance (encryption)
- Info.plist sets ITSAppUsesNonExemptEncryption = false. Opennote uses only standard, publicly specified algorithms: HTTPS/TLS from the OS and AES via the encrypt package for optional end-to-end encrypted sync. It does not implement proprietary or non-standard cryptography.
- Treat this as qualifying for the mass-market / standard-encryption exemption. Before the first submission the account owner must confirm that self-classification (including the France declaration question in App Store Connect and the U.S. BIS rules) and answer the ASC encryption questions consistently.
- If counsel decides the exemption does not apply, set the key to `true`, upload the annual self-classification report to BIS, and supply the documentation Apple requests.
### Submit
- [ ] TestFlight build processed and validated; attach it to version 1.0.
- [ ] Export compliance, content rights, and advertising identifier answers: **No IDFA**.
- [ ] Release option: manual release recommended for first submission.
