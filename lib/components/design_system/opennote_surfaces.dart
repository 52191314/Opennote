/// 🤖 Generated wholely or partially with Gemini 4 Neon (Medium); Google Antigravity
library;

import 'package:flutter/material.dart';
import 'package:saber/components/design_system/opennote_apple_tokens.dart';
import 'package:saber/components/design_system/opennote_tokens.dart';

/// Context-aware surface resolvers that pick Apple HIG tokens on iOS/macOS
/// and Opennote studio tokens elsewhere.
///
/// Prefer these over brightness-only [OpennoteTokens] resolvers in new UI so
/// iPhone, iPad, and Mac users get native grouped surfaces, `0.5px`
/// separators, whisper-soft shadows, and no Material ink ripples.
abstract final class OpennoteSurfaces {
  static Brightness _brightness(BuildContext context) =>
      Theme.of(context).colorScheme.brightness;

  static bool _apple(BuildContext context) =>
      OpennoteAppleTokens.isAppleStyle(context);

  /// Card and grouped-row surface color.
  static Color card(BuildContext context) => _apple(context)
      ? OpennoteAppleTokens.card(_brightness(context))
      : OpennoteTokens.cardSurface(_brightness(context));

  /// Elevated sheet, popover, and active thumb surface color.
  static Color elevated(BuildContext context) => _apple(context)
      ? OpennoteAppleTokens.elevated(_brightness(context))
      : OpennoteTokens.elevatedSurface(_brightness(context));

  /// Recessed input well and track fill color.
  static Color fill(BuildContext context) => _apple(context)
      ? OpennoteAppleTokens.fill(_brightness(context))
      : OpennoteTokens.subtleSurface(_brightness(context));

  /// Page/grouped background color.
  static Color background(BuildContext context) => _apple(context)
      ? OpennoteAppleTokens.paper(_brightness(context))
      : OpennoteTokens.studioSurface(_brightness(context));

  /// Hairline border side (`0.5px` on Apple, `1px` studio elsewhere).
  static BorderSide hairline(BuildContext context, {double alpha = 1}) {
    if (_apple(context)) {
      return OpennoteAppleTokens.hairlineSide(
        _brightness(context),
        alpha: alpha,
      );
    }
    return OpennoteTokens.hairlineBorder(
      Theme.of(context).colorScheme,
      alpha: alpha,
    );
  }

  /// Resting card shadow.
  static List<BoxShadow> cardShadow(BuildContext context) => _apple(context)
      ? OpennoteAppleTokens.softShadow(_brightness(context))
      : OpennoteTokens.cardShadow(_brightness(context));

  /// Floating toolbar, pill, and popover shadow.
  static List<BoxShadow> floatingShadow(BuildContext context) => _apple(context)
      ? OpennoteAppleTokens.floatingShadow(_brightness(context))
      : OpennoteTokens.floatingShadow(_brightness(context));

  /// Ink splash factory: silent on Apple platforms, theme default elsewhere.
  static InteractiveInkFeatureFactory splashFactory(BuildContext context) =>
      _apple(context)
      ? NoSplash.splashFactory
      : Theme.of(context).splashFactory;

  /// Press-down scale for buttons and compact controls.
  static double pressScale(BuildContext context) =>
      _apple(context) ? OpennoteAppleTokens.pressScale : 0.98;

  /// Continuous-corner shape on Apple, rounded rectangle elsewhere.
  static OutlinedBorder shape(
    BuildContext context,
    double radius, {
    BorderSide side = BorderSide.none,
  }) {
    if (_apple(context)) {
      return OpennoteAppleTokens.continuousShape(radius, side: side);
    }
    return RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(radius)),
      side: side,
    );
  }
}
