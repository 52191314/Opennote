/// 🤖 Generated wholely or partially with Claude Opus 4.6; Google Antigravity
library;

import 'package:flutter/material.dart';
import 'package:saber/components/design_system/opennote_tokens.dart';
import 'package:saber/components/theming/saber_theme.dart';

/// Shared Apple-aligned responsive layout, motion, hairline, and timestamp
/// ergonomics for Opennote's Home & Notebook Gallery surfaces.
abstract final class HomeStudioErgonomics {
  /// Delicate Retina hairline stroke width on Apple platforms (`0.5pt`).
  static const cupertinoHairlineWidth = 0.5;

  /// Warm alabaster paper mat color used to frame notebook previews in light mode.
  static const warmPaperLight = Color(0xFFFCFBF7);

  /// Calm OLED-friendly charcoal paper frame color in dark mode.
  static const warmPaperDark = Color(0xFF1C1C1E);

  /// Adaptive notebook grid column count for iPhone & iPadOS ergonomics:
  /// - Compact iPhone / Split View (`< 600pt`): 2 columns
  /// - iPad Mini / narrow portrait (`600–819pt`): 3 columns
  /// - iPad Air/Pro portrait (`820–1079pt`): 4 columns
  /// - iPad landscape / Mac desktop (`>= 1080pt`): 5 columns
  static int gridColumnsForWidth(double width) {
    if (width < 600) return 2;
    if (width < 820) return 3;
    if (width < 1080) return 4;
    return 5;
  }

  /// Adaptive folder grid column count tuned to keep folder cards spacious.
  static int folderColumnsForWidth(double width) {
    if (width < 600) return 2;
    if (width < 840) return 3;
    if (width < 1120) return 4;
    return 5;
  }

  /// Responsive horizontal gutter matching Apple Notes & Files studio margins.
  static double horizontalPaddingForWidth(double width) {
    if (width < 600) return 16;
    if (width < 1000) return 24;
    return 28;
  }

  /// Responsive inter-card grid spacing.
  static double gridSpacingForWidth(double width) {
    return width < 600 ? 12 : 16;
  }

  /// Platform-appropriate scroll physics (`BouncingScrollPhysics` on Apple).
  static ScrollPhysics scrollPhysicsFor(TargetPlatform platform) {
    if (platform.isCupertino) {
      return const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      );
    }
    return const AlwaysScrollableScrollPhysics();
  }

  /// Horizontal scroll physics for strips such as [QuickTemplateStrip].
  static ScrollPhysics horizontalPhysicsFor(TargetPlatform platform) {
    if (platform.isCupertino) {
      return const BouncingScrollPhysics();
    }
    return const ClampingScrollPhysics();
  }

  /// Returns `0.5px` delicate hairline on Apple platforms and `1.0px` elsewhere.
  static double hairlineWidthFor(TargetPlatform platform) {
    return platform.isCupertino
        ? cupertinoHairlineWidth
        : OpennoteTokens.hairlineWidth;
  }

  /// Builds a delicate `0.5px` hairline [BorderSide] harmonized with [scheme].
  static BorderSide cardHairlineBorder(
    ColorScheme scheme, {
    double width = cupertinoHairlineWidth,
    double? alpha,
  }) {
    final isDark = scheme.brightness == Brightness.dark;
    final resolvedAlpha = alpha ?? (isDark ? 0.55 : 0.72);
    return BorderSide(
      color: OpennoteTokens.hairlineColor(
        scheme,
      ).withValues(alpha: resolvedAlpha),
      width: width,
    );
  }

  /// Suppresses Android Material ink ripples on Apple platforms.
  static InteractiveInkFeatureFactory? splashFactoryFor(
    TargetPlatform platform,
  ) {
    return platform.isCupertino ? NoSplash.splashFactory : null;
  }

  /// Soft diffused ambient drop shadow for paper-tactile notebook cards.
  static List<BoxShadow> paperCardShadow(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return [
      BoxShadow(
        color: Colors.black.withValues(alpha: isDark ? 0.34 : 0.055),
        blurRadius: isDark ? 16 : 14,
        spreadRadius: 0,
        offset: const Offset(0, 4),
      ),
      BoxShadow(
        color: Colors.black.withValues(alpha: isDark ? 0.18 : 0.03),
        blurRadius: 3,
        spreadRadius: 0,
        offset: const Offset(0, 1),
      ),
    ];
  }

  /// Formats a note's last-modified [timestamp] as a concise, calm relative
  /// label (e.g. `Just now`, `14m ago`, `Today`, `Yesterday`, `Apr 12`).
  static String formatRelativeTimestamp(DateTime timestamp, {DateTime? now}) {
    final reference = (now ?? DateTime.now()).toLocal();
    final local = timestamp.toLocal();
    final diff = reference.difference(local);

    if (diff.isNegative || diff.inSeconds < 60) {
      return 'Just now';
    }
    if (diff.inMinutes < 60) {
      return '${diff.inMinutes}m ago';
    }

    final today = DateTime(reference.year, reference.month, reference.day);
    final noteDay = DateTime(local.year, local.month, local.day);
    final dayDiff = today.difference(noteDay).inDays;

    if (dayDiff == 0) {
      if (diff.inHours < 6) return '${diff.inHours}h ago';
      return 'Today';
    }
    if (dayDiff == 1) {
      return 'Yesterday';
    }
    if (dayDiff > 1 && dayDiff < 7) {
      return '${dayDiff}d ago';
    }

    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final monthLabel = months[local.month - 1];
    if (local.year == reference.year) {
      return '$monthLabel ${local.day}';
    }
    return '$monthLabel ${local.day}, ${local.year}';
  }
}

/// Applies a calm Apple-style tactile press depression (`AnimatedScale`) using
/// raw pointer events so it never competes with taps, drags, or long presses.
class TactilePressScale extends StatefulWidget {
  const TactilePressScale({
    super.key,
    required this.child,
    this.pressedScale = 0.974,
    this.enabled = true,
  });

  /// The widget to animate on press.
  final Widget child;

  /// Target scale factor while pressed.
  final double pressedScale;

  /// Whether press scaling is active.
  final bool enabled;

  @override
  State<TactilePressScale> createState() => _TactilePressScaleState();
}

class _TactilePressScaleState extends State<TactilePressScale> {
  var _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value || !mounted) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    if (!widget.enabled || disableAnimations) {
      return widget.child;
    }

    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _setPressed(true),
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: AnimatedScale(
        scale: _pressed ? widget.pressedScale : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}
