/// Modified with GPT-6 Codex.
/// 🤖 Generated wholely or partially with Claude Code; Google Antigravity
/// 🤖 Modified with Gemini 4 Neon (Medium); Google Antigravity
/// 🤖 Modified with Google Antigravity (editor-apple-calm)
library;

import 'package:flutter/material.dart';
import 'package:saber/components/toolbar/opennote/toolbar_primitives.dart';

/// An Opennote Studio toolbar button with a calm, Apple-style tinted pill for
/// the active tool and a comfortable (≥ 40pt) touch target on phone and iPad.
class ToolbarIconButton extends StatelessWidget {
  const ToolbarIconButton({
    super.key,
    this.tooltip,
    this.selected = false,
    this.enabled = true,
    required this.onPressed,
    this.onLongPress,
    required this.padding,
    required this.child,
  });

  final String? tooltip;
  final bool selected;
  final bool enabled;
  final VoidCallback? onPressed;
  final VoidCallback? onLongPress;

  final EdgeInsets padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final isDark = colorScheme.brightness == Brightness.dark;

    final backgroundColor = WidgetStateProperty.resolveWith<Color>((states) {
      if (states.contains(WidgetState.disabled)) {
        return Colors.transparent;
      }
      if (states.contains(WidgetState.selected)) {
        return colorScheme.primary.withValues(alpha: isDark ? 0.24 : 0.13);
      }
      if (states.contains(WidgetState.pressed)) {
        return colorScheme.onSurface.withValues(alpha: 0.10);
      }
      if (states.contains(WidgetState.hovered)) {
        return colorScheme.onSurface.withValues(alpha: 0.05);
      }
      return Colors.transparent;
    });

    final foregroundColor = WidgetStateProperty.resolveWith<Color>((states) {
      if (states.contains(WidgetState.disabled)) {
        return colorScheme.onSurface.withValues(alpha: 0.30);
      }
      if (states.contains(WidgetState.selected)) {
        return colorScheme.primary;
      }
      return colorScheme.onSurface.withValues(alpha: 0.72);
    });

    final buttonStyle = ButtonStyle(
      backgroundColor: backgroundColor,
      iconColor: foregroundColor,
      foregroundColor: foregroundColor,
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      splashFactory: NoSplash.splashFactory,
      shape: WidgetStatePropertyAll<OutlinedBorder>(
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      visualDensity: VisualDensity.standard,
      iconSize: const WidgetStatePropertyAll(19),
      padding: const WidgetStatePropertyAll(EdgeInsets.all(8)),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      minimumSize: const WidgetStatePropertyAll(
        Size.square(opennoteMinTouchTarget),
      ),
      animationDuration: opennoteChromeAnimationDuration,
    );

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: (padding.horizontal / 2 - 3).clamp(0, double.infinity),
        vertical: (padding.vertical / 2 - 3).clamp(0, double.infinity),
      ),
      child: IconButton.filled(
        onLongPress: enabled ? onLongPress : null,
        style: buttonStyle,
        onPressed: enabled ? onPressed : null,
        tooltip: tooltip,
        isSelected: selected,
        icon: AnimatedScale(
          scale: selected ? 1.06 : 1.0,
          duration: opennoteChromeAnimationDuration,
          curve: Curves.easeOutCubic,
          child: child,
        ),
      ),
    );
  }
}
