<!-- Modified with GPT-6 Codex. -->
# Opennote ASO Visual Kit & Growth Playbook

This directory contains Opennote's App Store & Google Play conversion strategy, 8-slide screenshot storyboard, and HTML preview gallery backed by a reproducible Python (Pillow) frame compositor.

## Apple app icon and launch screen

The iOS catalog and the in-app logo share the Opennote master in `assets/icon/icon_opaque.png`. After changing the master, run `submodules/flutter/bin/dart scripts/generate_apple_icons.dart` from the repository root and check `test/packaging_pipeline_test.dart`. The generator also updates the dark and tinted sources used by `icons_launcher`.

## Capture the current Apple UI

Run each command from the project root using the pinned Flutter SDK. The captures use isolated, temporary libraries. The gallery needs the Apple fonts used by `golden_screenshot`.

```sh
submodules/flutter/bin/flutter test --no-pub scripts/aso/capture_apple_screenshots_test.dart
submodules/flutter/bin/flutter test --no-pub test/aso/verify_apple_layouts.dart
submodules/flutter/bin/flutter test --no-pub --dart-define=ALL_SCREENSHOTS=true --name "for (iphone|ipad) in en" test/screenshot_goldens_test.dart
```

The first command renders seven English screenshots per device from the app's Flutter widgets. The output is RGB PNG at 1320 x 2868 under `build/appstore/iphone` and 2064 x 2752 under `build/appstore/ipad`. Inspect the saved titles, library covers, concealed Study Tape answer, template sheet and inverted ink before using the images.

The second command saves 74 layout previews in `build/apple-layouts`. It covers eight viewport and text scale combinations, all four tour steps, library views, settings, the upgrade sheet and the editor. Each preview checks iOS touch target sizes and accessible labels using Flutter's accessibility guidelines. Physical VoiceOver testing is a separate device check. It also opens a generated PDF and waits for a rendered page on both form factors. The upgrade previews use sample offers for layout testing. Exclude these previews from store assets.

The third command checks the Apple reference images under `metadata/en-US/images`. It does not update them.

### Device review before release

- On a clean install, skip onboarding, start a note, force quit and reopen it. Check the selected paper, title, handwriting and Study Tape state.
- With VoiceOver and larger text, navigate the library and editor, dismiss sheets, and confirm the purchase and restore actions are reachable.
- Rotate an iPad, resize the window, use Apple Pencil and export a page through the native share sheet.
- Use a sandbox Apple account to verify localized prices, introductory offer eligibility, cancellation, purchase and restore. Check offline recovery.
- Open the public terms and privacy URLs from outside the app and compare them with the bundled documents.

## Files in This Kit
- [`aso_master_strategy.md`](aso_master_strategy.md) — Keyword matrix, icon & screenshot CRO audit, 30s App Preview video script, 4 Custom Product Pages / Custom Store Listings, 90-day In-App Events calendar, 6-experiment A/B testing roadmap, and `ReviewPromptService` velocity loop.
- [`screenshot_storyboard.md`](screenshot_storyboard.md) — Exact 8-slide conversion storyboard (headlines `<= 5` words, subheads, studio color palettes, and platform dimensions).
- [`store_preview_gallery.html`](store_preview_gallery.html) — Visual contact sheet inspecting all generated App Store, iPad, Android, and Google Play Feature Graphic frames.
- [`../../scripts/aso/generate_store_frames.py`](../../scripts/aso/generate_store_frames.py) — Deterministic Pillow compositor that builds all store marketing frames from Opennote's existing UI screenshots/goldens and bundled fonts.

## 1-Line Run & Verify Command

Requires Python 3.10+ and `Pillow` (`pip install Pillow`). Run from the repository root:

```bash
python scripts/aso/generate_store_frames.py --output-dir build/aso_frames --preview-html docs/aso/store_preview_gallery.html --verify
```

### Generated Output Matrix
| Output Folder | Spec | Dimensions | Count |
| :--- | :--- | :--- | :--- |
| `build/aso_frames/ios_iphone_67/` | iOS App Store (iPhone 6.7") | `1290 × 2796` | 8 PNGs |
| `build/aso_frames/ios_ipad_129/` | iOS App Store (iPad Pro 12.9") | `2048 × 2732` | 8 PNGs |
| `build/aso_frames/android_phone/` | Google Play (Android Phone) | `1080 × 1920` | 8 PNGs |
| `build/aso_frames/google_play/` | Google Play Feature Graphic | `1024 × 500` | 1 PNG |

> **Note:** Generated PNGs are written to `build/aso_frames/` (or any `--output-dir` you choose) so the git repository stays lightweight and free of bloated binary duplicates.

## Updating Source UI Screenshots
When v2 Flutter golden screenshots are refreshed in `metadata/en-US/images/` or `test/goldens/`, re-run the 1-line command above to regenerate the entire 25-asset store suite in ~5 seconds.
