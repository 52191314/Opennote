/// Modified with GPT-6 Codex.
/// 🤖 Generated wholely or partially with Claude Code; Google Antigravity
/// 🤖 Modified with Claude Opus / Google Antigravity
library;

import 'dart:ui';

import 'package:flutter/material.dart' hide TransformationController;
import 'package:saber/components/design_system/opennote_tokens.dart';
import 'package:saber/data/haptics/apple_haptics.dart';
import 'package:saber/i18n/strings.g.dart';

/// A whisper-quiet frosted-glass HUD capsule displaying the current canvas
/// zoom magnification in tabular figures, with a 1-tap snap-to-100% reset
/// action when unlocked and a lock indicator when zoom is locked.
class CanvasZoomIndicator extends StatelessWidget {
  const CanvasZoomIndicator({
    super.key,
    required this.scale,
    required this.resetZoom,
  });

  final double scale;
  final VoidCallback? resetZoom;

  /// Formats the zoom magnification: displays percentage for scale < 0.1
  /// and multiplier 'Xx' for scale >= 0.1.
  static String formatZoomText(double scale) {
    if (!scale.isFinite || scale <= 0) {
      return '1.0x';
    }
    final clamped = scale < 0.001 ? 0.001 : scale;
    if (clamped < 0.01) {
      return '${(clamped * 100).toStringAsFixed(1)}%';
    } else if (clamped < 0.1) {
      return '${(clamped * 100).toStringAsFixed(0)}%';
    } else {
      return '${clamped.toStringAsFixed(1)}x';
    }
  }

  /// Formats [scale] as a clean whole-number percentage for accessibility and
  /// tooltip guidance (e.g. `100%`).
  static String formatPercentText(double scale) {
    if (!scale.isFinite || scale <= 0) return '100%';
    final pct = (scale * 100).round().clamp(1, 9999);
    return '$pct%';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = colorScheme.brightness == Brightness.dark;
    final isApple =
        theme.platform == TargetPlatform.iOS ||
        theme.platform == TargetPlatform.macOS;
    final isLocked = resetZoom == null;
    final formatted = formatZoomText(scale);
    final percentText = formatPercentText(scale);
    final isOffDefaultZoom =
        !isLocked && scale.isFinite && (scale - 1.0).abs() > 0.02;

    final fgColor = isLocked
        ? colorScheme.onPrimaryContainer
        : colorScheme.onSurface.withValues(alpha: 0.90);
    const borderRadius = OpennoteTokens.borderRadiusPill;

    final surfaceColor = isLocked
        ? colorScheme.primaryContainer.withValues(alpha: isDark ? 0.86 : 0.92)
        : OpennoteTokens.elevatedSurface(
            colorScheme.brightness,
          ).withValues(alpha: isDark ? 0.78 : 0.86);

    final borderColor = isLocked
        ? colorScheme.primary.withValues(alpha: 0.62)
        : isOffDefaultZoom
        ? colorScheme.primary.withValues(alpha: isDark ? 0.42 : 0.32)
        : OpennoteTokens.hairlineColor(colorScheme).withValues(alpha: 0.82);

    final tooltipMessage = isLocked
        ? 'Zoom locked ($percentText)'
        : '${t.editor.canvasHud.resetView} ($percentText → 100%)';

    return Semantics(
      button: !isLocked,
      enabled: !isLocked,
      label: isLocked
          ? 'Zoom locked at $formatted ($percentText)'
          : 'Zoom $formatted ($percentText)',
      child: Tooltip(
        message: tooltipMessage,
        child: MouseRegion(
          cursor: isLocked
              ? SystemMouseCursors.basic
              : SystemMouseCursors.click,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: borderRadius,
              boxShadow: OpennoteTokens.floatingShadow(colorScheme.brightness),
            ),
            child: ClipRRect(
              borderRadius: borderRadius,
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                child: AnimatedContainer(
                  duration: OpennoteTokens.durationFast,
                  curve: OpennoteTokens.curveStandard,
                  height: 44,
                  constraints: const BoxConstraints(minWidth: 56),
                  decoration: BoxDecoration(
                    color: surfaceColor,
                    borderRadius: borderRadius,
                    border: Border.all(
                      color: borderColor,
                      width: OpennoteTokens.hairlineWidth,
                    ),
                  ),
                  child: Material(
                    type: MaterialType.transparency,
                    borderRadius: borderRadius,
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      borderRadius: borderRadius,
                      splashFactory: isApple ? NoSplash.splashFactory : null,
                      splashColor: isApple ? Colors.transparent : null,
                      highlightColor: colorScheme.primary.withValues(
                        alpha: 0.10,
                      ),
                      hoverColor: colorScheme.onSurface.withValues(alpha: 0.05),
                      onTap: isLocked
                          ? null
                          : () {
                              AppleHaptics.light();
                              resetZoom!();
                            },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (isLocked) ...[
                              Icon(
                                Icons.lock_outline,
                                size: 14,
                                color: fgColor,
                              ),
                              const SizedBox(width: 4),
                            ] else if (isOffDefaultZoom) ...[
                              Container(
                                width: 5,
                                height: 5,
                                decoration: BoxDecoration(
                                  color: colorScheme.primary,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 5),
                            ],
                            Text(
                              formatted,
                              style: TextStyle(
                                color: fgColor,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                letterSpacing: -0.1,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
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
