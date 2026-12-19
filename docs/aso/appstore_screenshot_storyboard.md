# Opennote — App Store Screenshot Storyboard (iPhone & iPad)

> **Direction:** Calm Apple studio. Warm alabaster canvas (`#FBFBFD`), grouped gray (`#F2F2F7`), true-black Dark Mode slide (`#000000` / `#1C1C1E`), one refined cobalt accent (`#2563EB`), and a warm amber highlight (`#D97706`) used only on Study Tape. SF Pro Display Semibold headlines (<= 5 words), SF Pro Text subheads, generous whitespace, real captured UI only. No rainbow gradients, no badges or colored bars, no fake device chrome beyond the system bezel.
>
> Companion docs: `docs/aso/appstore/` (listing copy) and `docs/aso/aso_master_strategy.md` (keyword and CPP strategy).

---

## 1. Required Apple Output Sizes

| Display class | Device reference | Size (px) | Required? | Notes |
| :--- | :--- | :--- | :--- | :--- |
| **iPhone 6.9"** | iPhone 16 Pro Max | `1320 × 2868` | **Yes** (primary iPhone set) | App Store Connect scales this set down to smaller iPhones if no other set is uploaded |
| **iPhone 6.5"** | iPhone 11 Pro Max / XS Max | `1284 × 2778` (or `1242 × 2688`) | Only if 6.9" is not provided | Re-export from the same layout; keep text inside the safe zone |
| **iPad 13"** | iPad Pro 13" (M4) | `2064 × 2752` | **Yes** (iPad is supported) | Also accepted: `2048 × 2732` (12.9") |

Export as RGB PNG, no alpha, no rounded-corner transparency, sRGB. 3 to 10 screenshots per set; this storyboard uses **7**. Keep every headline inside the top 20% so it stays readable in the first-3 search-result strip.

Existing raw captures live in `metadata/en-US/images/iphoneScreenshots/` (`1320×2868`) and `ipadScreenshots/` (`2064×2752`). Replace the current Nextcloud Login capture (slot 3) — it implies required sign-in. Opennote needs no account.

---

## 2. Slide-by-Slide Storyboard (7 Slides)

### Slide 1 — Apple Pencil handwriting (hero, above the fold)
- **Headline:** **Write like it's paper**
- **Subhead:** Smooth vector ink with Apple Pencil, sharp at any zoom, up to 120Hz on supported devices.
- **Visual:** iPad Pro landscape with a handwritten page (math or lecture notes), Apple Pencil resting on the screen edge, toolbar showing pen, highlighter, eraser. iPhone set: close crop of a handwritten note with the pen toolbar.
- **Palette:** `#FBFBFD` canvas, `#0F172A` headline, `#2563EB` active tool accent.
- **Goal:** Category and quality recognition in under 2 seconds.

### Slide 2 — Infinite Canvas
- **Headline:** **Room for every idea**
- **Subhead:** An infinite canvas, plus tidy paged notebooks when you need them.
- **Visual:** Zoomed-out mind map with the zoom indicator visible; a callout arrow to the page/canvas switch. Dot grid culled to the visible area (matches real rendering).
- **Palette:** `#F2F2F7` canvas, `#E5E5EA` hairlines, `#2563EB` accent.
- **Goal:** Resolve "whiteboard or notebook?" — it is both.

### Slide 3 — Study Tape
- **Headline:** **Cover. Recall. Remember.**
- **Subhead:** Study Tape hides answers until you tap, turning notes into quick self-quizzes.
- **Visual:** Handwritten flashcard-style sheet with three amber tape strips, one peeled to reveal an answer.
- **Palette:** `#FBFBFD` canvas, `#D97706` tape (only place amber appears), `#0F172A` text.
- **Disclosure:** If the capture shows Pro-only Study Tape extras (`studyTapePro`), add the footnote "Some Study Tape features require Opennote Pro".
- **Goal:** Showcase the student-loved differentiator and hint at active recall.

### Slide 4 — Dark Mode comfort
- **Headline:** **Easy on late nights**
- **Subhead:** A true-black Dark Mode for PDFs and notes, comfortable for long study sessions.
- **Visual:** The only dark slide: `#000000` canvas, PDF page inverted with white ink annotations in cobalt-tinted highlights. iPad and iPhone show the same page side by side where space allows.
- **Palette:** `#000000`, `#1C1C1E` cards, `#F2F2F7` headline, `#60A5FA` accent.
- **Disclosure:** Add the footnote "PDF dark mode requires Opennote Pro" (catalog feature `pdfDarkModePro`); the standard app Dark Mode theme is free.
- **Goal:** Emotional comfort cue; supports the PDF annotation keyword cluster.

### Slide 5 — iPad Split View
- **Headline:** **Read here, write there**
- **Subhead:** Split View and Slide Over keep your notes beside your reading.
- **Visual (iPad set):** Real two-pane Split View: Safari or PDF reader on the left, Opennote on the right with in-progress notes. **iPhone set:** replace with a PDF annotation view titled "Mark up any PDF" (same layout otherwise).
- **Palette:** `#F2F2F7` canvas, white cards, `#2563EB` accent.
- **Goal:** Show real iPadOS multitasking support (Info.plist: `UIRequiresFullScreen = false`).

### Slide 6 — Precision tools
- **Headline:** **Draft with precision**
- **Subhead:** Isometric and millimeter grids, shape snapping, and clean vector export to PDF and SVG with Opennote Pro.
- **Visual:** Engineering diagram on isometric paper with angle readout and the drafting toolbar. Add the small footnote "Some tools require Opennote Pro" to stay honest about free vs. Pro (Guideline 2.3).
- **Palette:** `#FBFBFD` canvas, `#E2E8F0` grid, `#2563EB` accent.
- **Goal:** Pro value proof for engineering and STEM cohorts without hiding the paywall.

### Slide 7 — Privacy-first studio
- **Headline:** **Yours. Private. Offline.**
- **Subhead:** No account, no ads, no tracking. Your notes stay on your device, with optional encrypted sync to your own server.
- **Visual:** Home library with the app icon lockup and a calm three-line checklist (No account · No ads · Works offline). Include a small Opennote Pro card: "Try Pro free for 7 days. Cancel anytime."
- **Palette:** `#FBFBFD` canvas, `#16A34A` check marks (the only green), `#0F172A` text.
- **Goal:** Trust closer and soft conversion to the 7-day trial.

---

## 3. Localization & Production Notes

| Item | Guidance |
| :--- | :--- |
| Locales | Localize headline + subhead for all 10 listing locales (`en-US`, `ja`, `zh-Hans`, `zh-Hant`, `de`, `fr`, `es-ES`, `ko`, `vi`, `ar`). Arabic uses right-to-left layout: mirror the text block alignment, not the app UI captures. |
| Headlines | Keep <= 5 words (CJK <= 12 characters). Check that German and French do not exceed two lines at 120 pt. |
| Captures | Use real app UI, light-mode slides 1-3, 5-7; dark-mode slide 4. Hide personal data and status bar clutter (9:41, full battery). |
| Apple Pencil | Show the physical Apple Pencil only in the hero iPad frame; never alter product shape. Do not show other brands' devices or UI. |
| Claims | No unverified "#1", "best", or "free" in headlines. Free trial mentions only on slide 7 and only as "Try Pro free for 7 days". |
| App Preview video | Follow the 30-second script in `docs/aso/aso_master_strategy.md` section 2.3; iPad preview `1200 × 1600`, iPhone `886 × 1920`. |
| Pre-upload check | Run a quick PIL probe for exact dimensions and no alpha: `Image.open(p).size`, `Image.open(p).mode == "RGB"`. |

## 4. Upload Checklist

1. Export 7 PNGs per size class (iPhone 6.9", iPad 13"); optional 6.5" iPhone set if you do not want ASC to scale 6.9".
2. Name files `01_pencil.png` … `07_privacy.png` per locale folder.
3. Upload in the order above so the first three (Pencil, Infinite Canvas, Study Tape) carry the search-results strip.
4. Mirror the order for Custom Product Pages from `aso_master_strategy.md` section 3.
