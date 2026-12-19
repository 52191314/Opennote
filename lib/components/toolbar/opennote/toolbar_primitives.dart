/// 🤖 Generated wholely or partially with Google Antigravity
/// 🤖 Modified with Gemini 4 Neon (Medium); Google Antigravity
/// 🤖 Modified with Google Antigravity (editor-apple-calm)
library;

import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Minimum comfortable touch target for editor chrome (Apple HIG ≈ 44pt).
const opennoteMinTouchTarget = 44.0;

/// Shared duration for calm chrome transitions.
const opennoteChromeAnimationDuration = Duration(milliseconds: 180);

/// A floating frosted-glass capsule used by all editor chrome (header islands,
/// tool dock, contextual sub-bar) so the paper canvas stays the hero.
///
/// Renders a soft outer shadow, a translucent blurred backdrop and a crisp
/// 0.5px hairline border tuned separately for light and dark themes.
class OpennoteGlassCapsule extends StatelessWidget {
  const OpennoteGlassCapsule({
    super.key,
    required this.child,
    this.borderRadius = 999,
    this.width,
    this.height,
    this.margin,
    this.padding,
    this.tint,
  });

  final Widget child;
  final double borderRadius;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry? padding;

  /// Optional override for the translucent fill colour.
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final isDark = colorScheme.brightness == Brightness.dark;
    final radius = BorderRadius.circular(borderRadius);
    final fill =
        tint ??
        (isDark
            ? colorScheme.surfaceContainerHigh.withValues(alpha: 0.74)
            : colorScheme.surface.withValues(alpha: 0.78));
    final hairline = isDark
        ? Colors.white.withValues(alpha: 0.12)
        : Colors.black.withValues(alpha: 0.10);

    return Container(
      width: width,
      height: height,
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.28 : 0.07),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.16 : 0.04),
            blurRadius: 2,
            offset: const Offset(0, 0.5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: fill,
              borderRadius: radius,
              border: Border.all(color: hairline, width: 0.5),
            ),
            child: padding == null
                ? child
                : Padding(padding: padding!, child: child),
          ),
        ),
      ),
    );
  }
}

/// Standard padding shared by primary dock icon buttons.
const opennoteToolbarButtonPadding = EdgeInsets.symmetric(
  horizontal: 4,
  vertical: 3,
);

/// Vertical divider separating logical tool groups inside the toolbar capsules.
class ToolbarGroupDivider extends StatelessWidget {
  const ToolbarGroupDivider({super.key, required this.colorScheme});

  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 5),
      width: 0.5,
      height: 20,
      decoration: BoxDecoration(
        color: colorScheme.outlineVariant.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(1),
      ),
    );
  }
}

/// Compact pill button for selecting quick eraser preset sizes.
class EraserQuickSizeButton extends StatelessWidget {
  const EraserQuickSizeButton({
    super.key,
    required this.label,
    required this.size,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final double size;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedContainer(
        duration: opennoteChromeAnimationDuration,
        curve: Curves.easeOutCubic,
        constraints: const BoxConstraints(minHeight: 30),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: selected
              ? colorScheme.primaryContainer
              : colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected
                ? colorScheme.primary.withValues(alpha: 0.5)
                : Colors.transparent,
            width: 0.5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected
                ? colorScheme.onPrimaryContainer
                : colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}
