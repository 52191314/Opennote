/// 🤖 Generated wholely or partially with Gemini 4 Neon (Medium); Google Antigravity
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Apple Human Interface Guidelines design tokens (iOS 18 / iPadOS 18).
///
/// Calm alabaster paper surfaces, iOS grouped hierarchy, OLED-comfortable
/// dark tiers, `0.5px` separators, ultra-soft diffused shadows, liquid glass
/// materials, continuous (squircle) corners, and SF Pro optical typography.
///
/// These tokens are applied automatically by `SaberTheme` and the Opennote
/// design system components on iOS and macOS. Use [OpennoteSurfaces] when a
/// widget should adapt between Apple and studio surfaces automatically.
abstract final class OpennoteAppleTokens {
  // ---------------------------------------------------------------------------
  // Light Surfaces (Alabaster Paper)
  // ---------------------------------------------------------------------------

  /// Calm alabaster paper canvas for light mode (`#FBFBFD`).
  static const paperLight = Color(0xFFFBFBFD);

  /// iOS `systemGroupedBackground` for light mode (`#F2F2F7`).
  static const groupedBackgroundLight = Color(0xFFF2F2F7);

  /// Crisp white grouped card surface for light mode (`#FFFFFF`).
  static const cardLight = Color(0xFFFFFFFF);

  /// Elevated sheet and popover surface for light mode (`#FFFFFF`).
  static const elevatedLight = Color(0xFFFFFFFF);

  /// iOS opaque separator hairline for light mode (`#E5E5EA`).
  static const separatorLight = Color(0xFFE5E5EA);

  /// iOS translucent `tertiarySystemFill` for wells and tracks (light).
  static const fillLight = Color(0x1F767680);

  /// Segmented control selected thumb for light mode.
  static const thumbLight = Color(0xFFFFFFFF);

  /// Primary label ink for light mode (`#1D1D1F`).
  static const labelLight = Color(0xFF1D1D1F);

  /// Accessible secondary label ink for light mode (`#6C6C70`).
  static const secondaryLabelLight = Color(0xFF6C6C70);

  /// Sheet grabber pill color for light mode.
  static const grabberLight = Color(0x4D3C3C43);

  // ---------------------------------------------------------------------------
  // Dark Surfaces (OLED Comfortable)
  // ---------------------------------------------------------------------------

  /// True-black OLED canvas for dark mode (`#000000`).
  static const paperDark = Color(0xFF000000);

  /// iOS `systemGroupedBackground` for dark mode (`#000000`).
  static const groupedBackgroundDark = Color(0xFF000000);

  /// Grouped card surface for dark mode (`#1C1C1E`).
  static const cardDark = Color(0xFF1C1C1E);

  /// Elevated sheet and popover surface for dark mode (`#2C2C2E`).
  static const elevatedDark = Color(0xFF2C2C2E);

  /// iOS opaque separator hairline for dark mode (`#38383A`).
  static const separatorDark = Color(0xFF38383A);

  /// iOS translucent `tertiarySystemFill` for wells and tracks (dark).
  static const fillDark = Color(0x3D767680);

  /// Segmented control selected thumb for dark mode (`#636366`).
  static const thumbDark = Color(0xFF636366);

  /// Primary label ink for dark mode (`#F5F5F7`).
  static const labelDark = Color(0xFFF5F5F7);

  /// Secondary label ink for dark mode (`#AEAEB2`).
  static const secondaryLabelDark = Color(0xFFAEAEB2);

  /// Sheet grabber pill color for dark mode.
  static const grabberDark = Color(0x4DEBEBF5);

  // ---------------------------------------------------------------------------
  // Signature Accents (harmonized with iOS vibrancy)
  // ---------------------------------------------------------------------------

  /// Refined Opennote cobalt tint for light mode (matches the brand seed).
  static const cobaltLight = Color(0xFF3B5BDB);

  /// Luminous cobalt tint for OLED dark mode.
  static const cobaltDark = Color(0xFF7C93FF);

  /// Warm Notes-gold highlight for light mode.
  static const goldLight = Color(0xFFC08A1E);

  /// Warm Notes-gold highlight for dark mode.
  static const goldDark = Color(0xFFFFC94D);

  /// iOS `systemBlue` (light).
  static const systemBlueLight = Color(0xFF007AFF);

  /// iOS `systemBlue` (dark).
  static const systemBlueDark = Color(0xFF0A84FF);

  /// iOS `systemGreen` (light).
  static const systemGreenLight = Color(0xFF34C759);

  /// iOS `systemGreen` (dark).
  static const systemGreenDark = Color(0xFF30D158);

  /// iOS `systemRed` (light).
  static const systemRedLight = Color(0xFFFF3B30);

  /// iOS `systemRed` (dark).
  static const systemRedDark = Color(0xFFFF453A);

  // ---------------------------------------------------------------------------
  // Geometry
  // ---------------------------------------------------------------------------

  /// Retina hairline separator width (`0.5px`).
  static const hairlineWidth = 0.5;

  /// HIG minimum comfortable touch target (`44pt`).
  static const minTapTarget = 44.0;

  /// Modal sheet grabber pill size (`36x5`).
  static const grabberSize = Size(36, 5);

  /// Continuous corner radius for buttons and text fields (`12pt`).
  static const radiusControl = 12.0;

  /// Continuous corner radius for grouped cards (`14pt`).
  static const radiusCard = 14.0;

  /// Continuous top corner radius for modal sheets (`22pt`).
  static const radiusSheet = 22.0;

  /// Press-down scale for buttons and compact controls.
  static const pressScale = 0.97;

  /// Gentler press-down scale for large cards and tiles.
  static const cardPressScale = 0.985;

  // ---------------------------------------------------------------------------
  // Motion
  // ---------------------------------------------------------------------------

  /// Calm Apple-like settle curve for sheets, pages, and emphasis.
  static const Curve curveCalm = Curves.fastEaseInToSlowEaseOut;

  /// Smooth decelerating curve for everyday state changes.
  static const Curve curveSettle = Curves.easeOutCubic;

  /// Press feedback duration (`120ms`).
  static const durationPress = Duration(milliseconds: 120);

  /// Thumb, selection, and surface settle duration (`260ms`).
  static const durationSettle = Duration(milliseconds: 260);

  // ---------------------------------------------------------------------------
  // Liquid Glass Material
  // ---------------------------------------------------------------------------

  /// Default Gaussian blur sigma for frosted glass.
  static const glassBlurSigma = 20.0;

  /// Default backdrop saturation boost emulating iOS vibrancy.
  static const glassSaturation = 1.5;

  /// Translucent glass tint for [brightness].
  static Color glassTint(Brightness brightness) => brightness == Brightness.dark
      ? const Color(0xB82C2C2E)
      : const Color(0xC7FFFFFF);

  /// Specular top-edge rim highlight for [brightness].
  static Color glassRimHighlight(Brightness brightness) =>
      brightness == Brightness.dark
      ? Colors.white.withValues(alpha: 0.24)
      : Colors.white.withValues(alpha: 0.95);

  /// Lower rim color that grounds the glass edge for [brightness].
  static Color glassRimShade(Brightness brightness) =>
      brightness == Brightness.dark
      ? Colors.white.withValues(alpha: 0.06)
      : Colors.black.withValues(alpha: 0.08);

  /// Faint top sheen gradient overlay for [brightness].
  static Gradient glassSheen(Brightness brightness) => LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    stops: const [0, 0.55],
    colors: [
      Colors.white.withValues(
        alpha: brightness == Brightness.dark ? 0.07 : 0.28,
      ),
      Colors.white.withValues(alpha: 0),
    ],
  );

  /// Builds a blur + vibrancy backdrop filter for liquid glass surfaces.
  static ui.ImageFilter glassFilter({
    double sigma = glassBlurSigma,
    double saturation = glassSaturation,
  }) {
    final blur = ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma);
    if (saturation == 1) return blur;
    return ui.ImageFilter.compose(
      outer: blur,
      inner: ui.ColorFilter.matrix(_saturationMatrix(saturation)),
    );
  }

  static List<double> _saturationMatrix(double s) {
    const r = 0.2126, g = 0.7152, b = 0.0722;
    final inv = 1 - s;
    return [
      r * inv + s, g * inv, b * inv, 0, 0, //
      r * inv, g * inv + s, b * inv, 0, 0, //
      r * inv, g * inv, b * inv + s, 0, 0, //
      0, 0, 0, 1, 0, //
    ];
  }

  // ---------------------------------------------------------------------------
  // Typography
  // ---------------------------------------------------------------------------

  /// SF Pro Display fallback chain for display, headline, and title styles.
  static const displayFontFallback = [
    'CupertinoSystemDisplay',
    '.SF Pro Display',
    '.SF UI Display',
    '.AppleSystemUIFont',
    'SF Pro Display',
    'Helvetica Neue',
    'Inter',
    'Roboto',
  ];

  /// SF Pro Text fallback chain for body, label, and helper styles.
  static const textFontFallback = [
    'CupertinoSystemText',
    '.SF Pro Text',
    '.SF UI Text',
    '.AppleSystemUIFont',
    'SF Pro Text',
    'Helvetica Neue',
    'Inter',
    'Roboto',
  ];

  /// Tabular (monospaced) numerals for prices, zoom levels, and counters.
  static const tabularFigures = [FontFeature.tabularFigures()];

  /// Returns [style] with tabular numerals enabled.
  static TextStyle tabular(TextStyle style) => style.copyWith(
    fontFeatures: [...?style.fontFeatures, const FontFeature.tabularFigures()],
  );

  /// Optical letter-spacing (in logical px) for [fontSize].
  ///
  /// Large sizes tighten towards `-2.2%` (SF Pro Display feel) while small
  /// sizes open up slightly for legibility (SF Pro Text feel).
  static double opticalTracking(double fontSize) =>
      fontSize * (-0.0223 + 0.185 * math.exp(-0.1745 * fontSize));

  /// Returns [style] with [opticalTracking] applied for its font size.
  static TextStyle? withOpticalTracking(TextStyle? style) {
    final fontSize = style?.fontSize;
    if (style == null || fontSize == null) return style;
    return style.copyWith(letterSpacing: opticalTracking(fontSize));
  }

  // ---------------------------------------------------------------------------
  // Platform & Brightness Resolvers
  // ---------------------------------------------------------------------------

  /// Whether [platform] should render Apple HIG styling.
  static bool isApplePlatform(TargetPlatform platform) =>
      platform == TargetPlatform.iOS || platform == TargetPlatform.macOS;

  /// Whether the ambient [Theme] targets an Apple platform.
  static bool isAppleStyle(BuildContext context) =>
      isApplePlatform(Theme.of(context).platform);

  /// Returns the paper canvas color for [brightness].
  static Color paper(Brightness brightness) =>
      brightness == Brightness.dark ? paperDark : paperLight;

  /// Returns the grouped background color for [brightness].
  static Color groupedBackground(Brightness brightness) =>
      brightness == Brightness.dark
      ? groupedBackgroundDark
      : groupedBackgroundLight;

  /// Returns the grouped card color for [brightness].
  static Color card(Brightness brightness) =>
      brightness == Brightness.dark ? cardDark : cardLight;

  /// Returns the elevated sheet/popover color for [brightness].
  static Color elevated(Brightness brightness) =>
      brightness == Brightness.dark ? elevatedDark : elevatedLight;

  /// Returns the separator hairline color for [brightness].
  static Color separator(Brightness brightness) =>
      brightness == Brightness.dark ? separatorDark : separatorLight;

  /// Returns the translucent well/track fill for [brightness].
  static Color fill(Brightness brightness) =>
      brightness == Brightness.dark ? fillDark : fillLight;

  /// Returns the segmented thumb color for [brightness].
  static Color thumb(Brightness brightness) =>
      brightness == Brightness.dark ? thumbDark : thumbLight;

  /// Returns the primary label color for [brightness].
  static Color label(Brightness brightness) =>
      brightness == Brightness.dark ? labelDark : labelLight;

  /// Returns the secondary label color for [brightness].
  static Color secondaryLabel(Brightness brightness) =>
      brightness == Brightness.dark ? secondaryLabelDark : secondaryLabelLight;

  /// Returns the sheet grabber color for [brightness].
  static Color grabber(Brightness brightness) =>
      brightness == Brightness.dark ? grabberDark : grabberLight;

  /// Returns the signature cobalt tint for [brightness].
  static Color cobalt(Brightness brightness) =>
      brightness == Brightness.dark ? cobaltDark : cobaltLight;

  /// Returns the warm Notes-gold highlight for [brightness].
  static Color gold(Brightness brightness) =>
      brightness == Brightness.dark ? goldDark : goldLight;

  /// Returns a `0.5px` separator [BorderSide] for [brightness].
  static BorderSide hairlineSide(Brightness brightness, {double alpha = 1}) {
    return BorderSide(
      color: separator(brightness).withValues(alpha: alpha),
      width: hairlineWidth,
    );
  }

  /// Returns a continuous-corner (squircle) shape with [radius] and [side].
  static RoundedSuperellipseBorder continuousShape(
    double radius, {
    BorderSide side = BorderSide.none,
  }) {
    return RoundedSuperellipseBorder(
      borderRadius: BorderRadius.all(Radius.circular(radius)),
      side: side,
    );
  }

  // ---------------------------------------------------------------------------
  // Ultra-Soft Diffused Shadows
  // ---------------------------------------------------------------------------

  /// Whisper-soft resting shadow for grouped cards.
  static List<BoxShadow> softShadow(Brightness brightness) {
    if (brightness == Brightness.dark) {
      return const [
        BoxShadow(
          color: Color(0x73000000),
          blurRadius: 18,
          offset: Offset(0, 6),
        ),
      ];
    }
    return const [
      BoxShadow(color: Color(0x0D000000), blurRadius: 20, offset: Offset(0, 6)),
      BoxShadow(color: Color(0x08000000), blurRadius: 2, offset: Offset(0, 1)),
    ];
  }

  /// Diffused lift shadow for floating glass, popovers, and HUD pills.
  static List<BoxShadow> floatingShadow(Brightness brightness) {
    if (brightness == Brightness.dark) {
      return const [
        BoxShadow(
          color: Color(0x8C000000),
          blurRadius: 30,
          offset: Offset(0, 12),
        ),
        BoxShadow(
          color: Color(0x4D000000),
          blurRadius: 4,
          offset: Offset(0, 1),
        ),
      ];
    }
    return const [
      BoxShadow(
        color: Color(0x1A000000),
        blurRadius: 32,
        offset: Offset(0, 12),
      ),
      BoxShadow(color: Color(0x0A000000), blurRadius: 4, offset: Offset(0, 1)),
    ];
  }

  /// iOS segmented control thumb shadow.
  static List<BoxShadow> thumbShadow(Brightness brightness) {
    if (brightness == Brightness.dark) {
      return const [
        BoxShadow(
          color: Color(0x4D000000),
          blurRadius: 8,
          offset: Offset(0, 3),
        ),
      ];
    }
    return const [
      BoxShadow(color: Color(0x1F000000), blurRadius: 8, offset: Offset(0, 3)),
      BoxShadow(color: Color(0x0A000000), blurRadius: 1, offset: Offset(0, 3)),
    ];
  }
}
