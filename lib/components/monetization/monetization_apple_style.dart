/// 🤖 Generated wholely or partially with Antigravity; Google DeepMind
library;

import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:saber/components/design_system/opennote_tokens.dart';
import 'package:saber/data/haptics/apple_haptics.dart';

/// Shared Apple-native surface, typography, and interaction tokens used across
/// Opennote's monetization sheets, banners, and review prompts.
abstract final class MonetizationAppleStyle {
  /// Tabular figure feature list so prices and countdowns align crisply.
  static const tabularFigures = <FontFeature>[FontFeature.tabularFigures()];

  /// Returns `true` when the active widget theme targets iOS or macOS.
  static bool isApplePlatform(BuildContext context) {
    final platform = Theme.of(context).platform;
    return platform == TargetPlatform.iOS || platform == TargetPlatform.macOS;
  }

  /// Returns `true` only when running natively on Android without an Apple
  /// platform override, ensuring Apple builds and tests never leak Play Store
  /// phrasing.
  static bool usesGooglePlayCopy(BuildContext context) {
    if (isApplePlatform(context) || kIsWeb) return false;
    return Platform.isAndroid;
  }

  /// Returns `BouncingScrollPhysics` on Apple platforms and default physics
  /// elsewhere.
  static ScrollPhysics? scrollPhysics(BuildContext context) {
    if (!isApplePlatform(context)) return null;
    return const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics());
  }

  /// Suppresses Material ink ripples on Apple platforms.
  static InteractiveInkFeatureFactory? splashFactory(BuildContext context) {
    return isApplePlatform(context) ? NoSplash.splashFactory : null;
  }

  /// Returns crisp `0.5px` hairlines on Apple platforms and `1.0px` elsewhere.
  static double hairlineWidth(BuildContext context) {
    return isApplePlatform(context) ? 0.5 : 1.0;
  }

  /// Serene sheet canvas surface (warm alabaster light, deep graphite dark).
  static Color sheetBackground(Brightness brightness) {
    return brightness == Brightness.dark
        ? const Color(0xFF0E1015)
        : const Color(0xFFFBFBFD);
  }

  /// Elevated card fill harmonized with Apple grouped surfaces.
  static Color cardSurface(Brightness brightness) {
    return brightness == Brightness.dark
        ? const Color(0xFF1C1C1E)
        : const Color(0xFFFFFFFF);
  }

  /// Subtle recessed fill for icon wells, grabber chrome, and pill tracks.
  static Color subtleFill(Brightness brightness) {
    return brightness == Brightness.dark
        ? const Color(0xFF2C2C2E)
        : const Color(0xFFF2F2F7);
  }

  /// Delicate hairline divider and border color for Apple light & dark modes.
  static Color hairlineColor(Brightness brightness) {
    return brightness == Brightness.dark
        ? const Color(0xFF38383A)
        : const Color(0xFFE5E5EA);
  }

  /// Calm primary cobalt/indigo accent calibrated for light and dark legibility.
  static Color accentColor(Brightness brightness) {
    return brightness == Brightness.dark
        ? const Color(0xFF8FA5FF)
        : OpennoteTokens.brandSeed;
  }

  /// Warm amber/gold Pro accent for subtle badges and value highlights.
  static Color warmGold(Brightness brightness) {
    return brightness == Brightness.dark
        ? const Color(0xFFF5B74F)
        : OpennoteTokens.proAccent;
  }

  /// Calm semantic green for active Pro and verified confirmations.
  static Color successColor(Brightness brightness) {
    return brightness == Brightness.dark
        ? const Color(0xFF6EE7B7)
        : const Color(0xFF15803D);
  }

  /// Soft warm amber for Ask-to-Buy / pending approval guidance.
  static Color pendingColor(Brightness brightness) {
    return brightness == Brightness.dark
        ? const Color(0xFFFBBF24)
        : const Color(0xFFB45309);
  }

  /// Gentle muted rose for non-alarming error feedback.
  static Color calmErrorColor(Brightness brightness) {
    return brightness == Brightness.dark
        ? const Color(0xFFFCA5A5)
        : const Color(0xFFB91C1C);
  }
}

/// Centered Apple-style sheet drag grabber (`36×5` pill).
class MonetizationSheetGrabber extends StatelessWidget {
  /// Creates a [MonetizationSheetGrabber].
  const MonetizationSheetGrabber({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Center(
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: (isDark ? Colors.white : Colors.black).withValues(
              alpha: isDark ? 0.24 : 0.16,
            ),
            borderRadius: const BorderRadius.all(
              Radius.circular(OpennoteTokens.radiusPill),
            ),
          ),
          child: const SizedBox(width: 36, height: 5),
        ),
      ),
    );
  }
}

/// Immediately visible, Apple HIG `>= 44×44pt` circular close button (`×`).
class MonetizationCloseButton extends StatelessWidget {
  /// Creates a [MonetizationCloseButton].
  const MonetizationCloseButton({
    super.key,
    required this.onPressed,
    this.tooltip = 'Close',
  });

  /// Invoked when the user taps the close button.
  final VoidCallback onPressed;

  /// Accessible label and hover tooltip.
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final scheme = Theme.of(context).colorScheme;
    final isApple = MonetizationAppleStyle.isApplePlatform(context);

    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              unawaited(AppleHaptics.light());
              onPressed();
            },
            customBorder: const CircleBorder(),
            splashFactory: MonetizationAppleStyle.splashFactory(context),
            splashColor: isApple ? Colors.transparent : null,
            child: SizedBox(
              width: 44,
              height: 44,
              child: Center(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: MonetizationAppleStyle.subtleFill(brightness),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: MonetizationAppleStyle.hairlineColor(brightness),
                      width: MonetizationAppleStyle.hairlineWidth(context),
                    ),
                  ),
                  child: SizedBox(
                    width: 30,
                    height: 30,
                    child: Icon(
                      Icons.close_rounded,
                      size: 17,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Platform-adaptive subtle loading indicator (`CupertinoActivityIndicator` on
/// Apple platforms, `CircularProgressIndicator` elsewhere).
class MonetizationLoadingIndicator extends StatelessWidget {
  /// Creates a [MonetizationLoadingIndicator].
  const MonetizationLoadingIndicator({
    super.key,
    required this.color,
    this.size = 18,
  });

  /// Indicator foreground color.
  final Color color;

  /// Visual diameter in logical pixels.
  final double size;

  @override
  Widget build(BuildContext context) {
    if (MonetizationAppleStyle.isApplePlatform(context)) {
      return SizedBox(
        width: size,
        height: size,
        child: CupertinoActivityIndicator(radius: size / 2, color: color),
      );
    }
    return SizedBox(
      width: size,
      height: size,
      child: CircularProgressIndicator(strokeWidth: 2.1, color: color),
    );
  }
}
