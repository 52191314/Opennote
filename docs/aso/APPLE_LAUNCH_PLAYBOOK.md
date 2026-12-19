# Opennote — Apple App Store Launch Playbook & Growth Kit

> **App:** Opennote: Handwriting Notes (`com.opennote.app`)  
> **Platforms:** iPhone, iPad (iOS 15+ / iPadOS 15+, StoreKit 2, iCloud Drive `iCloud.com.opennote.app`)  
> **Positioning:** A calm, private, local-first digital notebook built around Apple Pencil, Study Tape active recall, infinite canvas + paged notebooks, and zero-account privacy.

---

## 1. Apple App Store Editorial Feature Nomination

Submit **4–6 weeks before release** (or ahead of a major update) at **`https://developer.apple.com/contact/app-store/promote/`**.

### Ready-to-Paste Nomination Fields

| Form Field | Entry |
| :--- | :--- |
| **App Name** | Opennote: Handwriting Notes |
| **Bundle ID / Apple ID** | `com.opennote.app` *(add numeric Apple ID once created in App Store Connect)* |
| **Primary / Secondary Category** | Productivity / Education |
| **Business Model** | Free with Optional In-App Purchases (Auto-Renewable Subscriptions + Lifetime Non-Consumable; 7-Day Free Trial) |
| **Target Launch / Update Date** | *(Insert planned release date — aim for Tuesday/Wednesday, 3+ weeks after submission)* |
| **Submission Type** | New App Launch *(or Major Update if submitting v1.x Wave 2)* |

### Elevator Pitch (Short Summary — ~45 words)
> Opennote is a calm, offline-first handwriting notebook for iPad and iPhone. Built for Apple Pencil Pro (Squeeze, Double-Tap, and Hover), 120Hz ProMotion, and Study Tape active recall, it keeps every note private on-device with optional personal iCloud Drive sync and zero account required.

### "What Makes Opennote Great on Apple Platforms" (Long Pitch)
```
We built Opennote for students, engineers, and visual thinkers who want the immediacy of paper on iPad without account walls, subscription anxiety, or ad tracking.

1. Deep Apple Pencil & iPadOS Hardware Craft
- Apple Pencil Pro & Apple Pencil 2: Native UIPencilInteraction support for Double-Tap tool switching and iOS 17.5+ Squeeze quick tool palettes, paired with a whisper-quiet Hover nib preview ring and Auto Apple Pencil Mode (finger automatically pans/zooms once stylus input is detected).
- 120Hz ProMotion Vector Ink: Crisp strokes at any zoom level with scribble-to-erase, zoom window, and precision drafting tools on isometric and millimeter grids.
- iPad Multitasking: Full Split View and Slide Over support (UIRequiresFullScreen = false) across all four orientations, plus a true-black Dark Mode for late-night PDF reading.

2. Study Tape & Dual-Canvas Thinking
- Study Tape lets students draw opaque tape strips directly over handwritten answers or lecture PDFs and tap to reveal them one by one for active recall.
- Dual-Mode Workspace: Spread big ideas across a boundless Infinite Canvas, or organize structured paged notebooks and PDFs in one local library.
- Interactive First Run: New users land on a seeded "/Welcome to Opennote" notebook where they can test vector ink and peel a real Study Tape strip within seconds.

3. Privacy-First, Ecosystem-Native Architecture
- Zero accounts, zero ads, zero IDFA / ATT tracking, and a complete PrivacyInfo.xcprivacy manifest.
- Personal iCloud Drive Sync: Notes sync privately through the user's own iCloud Drive container (iCloud.com.opennote.app) using NSFileCoordinator and conflict-safe backups—Opennote never operates a server that reads user notes. Power users can also choose end-to-end encrypted Nextcloud/WebDAV sync.
- Transparent StoreKit 2 Monetization: Core handwriting, infinite canvas, paged notebooks, and local export are free with zero nagging. Optional Opennote Pro ($9.99/yr with 7-day trial, $4.99/yr Student, $1.69/mo, or $23.99 Lifetime) uses native StoreKit 2 with Family Sharing.

4. Calm Apple HIG Polish
- Inset grouped Settings, frosted glass capsules over the canvas, SF Pro optical typography, subtle tactile haptics, and zero-guilt onboarding.
```

---

## 2. Authentic Community Launch Blueprints

> **Rule of thumb:** Write as a builder sharing real engineering/design choices, lead with transparency (free tier + pricing + open-source GPLv3 roots), never astroturf, and stick strictly to each subreddit's self-promotion rules.

### 2.1 `r/iPad` (Focus: Apple Pencil Pro, iPadOS multitasking, honest pricing)
- **Best timing:** Saturday/Sunday morning US Eastern, or within the subreddit's promo-allowed window.
- **Title:** `I built a calm, offline-first iPad notebook with Apple Pencil Pro Squeeze/Hover, Study Tape & private iCloud sync (no account required, $23.99 Lifetime option)`
- **Body blueprint:**
  - *Hook (2 sentences):* Why we built Opennote — wanting an Apple Pencil notebook that opens straight to paper with no login wall, works offline, and doesn't lock you out of your own notes.
  - *What feels great on iPad:* 120Hz ProMotion vector ink, Pencil Pro Squeeze palette + Hover nib preview + Double-Tap toggle, Split View & Slide Over, and both Infinite Canvas and paged notebooks.
  - *Favorite student feature:* **Study Tape** — cover formulas or diagrams and tap to peel/reveal during revision, plus a seeded interactive starter notebook so you can try it immediately.
  - *Privacy & pricing transparency:* No account, no ads, no tracking. Syncs privately via your own iCloud Drive (or E2E encrypted Nextcloud). Core notes & export are free (up to 5 notebooks free, always readable/exportable); optional Pro is $9.99/yr (7-day trial), $4.99/yr Student, or $23.99 one-time Lifetime.
  - *Closing:* Ask specifically for iPad + Apple Pencil latency and Split View feedback.

### 2.2 `r/GoodNotes` (Focus: Respectful alternative for local-first & infinite canvas)
- **Tone:** Never bash existing apps; frame around *specific workflow differences*.
- **Title:** `For anyone wanting Infinite Canvas + Study Tape + local-first iCloud sync (with a $23.99 one-time option): we just launched Opennote on iPad`
- **Body blueprint:**
  - Acknowledge what people love about classic paged note apps, and explain the three gaps Opennote targets: (1) switching freely between Infinite Canvas mind maps and paged PDFs/notebooks, (2) zero mandatory cloud account (pure local + your own iCloud Drive or Nextcloud), and (3) transparent $9.99/yr or $23.99 Lifetime pricing with open-source GPLv3 roots.
  - Invite honest comparisons on handwriting feel, PDF dark mode, and Study Tape.

### 2.3 `r/GetStudying` (Focus: Active recall & late-night PDF study)
- **Title:** `Built a free-to-start iPad study app with "Study Tape" active recall + dark mode PDF markup (no sign-up needed)`
- **Body blueprint:**
  - Lead with the study problem: passively re-reading highlighted slides doesn't stick.
  - Show a 10-second GIF/clip of covering equations/anatomy labels with **Study Tape** and tapping to reveal them, plus **Dark Mode** for late-night textbook PDFs and Cornell templates.
  - Mention the **$4.99/yr Student** option (and free core notebooks) without burying the lede.

### 2.4 `r/apple` (Focus: *Promo Sunday* / Indie Apple craft & privacy)
- **Check rule:** Post strictly on `r/apple`'s designated self-promotion day (Self-Promotion Saturday / Sunday per current sidebar rules).
- **Title:** `[Indie App] Opennote — privacy-first Apple Pencil notebook with iCloud Drive sync, Pencil Pro Squeeze/Hover, StoreKit 2, and zero tracking`
- **Body blueprint:**
  - Emphasize pure Apple-native craftsmanship: `UIPencilInteraction` Squeeze & Double-Tap, `CloudDocuments` personal iCloud Drive sync (`NSFileCoordinator` with conflict backups), native StoreKit 2 with Family Sharing, `PrivacyInfo.xcprivacy`, no IDFA, and full iPad Split View.

### 2.5 Product Hunt Launch Kit
- **Tagline (<= 60 chars):** `Calm, private Apple Pencil notebook with Study Tape & iCloud` (59 chars)
- **Short Description (<= 260 chars):**
  `Write naturally at 120Hz with Apple Pencil Pro Squeeze & Hover, study faster with interactive Study Tape, and switch between an infinite canvas and paged PDFs. Local-first, zero ads, no account required, with private iCloud Drive sync.` (236 chars)
- **5 Gallery Slides:** Reuse slides 1, 2, 3, 5, and 6 from `docs/aso/appstore/screenshots/ipad_13/` (landscape/4:3 tablet frames perform strongly on Product Hunt).
- **First Maker Comment:**
  - Why we built Opennote (calm alternative to bloated, account-gated note apps)
  - 3 technical highlights: (1) vector ink + Pencil Pro Squeeze/Hover at 120Hz, (2) Study Tape active recall + Infinite Canvas, (3) local-first `.sbn2` format + personal iCloud Drive / E2E Nextcloud sync
  - Honest pricing (`$0` core free tier, `$9.99/yr`, `$4.99/yr` Student, `$23.99` Lifetime) + open-source GPLv3 link
  - Ask the community: *"What's the single biggest friction in your current iPad note/PDF workflow?"*

---

## 3. TikTok / YouTube Micro-Creator Outreach & 15s Hooks

### 3.1 Target Creators
Search TikTok, Reels, and YouTube Shorts for **5K–100K follower** creators posting:
- `#iPadStudySetup`, `#GoodNotesAlternative`, `#MedSchooliPad`, `#EngineeringNotes`, `#ApplePencilPro`, `#DigitalNoteTaking`.
*(Micro-creators in STEM, med school, and architecture consistently drive higher install-to-trial conversion than broad tech channels.)*

### 3.2 Outreach DM / Email Template (Zero Cringe, No Forced Script)
```
Subject: Quick iPad note app to try — built for Apple Pencil Pro + Study Tape

Hey [Name],

Really enjoyed your recent video on [specific video detail, e.g., your anatomy iPad setup / GoodNotes workflow].

We just shipped Opennote on iPad and iPhone — it's an offline-first handwriting notebook built specifically around Apple Pencil (including Pencil Pro Squeeze + Hover), an Infinite Canvas alongside paged PDFs, and a built-in "Study Tape" tool where you cover answers and tap to reveal them.

Zero account sign-up, no ads, and it syncs through your personal iCloud Drive.

If you'd like to play around with it, I'd love to send you a free Lifetime unlock code (no strings attached, no script, only share if you genuinely like using it).

Want me to send over a TestFlight / App Store code?

Best,
[Your Name] · Opennote
```

### 3.3 Five 15-Second Demo Video Hooks

| # | Target Angle | 0–3s Visual Hook + On-Screen Text | 3–12s Action | 12–15s Payoff |
|---|---|---|---|---|
| **1** | **Study Tape Active Recall** | Close-up of iPad screen covered in crisp handwritten bio/math notes + amber tape strips. Text: *"Stop re-reading notes. Do this instead."* | Tap 3 Study Tape strips in rhythm (`tap -> reveal`, `tap -> reveal`, `tap -> reveal`). | Zoom out slightly: *"Study Tape in Opennote · Free to start"* |
| **2** | **Apple Pencil Pro Squeeze** | Over-the-shoulder iPad Pro shot, pencil hovering so nib ring glides smoothly. Text: *"Squeeze your Pencil Pro..."* | Squeeze Pencil Pro -> floating pen menu pops right by the nib -> switch color & draw crisp diagram. | Toggle double-tap to erase cleanly. *"Built for Apple Pencil Pro."* |
| **3** | **1 AM Dark Mode PDF** | Dim desk lamp, bright blinding white PDF turns instantly to obsidian black. Text: *"1 AM textbook reading shouldn't hurt."* | Invert dense textbook PDF page to Dark Mode -> highlight in glowing cobalt ink. | *"True-black PDF Dark Mode."* |
| **4** | **Infinite Canvas + Pages** | Pinch-zoom out from one neat equation to reveal a massive connected engineering mind map. Text: *"Whiteboard or notebook? Both."* | Switch smoothly from boundless Infinite Canvas to a tidy A4 Cornell notebook page. | *"Opennote on iPad & iPhone."* |
| **5** | **No Account / Instant iCloud** | Tap app icon -> lands straight on interactive Welcome notebook (no login wall). Text: *"Note apps shouldn't ask for your email."* | Peel the Welcome Study Tape, scribble a note, watch iCloud pill flip to `Synced` on iPhone beside it. | *"Private iCloud sync. Zero tracking."* |

---

## 4. TestFlight Beta 7-Day Validation Checklist

Run a focused 7-day TestFlight pass with **10–25 real iPad + iPhone testers** (mix of Apple Pencil Pro, Pencil 2, and finger-only iPhone users) before flipping the App Store release switch:

- [ ] **Day 1 — First-Run & Onboarding:** Fresh install shows smooth onboarding -> "Continue Free" / close button works immediately -> `/Welcome to Opennote` starter notebook is present -> Study Tape strip peels cleanly on first tap -> creating a second copy via Empty State button works.
- [ ] **Day 2 — Apple Pencil Feel & Latency:** Verify 120Hz ProMotion smoothness on iPad Pro / iPhone Pro, palm rejection accuracy (`Auto Apple Pencil Mode`), hover nib ring accuracy (`PointerDeviceKind.stylus`), Double-Tap switching (respecting system Settings > Apple Pencil preference), and Apple Pencil Pro Squeeze palette (`iOS 17.5+`).
- [ ] **Day 3 — iPadOS Multitasking & Safe Areas:** Test 50/50 Split View, 1/3 Slide Over, Stage Manager resizing, all 4 rotations, Dynamic Island, and home indicator clearance on iPhone & iPad.
- [ ] **Day 4 — iCloud Drive Sync (`iCloud.com.opennote.app`):** Enable iCloud sync in Settings on iPad + iPhone signed into the same Apple Account -> create/edit note on iPad -> verify sync pill updates (`Syncing...` -> `Synced`) and note appears on iPhone -> edit on both devices within 2 seconds to verify conflict-safe `*_conflict.sbn2` backup preserves both versions -> verify clean fallback when signed out of iCloud.
- [ ] **Day 5 — StoreKit 2 Sandbox Matrix:** Test `com.opennote.pro.annual` (7d trial), `com.opennote.pro.student.annual` (7d trial), `com.opennote.pro.monthly`, `com.opennote.pro.lifetime`, user cancel (silent), Ask to Buy (calm pending), Restore Purchases (Paywall, Onboarding, Settings), Manage Subscription sheet, Offer Code sheet, and offline airplane-mode grace.
- [ ] **Day 6 — Dark Mode & Launch Polish:** Verify zero white flash on Dark Mode cold launch (`LaunchScreen.storyboard`), crisp contrast on Settings inset-grouped cards, and PDF Dark Mode legibility.
- [ ] **Day 7 — Crash & Guideline Sweep:** Confirm 0 TestFlight crashes, 0 console StoreKit verification warnings, `PrivacyInfo.xcprivacy` clean in Xcode Organizer Privacy Report, and App Store Connect screenshots + 10-locale metadata uploaded.

---

## 5. Day 1–30 Conversion & Growth KPI Targets

Track using App Store Connect Analytics + PII-free Firebase Analytics milestones (`onboarding_started`, `pro_upsell_viewed`, `purchase_completed`) without ever tracking user content:

| Metric | Source | Day 1–7 Baseline Target | Day 30 Target | Action if Below Target |
| :--- | :--- | :---: | :---: | :--- |
| **Product Page Conversion Rate (Downloads / Impressions)** | App Store Connect | `>= 22%` | `>= 28%` | Run PPO test on Slide 1 headline & app icon contrast (`aso_master_strategy.md` §5) |
| **Onboarding Completion Rate** | Firebase Analytics | `>= 78%` | `>= 85%` | Trim step friction; check landscape button clearance |
| **Welcome Notebook / First Note Created (Day 0)** | Firebase Analytics | `>= 85%` | `>= 90%` | Inspect `StarterNotebookSeeder` timing & Empty State CTA |
| **Day-1 / Day-7 Retention** | App Store Connect | `>= 42%` / `>= 20%` | `>= 48%` / `>= 25%` | Audit Apple Pencil latency, palm rejection, and iCloud sync reliability |
| **Paywall Trial-Start Rate (Trial / Paywall Views)** | Firebase / ASC | `>= 6.0%` | `>= 9.0%` | Test post-AHA-moment soft prompt timing & Student/Lifetime anchoring |
| **Trial-to-Paid Conversion (Day 8+)** | App Store Connect | `>= 38%` | `>= 45%` | Improve Day 1–6 Pro value discovery (templates, Study Tape, SVG/PDF export) |
| **Annual + Lifetime Mix (% of Paid Revenue)** | App Store Connect | `>= 75%` | `>= 82%` | Keep Annual highlighted as recommended + clear Lifetime anchor |
| **Crash-Free Sessions** | ASC / Opt-in Sentry | `>= 99.6%` | `>= 99.85%` | Triage top stack trace immediately before scaling promo |
| **App Store Rating Average** | App Store Connect | `>= 4.6★` | `>= 4.75★` | Reply to every 1–3★ review within 24h; verify native review prompt triggers only after export/study milestones |
