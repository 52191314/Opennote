#!/usr/bin/env python3
"""Opennote Apple App Store Screenshot & Preview Gallery Generator.

Generates 14 upload-ready Apple App Store marketing screenshots (RGB PNG,
zero alpha channel, exact App Store Connect pixel dimensions):
  - iPhone 6.9" (iPhone 16 Pro Max): 1320 x 2868 -> docs/aso/appstore/screenshots/iphone_6_9/
  - iPad 13"   (iPad Pro 13" M4):    2064 x 2752 -> docs/aso/appstore/screenshots/ipad_13/

Also writes `docs/aso/appstore/preview_gallery.html` for side-by-side visual
review across both device classes.

Rendered via headless Microsoft Edge / Google Chrome at 2x Retina scale, then
composited and verified via Pillow (`mode == "RGB"`, exact size, visual variance).

🤖 Generated wholely or partially with Gemini 4 Neon (XHigh); Google Antigravity
"""

from __future__ import annotations

import argparse
import html
import shutil
import subprocess
import sys
import tempfile
from dataclasses import dataclass
from pathlib import Path

from PIL import Image, ImageStat


REPO_ROOT = Path(__file__).resolve().parents[2]
APPSTORE_DIR = REPO_ROOT / "docs" / "aso" / "appstore"
SCREENSHOTS_DIR = APPSTORE_DIR / "screenshots"
GALLERY_PATH = APPSTORE_DIR / "preview_gallery.html"

BROWSER_CANDIDATES = (
    Path(r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"),
    Path(r"C:\Program Files\Microsoft\Edge\Application\msedge.exe"),
    Path(r"C:\Program Files\Google\Chrome\Application\chrome.exe"),
    Path(r"C:\Program Files (x86)\Google\Chrome\Application\chrome.exe"),
)


@dataclass(frozen=True)
class DeviceSpec:
    key: str
    folder: str
    label: str
    device_name: str
    width: int
    height: int
    scale: int = 2

    @property
    def logical_width(self) -> int:
        return self.width // self.scale

    @property
    def logical_height(self) -> int:
        return self.height // self.scale


@dataclass(frozen=True)
class SlideSpec:
    index: int
    slug: str
    title: str
    headline: str
    subhead: str
    bg: str
    dark: bool = False
    footnote: str = ""


DEVICES: tuple[DeviceSpec, ...] = (
    DeviceSpec(
        key="iphone",
        folder="iphone_6_9",
        label='iPhone 6.9"',
        device_name="iPhone 16 Pro Max",
        width=1320,
        height=2868,
    ),
    DeviceSpec(
        key="ipad",
        folder="ipad_13",
        label='iPad 13"',
        device_name='iPad Pro 13" (M4)',
        width=2064,
        height=2752,
    ),
)

SLIDES: tuple[SlideSpec, ...] = (
    SlideSpec(
        index=1,
        slug="01_hero_studio",
        title="Calm Hero Studio",
        headline="Write like it's paper",
        subhead=(
            "A calm studio for handwritten notes, diagrams, and PDFs"
            "—up to 120Hz with Apple Pencil."
        ),
        bg="#FBFBFD",
    ),
    SlideSpec(
        index=2,
        slug="02_pencil_layers",
        title="Apple Pencil Pro & Layers",
        headline="Precision ink and layers",
        subhead=(
            "Pressure-sensitive vector pens, Apple Pencil Pro squeeze & hover, "
            "and organized drawing layers."
        ),
        bg="#F2F2F7",
        footnote="Unlimited layers require Opennote Pro.",
    ),
    SlideSpec(
        index=3,
        slug="03_study_tape",
        title="Study Tape Active Recall",
        headline="Cover. Recall. Remember.",
        subhead=(
            "Study Tape hides answers until you tap, turning handwritten notes "
            "into quick active-recall quizzes."
        ),
        bg="#FBFBFD",
        footnote="Some Study Tape styles require Opennote Pro.",
    ),
    SlideSpec(
        index=4,
        slug="04_infinite_canvas",
        title="Infinite Canvas Mind Map",
        headline="Room for every idea",
        subhead=(
            "Zoom freely across an infinite dot-grid canvas, or switch to tidy "
            "paged notebooks anytime."
        ),
        bg="#F2F2F7",
        footnote="Infinite Canvas requires Opennote Pro.",
    ),
    SlideSpec(
        index=5,
        slug="05_oled_dark_pdf",
        title="OLED Dark Mode & PDF Dark Mode",
        headline="Easy on late nights",
        subhead=(
            "True-black OLED Dark Mode for notes and inverted PDFs designed "
            "for calm late-night study."
        ),
        bg="#000000",
        dark=True,
        footnote="App Dark Mode is free. PDF Dark Mode requires Opennote Pro.",
    ),
    SlideSpec(
        index=6,
        slug="06_icloud_privacy",
        title="Private iCloud Sync & Offline-First",
        headline="Yours. Private. Synced.",
        subhead=(
            "No account, no ads, no tracking. Sync privately across iPhone "
            "and iPad with your own iCloud Drive."
        ),
        bg="#FBFBFD",
    ),
    SlideSpec(
        index=7,
        slug="07_honest_pricing",
        title="Transparent Honest Pricing",
        headline="Honest pricing. Zero traps.",
        subhead=(
            "Start free forever, or try Opennote Pro free for 7 days. "
            "Cancel anytime in Apple Settings."
        ),
        bg="#FBFBFD",
        footnote=(
            "Subscriptions auto-renew unless canceled at least 24 hours "
            "before the end of the current period."
        ),
    ),
)


def find_browser() -> Path:
    for candidate in BROWSER_CANDIDATES:
        if candidate.exists():
            return candidate
    for cmd in ("msedge", "chrome", "google-chrome", "chromium"):
        resolved = shutil.which(cmd)
        if resolved:
            return Path(resolved)
    raise RuntimeError(
        "No Chromium/Edge executable found. Install Microsoft Edge or Google Chrome."
    )


def opennote_mark_svg(size: int = 38) -> str:
    return f"""
    <svg width="{size}" height="{size}" viewBox="0 0 64 64" fill="none" xmlns="http://www.w3.org/2000/svg">
      <rect width="64" height="64" rx="15" fill="#2563EB"/>
      <rect x="14" y="13" width="36" height="38" rx="6" fill="#FFFFFF"/>
      <path d="M21 24H39M21 31H35M21 38H30" stroke="#CBD5E1" stroke-width="2.4" stroke-linecap="round"/>
      <path d="M32 41L46 27L50 31L36 45L30.5 46.5L32 41Z" fill="#1D1D1F"/>
      <path d="M44 29L48 33" stroke="#FFFFFF" stroke-width="1.6" stroke-linecap="round"/>
    </svg>
    """


def status_bar_html(device: DeviceSpec, dark: bool) -> str:
    ink = "#F5F5F7" if dark else "#1D1D1F"
    if device.key == "iphone":
        return f"""
        <div class="status-bar iphone-status" style="color:{ink}">
          <span class="sb-time">9:41</span>
          <div class="dynamic-island"></div>
          <div class="sb-icons">
            <svg width="16" height="11" viewBox="0 0 16 11" fill="none">
              <rect x="0.5" y="7" width="2.5" height="3.5" rx="0.8" fill="{ink}"/>
              <rect x="4.5" y="5" width="2.5" height="5.5" rx="0.8" fill="{ink}"/>
              <rect x="8.5" y="2.8" width="2.5" height="7.7" rx="0.8" fill="{ink}"/>
              <rect x="12.5" y="0.6" width="2.5" height="9.9" rx="0.8" fill="{ink}"/>
            </svg>
            <svg width="15" height="11" viewBox="0 0 15 11" fill="none">
              <path d="M1.2 3.8C4.8 0.9 10.2 0.9 13.8 3.8" stroke="{ink}" stroke-width="1.45" stroke-linecap="round"/>
              <path d="M3.6 6.4C5.9 4.5 9.1 4.5 11.4 6.4" stroke="{ink}" stroke-width="1.45" stroke-linecap="round"/>
              <circle cx="7.5" cy="9.2" r="1.25" fill="{ink}"/>
            </svg>
            <svg width="24" height="12" viewBox="0 0 24 12" fill="none">
              <rect x="0.7" y="1.2" width="19.6" height="9.6" rx="2.7" stroke="{ink}" stroke-opacity="0.45" stroke-width="1.1"/>
              <rect x="2.2" y="2.7" width="16.6" height="6.6" rx="1.5" fill="{ink}"/>
              <path d="M21.8 4.2V7.8" stroke="{ink}" stroke-opacity="0.45" stroke-width="1.4" stroke-linecap="round"/>
            </svg>
          </div>
        </div>
        """
    return f"""
    <div class="status-bar ipad-status" style="color:{ink}">
      <div class="sb-left">
        <span class="sb-time">9:41</span>
        <span class="sb-date">Tue Jun 10</span>
      </div>
      <div class="sb-icons">
        <svg width="15" height="11" viewBox="0 0 15 11" fill="none">
          <path d="M1.2 3.8C4.8 0.9 10.2 0.9 13.8 3.8" stroke="{ink}" stroke-width="1.45" stroke-linecap="round"/>
          <path d="M3.6 6.4C5.9 4.5 9.1 4.5 11.4 6.4" stroke="{ink}" stroke-width="1.45" stroke-linecap="round"/>
          <circle cx="7.5" cy="9.2" r="1.25" fill="{ink}"/>
        </svg>
        <span class="sb-pct">100%</span>
        <svg width="24" height="12" viewBox="0 0 24 12" fill="none">
          <rect x="0.7" y="1.2" width="19.6" height="9.6" rx="2.7" stroke="{ink}" stroke-opacity="0.45" stroke-width="1.1"/>
          <rect x="2.2" y="2.7" width="16.6" height="6.6" rx="1.5" fill="{ink}"/>
          <path d="M21.8 4.2V7.8" stroke="{ink}" stroke-opacity="0.45" stroke-width="1.4" stroke-linecap="round"/>
        </svg>
      </div>
    </div>
    """


def floating_dock_html(active: str = "pen", dark: bool = False) -> str:
    tools = [
        ("pen", "M5 17L15 7L17 9L7 19L4 20L5 17Z"),
        ("marker", "M4 16L13 7L17 11L8 20H4V16Z"),
        ("eraser", "M6 16L14 8L19 13L13 19H8L6 16Z"),
        ("lasso", "M6 12C6 8 10 6 14 7C18 8 19 12 16 15C13 18 7 17 6 12Z"),
        ("shapes", "M5 16L10 6L15 16H5ZM14 9A3.5 3.5 0 1 1 14 16"),
        ("tape", "M4 9H20V15H4V9ZM8 9V15M16 9V15"),
    ]
    cls = "glass-dock dark" if dark else "glass-dock"
    accent = "#60A5FA" if dark else "#2563EB"
    muted = "#AEAEB2" if dark else "#48484A"
    items: list[str] = []
    for name, path_d in tools:
        is_act = name == active
        stroke = accent if is_act else muted
        act_cls = "dock-tool active" if is_act else "dock-tool"
        items.append(
            f'<div class="{act_cls}"><svg width="20" height="20" viewBox="0 0 24 24" '
            f'fill="none"><path d="{path_d}" stroke="{stroke}" stroke-width="1.8" '
            f'stroke-linecap="round" stroke-linejoin="round"/></svg></div>'
        )
    swatches = (
        '<div class="dock-sep"></div>'
        '<span class="swatch" style="background:#1D1D1F"></span>'
        '<span class="swatch active-swatch" style="background:#2563EB"></span>'
        '<span class="swatch" style="background:#D97706"></span>'
    )
    if dark:
        swatches = (
            '<div class="dock-sep"></div>'
            '<span class="swatch" style="background:#F5F5F7"></span>'
            '<span class="swatch active-swatch" style="background:#60A5FA"></span>'
            '<span class="swatch" style="background:#F59E0B"></span>'
        )
    return f'<div class="{cls}">{"".join(items)}{swatches}</div>'


# ---------------------------------------------------------------------------
# Slide 1: Calm Hero Studio
# ---------------------------------------------------------------------------
def slide_1_screen(device: DeviceSpec) -> str:
    is_ipad = device.key == "ipad"
    notebooks = [
        (
            "Organic Chemistry",
            "Today · 14 pages",
            "#2563EB",
            """
            <svg viewBox="0 0 160 120" class="thumb-svg">
              <path d="M18 24H142M18 44H142M18 64H142M18 84H142M18 104H142" stroke="#EEF2F6" stroke-width="1"/>
              <path d="M24 30C35 27 48 31 62 28C74 26 84 29 98 27" stroke="#1D1D1F" stroke-width="2" stroke-linecap="round" fill="none"/>
              <polygon points="55,54 70,45 85,54 85,72 70,81 55,72" stroke="#2563EB" stroke-width="2" fill="#EFF6FF"/>
              <path d="M85 54L104 45M85 72L104 82M55 72L38 82" stroke="#2563EB" stroke-width="1.8" stroke-linecap="round"/>
              <path d="M26 98C44 95 66 99 92 96C110 94 124 97 136 95" stroke="#64748B" stroke-width="1.6" stroke-linecap="round" fill="none"/>
            </svg>
            """,
        ),
        (
            "Linear Algebra",
            "Yesterday · 9 pages",
            "#0F766E",
            """
            <svg viewBox="0 0 160 120" class="thumb-svg">
              <path d="M20 20V105M45 20V105M70 20V105M95 20V105M120 20V105M145 20V105" stroke="#F1F5F9" stroke-width="1"/>
              <path d="M16 32H148M16 56H148M16 80H148M16 104H148" stroke="#F1F5F9" stroke-width="1"/>
              <path d="M36 92V28M24 80H136" stroke="#94A3B8" stroke-width="1.4" stroke-linecap="round"/>
              <path d="M36 80L106 36" stroke="#2563EB" stroke-width="2.4" stroke-linecap="round"/>
              <path d="M36 80L116 66" stroke="#0F766E" stroke-width="2.2" stroke-linecap="round"/>
              <path d="M106 36L116 66" stroke="#94A3B8" stroke-width="1.4" stroke-dasharray="3 3"/>
              <circle cx="106" cy="36" r="3" fill="#2563EB"/>
            </svg>
            """,
        ),
        (
            "Product Roadmap",
            "Jun 8 · Infinite",
            "#7C3AED",
            """
            <svg viewBox="0 0 160 120" class="thumb-svg">
              <rect x="20" y="22" width="46" height="26" rx="6" fill="#EFF6FF" stroke="#2563EB" stroke-width="1.4"/>
              <rect x="94" y="18" width="48" height="24" rx="6" fill="#F8FAFC" stroke="#CBD5E1" stroke-width="1.3"/>
              <rect x="94" y="54" width="48" height="24" rx="6" fill="#FEF3C7" stroke="#D97706" stroke-width="1.3"/>
              <rect x="34" y="76" width="46" height="24" rx="6" fill="#F8FAFC" stroke="#CBD5E1" stroke-width="1.3"/>
              <path d="M66 35C80 35 80 30 94 30M66 35C80 35 80 66 94 66M43 48V76" stroke="#64748B" stroke-width="1.5" fill="none"/>
            </svg>
            """,
        ),
        (
            "Daily Journal",
            "Jun 7 · 22 pages",
            "#D97706",
            """
            <svg viewBox="0 0 160 120" class="thumb-svg">
              <path d="M18 28H142M18 48H142M18 68H142M18 88H142" stroke="#F1F5F9" stroke-width="1"/>
              <path d="M24 23C40 20 58 24 76 22" stroke="#1D1D1F" stroke-width="2.2" stroke-linecap="round" fill="none"/>
              <path d="M24 44C52 42 84 46 128 43" stroke="#475569" stroke-width="1.7" stroke-linecap="round" fill="none"/>
              <path d="M24 64C48 62 76 65 112 63" stroke="#475569" stroke-width="1.7" stroke-linecap="round" fill="none"/>
              <path d="M24 84C54 81 82 85 104 83" stroke="#94A3B8" stroke-width="1.6" stroke-linecap="round" fill="none"/>
            </svg>
            """,
        ),
    ]
    cards_to_show = notebooks if is_ipad else notebooks[:2]
    cards_html = "".join(
        f"""
        <div class="note-card">
          <div class="note-thumb">{svg}</div>
          <div class="note-meta">
            <div class="note-name">{title}</div>
            <div class="note-sub">{sub}</div>
          </div>
        </div>
        """
        for title, sub, _, svg in cards_to_show
    )
    hero_page = """
    <div class="hero-open-note">
      <div class="hero-note-bar">
        <span class="hn-title">Calculus III — Lecture 12</span>
        <span class="hn-meta">120Hz · Vector Ink</span>
      </div>
      <svg viewBox="0 0 540 290" class="hero-note-svg">
        <defs>
          <pattern id="ruled1" width="540" height="32" patternUnits="userSpaceOnUse">
            <line x1="0" y1="31.5" x2="540" y2="31.5" stroke="#E5E7EB" stroke-width="1"/>
          </pattern>
        </defs>
        <rect width="540" height="290" fill="#FFFFFF"/>
        <rect width="540" height="290" fill="url(#ruled1)"/>
        <line x1="56" y1="0" x2="56" y2="290" stroke="#FECACA" stroke-width="1.2"/>
        <!-- Highlight strip -->
        <rect x="74" y="42" width="218" height="20" rx="5" fill="#DBEAFE" opacity="0.85"/>
        <!-- Handwritten Title -->
        <text x="76" y="57" font-family="'Segoe Print','Bradley Hand',cursive" font-size="20" font-weight="700" fill="#1D1D1F">Green's Theorem &amp; Flux</text>
        <!-- Handwritten equation -->
        <text x="76" y="92" font-family="'Segoe Print','Bradley Hand',cursive" font-size="16" fill="#2563EB">&#8750; (P dx + Q dy)  =  &#8748; (&#8706;Q/&#8706;x &#8722; &#8706;P/&#8706;y) dA</text>
        <text x="76" y="124" font-family="'Segoe Print','Bradley Hand',cursive" font-size="14" fill="#475569">• Counterclockwise boundary C encloses smooth region D</text>
        <text x="76" y="154" font-family="'Segoe Print','Bradley Hand',cursive" font-size="14" fill="#475569">• Circulation along edge = sum of local curl inside</text>
        <!-- Vector sketch of closed curve D -->
        <path d="M124 232C116 196 168 176 226 184C276 191 298 220 278 248C258 274 134 268 124 232Z" fill="#EFF6FF" stroke="#2563EB" stroke-width="2.4"/>
        <path d="M210 183L222 178L217 190" stroke="#2563EB" stroke-width="2" fill="none" stroke-linecap="round" stroke-linejoin="round"/>
        <text x="196" y="232" font-family="'Segoe Print','Bradley Hand',cursive" font-size="16" fill="#1E40AF">Region D</text>
        <text x="292" y="220" font-family="'Segoe Print','Bradley Hand',cursive" font-size="14" fill="#2563EB">&#8594; Boundary C</text>
        <!-- Mini vector arrows inside -->
        <path d="M362 246V182M348 232H492" stroke="#64748B" stroke-width="1.6" stroke-linecap="round"/>
        <path d="M362 232C396 224 426 198 468 188" stroke="#2563EB" stroke-width="2.6" fill="none" stroke-linecap="round"/>
        <circle cx="468" cy="188" r="4" fill="#2563EB"/>
        <text x="412" y="256" font-family="'Segoe Print','Bradley Hand',cursive" font-size="13" fill="#64748B">smooth vector curve</text>
      </svg>
    </div>
    """

    templates = """
    <div class="tpl-strip">
      <div class="tpl-item active"><div class="tpl-paper blank"></div><span>Blank</span></div>
      <div class="tpl-item"><div class="tpl-paper ruled"></div><span>Ruled</span></div>
      <div class="tpl-item"><div class="tpl-paper grid"></div><span>Grid</span></div>
      <div class="tpl-item"><div class="tpl-paper dots"></div><span>Dot</span></div>
      <div class="tpl-item"><div class="tpl-paper cornell"></div><span>Cornell</span></div>
    </div>
    """

    if is_ipad:
        return f"""
        <div class="app-screen light-studio ipad-split-studio">
          <aside class="ipad-rail">
            <div class="rail-brand">{opennote_mark_svg(34)}</div>
            <div class="rail-item active">Recent</div>
            <div class="rail-item">Folders</div>
            <div class="rail-item">Canvas</div>
            <div class="rail-item">Settings</div>
          </aside>
          <main class="studio-main">
            <div class="studio-top">
              <div>
                <div class="studio-h1">Notes</div>
                <div class="studio-sub">All Notebooks · iCloud Ready</div>
              </div>
              <div class="search-pill">
                <span class="search-ic">&#8981;</span> Search notes and folders
              </div>
            </div>
            {templates}
            <div class="notes-grid cols-4">{cards_html}</div>
            {hero_page}
            <div class="dock-anchor">{floating_dock_html("pen")}</div>
          </main>
        </div>
        """

    return f"""
    <div class="app-screen light-studio iphone-studio">
      <div class="studio-top-mobile">
        <div class="studio-h1">Notes</div>
        <div class="studio-plus">+</div>
      </div>
      <div class="search-pill full">
        <span class="search-ic">&#8981;</span> Search notes and folders
      </div>
      {templates}
      <div class="notes-grid cols-2">{cards_html}</div>
      {hero_page}
      <div class="dock-anchor">{floating_dock_html("pen")}</div>
    </div>
    """


# ---------------------------------------------------------------------------
# Slide 2: Apple Pencil Pro + Layers + Handwritten Notes
# ---------------------------------------------------------------------------
def slide_2_screen(device: DeviceSpec) -> str:
    is_ipad = device.key == "ipad"
    layers_popover = """
    <div class="layers-card">
      <div class="layers-head">
        <span>Layers</span>
        <span class="layers-add">+ New</span>
      </div>
      <div class="layer-row active">
        <span class="l-dot" style="background:#2563EB"></span>
        <span class="l-name">Highlights &amp; Callouts</span>
        <span class="l-flag">Active</span>
      </div>
      <div class="layer-row">
        <span class="l-dot" style="background:#1D1D1F"></span>
        <span class="l-name">Lecture Handwriting</span>
        <span class="l-eye">&#9673;</span>
      </div>
      <div class="layer-row">
        <span class="l-dot" style="background:#0F766E"></span>
        <span class="l-name">Unit Circle Diagram</span>
        <span class="l-eye">&#9673;</span>
      </div>
      <div class="layer-row muted">
        <span class="l-dot" style="background:#94A3B8"></span>
        <span class="l-name">Millimeter Grid</span>
        <span class="l-eye">Locked</span>
      </div>
    </div>
    """
    squeeze_wheel = """
    <div class="squeeze-palette">
      <div class="sq-label">Pencil Pro Squeeze</div>
      <div class="sq-ring">
        <span class="sq-node active">Pen</span>
        <span class="sq-node">Marker</span>
        <span class="sq-node">Eraser</span>
        <span class="sq-node">Undo</span>
      </div>
    </div>
    """
    pencil_svg = (
        """
        <svg class="apple-pencil-svg" viewBox="0 0 380 28" xmlns="http://www.w3.org/2000/svg">
          <defs>
            <linearGradient id="pBody" x1="0" y1="0" x2="0" y2="1">
              <stop offset="0%" stop-color="#FFFFFF"/>
              <stop offset="55%" stop-color="#F1F5F9"/>
              <stop offset="100%" stop-color="#CBD5E1"/>
            </linearGradient>
          </defs>
          <path d="M8 14L44 4H356C366 4 372 8 372 14C372 20 366 24 356 24H44L8 14Z" fill="url(#pBody)" stroke="#CBD5E1" stroke-width="0.9"/>
          <path d="M8 14L20 10.7V17.3L8 14Z" fill="#94A3B8"/>
          <line x1="44" y1="4.5" x2="44" y2="23.5" stroke="#E2E8F0" stroke-width="1"/>
          <text x="165" y="17.5" font-family="-apple-system,sans-serif" font-size="8.5" font-weight="600" fill="#94A3B8" letter-spacing="0.4">Pencil Pro</text>
        </svg>
        """
        if is_ipad
        else ""
    )

    canvas_svg = """
    <svg viewBox="0 0 600 500" class="editor-paper-svg">
      <defs>
        <pattern id="engGrid" width="24" height="24" patternUnits="userSpaceOnUse">
          <path d="M 24 0 L 0 0 0 24" fill="none" stroke="#EDF1F7" stroke-width="1"/>
        </pattern>
      </defs>
      <rect width="600" height="500" fill="#FFFFFF"/>
      <rect width="600" height="500" fill="url(#engGrid)"/>
      <!-- Header -->
      <rect x="28" y="28" width="260" height="26" rx="6" fill="#EFF6FF"/>
      <text x="38" y="47" font-family="'Segoe Print','Bradley Hand',cursive" font-size="21" font-weight="700" fill="#1D1D1F">Euler's Formula &amp; Signals</text>
      <text x="38" y="86" font-family="'Segoe Print','Bradley Hand',cursive" font-size="18" fill="#2563EB">e^(i&#952;)  =  cos(&#952;)  +  i&#183;sin(&#952;)</text>
      <text x="38" y="118" font-family="'Segoe Print','Bradley Hand',cursive" font-size="15" fill="#475569">1. Magnitude stays |e^(i&#952;)| = 1 on the unit circle</text>
      <text x="38" y="146" font-family="'Segoe Print','Bradley Hand',cursive" font-size="15" fill="#475569">2. Phase rotation &#952; maps frequency to oscillation</text>
      <!-- Unit circle diagram -->
      <line x1="64" y1="305" x2="310" y2="305" stroke="#94A3B8" stroke-width="1.6"/>
      <line x1="186" y1="186" x2="186" y2="424" stroke="#94A3B8" stroke-width="1.6"/>
      <circle cx="186" cy="305" r="88" fill="#F8FAFC" fill-opacity="0.7" stroke="#0F766E" stroke-width="2.2"/>
      <!-- Vector radius -->
      <line x1="186" y1="305" x2="248" y2="243" stroke="#2563EB" stroke-width="3" stroke-linecap="round"/>
      <line x1="248" y1="243" x2="248" y2="305" stroke="#D97706" stroke-width="2" stroke-dasharray="5 4"/>
      <line x1="186" y1="305" x2="248" y2="305" stroke="#2563EB" stroke-width="2.2"/>
      <path d="M214 305A28 28 0 0 0 206 285" stroke="#2563EB" stroke-width="2" fill="none"/>
      <circle cx="248" cy="243" r="5" fill="#2563EB"/>
      <text x="258" y="238" font-family="'Segoe Print','Bradley Hand',cursive" font-size="14" font-weight="700" fill="#2563EB">(cos &#952;, sin &#952;)</text>
      <text x="220" y="294" font-family="'Segoe Print','Bradley Hand',cursive" font-size="14" fill="#1D1D1F">&#952;</text>
      <text x="255" y="280" font-family="'Segoe Print','Bradley Hand',cursive" font-size="13" fill="#D97706">sin &#952;</text>
      <text x="200" y="324" font-family="'Segoe Print','Bradley Hand',cursive" font-size="13" fill="#2563EB">cos &#952;</text>
      <!-- Sine wave preview -->
      <path d="M342 305Q376 232 410 305T478 305T546 305" stroke="#2563EB" stroke-width="2.8" fill="none" stroke-linecap="round"/>
      <line x1="336" y1="305" x2="558" y2="305" stroke="#CBD5E1" stroke-width="1.4"/>
      <text x="364" y="346" font-family="'Segoe Print','Bradley Hand',cursive" font-size="14" fill="#475569">Harmonic projection f(t)</text>
      <!-- Hover cursor indicator -->
      <circle cx="248" cy="243" r="14" fill="#2563EB" fill-opacity="0.12" stroke="#2563EB" stroke-width="1.2" stroke-dasharray="3 3"/>
      <text x="40" y="464" font-family="'Segoe Print','Bradley Hand',cursive" font-size="14" fill="#64748B">Key identity:  e^(i&#960;) + 1 = 0  &#10003;</text>
    </svg>
    """

    return f"""
    <div class="app-screen editor-screen">
      <div class="editor-header">
        <div class="eh-pill">&#8249; Notes</div>
        <div class="eh-center">Signals &amp; Systems · Page 3</div>
        <div class="eh-pill accent-txt">Layers (4)</div>
      </div>
      <div class="editor-stage {'ipad-stage' if is_ipad else 'iphone-stage'}">
        <div class="paper-sheet">{canvas_svg}</div>
        <div class="editor-overlays {'ipad-ov' if is_ipad else 'iphone-ov'}">
          {layers_popover}
          {squeeze_wheel}
        </div>
        {pencil_svg}
      </div>
      <div class="dock-anchor">{floating_dock_html("pen")}</div>
    </div>
    """


# ---------------------------------------------------------------------------
# Slide 3: Study Tape Active Recall
# ---------------------------------------------------------------------------
def slide_3_screen(device: DeviceSpec) -> str:
    is_ipad = device.key == "ipad"
    return f"""
    <div class="app-screen editor-screen">
      <div class="editor-header">
        <div class="eh-pill">&#8249; Biology</div>
        <div class="eh-center">Cellular Respiration · Exam Prep</div>
        <div class="eh-pill">Quiz Mode</div>
      </div>
      <div class="study-sheet {'ipad-study' if is_ipad else 'iphone-study'}">
        <div class="cornell-head">
          <div>
            <div class="cornell-title">ATP Synthesis &amp; Pathways</div>
            <div class="cornell-sub">Biology 204 · Tap amber tape strips to test active recall</div>
          </div>
          <div class="recall-counter">1 of 3 revealed</div>
        </div>

        <div class="cornell-body">
          <div class="qa-row">
            <div class="qa-cue">1. Net ATP yield per glucose</div>
            <div class="qa-answer revealed">
              <div class="peeled-tape">
                <span class="peel-tag">Revealed</span>
                <span class="ans-hand">36–38 ATP via oxidative phosphorylation</span>
              </div>
              <div class="tape-curl"></div>
            </div>
          </div>

          <div class="qa-row">
            <div class="qa-cue">2. Final electron acceptor</div>
            <div class="qa-answer">
              <div class="amber-tape">
                <span class="tape-pattern"></span>
                <span class="tape-label">Tap to reveal answer</span>
              </div>
            </div>
          </div>

          <div class="qa-row">
            <div class="qa-cue">3. Where Krebs cycle occurs</div>
            <div class="qa-answer">
              <div class="amber-tape">
                <span class="tape-pattern"></span>
                <span class="tape-label">Tap to reveal answer</span>
              </div>
            </div>
          </div>

          <div class="pathway-box">
            <svg viewBox="0 0 540 120" class="pathway-svg">
              <rect x="14" y="34" width="128" height="48" rx="10" fill="#F8FAFC" stroke="#CBD5E1" stroke-width="1.5"/>
              <text x="78" y="55" text-anchor="middle" font-family="-apple-system,sans-serif" font-size="13" font-weight="600" fill="#1D1D1F">Glycolysis</text>
              <text x="78" y="72" text-anchor="middle" font-family="-apple-system,sans-serif" font-size="11" fill="#64748B">2 ATP · Cytosol</text>
              <path d="M144 58H190" stroke="#D97706" stroke-width="2.2" stroke-linecap="round"/>
              <path d="M184 52L192 58L184 64" stroke="#D97706" stroke-width="2.2" fill="none" stroke-linecap="round" stroke-linejoin="round"/>
              <rect x="196" y="34" width="140" height="48" rx="10" fill="#FFFBEB" stroke="#D97706" stroke-width="1.6"/>
              <text x="266" y="55" text-anchor="middle" font-family="-apple-system,sans-serif" font-size="13" font-weight="600" fill="#92400E">Citric Acid Cycle</text>
              <text x="266" y="72" text-anchor="middle" font-family="-apple-system,sans-serif" font-size="11" fill="#B45309">NADH + FADH2</text>
              <path d="M338 58H384" stroke="#D97706" stroke-width="2.2" stroke-linecap="round"/>
              <path d="M378 52L386 58L378 64" stroke="#D97706" stroke-width="2.2" fill="none" stroke-linecap="round" stroke-linejoin="round"/>
              <rect x="390" y="34" width="136" height="48" rx="10" fill="#EFF6FF" stroke="#2563EB" stroke-width="1.6"/>
              <text x="458" y="55" text-anchor="middle" font-family="-apple-system,sans-serif" font-size="13" font-weight="600" fill="#1E40AF">Electron Chain</text>
              <text x="458" y="72" text-anchor="middle" font-family="-apple-system,sans-serif" font-size="11" fill="#2563EB">32–34 ATP</text>
            </svg>
          </div>
        </div>
      </div>

      <div class="study-hud-pill">
        <span class="amber-dot"></span> Study Tape Active · Tap strip to peek · Hide All
      </div>
      <div class="dock-anchor">{floating_dock_html("tape")}</div>
    </div>
    """


# ---------------------------------------------------------------------------
# Slide 4: Infinite Canvas Mind Map
# ---------------------------------------------------------------------------
def slide_4_screen(device: DeviceSpec) -> str:
    is_ipad = device.key == "ipad"
    vb = "0 0 820 760" if is_ipad else "0 0 540 760"
    if is_ipad:
        mindmap_svg = f"""
        <svg viewBox="{vb}" class="mindmap-svg">
          <defs>
            <pattern id="dotGrid" width="24" height="24" patternUnits="userSpaceOnUse">
              <circle cx="12" cy="12" r="1.25" fill="#CBD5E1"/>
            </pattern>
          </defs>
          <rect width="820" height="760" fill="#FFFFFF"/>
          <rect width="820" height="760" fill="url(#dotGrid)"/>
          <!-- Branches -->
          <path d="M410 350C310 350 280 215 196 195" stroke="#2563EB" stroke-width="2.6" fill="none" stroke-linecap="round"/>
          <path d="M410 350C510 350 540 210 626 190" stroke="#0F766E" stroke-width="2.6" fill="none" stroke-linecap="round"/>
          <path d="M410 350C310 370 280 515 196 540" stroke="#7C3AED" stroke-width="2.6" fill="none" stroke-linecap="round"/>
          <path d="M410 350C510 370 545 515 626 540" stroke="#D97706" stroke-width="2.6" fill="none" stroke-linecap="round"/>
          <path d="M196 195C140 165 118 118 118 96" stroke="#93C5FD" stroke-width="1.8" fill="none"/>
          <path d="M626 190C676 155 702 120 710 92" stroke="#5EEAD4" stroke-width="1.8" fill="none"/>
          <!-- Central Node -->
          <rect x="308" y="302" width="204" height="96" rx="22" fill="#2563EB"/>
          <text x="410" y="344" text-anchor="middle" font-family="-apple-system,sans-serif" font-size="22" font-weight="700" fill="#FFFFFF">System Design</text>
          <text x="410" y="370" text-anchor="middle" font-family="-apple-system,sans-serif" font-size="13" fill="#DBEAFE">Infinite Canvas · Freeform</text>
          <!-- Top-Left: Architecture -->
          <rect x="52" y="136" width="204" height="114" rx="16" fill="#FFFFFF" stroke="#2563EB" stroke-width="1.6"/>
          <text x="72" y="168" font-family="-apple-system,sans-serif" font-size="16" font-weight="700" fill="#1D1D1F">Architecture</text>
          <text x="72" y="194" font-family="'Segoe Print','Bradley Hand',cursive" font-size="13" fill="#475569">• Local-first storage</text>
          <text x="72" y="216" font-family="'Segoe Print','Bradley Hand',cursive" font-size="13" fill="#475569">• Vector ink engine</text>
          <text x="72" y="238" font-family="'Segoe Print','Bradley Hand',cursive" font-size="13" fill="#2563EB">• 120Hz frame budget</text>
          <!-- Top-Right: Research -->
          <rect x="564" y="132" width="206" height="114" rx="16" fill="#FFFFFF" stroke="#0F766E" stroke-width="1.6"/>
          <text x="584" y="164" font-family="-apple-system,sans-serif" font-size="16" font-weight="700" fill="#1D1D1F">User Research</text>
          <text x="584" y="190" font-family="'Segoe Print','Bradley Hand',cursive" font-size="13" fill="#475569">• Medical &amp; STEM exams</text>
          <text x="584" y="212" font-family="'Segoe Print','Bradley Hand',cursive" font-size="13" fill="#475569">• Split View lectures</text>
          <text x="584" y="234" font-family="'Segoe Print','Bradley Hand',cursive" font-size="13" fill="#0F766E">• Zero clutter chrome</text>
          <!-- Bottom-Left: Sketch Card -->
          <rect x="52" y="484" width="210" height="128" rx="16" fill="#FFFFFF" stroke="#7C3AED" stroke-width="1.6"/>
          <text x="72" y="516" font-family="-apple-system,sans-serif" font-size="16" font-weight="700" fill="#1D1D1F">Flow Sketches</text>
          <rect x="74" y="534" width="54" height="28" rx="6" fill="#F5F3FF" stroke="#7C3AED" stroke-width="1.3"/>
          <path d="M128 548H156" stroke="#7C3AED" stroke-width="1.8"/>
          <rect x="156" y="534" width="84" height="28" rx="6" fill="#EFF6FF" stroke="#2563EB" stroke-width="1.3"/>
          <text x="101" y="552" text-anchor="middle" font-family="-apple-system,sans-serif" font-size="11" fill="#6D28D9">Draft</text>
          <text x="198" y="552" text-anchor="middle" font-family="-apple-system,sans-serif" font-size="11" fill="#1D4ED8">Export PDF</text>
          <text x="74" y="592" font-family="'Segoe Print','Bradley Hand',cursive" font-size="12.5" fill="#64748B">Snap shapes &amp; arrows cleanly</text>
          <!-- Bottom-Right: Milestones Sticky -->
          <rect x="560" y="484" width="210" height="128" rx="16" fill="#FFFBEB" stroke="#D97706" stroke-width="1.6"/>
          <text x="580" y="516" font-family="-apple-system,sans-serif" font-size="16" font-weight="700" fill="#92400E">Milestones</text>
          <text x="580" y="544" font-family="'Segoe Print','Bradley Hand',cursive" font-size="13" fill="#78350F">&#10003; iCloud Drive Sync</text>
          <text x="580" y="568" font-family="'Segoe Print','Bradley Hand',cursive" font-size="13" fill="#78350F">&#10003; Apple Pencil Pro</text>
          <text x="580" y="592" font-family="'Segoe Print','Bradley Hand',cursive" font-size="13" fill="#78350F">&#10003; Study Tape Recall</text>
          <!-- Handwritten margin callout -->
          <text x="318" y="660" font-family="'Segoe Print','Bradley Hand',cursive" font-size="16" fill="#64748B">Pan &amp; pinch anywhere — zero page walls</text>
        </svg>
        """
    else:
        mindmap_svg = f"""
        <svg viewBox="{vb}" class="mindmap-svg">
          <defs>
            <pattern id="dotGridM" width="22" height="22" patternUnits="userSpaceOnUse">
              <circle cx="11" cy="11" r="1.2" fill="#CBD5E1"/>
            </pattern>
          </defs>
          <rect width="540" height="760" fill="#FFFFFF"/>
          <rect width="540" height="760" fill="url(#dotGridM)"/>
          <path d="M270 350C270 265 162 245 144 195" stroke="#2563EB" stroke-width="2.5" fill="none"/>
          <path d="M270 350C270 265 378 245 396 195" stroke="#0F766E" stroke-width="2.5" fill="none"/>
          <path d="M270 410C270 495 162 515 144 565" stroke="#7C3AED" stroke-width="2.5" fill="none"/>
          <path d="M270 410C270 495 378 515 396 565" stroke="#D97706" stroke-width="2.5" fill="none"/>
          <!-- Central Node -->
          <rect x="158" y="330" width="224" height="92" rx="22" fill="#2563EB"/>
          <text x="270" y="372" text-anchor="middle" font-family="-apple-system,sans-serif" font-size="22" font-weight="700" fill="#FFFFFF">System Design</text>
          <text x="270" y="398" text-anchor="middle" font-family="-apple-system,sans-serif" font-size="13" fill="#DBEAFE">Infinite Canvas · Freeform</text>
          <!-- 4 Nodes -->
          <rect x="30" y="92" width="218" height="110" rx="16" fill="#FFFFFF" stroke="#2563EB" stroke-width="1.6"/>
          <text x="48" y="124" font-family="-apple-system,sans-serif" font-size="16" font-weight="700" fill="#1D1D1F">Architecture</text>
          <text x="48" y="152" font-family="'Segoe Print','Bradley Hand',cursive" font-size="13" fill="#475569">• Local-first storage</text>
          <text x="48" y="176" font-family="'Segoe Print','Bradley Hand',cursive" font-size="13" fill="#2563EB">• 120Hz vector ink</text>

          <rect x="292" y="92" width="218" height="110" rx="16" fill="#FFFFFF" stroke="#0F766E" stroke-width="1.6"/>
          <text x="310" y="124" font-family="-apple-system,sans-serif" font-size="16" font-weight="700" fill="#1D1D1F">Research</text>
          <text x="310" y="152" font-family="'Segoe Print','Bradley Hand',cursive" font-size="13" fill="#475569">• STEM &amp; lectures</text>
          <text x="310" y="176" font-family="'Segoe Print','Bradley Hand',cursive" font-size="13" fill="#0F766E">• Split View ready</text>

          <rect x="30" y="556" width="218" height="114" rx="16" fill="#FFFFFF" stroke="#7C3AED" stroke-width="1.6"/>
          <text x="48" y="588" font-family="-apple-system,sans-serif" font-size="16" font-weight="700" fill="#1D1D1F">Sketches</text>
          <text x="48" y="616" font-family="'Segoe Print','Bradley Hand',cursive" font-size="13" fill="#475569">• Auto shape snap</text>
          <text x="48" y="640" font-family="'Segoe Print','Bradley Hand',cursive" font-size="13" fill="#7C3AED">• Clean SVG export</text>

          <rect x="292" y="556" width="218" height="114" rx="16" fill="#FFFBEB" stroke="#D97706" stroke-width="1.6"/>
          <text x="310" y="588" font-family="-apple-system,sans-serif" font-size="16" font-weight="700" fill="#92400E">Milestones</text>
          <text x="310" y="616" font-family="'Segoe Print','Bradley Hand',cursive" font-size="13" fill="#78350F">&#10003; iCloud Sync</text>
          <text x="310" y="640" font-family="'Segoe Print','Bradley Hand',cursive" font-size="13" fill="#78350F">&#10003; Study Tape</text>
        </svg>
        """

    return f"""
    <div class="app-screen editor-screen">
      <div class="editor-header">
        <div class="eh-pill">&#8249; Boards</div>
        <div class="mode-seg">
          <span class="seg-active">Infinite</span>
          <span>Paged</span>
        </div>
        <div class="zoom-pill">68%</div>
      </div>
      <div class="mindmap-wrap">{mindmap_svg}</div>
      <div class="dock-anchor">{floating_dock_html("shapes")}</div>
    </div>
    """


# ---------------------------------------------------------------------------
# Slide 5: OLED Dark Mode + PDF Dark Mode
# ---------------------------------------------------------------------------
def slide_5_screen(device: DeviceSpec) -> str:
    is_ipad = device.key == "ipad"
    sidebar = (
        """
        <aside class="dark-outline">
          <div class="do-title">PDF Outline</div>
          <div class="do-item">1. Introduction</div>
          <div class="do-item">2. Embedding Space</div>
          <div class="do-item active">3. Scaled Attention</div>
          <div class="do-item">4. Layer Normalization</div>
          <div class="do-item">5. Benchmarks</div>
          <div class="do-divider"></div>
          <div class="do-meta">True-Black OLED<br/>PDF Invert: On</div>
        </aside>
        """
        if is_ipad
        else ""
    )
    return f"""
    <div class="app-screen dark-oled-screen">
      <div class="editor-header dark">
        <div class="eh-pill dark">&#8249; Papers</div>
        <div class="eh-center dark">Attention_Notes.pdf · p. 4</div>
        <div class="eh-pill dark accent-dark">PDF Dark</div>
      </div>
      <div class="dark-body {'ipad-dark-body' if is_ipad else ''}">
        {sidebar}
        <div class="dark-pdf-page">
          <div class="pdf-sec">SECTION 3.2 · SCALED DOT-PRODUCT ATTENTION</div>
          <div class="pdf-h2">Vector Similarity &amp; Scaling Factor</div>
          <p class="pdf-p">
            For queries <span class="hl-cobalt">Q</span>, keys <span class="hl-cobalt">K</span>, and values <span class="hl-cobalt">V</span>,
            dot products grow large in magnitude as dimension d<sub>k</sub> increases, pushing softmax into
            small-gradient regions. Dividing by &#8730;d<sub>k</sub> preserves numerical stability.
          </p>
          <div class="pdf-eq-box">
            Attention(Q, K, V) = softmax( QK<sup>T</sup> / &#8730;d<sub>k</sub> ) V
          </div>
          <!-- Handwritten dark-mode annotations -->
          <svg viewBox="0 0 540 240" class="dark-ink-svg">
            <path d="M24 38C56 18 112 18 148 34" stroke="#60A5FA" stroke-width="2.6" fill="none" stroke-linecap="round"/>
            <text x="164" y="42" font-family="'Segoe Print','Bradley Hand',cursive" font-size="16" fill="#60A5FA">&#8592; keeps variance = 1.0!</text>
            <rect x="24" y="68" width="232" height="24" rx="6" fill="#1D4ED8" fill-opacity="0.35"/>
            <text x="34" y="85" font-family="'Segoe Print','Bradley Hand',cursive" font-size="15" fill="#F5F5F7">Key exam question: why divide?</text>
            <text x="34" y="118" font-family="'Segoe Print','Bradley Hand',cursive" font-size="14" fill="#AEAEB2">• Without &#8730;d_k, logits saturate softmax</text>
            <text x="34" y="144" font-family="'Segoe Print','Bradley Hand',cursive" font-size="14" fill="#AEAEB2">• Gradients vanish during backprop</text>
            <!-- Mini attention matrix diagram -->
            <rect x="336" y="68" width="166" height="128" rx="12" fill="#1C1C1E" stroke="#38383A" stroke-width="1.4"/>
            <text x="419" y="92" text-anchor="middle" font-family="-apple-system,sans-serif" font-size="12" font-weight="600" fill="#F5F5F7">Attention Weights</text>
            <rect x="360" y="106" width="28" height="22" rx="4" fill="#60A5FA" fill-opacity="0.85"/>
            <rect x="394" y="106" width="28" height="22" rx="4" fill="#60A5FA" fill-opacity="0.25"/>
            <rect x="428" y="106" width="28" height="22" rx="4" fill="#60A5FA" fill-opacity="0.15"/>
            <rect x="462" y="106" width="24" height="22" rx="4" fill="#60A5FA" fill-opacity="0.1"/>
            <rect x="360" y="134" width="28" height="22" rx="4" fill="#60A5FA" fill-opacity="0.2"/>
            <rect x="394" y="134" width="28" height="22" rx="4" fill="#60A5FA" fill-opacity="0.9"/>
            <rect x="428" y="134" width="28" height="22" rx="4" fill="#60A5FA" fill-opacity="0.35"/>
            <rect x="462" y="134" width="24" height="22" rx="4" fill="#60A5FA" fill-opacity="0.15"/>
            <rect x="360" y="162" width="28" height="22" rx="4" fill="#60A5FA" fill-opacity="0.12"/>
            <rect x="394" y="162" width="28" height="22" rx="4" fill="#60A5FA" fill-opacity="0.3"/>
            <rect x="428" y="162" width="28" height="22" rx="4" fill="#60A5FA" fill-opacity="0.85"/>
            <rect x="462" y="162" width="24" height="22" rx="4" fill="#60A5FA" fill-opacity="0.4"/>
            <text x="34" y="210" font-family="'Segoe Print','Bradley Hand',cursive" font-size="14" fill="#60A5FA">Review Ch. 4 before Thursday quiz &#9733;</text>
          </svg>
        </div>
      </div>
      <div class="dock-anchor">{floating_dock_html("marker", dark=True)}</div>
    </div>
    """


# ---------------------------------------------------------------------------
# Slide 6: Private iCloud Sync + Offline-First
# ---------------------------------------------------------------------------
def slide_6_screen(device: DeviceSpec) -> str:
    is_ipad = device.key == "ipad"
    icloud_card = """
    <div class="ios-group-section">
      <div class="ios-sec-label">ICLOUD DRIVE SYNC</div>
      <div class="ios-group-card">
        <div class="ios-row">
          <div class="ios-row-main">
            <div class="ios-row-title">iCloud Drive Sync</div>
            <div class="ios-row-sub">Synced · Just now · 24 notebooks</div>
          </div>
          <div class="ios-switch on"><div class="ios-knob"></div></div>
        </div>
        <div class="ios-divider"></div>
        <div class="ios-row">
          <div class="ios-row-main">
            <div class="ios-row-title">Connected Devices</div>
            <div class="ios-row-sub">iPhone 16 Pro Max · iPad Pro 13"</div>
          </div>
          <div class="status-green">Active</div>
        </div>
        <div class="ios-divider"></div>
        <div class="ios-row">
          <div class="ios-row-main">
            <div class="ios-row-title">Storage Location</div>
            <div class="ios-row-sub">Personal iCloud Drive · Local-First</div>
          </div>
          <div class="ios-chevron">Files &#8250;</div>
        </div>
      </div>
    </div>
    """

    privacy_card = """
    <div class="ios-group-section">
      <div class="ios-sec-label">PRIVACY GUARANTEE</div>
      <div class="ios-group-card">
        <div class="priv-row"><span class="green-chk">&#10003;</span><div><div class="ios-row-title">Works 100% offline</div><div class="ios-row-sub">Every note lives on your device first—flights, lecture halls, anywhere.</div></div></div>
        <div class="ios-divider"></div>
        <div class="priv-row"><span class="green-chk">&#10003;</span><div><div class="ios-row-title">No account required</div><div class="ios-row-sub">Open the app and start writing immediately. Zero login walls.</div></div></div>
        <div class="ios-divider"></div>
        <div class="priv-row"><span class="green-chk">&#10003;</span><div><div class="ios-row-title">Zero ads or tracking</div><div class="ios-row-sub">No ad SDKs, no data brokers, and Opennote never sees your notes.</div></div></div>
        <div class="ios-divider"></div>
        <div class="priv-row"><span class="green-chk">&#10003;</span><div><div class="ios-row-title">Open formats &amp; full ownership</div><div class="ios-row-sub">Export clean vector PDFs and SVGs anytime. Your notes stay yours.</div></div></div>
      </div>
    </div>
    """

    sync_diagram = """
    <div class="sync-visual-card">
      <div class="sync-node">
        <div class="sn-icon">iPad Pro</div>
        <div class="sn-sub">120Hz Pencil</div>
      </div>
      <div class="sync-bridge">
        <div class="sync-line"></div>
        <div class="sync-cloud">iCloud Drive</div>
        <div class="sync-line"></div>
      </div>
      <div class="sync-node">
        <div class="sn-icon">iPhone</div>
        <div class="sn-sub">Always synced</div>
      </div>
    </div>
    """

    if is_ipad:
        return f"""
        <div class="app-screen ios-grouped-screen ipad-settings-wrap">
          <div class="settings-top-lockup">
            {opennote_mark_svg(44)}
            <div>
              <div class="studio-h1">Privacy &amp; Sync</div>
              <div class="studio-sub">Your notes stay private on your device and in your personal iCloud Drive.</div>
            </div>
          </div>
          {sync_diagram}
          <div class="ipad-two-col">
            <div>{icloud_card}</div>
            <div>{privacy_card}</div>
          </div>
        </div>
        """

    return f"""
    <div class="app-screen ios-grouped-screen iphone-settings-wrap">
      <div class="settings-top-lockup compact">
        {opennote_mark_svg(36)}
        <div class="studio-h1">Privacy &amp; Sync</div>
      </div>
      {sync_diagram}
      {icloud_card}
      {privacy_card}
    </div>
    """


# ---------------------------------------------------------------------------
# Slide 7: Transparent Honest Pricing
# ---------------------------------------------------------------------------
def slide_7_screen(device: DeviceSpec) -> str:
    is_ipad = device.key == "ipad"
    plans_html = """
    <div class="plan-card selected">
      <div class="plan-top">
        <div>
          <div class="plan-name">Opennote Pro · Annual</div>
          <div class="plan-desc">7-day free trial · Billed annually</div>
        </div>
        <div class="plan-price-col">
          <div class="plan-price">$9.99<span class="plan-per">/yr</span></div>
          <div class="plan-eq">$0.83/mo · Best Value</div>
        </div>
      </div>
    </div>

    <div class="plan-card">
      <div class="plan-top">
        <div>
          <div class="plan-name">Student &amp; Educator</div>
          <div class="plan-desc">7-day free trial · Billed annually</div>
        </div>
        <div class="plan-price-col">
          <div class="plan-price">$4.99<span class="plan-per">/yr</span></div>
          <div class="plan-eq">$0.42/mo</div>
        </div>
      </div>
    </div>

    <div class="plan-card">
      <div class="plan-top">
        <div>
          <div class="plan-name">Lifetime Studio</div>
          <div class="plan-desc">One-time purchase · No subscription</div>
        </div>
        <div class="plan-price-col">
          <div class="plan-price">$23.99</div>
          <div class="plan-eq">Pay once, own forever</div>
        </div>
      </div>
    </div>

    <div class="plan-card">
      <div class="plan-top">
        <div>
          <div class="plan-name">Monthly Pro</div>
          <div class="plan-desc">Flexible · Billed monthly</div>
        </div>
        <div class="plan-price-col">
          <div class="plan-price">$1.69<span class="plan-per">/mo</span></div>
          <div class="plan-eq">Cancel anytime</div>
        </div>
      </div>
    </div>
    """

    benefits = """
    <div class="pro-benefits-card">
      <div class="pb-item"><span class="green-chk">&#10003;</span> Infinite Canvas &amp; Unlimited Layers</div>
      <div class="pb-item"><span class="green-chk">&#10003;</span> Study Tape Pro &amp; Paper Templates</div>
      <div class="pb-item"><span class="green-chk">&#10003;</span> PDF Dark Mode &amp; Clean Vector Export</div>
      <div class="pb-item"><span class="green-chk">&#10003;</span> Free tier includes unlimited notebooks forever</div>
    </div>
    """

    return f"""
    <div class="app-screen pricing-screen {'ipad-pricing' if is_ipad else 'iphone-pricing'}">
      <div class="sheet-grabber"></div>
      <div class="pricing-head">
        {opennote_mark_svg(44 if is_ipad else 38)}
        <div class="pricing-title">Opennote Pro</div>
        <div class="pricing-sub">Calm tools for deep thinking. No dark patterns, no nagging.</div>
      </div>

      <div class="pricing-layout {'ipad-price-grid' if is_ipad else ''}">
        <div class="plans-stack">{plans_html}</div>
        {benefits}
      </div>

      <div class="pricing-footer">
        <div class="cta-primary">Try Pro Free for 7 Days</div>
        <div class="cta-footnote">7 days free, then $9.99/year · Cancel anytime in Apple Settings</div>
        <div class="legal-row">
          <span>Restore Purchases</span>
          <span>·</span>
          <span>Terms of Use</span>
          <span>·</span>
          <span>Privacy Policy</span>
        </div>
      </div>
    </div>
    """


def render_screen(slide: SlideSpec, device: DeviceSpec) -> str:
    dispatch = {
        1: slide_1_screen,
        2: slide_2_screen,
        3: slide_3_screen,
        4: slide_4_screen,
        5: slide_5_screen,
        6: slide_6_screen,
        7: slide_7_screen,
    }
    return dispatch[slide.index](device)


def build_slide_html(slide: SlideSpec, device: DeviceSpec) -> str:
    w = device.logical_width
    h = device.logical_height
    is_ipad = device.key == "ipad"
    headline_color = "#F5F5F7" if slide.dark else "#1D1D1F"
    subhead_color = "#AEAEB2" if slide.dark else "#6C6C70"
    footnote_color = "#8E8E93" if slide.dark else "#86868B"
    bezel_bg = "#1D1D1F" if not slide.dark else "#2C2C2E"
    bezel_border = "#D1D1D6" if not slide.dark else "#48484A"
    screen_bg = "#000000" if slide.dark else "#FFFFFF"
    home_bar = "#F5F5F7" if slide.dark else "#1D1D1F"

    footnote_html = (
        f'<div class="slide-footnote" style="color:{footnote_color}">'
        f"{html.escape(slide.footnote)}</div>"
        if slide.footnote
        else '<div class="slide-footnote"></div>'
    )

    return f"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8" />
<style>
  * {{ box-sizing: border-box; margin: 0; padding: 0; }}
  html, body {{
    width: {w}px;
    height: {h}px;
    overflow: hidden;
    background: {slide.bg};
    font-family: -apple-system, BlinkMacSystemFont, "SF Pro Display", "SF Pro Text",
                 "Segoe UI", "Inter", system-ui, sans-serif;
    -webkit-font-smoothing: antialiased;
    text-rendering: optimizeLegibility;
  }}
  .frame {{
    width: {w}px;
    height: {h}px;
    display: flex;
    flex-direction: column;
    align-items: center;
    padding: {'46px 48px 26px' if is_ipad else '56px 40px 28px'};
  }}
  .copy-zone {{
    width: 100%;
    text-align: center;
    margin-bottom: {'26px' if is_ipad else '30px'};
    flex-shrink: 0;
  }}
  .headline {{
    font-size: {'60px' if is_ipad else '52px'};
    font-weight: 700;
    letter-spacing: -0.032em;
    line-height: 1.07;
    color: {headline_color};
    margin-bottom: 14px;
  }}
  .subhead {{
    font-size: {'23px' if is_ipad else '21px'};
    font-weight: 400;
    letter-spacing: -0.01em;
    line-height: 1.38;
    color: {subhead_color};
    max-width: {'780px' if is_ipad else '550px'};
    margin: 0 auto;
  }}
  .device-shell {{
    width: {'912px' if is_ipad else '566px'};
    flex: 1;
    min-height: 0;
    background: {bezel_bg};
    border-radius: {'40px' if is_ipad else '58px'};
    padding: {'15px' if is_ipad else '13px'};
    border: 1.5px solid {bezel_border};
    box-shadow: {'0 26px 64px rgba(0,0,0,0.45)' if slide.dark else '0 24px 64px rgba(15,23,42,0.11), 0 4px 12px rgba(15,23,42,0.05)'};
    display: flex;
    flex-direction: column;
  }}
  .device-screen {{
    flex: 1;
    min-height: 0;
    background: {screen_bg};
    border-radius: {'26px' if is_ipad else '46px'};
    overflow: hidden;
    display: flex;
    flex-direction: column;
    position: relative;
  }}
  .status-bar {{
    height: {'32px' if is_ipad else '48px'};
    padding: {'0 22px' if is_ipad else '0 26px'};
    display: flex;
    align-items: center;
    justify-content: space-between;
    font-size: 13px;
    font-weight: 600;
    flex-shrink: 0;
    background: transparent;
    position: relative;
    z-index: 5;
  }}
  .sb-left {{ display: flex; gap: 10px; align-items: center; }}
  .sb-date {{ font-weight: 500; opacity: 0.72; }}
  .sb-icons {{ display: flex; gap: 6px; align-items: center; }}
  .sb-pct {{ font-size: 12px; font-weight: 600; font-variant-numeric: tabular-nums; }}
  .dynamic-island {{
    width: 118px;
    height: 30px;
    background: #000000;
    border-radius: 18px;
    position: absolute;
    left: 50%;
    top: 9px;
    transform: translateX(-50%);
  }}
  .screen-content {{
    flex: 1;
    min-height: 0;
    display: flex;
    flex-direction: column;
    position: relative;
  }}
  .home-indicator-wrap {{
    height: 20px;
    display: flex;
    align-items: center;
    justify-content: center;
    flex-shrink: 0;
  }}
  .home-indicator {{
    width: {'180px' if is_ipad else '140px'};
    height: 5px;
    border-radius: 999px;
    background: {home_bar};
    opacity: 0.25;
  }}
  .slide-footnote {{
    height: 28px;
    margin-top: 14px;
    font-size: {'14px' if is_ipad else '13px'};
    font-weight: 400;
    text-align: center;
    line-height: 28px;
    flex-shrink: 0;
  }}

  /* Shared App Chrome */
  .app-screen {{
    flex: 1;
    min-height: 0;
    display: flex;
    flex-direction: column;
    position: relative;
    overflow: hidden;
  }}
  .light-studio {{ background: #FBFBFD; color: #1D1D1F; }}
  .ipad-split-studio {{ flex-direction: row; }}
  .ipad-rail {{
    width: 104px;
    background: #F2F2F7;
    border-right: 1px solid #E5E5EA;
    padding: 18px 12px;
    display: flex;
    flex-direction: column;
    align-items: center;
    gap: 10px;
  }}
  .rail-brand {{ margin-bottom: 14px; }}
  .rail-item {{
    width: 100%;
    text-align: center;
    padding: 10px 6px;
    border-radius: 10px;
    font-size: 13px;
    font-weight: 500;
    color: #6C6C70;
  }}
  .rail-item.active {{
    background: rgba(37,99,235,0.12);
    color: #2563EB;
    font-weight: 600;
  }}
  .studio-main {{
    flex: 1;
    min-width: 0;
    padding: 16px 24px 72px;
    display: flex;
    flex-direction: column;
    gap: 14px;
    position: relative;
  }}
  .iphone-studio {{
    padding: 6px 18px 72px;
    gap: 12px;
  }}
  .studio-top {{
    display: flex;
    justify-content: space-between;
    align-items: center;
    gap: 14px;
  }}
  .studio-top-mobile {{
    display: flex;
    justify-content: space-between;
    align-items: center;
  }}
  .studio-h1 {{
    font-size: {'28px' if is_ipad else '26px'};
    font-weight: 700;
    letter-spacing: -0.025em;
    color: #1D1D1F;
  }}
  .studio-sub {{ font-size: 13px; color: #6C6C70; margin-top: 2px; }}
  .studio-plus {{
    width: 34px;
    height: 34px;
    border-radius: 50%;
    background: #2563EB;
    color: #FFFFFF;
    font-size: 22px;
    line-height: 32px;
    text-align: center;
    font-weight: 500;
  }}
  .search-pill {{
    background: rgba(118,118,128,0.12);
    border-radius: 12px;
    padding: 9px 14px;
    font-size: 13.5px;
    color: #6C6C70;
    min-width: 240px;
    display: flex;
    align-items: center;
    gap: 8px;
  }}
  .search-pill.full {{ width: 100%; }}
  .search-ic {{ font-size: 15px; opacity: 0.7; }}

  /* Template Strip */
  .tpl-strip {{
    display: flex;
    gap: 10px;
  }}
  .tpl-item {{
    flex: 1;
    background: #FFFFFF;
    border: 1px solid #E5E5EA;
    border-radius: 12px;
    padding: 8px;
    display: flex;
    flex-direction: column;
    align-items: center;
    gap: 5px;
    font-size: 11.5px;
    font-weight: 500;
    color: #48484A;
  }}
  .tpl-item.active {{ border-color: #2563EB; color: #2563EB; }}
  .tpl-paper {{
    width: 100%;
    height: {'34px' if is_ipad else '28px'};
    border-radius: 6px;
    border: 1px solid #E5E7EB;
    background: #FFFFFF;
  }}
  .tpl-paper.ruled {{
    background: repeating-linear-gradient(to bottom, #FFFFFF 0 6px, #E2E8F0 6px 7px);
  }}
  .tpl-paper.grid {{
    background-image: linear-gradient(to right, #E2E8F0 1px, transparent 1px),
                      linear-gradient(to bottom, #E2E8F0 1px, transparent 1px);
    background-size: 8px 8px;
  }}
  .tpl-paper.dots {{
    background-image: radial-gradient(#CBD5E1 1px, transparent 1px);
    background-size: 7px 7px;
  }}
  .tpl-paper.cornell {{
    background: linear-gradient(to right, #EFF6FF 0 28%, #E2E8F0 28% 30%, #FFFFFF 30%);
  }}

  /* Notebook Grid */
  .notes-grid {{ display: grid; gap: 12px; }}
  .notes-grid.cols-4 {{ grid-template-columns: repeat(4, 1fr); }}
  .notes-grid.cols-2 {{ grid-template-columns: repeat(2, 1fr); }}
  .note-card {{
    background: #FFFFFF;
    border: 1px solid #E5E5EA;
    border-radius: 14px;
    overflow: hidden;
    box-shadow: 0 2px 10px rgba(15,23,42,0.04);
  }}
  .note-thumb {{
    background: #F8FAFC;
    border-bottom: 1px solid #F1F5F9;
    padding: 6px;
  }}
  .thumb-svg {{ width: 100%; height: {'92px' if is_ipad else '94px'}; display: block; }}
  .note-meta {{ padding: 9px 11px 10px; }}
  .note-name {{ font-size: 13px; font-weight: 600; color: #1D1D1F; }}
  .note-sub {{ font-size: 11px; color: #6C6C70; margin-top: 2px; }}

  /* Hero Open Note */
  .hero-open-note {{
    flex: 1;
    min-height: 0;
    background: #FFFFFF;
    border: 1px solid #E5E5EA;
    border-radius: 16px;
    overflow: hidden;
    display: flex;
    flex-direction: column;
    box-shadow: 0 6px 24px rgba(15,23,42,0.06);
  }}
  .hero-note-bar {{
    padding: 10px 14px;
    border-bottom: 1px solid #E5E5EA;
    display: flex;
    justify-content: space-between;
    align-items: center;
    background: #FBFBFD;
  }}
  .hn-title {{ font-size: 13px; font-weight: 600; color: #1D1D1F; }}
  .hn-meta {{ font-size: 11.5px; color: #2563EB; font-weight: 600; }}
  .hero-note-svg {{ width: 100%; flex: 1; min-height: 0; display: block; }}

  /* Floating Frosted Glass Dock */
  .dock-anchor {{
    position: absolute;
    left: 0;
    right: 0;
    bottom: 14px;
    display: flex;
    justify-content: center;
    z-index: 10;
  }}
  .glass-dock {{
    background: rgba(255,255,255,0.88);
    backdrop-filter: blur(20px);
    border: 1px solid #E5E5EA;
    border-radius: 999px;
    padding: 7px 14px;
    display: flex;
    align-items: center;
    gap: 7px;
    box-shadow: 0 10px 28px rgba(15,23,42,0.12), inset 0 1px 0 rgba(255,255,255,0.9);
  }}
  .glass-dock.dark {{
    background: rgba(44,44,46,0.86);
    border-color: #38383A;
    box-shadow: 0 12px 32px rgba(0,0,0,0.55), inset 0 1px 0 rgba(255,255,255,0.16);
  }}
  .dock-tool {{
    width: 34px;
    height: 34px;
    border-radius: 50%;
    display: flex;
    align-items: center;
    justify-content: center;
  }}
  .dock-tool.active {{ background: rgba(37,99,235,0.12); }}
  .glass-dock.dark .dock-tool.active {{ background: rgba(96,165,250,0.2); }}
  .dock-sep {{ width: 1px; height: 20px; background: #E5E5EA; margin: 0 3px; }}
  .glass-dock.dark .dock-sep {{ background: #48484A; }}
  .swatch {{
    width: 18px;
    height: 18px;
    border-radius: 50%;
    display: inline-block;
    border: 2px solid transparent;
  }}
  .swatch.active-swatch {{ box-shadow: 0 0 0 2px #FFFFFF, 0 0 0 3.5px #2563EB; }}
  .glass-dock.dark .swatch.active-swatch {{ box-shadow: 0 0 0 2px #2C2C2E, 0 0 0 3.5px #60A5FA; }}

  /* Editor Header & Slide 2 */
  .editor-screen {{ background: #F2F2F7; padding-bottom: 66px; }}
  .editor-header {{
    padding: 8px 16px 10px;
    display: flex;
    justify-content: space-between;
    align-items: center;
    gap: 10px;
    flex-shrink: 0;
  }}
  .eh-pill {{
    background: rgba(255,255,255,0.9);
    border: 1px solid #E5E5EA;
    border-radius: 999px;
    padding: 6px 13px;
    font-size: 12.5px;
    font-weight: 600;
    color: #1D1D1F;
  }}
  .eh-pill.accent-txt {{ color: #2563EB; }}
  .eh-pill.dark {{
    background: rgba(44,44,46,0.9);
    border-color: #38383A;
    color: #F5F5F7;
  }}
  .eh-pill.accent-dark {{ color: #60A5FA; }}
  .eh-center {{
    font-size: 13px;
    font-weight: 600;
    color: #48484A;
  }}
  .eh-center.dark {{ color: #AEAEB2; }}
  .editor-stage {{
    flex: 1;
    min-height: 0;
    padding: 0 16px;
    display: flex;
    gap: 14px;
    position: relative;
  }}
  .editor-stage.iphone-stage {{ flex-direction: column; }}
  .paper-sheet {{
    flex: 1;
    min-height: 0;
    background: #FFFFFF;
    border: 1px solid #E5E5EA;
    border-radius: 16px;
    overflow: hidden;
    box-shadow: 0 4px 18px rgba(15,23,42,0.05);
  }}
  .editor-paper-svg {{ width: 100%; height: 100%; display: block; }}
  .editor-overlays.ipad-ov {{
    width: 248px;
    display: flex;
    flex-direction: column;
    gap: 12px;
    flex-shrink: 0;
  }}
  .editor-overlays.iphone-ov {{
    display: flex;
    flex-direction: column;
    gap: 10px;
    flex-shrink: 0;
  }}
  .layers-card {{
    background: rgba(255,255,255,0.94);
    border: 1px solid #E5E5EA;
    border-radius: 16px;
    padding: 12px;
    box-shadow: 0 8px 24px rgba(15,23,42,0.07);
  }}
  .layers-head {{
    display: flex;
    justify-content: space-between;
    font-size: 13px;
    font-weight: 700;
    color: #1D1D1F;
    margin-bottom: 9px;
  }}
  .layers-add {{ color: #2563EB; font-weight: 600; }}
  .layer-row {{
    display: flex;
    align-items: center;
    gap: 8px;
    padding: 8px 10px;
    border-radius: 10px;
    font-size: 12.5px;
    color: #1D1D1F;
  }}
  .layer-row.active {{
    background: #EFF6FF;
    color: #1E40AF;
    font-weight: 600;
  }}
  .layer-row.muted {{ color: #8E8E93; }}
  .l-dot {{ width: 8px; height: 8px; border-radius: 50%; flex-shrink: 0; }}
  .l-name {{ flex: 1; }}
  .l-flag {{ font-size: 11px; color: #2563EB; font-weight: 600; }}
  .l-eye {{ font-size: 11px; color: #8E8E93; }}
  .squeeze-palette {{
    background: #FFFFFF;
    border: 1px solid #E5E5EA;
    border-radius: 16px;
    padding: 11px 12px;
  }}
  .sq-label {{
    font-size: 11.5px;
    font-weight: 600;
    color: #6C6C70;
    margin-bottom: 8px;
  }}
  .sq-ring {{ display: flex; gap: 6px; }}
  .sq-node {{
    flex: 1;
    text-align: center;
    padding: 7px 4px;
    border-radius: 10px;
    background: #F2F2F7;
    font-size: 11.5px;
    font-weight: 600;
    color: #48484A;
  }}
  .sq-node.active {{ background: #2563EB; color: #FFFFFF; }}
  .apple-pencil-svg {{
    position: absolute;
    right: 26px;
    bottom: 16px;
    width: 244px;
    height: auto;
    filter: drop-shadow(0 8px 12px rgba(15,23,42,0.16));
  }}

  /* Slide 3: Study Tape */
  .study-sheet {{
    flex: 1;
    min-height: 0;
    margin: 0 16px 12px;
    background: #FFFFFF;
    border: 1px solid #E5E5EA;
    border-radius: 18px;
    padding: {'22px 26px' if is_ipad else '18px 16px'};
    display: flex;
    flex-direction: column;
    gap: {'18px' if is_ipad else '14px'};
    box-shadow: 0 4px 18px rgba(15,23,42,0.05);
  }}
  .cornell-head {{
    display: flex;
    justify-content: space-between;
    align-items: flex-start;
    border-bottom: 1px solid #E5E5EA;
    padding-bottom: 12px;
    gap: 10px;
  }}
  .cornell-title {{ font-size: {'21px' if is_ipad else '18px'}; font-weight: 700; color: #1D1D1F; }}
  .cornell-sub {{ font-size: 12.5px; color: #6C6C70; margin-top: 3px; }}
  .recall-counter {{
    font-size: 12px;
    font-weight: 600;
    color: #B45309;
    background: #FEF3C7;
    padding: 5px 11px;
    border-radius: 999px;
    white-space: nowrap;
    font-variant-numeric: tabular-nums;
  }}
  .cornell-body {{
    flex: 1;
    display: flex;
    flex-direction: column;
    gap: {'16px' if is_ipad else '14px'};
  }}
  .qa-row {{
    display: flex;
    flex-direction: {'row' if is_ipad else 'column'};
    align-items: {'center' if is_ipad else 'stretch'};
    gap: {'18px' if is_ipad else '7px'};
    padding-bottom: 12px;
    border-bottom: 1px dashed #E5E7EB;
  }}
  .qa-cue {{
    width: {'235px' if is_ipad else '100%'};
    font-size: 14px;
    font-weight: 600;
    color: #1D1D1F;
    flex-shrink: 0;
  }}
  .qa-answer {{ flex: 1; position: relative; }}
  .peeled-tape {{
    background: #FFFBEB;
    border: 1px solid #FDE68A;
    border-radius: 12px;
    padding: 12px 14px;
    display: flex;
    align-items: center;
    gap: 10px;
  }}
  .peel-tag {{
    font-size: 11px;
    font-weight: 700;
    color: #B45309;
    text-transform: uppercase;
    letter-spacing: 0.04em;
  }}
  .ans-hand {{
    font-family: "Segoe Print", "Bradley Hand", cursive;
    font-size: 15px;
    color: #1D1D1F;
    font-weight: 700;
  }}
  .amber-tape {{
    height: 48px;
    border-radius: 10px;
    background: repeating-linear-gradient(
      -45deg,
      #F59E0B,
      #F59E0B 10px,
      #D97706 10px,
      #D97706 20px
    );
    display: flex;
    align-items: center;
    justify-content: center;
    box-shadow: 0 4px 10px rgba(217,119,6,0.24);
  }}
  .tape-label {{
    background: rgba(255,255,255,0.92);
    color: #92400E;
    font-size: 12.5px;
    font-weight: 700;
    padding: 4px 12px;
    border-radius: 999px;
  }}
  .pathway-box {{
    margin-top: auto;
    background: #FBFBFD;
    border: 1px solid #E5E5EA;
    border-radius: 14px;
    padding: 10px;
  }}
  .pathway-svg {{ width: 100%; height: {'116px' if is_ipad else '94px'}; display: block; }}
  .study-hud-pill {{
    margin: 0 auto 8px;
    background: #FFFFFF;
    border: 1px solid #FDE68A;
    border-radius: 999px;
    padding: 7px 16px;
    font-size: 12.5px;
    font-weight: 600;
    color: #92400E;
    display: inline-flex;
    align-items: center;
    gap: 8px;
  }}
  .amber-dot {{ width: 8px; height: 8px; border-radius: 50%; background: #D97706; }}

  /* Slide 4: Infinite Canvas */
  .mode-seg {{
    background: rgba(118,118,128,0.12);
    border-radius: 10px;
    padding: 3px;
    display: flex;
    gap: 2px;
    font-size: 12px;
    font-weight: 600;
    color: #6C6C70;
  }}
  .mode-seg span {{ padding: 4px 12px; border-radius: 8px; }}
  .mode-seg .seg-active {{
    background: #FFFFFF;
    color: #1D1D1F;
    box-shadow: 0 2px 6px rgba(0,0,0,0.08);
  }}
  .zoom-pill {{
    background: rgba(255,255,255,0.92);
    border: 1px solid #E5E5EA;
    border-radius: 999px;
    padding: 6px 13px;
    font-size: 12.5px;
    font-weight: 600;
    color: #1D1D1F;
    font-variant-numeric: tabular-nums;
  }}
  .mindmap-wrap {{
    flex: 1;
    min-height: 0;
    margin: 0 16px;
    border-radius: 18px;
    border: 1px solid #E5E5EA;
    overflow: hidden;
    background: #FFFFFF;
  }}
  .mindmap-svg {{ width: 100%; height: 100%; display: block; }}

  /* Slide 5: OLED Dark PDF */
  .dark-oled-screen {{
    background: #000000;
    color: #F5F5F7;
    padding-bottom: 66px;
  }}
  .dark-body {{
    flex: 1;
    min-height: 0;
    padding: 0 16px;
    display: flex;
    gap: 14px;
  }}
  .dark-outline {{
    width: 186px;
    background: #1C1C1E;
    border: 1px solid #38383A;
    border-radius: 16px;
    padding: 14px 12px;
    display: flex;
    flex-direction: column;
    gap: 6px;
    flex-shrink: 0;
  }}
  .do-title {{
    font-size: 11.5px;
    font-weight: 700;
    color: #8E8E93;
    letter-spacing: 0.05em;
    text-transform: uppercase;
    margin-bottom: 4px;
  }}
  .do-item {{
    font-size: 12.5px;
    color: #AEAEB2;
    padding: 7px 9px;
    border-radius: 9px;
  }}
  .do-item.active {{
    background: rgba(96,165,250,0.16);
    color: #60A5FA;
    font-weight: 600;
  }}
  .do-divider {{ height: 1px; background: #38383A; margin: auto 0 8px; }}
  .do-meta {{ font-size: 11.5px; color: #8E8E93; line-height: 1.45; }}
  .dark-pdf-page {{
    flex: 1;
    min-height: 0;
    background: #0B0B0D;
    border: 1px solid #2C2C2E;
    border-radius: 16px;
    padding: {'24px 28px' if is_ipad else '20px 18px'};
    display: flex;
    flex-direction: column;
    gap: 14px;
  }}
  .pdf-sec {{
    font-size: 11px;
    font-weight: 700;
    letter-spacing: 0.06em;
    color: #60A5FA;
  }}
  .pdf-h2 {{ font-size: {'21px' if is_ipad else '18px'}; font-weight: 700; color: #F5F5F7; }}
  .pdf-p {{ font-size: 14px; line-height: 1.55; color: #D1D1D6; }}
  .hl-cobalt {{
    background: rgba(96,165,250,0.22);
    color: #93C5FD;
    padding: 1px 6px;
    border-radius: 5px;
    font-weight: 600;
  }}
  .pdf-eq-box {{
    background: #1C1C1E;
    border: 1px solid #38383A;
    border-radius: 12px;
    padding: 14px;
    text-align: center;
    font-family: Georgia, serif;
    font-size: {'17px' if is_ipad else '14.5px'};
    color: #F5F5F7;
  }}
  .dark-ink-svg {{ width: 100%; flex: 1; min-height: 0; display: block; }}

  /* Slide 6: Private iCloud Sync */
  .ios-grouped-screen {{
    background: #F2F2F7;
    padding: {'18px 26px 22px' if is_ipad else '10px 18px 18px'};
    gap: {'16px' if is_ipad else '12px'};
  }}
  .settings-top-lockup {{
    display: flex;
    align-items: center;
    gap: 14px;
  }}
  .sync-visual-card {{
    background: #FFFFFF;
    border: 1px solid #E5E5EA;
    border-radius: 16px;
    padding: {'16px 26px' if is_ipad else '13px 14px'};
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 12px;
  }}
  .sync-node {{ text-align: center; min-width: {'120px' if is_ipad else '92px'}; }}
  .sn-icon {{ font-size: 14px; font-weight: 700; color: #1D1D1F; }}
  .sn-sub {{ font-size: 11.5px; color: #6C6C70; margin-top: 2px; }}
  .sync-bridge {{
    flex: 1;
    display: flex;
    align-items: center;
    gap: 8px;
  }}
  .sync-line {{ flex: 1; height: 2px; background: #BFDBFE; border-radius: 2px; }}
  .sync-cloud {{
    background: #EFF6FF;
    color: #2563EB;
    border: 1px solid #BFDBFE;
    border-radius: 999px;
    padding: 5px 14px;
    font-size: 12px;
    font-weight: 700;
    white-space: nowrap;
  }}
  .ipad-two-col {{
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: 18px;
    flex: 1;
  }}
  .ios-sec-label {{
    font-size: 11.5px;
    font-weight: 600;
    letter-spacing: 0.04em;
    color: #6C6C70;
    padding: 0 0 6px 12px;
  }}
  .ios-group-card {{
    background: #FFFFFF;
    border: 1px solid #E5E5EA;
    border-radius: 14px;
    overflow: hidden;
  }}
  .ios-row, .priv-row {{
    padding: {'13px 16px' if is_ipad else '11px 14px'};
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 12px;
  }}
  .priv-row {{ justify-content: flex-start; align-items: flex-start; }}
  .ios-row-title {{ font-size: 14px; font-weight: 600; color: #1D1D1F; }}
  .ios-row-sub {{ font-size: 12px; color: #6C6C70; margin-top: 2px; line-height: 1.35; }}
  .ios-divider {{ height: 1px; background: #E5E5EA; margin-left: 16px; }}
  .ios-switch {{
    width: 46px;
    height: 28px;
    border-radius: 999px;
    background: #34C759;
    padding: 2px;
    display: flex;
    justify-content: flex-end;
    flex-shrink: 0;
  }}
  .ios-knob {{
    width: 24px;
    height: 24px;
    border-radius: 50%;
    background: #FFFFFF;
    box-shadow: 0 2px 4px rgba(0,0,0,0.18);
  }}
  .status-green {{ font-size: 13px; font-weight: 600; color: #16A34A; }}
  .ios-chevron {{ font-size: 13px; color: #8E8E93; font-weight: 500; }}
  .green-chk {{
    width: 22px;
    height: 22px;
    border-radius: 50%;
    background: #DCFCE7;
    color: #16A34A;
    font-size: 13px;
    font-weight: 700;
    display: inline-flex;
    align-items: center;
    justify-content: center;
    flex-shrink: 0;
  }}

  /* Slide 7: Transparent Honest Pricing */
  .pricing-screen {{
    background: #FBFBFD;
    padding: {'12px 34px 20px' if is_ipad else '8px 20px 18px'};
    gap: {'16px' if is_ipad else '12px'};
  }}
  .sheet-grabber {{
    width: 38px;
    height: 5px;
    border-radius: 999px;
    background: rgba(60,60,67,0.28);
    margin: 2px auto 0;
  }}
  .pricing-head {{
    display: flex;
    flex-direction: column;
    align-items: center;
    text-align: center;
    gap: 6px;
  }}
  .pricing-title {{
    font-size: {'26px' if is_ipad else '23px'};
    font-weight: 700;
    letter-spacing: -0.025em;
    color: #1D1D1F;
  }}
  .pricing-sub {{ font-size: 13.5px; color: #6C6C70; max-width: 440px; }}
  .pricing-layout {{
    flex: 1;
    min-height: 0;
    display: flex;
    flex-direction: column;
    gap: 12px;
  }}
  .pricing-layout.ipad-price-grid {{
    display: grid;
    grid-template-columns: 1.25fr 0.9fr;
    gap: 18px;
    align-items: start;
  }}
  .plans-stack {{ display: flex; flex-direction: column; gap: 10px; }}
  .plan-card {{
    background: #FFFFFF;
    border: 1px solid #E5E5EA;
    border-radius: 14px;
    padding: {'14px 16px' if is_ipad else '12px 14px'};
  }}
  .plan-card.selected {{
    border: 2px solid #2563EB;
    background: #F8FAFF;
  }}
  .plan-top {{
    display: flex;
    justify-content: space-between;
    align-items: center;
    gap: 10px;
  }}
  .plan-name {{ font-size: 15px; font-weight: 700; color: #1D1D1F; }}
  .plan-desc {{ font-size: 12px; color: #6C6C70; margin-top: 2px; }}
  .plan-price-col {{ text-align: right; font-variant-numeric: tabular-nums; }}
  .plan-price {{ font-size: 18px; font-weight: 700; color: #1D1D1F; }}
  .plan-per {{ font-size: 12.5px; font-weight: 500; color: #6C6C70; }}
  .plan-eq {{ font-size: 11.5px; color: #2563EB; font-weight: 600; margin-top: 1px; }}
  .pro-benefits-card {{
    background: #FFFFFF;
    border: 1px solid #E5E5EA;
    border-radius: 14px;
    padding: {'16px' if is_ipad else '12px 14px'};
    display: flex;
    flex-direction: column;
    gap: {'12px' if is_ipad else '8px'};
  }}
  .pb-item {{
    display: flex;
    align-items: center;
    gap: 10px;
    font-size: 13px;
    font-weight: 500;
    color: #1D1D1F;
  }}
  .pricing-footer {{
    margin-top: auto;
    display: flex;
    flex-direction: column;
    align-items: center;
    gap: 8px;
  }}
  .cta-primary {{
    width: 100%;
    max-width: 480px;
    background: #2563EB;
    color: #FFFFFF;
    text-align: center;
    padding: 14px 20px;
    border-radius: 13px;
    font-size: 15.5px;
    font-weight: 700;
    letter-spacing: -0.01em;
  }}
  .cta-footnote {{
    font-size: 12px;
    color: #6C6C70;
    text-align: center;
    font-variant-numeric: tabular-nums;
  }}
  .legal-row {{
    display: flex;
    gap: 10px;
    font-size: 11.5px;
    color: #6C6C70;
    font-weight: 500;
  }}
</style>
</head>
<body>
  <div class="frame">
    <div class="copy-zone">
      <div class="headline">{html.escape(slide.headline)}</div>
      <div class="subhead">{html.escape(slide.subhead)}</div>
    </div>
    <div class="device-shell">
      <div class="device-screen">
        {status_bar_html(device, slide.dark)}
        <div class="screen-content">
          {render_screen(slide, device)}
        </div>
        <div class="home-indicator-wrap">
          <div class="home-indicator"></div>
        </div>
      </div>
    </div>
    {footnote_html}
  </div>
</body>
</html>
"""


def parse_hex_rgb(hex_color: str) -> tuple[int, int, int]:
    cleaned = hex_color.lstrip("#")
    return (int(cleaned[0:2], 16), int(cleaned[2:4], 16), int(cleaned[4:6], 16))


def capture_slide(
    browser: Path,
    slide: SlideSpec,
    device: DeviceSpec,
    out_path: Path,
    tmp_dir: Path,
) -> None:
    html_file = tmp_dir / f"{device.key}_{slide.slug}.html"
    raw_png = tmp_dir / f"{device.key}_{slide.slug}_raw.png"
    html_file.write_text(build_slide_html(slide, device), encoding="utf-8")

    cmd = [
        str(browser),
        "--headless=new",
        "--disable-gpu",
        "--hide-scrollbars",
        "--no-first-run",
        "--no-default-browser-check",
        f"--force-device-scale-factor={device.scale}",
        f"--window-size={device.logical_width},{device.logical_height}",
        "--virtual-time-budget=1500",
        f"--screenshot={raw_png}",
        html_file.resolve().as_uri(),
    ]
    subprocess.run(
        cmd,
        check=True,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
    )

    bg_rgb = parse_hex_rgb(slide.bg)
    with Image.open(raw_png) as captured:
        if captured.mode != "RGB":
            rgba = captured.convert("RGBA")
            canvas = Image.new("RGB", rgba.size, bg_rgb)
            canvas.paste(rgba, mask=rgba.getchannel("A"))
            img = canvas
        else:
            img = captured.copy()

    if img.size != (device.width, device.height):
        img = img.resize((device.width, device.height), Image.Resampling.LANCZOS)

    out_path.parent.mkdir(parents=True, exist_ok=True)
    img.save(out_path, format="PNG", optimize=True)


def verify_screenshots() -> list[str]:
    errors: list[str] = []
    for device in DEVICES:
        for slide in SLIDES:
            path = SCREENSHOTS_DIR / device.folder / f"{slide.slug}.png"
            if not path.exists():
                errors.append(f"MISSING: {path}")
                continue
            size_bytes = path.stat().st_size
            if size_bytes < 25_000:
                errors.append(f"TOO SMALL ({size_bytes} B): {path}")
            with Image.open(path) as im:
                if im.size != (device.width, device.height):
                    errors.append(
                        f"SIZE MISMATCH {im.size} != {(device.width, device.height)}: {path}"
                    )
                if im.mode != "RGB":
                    errors.append(f"MODE NOT RGB ({im.mode}): {path}")
                stat = ImageStat.Stat(im)
                avg_std = sum(stat.stddev) / 3.0
                if avg_std < 8.0:
                    errors.append(
                        f"LOW VISUAL VARIANCE (stddev={avg_std:.2f}): {path}"
                    )
    return errors


def write_preview_gallery() -> None:
    sections: list[str] = []
    for device in DEVICES:
        cards: list[str] = []
        for slide in SLIDES:
            rel = f"screenshots/{device.folder}/{slide.slug}.png"
            footnote_note = (
                f'<div class="fn">{html.escape(slide.footnote)}</div>'
                if slide.footnote
                else ""
            )
            cards.append(
                f"""
                <article class="card">
                  <div class="shot-wrap {'dark-wrap' if slide.dark else ''}">
                    <img src="{rel}" alt="{html.escape(slide.headline)}" loading="lazy" />
                  </div>
                  <div class="card-meta">
                    <div class="slide-num">Slide {slide.index} · {html.escape(slide.title)}</div>
                    <h3>{html.escape(slide.headline)}</h3>
                    <p>{html.escape(slide.subhead)}</p>
                    {footnote_note}
                    <div class="spec"><code>{slide.slug}.png</code> · {device.width}×{device.height} RGB PNG</div>
                  </div>
                </article>
                """
            )
        sections.append(
            f"""
            <section class="device-group">
              <div class="group-head">
                <h2>{html.escape(device.label)} — {html.escape(device.device_name)}</h2>
                <span class="dims">{device.width} × {device.height} px · RGB (No Alpha)</span>
              </div>
              <div class="grid {device.key}-grid">
                {"".join(cards)}
              </div>
            </section>
            """
        )

    gallery_html = f"""<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>Opennote — Apple App Store Screenshot Preview Gallery</title>
  <style>
    :root {{
      --bg: #FBFBFD;
      --surface: #FFFFFF;
      --border: #E5E5EA;
      --text: #1D1D1F;
      --muted: #6C6C70;
      --accent: #2563EB;
    }}
    * {{ box-sizing: border-box; }}
    body {{
      margin: 0;
      padding: 40px 32px 80px;
      font-family: -apple-system, BlinkMacSystemFont, "SF Pro Display", "SF Pro Text", "Segoe UI", sans-serif;
      background: var(--bg);
      color: var(--text);
      line-height: 1.48;
    }}
    header {{
      max-width: 1480px;
      margin: 0 auto 40px;
      padding-bottom: 24px;
      border-bottom: 1px solid var(--border);
    }}
    header h1 {{
      margin: 0 0 8px;
      font-size: 30px;
      letter-spacing: -0.025em;
    }}
    header p {{ margin: 0; color: var(--muted); font-size: 15px; }}
    .device-group {{ max-width: 1480px; margin: 0 auto 56px; }}
    .group-head {{
      display: flex;
      justify-content: space-between;
      align-items: baseline;
      flex-wrap: wrap;
      gap: 12px;
      margin-bottom: 20px;
    }}
    .group-head h2 {{ margin: 0; font-size: 21px; letter-spacing: -0.02em; }}
    .dims {{ font-size: 13px; color: var(--muted); font-variant-numeric: tabular-nums; }}
    .grid {{
      display: grid;
      gap: 20px;
    }}
    .iphone-grid {{ grid-template-columns: repeat(auto-fill, minmax(230px, 1fr)); }}
    .ipad-grid {{ grid-template-columns: repeat(auto-fill, minmax(310px, 1fr)); }}
    .card {{
      background: var(--surface);
      border: 1px solid var(--border);
      border-radius: 12px;
      overflow: hidden;
      display: flex;
      flex-direction: column;
    }}
    .shot-wrap {{
      background: #F2F2F7;
      padding: 12px;
      border-bottom: 1px solid var(--border);
    }}
    .shot-wrap.dark-wrap {{ background: #1C1C1E; }}
    .shot-wrap img {{
      width: 100%;
      height: auto;
      display: block;
      border-radius: 8px;
      border: 1px solid rgba(0,0,0,0.08);
    }}
    .card-meta {{ padding: 14px 16px 16px; display: flex; flex-direction: column; gap: 6px; flex: 1; }}
    .slide-num {{ font-size: 11.5px; font-weight: 600; color: var(--accent); }}
    .card-meta h3 {{ margin: 0; font-size: 16px; letter-spacing: -0.015em; }}
    .card-meta p {{ margin: 0; font-size: 13px; color: var(--muted); }}
    .fn {{ font-size: 11.5px; color: #8E8E93; }}
    .spec {{ margin-top: auto; padding-top: 8px; font-size: 12px; color: var(--muted); font-variant-numeric: tabular-nums; }}
    code {{ background: #F2F2F7; padding: 2px 6px; border-radius: 5px; font-size: 11.5px; }}
  </style>
</head>
<body>
  <header>
    <h1>Opennote — Apple App Store Screenshot Preview Gallery</h1>
    <p>14 upload-ready RGB PNG marketing frames (7 slides × iPhone 6.9&quot; and iPad 13&quot;). Re-generate anytime with <code>python scripts/aso/generate_apple_store_screenshots.py</code>.</p>
  </header>
  {"".join(sections)}
</body>
</html>
"""
    GALLERY_PATH.write_text(gallery_html, encoding="utf-8")


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Generate and verify Apple App Store screenshots for Opennote."
    )
    parser.add_argument(
        "--verify-only",
        action="store_true",
        help="Only verify existing generated screenshots without re-rendering.",
    )
    args = parser.parse_args()

    if not args.verify_only:
        browser = find_browser()
        print(f"Using headless browser: {browser}")
        with tempfile.TemporaryDirectory(prefix="opennote_aso_") as tmp:
            tmp_dir = Path(tmp)
            for device in DEVICES:
                for slide in SLIDES:
                    out_path = SCREENSHOTS_DIR / device.folder / f"{slide.slug}.png"
                    capture_slide(browser, slide, device, out_path, tmp_dir)
                    with Image.open(out_path) as im:
                        stat = ImageStat.Stat(im)
                        std = sum(stat.stddev) / 3.0
                        kb = out_path.stat().st_size / 1024
                        print(
                            f"  OK {device.folder}/{slide.slug}.png "
                            f"{im.size[0]}x{im.size[1]} {im.mode} "
                            f"stddev={std:.1f} ({kb:.1f} KB)"
                        )
        write_preview_gallery()
        print(f"Wrote preview gallery: {GALLERY_PATH.relative_to(REPO_ROOT)}")

    errors = verify_screenshots()
    if errors:
        print("VERIFICATION FAILED:", file=sys.stderr)
        for err in errors:
            print(f"  - {err}", file=sys.stderr)
        return 1

    print(
        f"ALL PASS: {len(DEVICES) * len(SLIDES)} screenshots verified "
        f"(RGB, zero alpha, exact Apple App Store dimensions)."
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
