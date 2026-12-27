/// Modified with GPT-6 Codex.
/// 🤖 Generated wholely or partially with Gemini 4 Neon (Medium); Google Antigravity
/// 🤖 Modified with Antigravity; Google DeepMind
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:saber/components/design_system/opennote_tokens.dart';
import 'package:saber/components/monetization/monetization_apple_style.dart';
import 'package:saber/data/haptics/apple_haptics.dart';

/// Visual size preset for [ProBadge].
enum ProBadgeSize {
  /// Ultra-compact micro pill for inline toolbars and list tiles.
  compact,

  /// Standard pill for headers, banners, and feature gate sheets.
  standard,
}

/// Tasteful `PRO` micro-pill badge harmonized with Apple light & dark surfaces.
class ProBadge extends StatelessWidget {
  /// Creates a [ProBadge].
  const ProBadge({
    super.key,
    this.label = 'PRO',
    this.size = ProBadgeSize.standard,
    this.showIcon = false,
  });

  /// Short uppercase label rendered inside the pill.
  final String label;

  /// Sizing preset for compact vs standard surfaces.
  final ProBadgeSize size;

  /// Whether to show a subtle leading sparkle icon.
  final bool showIcon;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final isCompact = size == ProBadgeSize.compact;

    final accent = MonetizationAppleStyle.accentColor(brightness);
    final backgroundColor = accent.withValues(alpha: isDark ? 0.20 : 0.10);
    final borderColor = accent.withValues(alpha: isDark ? 0.38 : 0.24);
    final foregroundColor = isDark
        ? const Color(0xFFC5D2FF)
        : OpennoteTokens.brandSeed;

    return Semantics(
      label: label,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: const BorderRadius.all(
            Radius.circular(OpennoteTokens.radiusPill),
          ),
          border: Border.all(
            color: borderColor,
            width: MonetizationAppleStyle.hairlineWidth(context),
          ),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isCompact ? 6 : 9,
            vertical: isCompact ? 2.5 : 3.5,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (showIcon) ...[
                Icon(
                  Icons.auto_awesome_rounded,
                  size: isCompact ? 10 : 12,
                  color: MonetizationAppleStyle.warmGold(brightness),
                ),
                const SizedBox(width: 4),
              ],
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    color: foregroundColor,
                    fontSize: isCompact ? 10 : 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.7,
                    height: 1.1,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Sleek status pill showing remaining free-trial days or active Pro status.
class TrialCountdownPill extends StatelessWidget {
  /// Creates a [TrialCountdownPill].
  const TrialCountdownPill({
    super.key,
    required this.daysRemaining,
    this.onTap,
  });

  /// Number of days remaining in the free trial.
  ///
  /// Values `<= 0` render a calm ending-today notice.
  final int daysRemaining;

  /// Optional tap callback (e.g. to open subscription management or paywall).
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final isApple = MonetizationAppleStyle.isApplePlatform(context);
    final isEndingSoon = daysRemaining <= 2;

    final accentColor = isEndingSoon
        ? MonetizationAppleStyle.warmGold(brightness)
        : MonetizationAppleStyle.successColor(brightness);
    final backgroundColor = accentColor.withValues(alpha: isDark ? 0.16 : 0.10);
    final borderColor = accentColor.withValues(alpha: isDark ? 0.36 : 0.24);

    final label = switch (daysRemaining) {
      <= 0 => 'Trial ends today',
      1 => '1 day left in trial',
      _ => '$daysRemaining days left in trial',
    };

    final chip = DecoratedBox(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: const BorderRadius.all(
          Radius.circular(OpennoteTokens.radiusPill),
        ),
        border: Border.all(
          color: borderColor,
          width: MonetizationAppleStyle.hairlineWidth(context),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: OpennoteTokens.s2 + 2,
          vertical: OpennoteTokens.s1,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: accentColor,
                shape: BoxShape.circle,
              ),
              child: const SizedBox(width: 6, height: 6),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: accentColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  height: 1.2,
                  fontFeatures: MonetizationAppleStyle.tabularFigures,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    if (onTap == null) return chip;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          unawaited(AppleHaptics.light());
          onTap!();
        },
        splashFactory: MonetizationAppleStyle.splashFactory(context),
        splashColor: isApple ? Colors.transparent : null,
        borderRadius: const BorderRadius.all(
          Radius.circular(OpennoteTokens.radiusPill),
        ),
        child: chip,
      ),
    );
  }
}
