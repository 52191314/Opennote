/// Modified with GPT-6 Codex.
/// 🤖 Generated wholely or partially with Google Antigravity
/// 🤖 Modified with Claude Opus / Google Antigravity
library;

import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:saber/components/design_system/opennote_tokens.dart';
import 'package:saber/data/haptics/apple_haptics.dart';

/// A whisper-quiet Opennote Studio HUD toggle button with crisp 1px borders,
/// >= 40x40 touch targets, Apple-clean tactile feedback, and clear active state.
class CanvasGestureLockBtn extends StatelessWidget {
  /// Either [icon] or [child] must be provided.
  /// If both are provided, [child] will be used.
  /// If [child] is provided, you are required to handle the animation.
  const CanvasGestureLockBtn({
    super.key,
    required this.lock,
    required this.setLock,
    required this.tooltip,
    this.icon,
    this.child,
    this.size = 44.0,
    this.semanticsLabel,
    this.frosted = false,
  }) : assert(icon != null || child != null);

  final bool lock;
  final ValueChanged<bool> setLock;
  final String tooltip;
  final IconData? icon;
  final Widget? child;
  final double size;
  final String? semanticsLabel;

  /// Whether this button renders its own frosted-glass backdrop (for standalone
  /// floating pills outside a frosted container).
  final bool frosted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = colorScheme.brightness == Brightness.dark;
    final isApple =
        theme.platform == TargetPlatform.iOS ||
        theme.platform == TargetPlatform.macOS;
    final fgColor = lock
        ? colorScheme.onPrimaryContainer
        : colorScheme.onSurface.withValues(alpha: 0.86);
    const borderRadius = BorderRadius.all(Radius.circular(12));

    final restingSurface = frosted
        ? OpennoteTokens.elevatedSurface(
            colorScheme.brightness,
          ).withValues(alpha: isDark ? 0.78 : 0.86)
        : (isDark
              ? OpennoteTokens.elevatedDarkSurface.withValues(alpha: 0.55)
              : OpennoteTokens.cardLightSurface.withValues(alpha: 0.72));

    final activeSurface = colorScheme.primaryContainer.withValues(
      alpha: isDark ? 0.88 : 0.94,
    );

    final borderColor = lock
        ? colorScheme.primary.withValues(alpha: isDark ? 0.72 : 0.58)
        : OpennoteTokens.hairlineColor(
            colorScheme,
          ).withValues(alpha: frosted ? 0.85 : 0.55);

    void toggle() {
      AppleHaptics.selection();
      setLock(!lock);
    }

    Widget content = AnimatedContainer(
      duration: OpennoteTokens.durationFast,
      curve: OpennoteTokens.curveStandard,
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: lock ? activeSurface : restingSurface,
        borderRadius: borderRadius,
        border: Border.all(
          color: borderColor,
          width: OpennoteTokens.hairlineWidth,
        ),
        boxShadow: frosted
            ? OpennoteTokens.floatingShadow(colorScheme.brightness)
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.16 : 0.04),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ],
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: borderRadius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          borderRadius: borderRadius,
          splashFactory: isApple ? NoSplash.splashFactory : null,
          splashColor: isApple ? Colors.transparent : null,
          highlightColor: colorScheme.primary.withValues(alpha: 0.10),
          hoverColor: colorScheme.onSurface.withValues(alpha: 0.05),
          onTap: toggle,
          child: Center(
            child: IconTheme.merge(
              data: IconThemeData(color: fgColor, size: 20),
              child:
                  child ??
                  AnimatedSwitcher(
                    duration: OpennoteTokens.durationFast,
                    switchInCurve: OpennoteTokens.curveStandard,
                    switchOutCurve: OpennoteTokens.curveStandard,
                    child: Icon(
                      icon,
                      key: ValueKey(icon),
                      size: 20,
                      color: fgColor,
                    ),
                  ),
            ),
          ),
        ),
      ),
    );

    if (frosted) {
      content = ClipRRect(
        borderRadius: borderRadius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: content,
        ),
      );
    }

    return Semantics(
      button: true,
      toggled: lock,
      onTap: toggle,
      label: semanticsLabel ?? tooltip,
      excludeSemantics: true,
      child: Tooltip(
        message: tooltip,
        child: MouseRegion(cursor: SystemMouseCursors.click, child: content),
      ),
    );
  }
}
