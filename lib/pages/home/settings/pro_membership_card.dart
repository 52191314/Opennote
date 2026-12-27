/// Modified with GPT-6 Codex.
/// 🤖 Generated wholely or partially with Gemini 4 Neon (Medium); Google Antigravity
/// 🤖 Modified with Gemini 4 Neon (Medium); Google Antigravity
library;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:saber/components/design_system/opennote_tokens.dart';
import 'package:saber/components/theming/adaptive_circular_progress_indicator.dart';
import 'package:saber/components/theming/saber_theme.dart';
import 'package:saber/data/haptics/apple_haptics.dart';
import 'package:saber/data/monetization/monetization.dart';

/// Top-of-settings membership hero card for Opennote Pro.
///
/// Displays an active Pro membership status card when [isPro] is true, or an
/// inviting, zero-pressure 7-day free trial invitation card when [isPro] is false.
class ProMembershipCard extends StatelessWidget {
  const ProMembershipCard({
    super.key,
    this.isPro = false,
    this.planSummary,
    this.isTrialEligible,
    this.trialSummary,
    this.onUpgradeTap,
    this.onManageSubscriptionTap,
    this.onRestorePurchasesTap,
    this.isRestoring = false,
    this.margin = const EdgeInsets.fromLTRB(16, 8, 16, 8),
  });

  /// Whether the user currently holds an active Opennote Pro entitlement.
  final bool isPro;

  /// Optional short description of the active plan or trial status.
  final String? planSummary;

  /// Optional override indicating whether the user is eligible for an intro free trial.
  ///
  /// When null, eligibility is read from [MonetizationCoordinator.instance].
  final bool? isTrialEligible;

  /// Optional preformatted trial disclosure string (e.g. from StoreKit).
  final String? trialSummary;

  /// Called when the user taps the primary upgrade or manage subscription CTA.
  final VoidCallback? onUpgradeTap;

  /// Optional explicit handler for "Manage Subscription" when Pro is active.
  final VoidCallback? onManageSubscriptionTap;

  /// Called when the user taps "Restore Purchases".
  final VoidCallback? onRestorePurchasesTap;

  /// Whether a purchase restoration is currently in flight.
  final bool isRestoring;

  /// Outer padding around the card.
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final isDark = colorScheme.brightness == Brightness.dark;
    final cupertino = Theme.of(context).platform.isCupertino;
    final cardSurface = isDark
        ? const Color(0xFF1C1C1E)
        : OpennoteTokens.cardLightSurface;
    final coordinator = MonetizationCoordinator.instance;
    final resolvedTrialSummary =
        trialSummary ??
        coordinator.introTrialSummaryFor(
          OpennoteSubscriptionCatalog.annualSkuId,
        );
    final trialEligible = isTrialEligible ?? (resolvedTrialSummary != null);
    final annualPriceWithPeriod = coordinator.localizedPriceWithPeriodFor(
      OpennoteSubscriptionCatalog.annualSkuId,
    );

    return Padding(
      padding: margin,
      child: Material(
        key: const ValueKey('opennote-pro-membership-card'),
        color: cardSurface,
        borderRadius: BorderRadius.circular(OpennoteTokens.radiusMd),
        clipBehavior: Clip.antiAlias,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(OpennoteTokens.radiusMd),
            border: Border.all(
              color: isPro
                  ? colorScheme.primary.withValues(alpha: isDark ? 0.45 : 0.35)
                  : colorScheme.outlineVariant.withValues(
                      alpha: isDark ? 0.45 : 0.55,
                    ),
              width: 0.5,
            ),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isPro
                  ? [
                      colorScheme.primary.withValues(
                        alpha: isDark ? 0.18 : 0.08,
                      ),
                      cardSurface,
                    ]
                  : [
                      OpennoteTokens.proAccentFor(
                        colorScheme.brightness,
                      ).withValues(alpha: isDark ? 0.14 : 0.08),
                      colorScheme.primary.withValues(
                        alpha: isDark ? 0.10 : 0.05,
                      ),
                    ],
            ),
            boxShadow: isDark
                ? null
                : OpennoteTokens.cardShadow(colorScheme.brightness),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: isPro
                ? _ProActiveContent(
                    planSummary: planSummary,
                    cupertino: cupertino,
                    onManageTap: onManageSubscriptionTap ?? onUpgradeTap,
                  )
                : _FreeUpgradeContent(
                    planSummary: planSummary,
                    cupertino: cupertino,
                    isRestoring: isRestoring,
                    trialEligible: trialEligible,
                    trialSummary: resolvedTrialSummary,
                    annualPriceWithPeriod: annualPriceWithPeriod,
                    onUpgradeTap: onUpgradeTap,
                    onRestorePurchasesTap: onRestorePurchasesTap,
                  ),
          ),
        ),
      ),
    );
  }
}

class _ProActiveContent extends StatelessWidget {
  const _ProActiveContent({
    required this.planSummary,
    required this.cupertino,
    required this.onManageTap,
  });

  final String? planSummary;
  final bool cupertino;
  final VoidCallback? onManageTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _BrandIconBadge(
              icon: cupertino
                  ? CupertinoIcons.sparkles
                  : Icons.workspace_premium_rounded,
              colorScheme: colorScheme,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        'Opennote Pro',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.3,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      DecoratedBox(
                        key: const ValueKey('pro-active-badge'),
                        decoration: BoxDecoration(
                          color: colorScheme.primary,
                          borderRadius: BorderRadius.circular(
                            OpennoteTokens.radiusPill,
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          child: Text(
                            'PRO ACTIVE',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.4,
                              color: colorScheme.onPrimary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    planSummary ??
                        'Unlimited drafting tools, high-res exports, and studio templates unlocked.',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Thank you for supporting independent, privacy-first software.',
                    style: TextStyle(
                      fontSize: 12,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          key: const ValueKey('pro-manage-button'),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(44, 44),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(OpennoteTokens.radiusSm),
            ),
          ),
          onPressed: onManageTap == null
              ? null
              : () {
                  AppleHaptics.light();
                  onManageTap!();
                },
          icon: Icon(
            cupertino ? CupertinoIcons.slider_horizontal_3 : Icons.tune_rounded,
            size: 16,
          ),
          label: const Text('Manage Subscription'),
        ),
      ],
    );
  }
}

class _FreeUpgradeContent extends StatelessWidget {
  const _FreeUpgradeContent({
    required this.planSummary,
    required this.cupertino,
    required this.isRestoring,
    required this.trialEligible,
    required this.trialSummary,
    required this.annualPriceWithPeriod,
    required this.onUpgradeTap,
    required this.onRestorePurchasesTap,
  });

  final String? planSummary;
  final bool cupertino;
  final bool isRestoring;
  final bool trialEligible;
  final String? trialSummary;
  final String? annualPriceWithPeriod;
  final VoidCallback? onUpgradeTap;
  final VoidCallback? onRestorePurchasesTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final proAccent = OpennoteTokens.proAccentFor(colorScheme.brightness);
    final days = MonetizationCoordinator.instance.annualOfferDays;
    final headline = trialEligible
        ? 'Unlock Opennote Pro · $days-Day Free Trial'
        : 'Unlock Opennote Pro';
    final ctaLabel = trialEligible
        ? 'Start $days-Day Free Trial'
        : 'See Pro Plans';
    final footnote = trialEligible
        ? (trialSummary ??
              (cupertino
                  ? '$days-day free trial · Cancel anytime in Apple Settings'
                  : '$days-day free trial · Cancel anytime'))
        : (annualPriceWithPeriod != null
              ? (cupertino
                    ? 'Annual plan $annualPriceWithPeriod · Cancel anytime in Apple Settings'
                    : 'Annual plan $annualPriceWithPeriod · Cancel anytime')
              : (cupertino
                    ? 'Cancel anytime in Apple Settings'
                    : 'Cancel anytime'));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _BrandIconBadge(
              icon: cupertino
                  ? CupertinoIcons.sparkles
                  : Icons.auto_awesome_rounded,
              colorScheme: colorScheme,
              tint: proAccent,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    headline,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    planSummary ??
                        'Precision drafting, unlimited layers and vector PDF export.',
                    style: TextStyle(
                      fontSize: 13,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (MediaQuery.sizeOf(context).width >= 500)
          Wrap(
            spacing: 5,
            runSpacing: 4,
            children: [
              _BenefitPill(
                label: cupertino ? 'Apple Pencil Studio' : 'Precision Stylus',
                colorScheme: colorScheme,
              ),
              _BenefitPill(label: 'Infinite Canvas', colorScheme: colorScheme),
              _BenefitPill(
                label: 'Vector PDF Export',
                colorScheme: colorScheme,
              ),
            ],
          ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            FilledButton.icon(
              key: const ValueKey('pro-upgrade-button'),
              style: FilledButton.styleFrom(
                minimumSize: const Size(44, 42),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(OpennoteTokens.radiusSm),
                ),
              ),
              onPressed: onUpgradeTap == null
                  ? null
                  : () {
                      AppleHaptics.medium();
                      onUpgradeTap!();
                    },
              icon: Icon(
                cupertino
                    ? CupertinoIcons.sparkles
                    : Icons.rocket_launch_rounded,
                size: 16,
              ),
              label: Text(ctaLabel),
            ),
            TextButton(
              key: const ValueKey('pro-card-restore-button'),
              style: TextButton.styleFrom(minimumSize: const Size(44, 42)),
              onPressed: isRestoring || onRestorePurchasesTap == null
                  ? null
                  : () {
                      AppleHaptics.light();
                      onRestorePurchasesTap!();
                    },
              child: isRestoring
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: AdaptiveCircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Restore Purchases'),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          footnote,
          style: TextStyle(
            fontSize: 11,
            color: colorScheme.onSurfaceVariant.withValues(alpha: 0.85),
          ),
        ),
      ],
    );
  }
}

class _BenefitPill extends StatelessWidget {
  const _BenefitPill({required this.label, required this.colorScheme});

  final String label;
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    final isDark = colorScheme.brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.onSurface.withValues(alpha: isDark ? 0.08 : 0.05),
        borderRadius: BorderRadius.circular(OpennoteTokens.radiusPill),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w500,
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _BrandIconBadge extends StatelessWidget {
  const _BrandIconBadge({
    required this.icon,
    required this.colorScheme,
    this.tint,
  });

  final IconData icon;
  final ColorScheme colorScheme;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final effectiveTint = tint ?? colorScheme.primary;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: effectiveTint.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(OpennoteTokens.radiusSm),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Icon(icon, size: 22, color: effectiveTint),
      ),
    );
  }
}
