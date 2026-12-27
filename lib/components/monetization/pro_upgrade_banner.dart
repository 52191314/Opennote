/// Modified with GPT-6 Codex.
/// 🤖 Generated wholely or partially with Gemini 4 Neon (Medium); Google Antigravity
/// 🤖 Modified with Antigravity; Google DeepMind
library;

import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:saber/components/design_system/opennote_tokens.dart';
import 'package:saber/components/monetization/monetization_apple_style.dart';
import 'package:saber/components/monetization/pro_badge.dart';
import 'package:saber/data/haptics/apple_haptics.dart';

/// Compact, calm warm-tinted Opennote Pro status and upgrade banner for Home
/// and Settings surfaces.
class ProUpgradeBanner extends StatefulWidget {
  /// Creates a [ProUpgradeBanner].
  const ProUpgradeBanner({
    super.key,
    this.isPro = false,
    this.trialDaysRemaining,
    this.activePlanLabel,
    this.isCompact = false,
    this.offerDays = 7,
    this.onTap,
    this.onDismiss,
  });

  /// Whether the user currently holds an active Opennote Pro entitlement.
  final bool isPro;

  /// Remaining free-trial days when the user is on an active trial.
  final int? trialDaysRemaining;

  /// Optional subscribed plan label (e.g. `Annual Plan`, `Lifetime Pro`).
  final String? activePlanLabel;

  /// Uses a tighter single-row layout suited for Home headers or sidebars.
  final bool isCompact;

  /// Number of free days offered on the current annual plan.
  final int offerDays;

  /// Invoked when the banner is tapped (e.g. open paywall or manage plan).
  final VoidCallback? onTap;

  /// Optional dismiss callback shown only for free-tier banners.
  final VoidCallback? onDismiss;

  @override
  State<ProUpgradeBanner> createState() => _ProUpgradeBannerState();
}

class _ProUpgradeBannerState extends State<ProUpgradeBanner> {
  var _pressed = false;

  bool get _isInTrial => widget.trialDaysRemaining != null;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final brightness = scheme.brightness;
    final isDark = brightness == Brightness.dark;
    final isApple = MonetizationAppleStyle.isApplePlatform(context);
    final accent = MonetizationAppleStyle.accentColor(brightness);
    final warmGold = MonetizationAppleStyle.warmGold(brightness);

    final cardBase = MonetizationAppleStyle.cardSurface(brightness);
    final gradientColors = (widget.isPro || _isInTrial)
        ? [cardBase, cardBase]
        : isDark
        ? [
            Color.lerp(cardBase, accent, 0.08)!,
            Color.lerp(cardBase, warmGold, 0.05)!,
          ]
        : [
            Color.lerp(cardBase, accent, 0.035)!,
            Color.lerp(cardBase, warmGold, 0.045)!,
          ];
    final borderColor = (widget.isPro || _isInTrial)
        ? MonetizationAppleStyle.hairlineColor(brightness)
        : accent.withValues(alpha: isDark ? 0.34 : 0.22);

    return AnimatedScale(
      scale: _pressed && widget.onTap != null ? 0.988 : 1.0,
      duration: OpennoteTokens.durationInstant,
      curve: Curves.easeOutCubic,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: const Key('pro_upgrade_banner'),
          onTap: widget.onTap == null
              ? null
              : () {
                  unawaited(AppleHaptics.light());
                  widget.onTap!();
                },
          onHighlightChanged: (pressed) {
            if (widget.onTap != null || !pressed) {
              setState(() => _pressed = pressed);
            }
          },
          splashFactory: MonetizationAppleStyle.splashFactory(context),
          splashColor: isApple ? Colors.transparent : null,
          borderRadius: const BorderRadius.all(
            Radius.circular(OpennoteTokens.radiusMd + 2),
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: gradientColors,
              ),
              borderRadius: const BorderRadius.all(
                Radius.circular(OpennoteTokens.radiusMd + 2),
              ),
              border: Border.all(
                color: borderColor,
                width: MonetizationAppleStyle.hairlineWidth(context),
              ),
              boxShadow: OpennoteTokens.cardShadow(brightness),
            ),
            child: Padding(
              padding: EdgeInsets.all(
                widget.isCompact ? OpennoteTokens.s3 : OpennoteTokens.s4,
              ),
              child: _isInTrial
                  ? _buildTrialContent(theme, scheme, accent)
                  : widget.isPro
                  ? _buildProActiveContent(theme, scheme)
                  : _buildFreeUpgradeContent(context, theme, scheme, accent),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFreeUpgradeContent(
    BuildContext context,
    ThemeData theme,
    ColorScheme scheme,
    Color accent,
  ) {
    final isApple = MonetizationAppleStyle.isApplePlatform(context);

    return Row(
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.13),
            borderRadius: const BorderRadius.all(
              Radius.circular(OpennoteTokens.radiusSm),
            ),
          ),
          child: SizedBox(
            width: widget.isCompact ? 36 : 42,
            height: widget.isCompact ? 36 : 42,
            child: Icon(
              Icons.workspace_premium_rounded,
              color: accent,
              size: widget.isCompact ? 20 : 22,
            ),
          ),
        ),
        const SizedBox(width: OpennoteTokens.s3),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Wrap(
                spacing: 6,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    widget.isCompact
                        ? 'Explore Opennote Pro'
                        : widget.offerDays > 0
                        ? 'Upgrade to Opennote Pro \u00b7 ${widget.offerDays} Days Free'
                        : 'Explore Opennote Pro',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.15,
                      color: scheme.onSurface,
                    ),
                  ),
                  if (!widget.isCompact)
                    const ProBadge(size: ProBadgeSize.compact),
                ],
              ),
              if (!widget.isCompact) ...[
                const SizedBox(height: 3),
                Text(
                  'Infinite paper, precision drafting, vector export & private sync.',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.38,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: OpennoteTokens.s1),
        if (widget.onDismiss != null)
          IconButton(
            key: const Key('pro_banner_dismiss_button'),
            tooltip: 'Dismiss',
            onPressed: () {
              unawaited(AppleHaptics.light());
              widget.onDismiss!();
            },
            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            padding: EdgeInsets.zero,
            style: IconButton.styleFrom(
              splashFactory: MonetizationAppleStyle.splashFactory(context),
            ),
            icon: Icon(
              Icons.close_rounded,
              size: 18,
              color: scheme.onSurfaceVariant,
            ),
          )
        else
          Icon(
            isApple
                ? CupertinoIcons.chevron_right
                : Icons.chevron_right_rounded,
            size: isApple ? 18 : 22,
            color: accent,
          ),
      ],
    );
  }

  Widget _buildTrialContent(ThemeData theme, ColorScheme scheme, Color accent) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Wrap(
                spacing: OpennoteTokens.s2,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const ProBadge(label: 'PRO TRIAL', showIcon: true),
                  TrialCountdownPill(daysRemaining: widget.trialDaysRemaining!),
                ],
              ),
              if (!widget.isCompact) ...[
                const SizedBox(height: OpennoteTokens.s2),
                Text(
                  'All Opennote Pro tools are unlocked. Manage or cancel anytime.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.38,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: OpennoteTokens.s2),
        Icon(Icons.chevron_right_rounded, color: accent),
      ],
    );
  }

  Widget _buildProActiveContent(ThemeData theme, ColorScheme scheme) {
    final successColor = MonetizationAppleStyle.successColor(scheme.brightness);

    return Row(
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: successColor.withValues(alpha: 0.14),
            borderRadius: const BorderRadius.all(
              Radius.circular(OpennoteTokens.radiusSm),
            ),
          ),
          child: SizedBox(
            width: widget.isCompact ? 34 : 40,
            height: widget.isCompact ? 34 : 40,
            child: Icon(Icons.verified_rounded, color: successColor, size: 20),
          ),
        ),
        const SizedBox(width: OpennoteTokens.s3),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Wrap(
                spacing: 6,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    'Opennote Pro Active',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.15,
                      color: scheme.onSurface,
                    ),
                  ),
                  if (!widget.isCompact)
                    const ProBadge(size: ProBadgeSize.compact),
                ],
              ),
              if (widget.activePlanLabel != null) ...[
                const SizedBox(height: 2),
                Text(
                  widget.activePlanLabel!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (widget.onTap != null)
          Icon(Icons.chevron_right_rounded, color: scheme.onSurfaceVariant),
      ],
    );
  }
}
