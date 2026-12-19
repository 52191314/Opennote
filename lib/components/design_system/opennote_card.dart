/// 🤖 Generated wholely or partially with Gemini 4 Neon (Medium); Google Antigravity
library;

import 'package:flutter/material.dart';
import 'package:saber/components/design_system/opennote_apple_tokens.dart';
import 'package:saber/components/design_system/opennote_surfaces.dart';
import 'package:saber/components/design_system/opennote_tokens.dart';

/// A clean bordered studio card with smooth hover and press elevation.
///
/// Uses a `1px` neutral hairline border and pure/elevated surface tier from
/// [OpennoteTokens]. When [onTap] or [onLongPress] is provided, hovering or
/// pressing animates the elevation and border subtly for tactile feedback.
///
/// On iOS/macOS the card follows Apple grouped styling: continuous corners,
/// a `0.5px` separator, ultra-soft diffused shadow, and silent press feedback.
class OpennoteCard extends StatefulWidget {
  /// Creates an [OpennoteCard].
  const OpennoteCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(OpennoteTokens.s4),
    this.margin,
    this.borderRadius,
    this.backgroundColor,
    this.borderColor,
    this.selected = false,
    this.elevated = true,
    this.clipBehavior = Clip.antiAlias,
    this.onTap,
    this.onLongPress,
    this.semanticLabel,
  });

  /// Content displayed inside the card.
  final Widget child;

  /// Inner padding around [child]. Defaults to `16px` (`OpennoteTokens.s4`).
  final EdgeInsetsGeometry? padding;

  /// Optional outer margin around the card.
  final EdgeInsetsGeometry? margin;

  /// Corner radius of the card. Defaults to [OpennoteTokens.borderRadiusMd].
  final BorderRadius? borderRadius;

  /// Optional override for the card surface color.
  final Color? backgroundColor;

  /// Optional override for the `1px` hairline border color.
  final Color? borderColor;

  /// Highlights the card with the primary accent border and subtle tint.
  final bool selected;

  /// Whether to render the subtle studio card shadow.
  final bool elevated;

  /// Clipping behavior for card contents.
  final Clip clipBehavior;

  /// Optional tap callback; enables interactive hover/press feedback.
  final VoidCallback? onTap;

  /// Optional long-press callback.
  final VoidCallback? onLongPress;

  /// Optional semantic label for accessibility.
  final String? semanticLabel;

  @override
  State<OpennoteCard> createState() => _OpennoteCardState();
}

class _OpennoteCardState extends State<OpennoteCard> {
  var _hovered = false;
  var _pressed = false;

  bool get _isInteractive => widget.onTap != null || widget.onLongPress != null;

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final brightness = colorScheme.brightness;
    final isApple = OpennoteAppleTokens.isAppleStyle(context);
    final resolvedRadius = widget.borderRadius ?? OpennoteTokens.borderRadiusMd;

    final baseBg = widget.backgroundColor ?? OpennoteSurfaces.card(context);
    final resolvedBg = widget.selected
        ? Color.alphaBlend(colorScheme.primary.withValues(alpha: 0.05), baseBg)
        : baseBg;

    final resolvedBorder = _resolveBorder(context, colorScheme);
    final shadows = _resolveShadows(context, brightness, isApple);
    final shape = _resolveShape(resolvedRadius, resolvedBorder, isApple);

    Widget content = widget.child;
    if (widget.padding != null) {
      content = Padding(padding: widget.padding!, child: content);
    }

    if (_isInteractive) {
      content = InkWell(
        customBorder: shape,
        onTap: widget.onTap,
        onLongPress: widget.onLongPress,
        onHover: (hovered) => setState(() => _hovered = hovered),
        onHighlightChanged: (pressed) => setState(() => _pressed = pressed),
        splashFactory: OpennoteSurfaces.splashFactory(context),
        highlightColor: colorScheme.onSurface.withValues(
          alpha: isApple ? 0.04 : 0.06,
        ),
        hoverColor: colorScheme.onSurface.withValues(alpha: 0.025),
        splashColor: isApple
            ? Colors.transparent
            : colorScheme.primary.withValues(alpha: 0.06),
        child: content,
      );
    }

    Widget card = AnimatedScale(
      scale: _pressed && _isInteractive
          ? (isApple ? OpennoteAppleTokens.cardPressScale : 0.992)
          : 1.0,
      duration: isApple
          ? OpennoteAppleTokens.durationPress
          : OpennoteTokens.durationInstant,
      curve: isApple
          ? OpennoteAppleTokens.curveSettle
          : OpennoteTokens.curveStandard,
      child: AnimatedContainer(
        duration: OpennoteTokens.durationFast,
        curve: OpennoteTokens.curveStandard,
        decoration: ShapeDecoration(
          color: resolvedBg,
          shape: shape,
          shadows: shadows,
        ),
        child: Material(
          type: MaterialType.transparency,
          shape: shape,
          clipBehavior: widget.clipBehavior,
          child: content,
        ),
      ),
    );

    if (widget.margin != null) {
      card = Padding(padding: widget.margin!, child: card);
    }

    if (widget.semanticLabel != null) {
      card = Semantics(
        label: widget.semanticLabel,
        selected: widget.selected,
        button: _isInteractive,
        child: card,
      );
    }

    return card;
  }

  BorderSide _resolveBorder(BuildContext context, ColorScheme colorScheme) {
    if (widget.selected) return OpennoteTokens.focusBorder(colorScheme);
    final width = OpennoteAppleTokens.isAppleStyle(context)
        ? OpennoteAppleTokens.hairlineWidth
        : OpennoteTokens.hairlineWidth;
    if (widget.borderColor != null) {
      return BorderSide(color: widget.borderColor!, width: width);
    }
    return OpennoteSurfaces.hairline(context, alpha: _hovered ? 1.0 : 0.85);
  }

  List<BoxShadow>? _resolveShadows(
    BuildContext context,
    Brightness brightness,
    bool isApple,
  ) {
    if (!widget.elevated) return null;
    if (_hovered && !_pressed && _isInteractive) {
      return isApple
          ? OpennoteAppleTokens.floatingShadow(brightness)
          : OpennoteTokens.hoverCardShadow(brightness);
    }
    return OpennoteSurfaces.cardShadow(context);
  }

  OutlinedBorder _resolveShape(
    BorderRadius radius,
    BorderSide side,
    bool isApple,
  ) {
    if (isApple) {
      return RoundedSuperellipseBorder(borderRadius: radius, side: side);
    }
    return RoundedRectangleBorder(borderRadius: radius, side: side);
  }
}
