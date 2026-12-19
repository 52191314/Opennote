# Opennote — App Store Connect "App Privacy" Answers

Use this page to fill in **App Store Connect > App Privacy**. It must stay in sync with `ios/Runner/PrivacyInfo.xcprivacy` and `docs/privacy-policy.html` (section 11, "Apple App Store, iPhone & iPad").

- **App:** Opennote (`com.opennote.app`)
- **Privacy Policy URL:** https://52191314.github.io/Opennote/privacy-policy.html
- **Headline:** No tracking. No account. Notes stay on device. Only pseudonymous, never-linked product analytics (and opt-in crash reports) leave the device.

---

## 1. Top-Level Questionnaire

| ASC Question | Answer | Why |
| :--- | :--- | :--- |
| Do you or your third-party partners collect data from this app? | **Yes** (see section 2) | Firebase Analytics (pseudonymous usage events) and opt-in Sentry crash reports are processed off device. Apple requires disclosure even for anonymous analytics. |
| Does any data type get used to **track** users (linked with third-party data for ads, or shared with data brokers)? | **No** | No ads, no IDFA, no data brokers, no cross-app/website linking. `NSPrivacyTracking = false`, `NSPrivacyTrackingDomains = []`, no ATT prompt. |
| Is any collected data **linked to the user's identity**? | **No** | No account, no email, no name; events carry only an app-instance identifier that is not tied to a person. |

Resulting App Store label: **"Data Not Linked to You"** (Usage Data, Identifiers, Purchases, Diagnostics). **Not** "Data Used to Track You".

> [!IMPORTANT]
> "Data Not Collected" is only correct if Firebase Analytics and Sentry are **both** disabled or not shipped in the iOS binary. As of this pack, `pubspec.yaml` includes `firebase_analytics` and `sentry_flutter`, and `ios/` has no `GoogleService-Info.plist` yet. Decision rule:
> - Firebase and Sentry both ship in the iOS binary (confirmed by @ios-storekit-native), so use the answers below. The manifest is kept as a superset: over-declaring is safe, under-declaring risks rejection.
> - If neither can send data on iOS: change the top-level answer to **No, we do not collect data from this app**, empty `NSPrivacyCollectedDataTypes`, and update policy section 11.

---

## 2. Data Types Collected (only these four categories)

| Category | Data Type | Collected? | Linked to User? | Used for Tracking? | Purposes (choose) | Source / Notes |
| :--- | :--- | :---: | :---: | :---: | :--- | :--- |
| Usage Data | **Product Interaction** | Yes | No | No | Analytics | Firebase Analytics events: onboarding steps, paywall views, purchase milestones (`onboarding_started`, `pro_upsell_viewed`, `purchase_completed`) |
| Identifiers | **Device ID** | Yes | No | No | Analytics | Firebase pseudonymous app-instance ID (vendor identifier based; never the advertising identifier) |
| Purchases | **Purchase History** | Yes | No | No | Analytics, App Functionality | Firebase logs purchase_completed and the automatic in_app_purchase event (product ID and trial/renewal state only; no payment details, no identity) |
| Diagnostics | **Crash Data** | Yes (opt-in only) | No | No | App Functionality | Sentry crash/stack trace report, disabled by default, sent only after the user consents in Settings |
| Diagnostics | **Performance Data** | Yes (opt-in only) | No | No | App Functionality | Only if the Sentry opt-in is on; app version, OS version, device class |
| Diagnostics | **Other Diagnostic Data** | Yes (opt-in only) | No | No | App Functionality | Opt-in Sentry reports include OS and device context |

Apple's optional-disclosure rule does not apply to analytics, so declare these even though crash reports are opt-in.

### Data types answered **No** (never collected by Opennote)

| Category | Answer |
| :--- | :--- |
| Contact Info (name, email, phone, address) | Not collected |
| Health & Fitness | Not collected |
| Financial Info (payment info, credit info) | Not collected. Payments are handled entirely by Apple; Opennote only sees an entitlement/transaction result on device |
| Location (precise or coarse) | Not collected |
| Sensitive Info | Not collected |
| Contacts | Not collected |
| User Content (photos, audio, other user content, customer support) | Not collected. Notes, strokes, PDFs, and images stay on device; optional personal **iCloud Drive** sync (`CloudDocuments`, container `iCloud.com.opennote.app`) stores files solely inside the user's own private iCloud account under Apple's encryption & security controls, and optional Nextcloud/WebDAV sync is end-to-end encrypted to the user's own server. Opennote never receives or reads user notes. |
| Browsing History / Search History | Not collected |
| Identifiers: User ID | Not collected (no account) |
| Usage Data: Advertising Data | Not collected (no ads) |
| Other Data Types | Not collected |

---

## 3. Mapping to `PrivacyInfo.xcprivacy`

Ask `@ios-storekit-native` (owner of the manifest) to keep these entries identical to the table above:

```
NSPrivacyTracking                -> false
NSPrivacyTrackingDomains         -> []
NSPrivacyCollectedDataTypes:
  NSPrivacyCollectedDataTypeProductInteraction : Linked=false, Tracking=false, Purposes=[Analytics]
  NSPrivacyCollectedDataTypeDeviceID           : Linked=false, Tracking=false, Purposes=[Analytics]
  NSPrivacyCollectedDataTypePurchaseHistory    : Linked=false, Tracking=false, Purposes=[Analytics, AppFunctionality]
  NSPrivacyCollectedDataTypeCrashData          : Linked=false, Tracking=false, Purposes=[AppFunctionality]
  NSPrivacyCollectedDataTypePerformanceData    : Linked=false, Tracking=false, Purposes=[AppFunctionality]
  NSPrivacyCollectedDataTypeOtherDiagnosticData: Linked=false, Tracking=false, Purposes=[AppFunctionality]
NSPrivacyAccessedAPITypes (Required Reason APIs used by Flutter and plugins):
  UserDefaults   -> CA92.1
  FileTimestamp  -> C617.1, 3B52.1 (Files-app in-place documents)
  DiskSpace      -> E174.1
  SystemBootTime -> 35F9.1   (Flutter engine and Sentry elapsed-time APIs)
```

Rules for future changes:
1. Adding any new SDK that sends data off device: update this file, the manifest, and the policy before submitting.
2. If an ATT prompt or IDFA is ever introduced, the tracking answers above change to **Yes** and `NSPrivacyTrackingDomains` must list the tracking hosts. Do not do this without a product decision.

---

## 4. Personal iCloud Drive Sync (`CloudDocuments`) Alignment

Opennote optionally syncs `.sbn2` notebooks and assets through Apple's **`CloudDocuments`** ubiquity container (`iCloud.com.opennote.app`, configured in `ios/Runner/Runner.entitlements`):

- **User-owned storage, not developer collection:** Under Apple's App Privacy Guidelines, data stored exclusively in the user's private iCloud container (via `FileManager.url(forUbiquityContainerIdentifier:)` and `NSFileCoordinator`) is hosted by Apple on behalf of the user's Apple Account and is **never accessible to the developer**. Therefore, **User Content** remains **"Not collected"** in App Store Connect App Privacy.
- **Off by default, zero account wall:** iCloud Sync defaults to `false` (`PlainStow('icloudSyncEnabled', false)`) and can be toggled at any time in *Settings > Membership & Sync*. If the user is signed out of iCloud or offline, Opennote operates 100% locally without error nagging.
- **No CloudKit public database / no sharing telemetry:** Opennote uses only private `CloudDocuments` file synchronization—no CloudKit public databases, no server-side indexing, and no tracking identifiers.

---

## 5. Related Privacy Surfaces (must agree)

| Surface | Location | Required statement |
| :--- | :--- | :--- |
| Privacy policy | `docs/privacy-policy.html` section 11 | Covers Apple App Store, StoreKit IAP, iOS storage, optional analytics/crash reporting, deletion on iOS |
| Terms | `docs/terms.html` sections 3 and 6 | Apple IAP, 7-day trial, cancel in Apple Account Settings, Apple Standard EULA |
| Permission strings | `ios/Runner/Info.plist` | Camera, Photo Library, Photo Library Add: plain-language benefit text |
| Entitlements | `ios/Runner/Runner.entitlements` | `CloudDocuments` restricted to `iCloud.com.opennote.app` |
| App Store listing | `docs/aso/appstore/*.txt` | "No account, no ads, no tracking" + private personal iCloud Drive sync |
