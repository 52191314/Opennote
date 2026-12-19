/// 🤖 Generated wholely or partially with Gemini 4 Neon (Medium); Google Antigravity
library;

import 'package:flutter/material.dart';
import 'package:saber/components/design_system/opennote_apple_tokens.dart';
import 'package:saber/components/design_system/opennote_tokens.dart';

/// A translucent liquid-glass pill container used for Opennote Studio
/// floating toolbars, HUD badges, and action bars.
///
/// Combines a `BackdropFilter` blur with an iOS-style vibrancy saturation
/// boost, a translucent tint, a faint top sheen, and a specular rim that is
/// bright along the top edge and settles into a hairline towards the bottom.
class OpennoteGlassPill extends StatelessWidget {
  /// Creates an [OpennoteGlassPill].
  const OpennoteGlassPill({
    super.key,
    required this.child,
    this.padding,
    this.borderRadius,
    this.backgroundColor,
    this.borderColor,
    this.enableBlur = true,
    this.blurSigma = OpennoteAppleTokens.glassBlurSigma,
    this.borderAlpha = 0.72,
    this.showShadow = true,
    this.showHighlight = true,
    this.saturation = OpennoteAppleTokens.glassSaturation,
  });

  /// The widget displayed inside the glass pill.
  final Widget child;

  /// Optional inner padding around [child].
  final EdgeInsetsGeometry? padding;

  /// Corner radius of the pill. Defaults to a full stadium pill (`radiusPill`).
  final BorderRadius? borderRadius;

  /// Optional custom background color before translucency is applied.
  final Color? backgroundColor;

  /// Optional override color for the hairline rim.
  final Color? borderColor;

  /// Whether to apply a `BackdropFilter` blur behind the pill.
  final bool enableBlur;

  /// Gaussian blur sigma when [enableBlur] is true.
  final double blurSigma;

  /// Opacity multiplier for the hairline rim.
  final double borderAlpha;

  /// Whether to render the ambient floating shadow.
  final bool showShadow;

  /// Whether to render the specular top-edge highlight and sheen.
  final bool showHighlight;

  /// Backdrop saturation boost (`1.0` disables vibrancy).
  final double saturation;

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final brightness = colorScheme.brightness;
    final isApple = OpennoteAppleTokens.isAppleStyle(context);
    final resolvedRadius = borderRadius ?? OpennoteTokens.borderRadiusPill;
    final resolvedBg = backgroundColor ?? _defaultTint(brightness, isApple);
    final rimBase =
        borderColor ??
        (isApple
            ? OpennoteAppleTokens.separator(brightness)
            : OpennoteTokens.hairlineColor(colorScheme));
    final rimBottom = rimBase.withValues(
      alpha: rimBase.a * borderAlpha.clamp(0.0, 1.0),
    );
    final rimTop = showHighlight && borderColor == null
        ? OpennoteAppleTokens.glassRimHighlight(brightness)
        : rimBottom;

    Widget content = child;
    if (padding != null) {
      content = Padding(padding: padding!, child: content);
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: resolvedRadius,
        boxShadow: showShadow ? _shadow(brightness, isApple) : null,
      ),
      child: ClipRRect(
        borderRadius: resolvedRadius,
        child: BackdropFilter(
          enabled: enableBlur,
          filter: OpennoteAppleTokens.glassFilter(
            sigma: blurSigma,
            saturation: saturation,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(color: resolvedBg),
            child: CustomPaint(
              foregroundPainter: _GlassRimPainter(
                borderRadius: resolvedRadius,
                top: rimTop,
                bottom: rimBottom,
                width: isApple
                    ? OpennoteAppleTokens.hairlineWidth
                    : OpennoteTokens.hairlineWidth,
                sheen: showHighlight
                    ? OpennoteAppleTokens.glassSheen(brightness)
                    : null,
              ),
              child: Material(type: MaterialType.transparency, child: content),
            ),
          ),
        ),
      ),
    );
  }

  Color _defaultTint(Brightness brightness, bool isApple) {
    if (!enableBlur) {
      return isApple
          ? OpennoteAppleTokens.elevated(brightness)
          : _studioBase(brightness);
    }
    if (isApple) return OpennoteAppleTokens.glassTint(brightness);
    return _studioBase(
      brightness,
    ).withValues(alpha: brightness == Brightness.dark ? 0.84 : 0.90);
  }

  Color _studioBase(Brightness brightness) => brightness == Brightness.dark
      ? OpennoteTokens.elevatedDarkSurface
      : OpennoteTokens.cardLightSurface;

  List<BoxShadow> _shadow(Brightness brightness, bool isApple) => isApple
      ? OpennoteAppleTokens.floatingShadow(brightness)
      : OpennoteTokens.floatingShadow(brightness);
}

/// Paints the glass sheen and a vertical-gradient specular rim.
class _GlassRimPainter extends CustomPainter {
  const _GlassRimPainter({
    required this.borderRadius,
    required this.top,
    required this.bottom,
    required this.width,
    this.sheen,
  });

  final BorderRadius borderRadius;
  final Color top;
  final Color bottom;
  final double width;
  final Gradient? sheen;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final outer = borderRadius.toRRect(rect);
    if (sheen != null) {
      canvas.drawRRect(outer, Paint()..shader = sheen!.createShader(rect));
    }
    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        stops: const [0, 0.6],
        colors: [top, bottom],
      ).createShader(rect);
    canvas.drawRRect(outer.deflate(width / 2), rimPaint);
  }

  @override
  bool shouldRepaint(_GlassRimPainter oldDelegate) =>
      oldDelegate.borderRadius != borderRadius ||
      oldDelegate.top != top ||
      oldDelegate.bottom != bottom ||
      oldDelegate.width != width ||
      oldDelegate.sheen != sheen;
}
