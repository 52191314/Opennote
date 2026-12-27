/// Modified with GPT-6 Codex.
/// 🤖 Generated wholely or partially with Gemini 4 Neon (Medium); Google Antigravity
/// 🤖 Modified with Claude Opus 4.5; Google Antigravity
/// 🤖 Modified with Claude Opus 5.5; Google Antigravity
/// 🤖 Modified with Gemini 4 Neon (High); Google Antigravity
library;

import 'package:flutter/material.dart';
import 'package:saber/components/onboarding/onboarding_models.dart';
import 'package:saber/components/onboarding/onboarding_motion.dart';
import 'package:saber/data/haptics/apple_haptics.dart';
import 'package:saber/i18n/strings.g.dart';

/// Step 4: a zero-anxiety, fully transparent free-trial offer.
///
/// Meets App Store Guideline 3.1.2: the price and billing cycle sit right
/// above the call to action, the free option is an equally sized button, and
/// Restore Purchases, Terms of Use and Privacy Policy are always tappable.
class OnboardingTrialStep extends StatelessWidget {
  /// Creates the trial step.
  const OnboardingTrialStep({
    super.key,
    required this.persona,
    required this.selectedPlanSku,
    required this.onPlanSelected,
    required this.onStartTrial,
    required this.onContinueFree,
    this.onRestorePurchases,
    this.onOpenTerms,
    this.onOpenPrivacy,
    this.isBusy = false,
    this.pricing,
  });

  /// Persona chosen in Step 2, used to tailor the supporting line.
  final OnboardingPersona persona;

  /// Currently highlighted plan SKU from [OnboardingPlanSku].
  final String selectedPlanSku;

  /// Invoked when the user switches between plans.
  final ValueChanged<String> onPlanSelected;

  /// Invoked when the user taps the primary call to action.
  final VoidCallback onStartTrial;

  /// Invoked when the user chooses to continue on the Free plan.
  final VoidCallback onContinueFree;

  /// Invoked when the user taps Restore Purchases.
  final VoidCallback? onRestorePurchases;

  /// Invoked when the user taps Terms of Use.
  final VoidCallback? onOpenTerms;

  /// Invoked when the user taps Privacy Policy.
  final VoidCallback? onOpenPrivacy;

  /// Disables purchase actions while a store request is in flight.
  final bool isBusy;

  /// Live localized pricing; defaults to [OnboardingTrialPricing.fallback].
  final OnboardingTrialPricing? pricing;

  /// Label of the honest, equally prominent free option.
  static String get continueFreeLabel => t.onboarding.flow.continueWithFree;

  @override
  Widget build(BuildContext context) {
    final prices = pricing ?? OnboardingTrialPricing.fallback;
    final store = TrialStoreCopy.of(Theme.of(context).platform);
    final hasTrial = prices.hasTrialFor(selectedPlanSku);

    return OnboardingPageBody(
      children: [
        OnboardingEntrance(
          child: OnboardingHeadline(
            title: hasTrial
                ? 'Try Opennote Pro free for ${prices.trialDays} days'
                : 'Unlock Opennote Pro',
            subtitle: persona.family.trialHeadline,
          ),
        ),
        const SizedBox(height: 24),
        OnboardingEntrance(
          order: 1,
          child: AnimatedSwitcher(
            duration: OnboardingMotion.quick,
            child: hasTrial
                ? TrialTimeline(
                    key: const ValueKey('trial-timeline'),
                    pricing: prices,
                    store: store,
                  )
                : _BilledTodaySummary(
                    key: const ValueKey('billed-today-summary'),
                    billingLabel: prices.billingLabelFor(selectedPlanSku),
                    store: store,
                  ),
          ),
        ),
        const SizedBox(height: 16),
        OnboardingEntrance(
          order: 2,
          child: _ComfortGuarantees(hasTrial: hasTrial, store: store),
        ),
        const SizedBox(height: 24),
        OnboardingEntrance(
          order: 3,
          child: _PlanSelector(
            pricing: prices,
            selectedPlanSku: selectedPlanSku,
            onPlanSelected: onPlanSelected,
          ),
        ),
        const SizedBox(height: 16),
        _PurchaseActions(
          pricing: prices,
          selectedPlanSku: selectedPlanSku,
          isBusy: isBusy,
          onStartTrial: onStartTrial,
          onContinueFree: onContinueFree,
        ),
        const SizedBox(height: 12),
        _LegalFooter(
          store: store,
          isBusy: isBusy,
          hasTrial: hasTrial,
          onRestorePurchases: onRestorePurchases,
          onOpenTerms: onOpenTerms,
          onOpenPrivacy: onOpenPrivacy,
        ),
      ],
    );
  }
}

/// Store-specific wording so cancellation guidance is always accurate.
@immutable
class TrialStoreCopy {
  /// Creates store wording.
  const TrialStoreCopy({
    required this.cancelLocation,
    required this.cancelAnytime,
    required this.account,
  });

  /// Wording for Apple platforms.
  static const apple = TrialStoreCopy(
    cancelLocation: 'Apple ID Settings',
    cancelAnytime: 'Cancel anytime in Apple Settings.',
    account: 'Apple ID',
  );

  /// Wording for Google Play.
  static const googlePlay = TrialStoreCopy(
    cancelLocation: 'Google Play Subscriptions',
    cancelAnytime: 'Cancel anytime in Google Play.',
    account: 'Google Play account',
  );

  /// Resolves wording for [platform].
  static TrialStoreCopy of(TargetPlatform platform) => switch (platform) {
    TargetPlatform.iOS || TargetPlatform.macOS => apple,
    _ => googlePlay,
  };

  /// Where the user manages and cancels the subscription.
  final String cancelLocation;

  /// One-line reassurance that the user can cancel anytime in store settings.
  final String cancelAnytime;

  /// Name of the account that is charged.
  final String account;
}

/// Apple-style vertical three-milestone timeline explaining the free trial.
class TrialTimeline extends StatelessWidget {
  /// Creates the trial timeline.
  const TrialTimeline({super.key, required this.pricing, required this.store});

  /// Pricing that drives the trial length and billed amount.
  final OnboardingTrialPricing pricing;

  /// Store wording used for cancellation guidance.
  final TrialStoreCopy store;

  static const _todayTitle = 'Unlock full Opennote Pro Studio';
  static const _midwayTitle = 'Decide at your pace';
  static const _billingTitle = 'Billing starts';

  @override
  Widget build(BuildContext context) {
    final milestones = [
      _Milestone(
        icon: Icons.lock_open_rounded,
        day: 'Today',
        title: _todayTitle,
        detail: 'Free for ${pricing.trialDays} days. No charge today.',
      ),
      _Milestone(
        icon: Icons.event_available_rounded,
        day: 'Day ${pricing.reminderDay}',
        title: _midwayTitle,
        detail: store == TrialStoreCopy.apple
            ? 'To avoid a charge, cancel in Settings at least 24 hours before the trial ends.'
            : 'To avoid a charge, cancel in ${store.cancelLocation} before the trial ends.',
      ),
      _Milestone(
        icon: Icons.star_rounded,
        day: 'Day ${pricing.trialDays}',
        title: _billingTitle,
        detail: '${pricing.annualBillingLabel}. ${store.cancelAnytime}',
      ),
    ];

    return _GroupedCard(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 6),
      child: Column(
        children: [
          for (var i = 0; i < milestones.length; i++)
            _MilestoneRow(
              milestone: milestones[i],
              isFirst: i == 0,
              isLast: i == milestones.length - 1,
            ),
        ],
      ),
    );
  }
}

class _Milestone {
  const _Milestone({
    required this.icon,
    required this.day,
    required this.title,
    required this.detail,
  });

  final IconData icon;
  final String day;
  final String title;
  final String detail;
}

class _MilestoneRow extends StatelessWidget {
  const _MilestoneRow({
    required this.milestone,
    required this.isFirst,
    required this.isLast,
  });

  final _Milestone milestone;
  final bool isFirst;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Semantics(
      container: true,
      label: '${milestone.day}. ${milestone.title}. ${milestone.detail}',
      excludeSemantics: true,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 32,
              child: Column(
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: isFirst
                          ? colorScheme.primary
                          : colorScheme.primary.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: SizedBox(
                      width: 32,
                      height: 32,
                      child: Icon(
                        milestone.icon,
                        size: 17,
                        color: isFirst
                            ? colorScheme.onPrimary
                            : colorScheme.primary,
                      ),
                    ),
                  ),
                  if (!isLast)
                    Expanded(
                      child: Container(
                        width: 2,
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        color: colorScheme.primary.withValues(alpha: 0.18),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      milestone.day,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      milestone.title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      milestone.detail,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BilledTodaySummary extends StatelessWidget {
  const _BilledTodaySummary({
    super.key,
    required this.billingLabel,
    required this.store,
  });

  final String billingLabel;
  final TrialStoreCopy store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return _GroupedCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Icon(Icons.event_repeat_rounded, color: theme.colorScheme.primary),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              'Billed $billingLabel, starting today. ${store.cancelAnytime}',
              style: theme.textTheme.bodyMedium?.copyWith(height: 1.35),
            ),
          ),
        ],
      ),
    );
  }
}

class _ComfortGuarantees extends StatelessWidget {
  const _ComfortGuarantees({required this.hasTrial, required this.store});

  final bool hasTrial;
  final TrialStoreCopy store;

  @override
  Widget build(BuildContext context) {
    final guarantees = [
      if (hasTrial) 'No charge today',
      'Cancel anytime in ${store.cancelLocation}',
      'Your notes remain yours forever',
    ];
    return Column(
      children: [
        for (final guarantee in guarantees)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: _GuaranteeRow(text: guarantee),
          ),
      ],
    );
  }
}

class _GuaranteeRow extends StatelessWidget {
  const _GuaranteeRow({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(
          Icons.check_circle_rounded,
          size: 20,
          color: theme.colorScheme.primary,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

class _PlanSelector extends StatelessWidget {
  const _PlanSelector({
    required this.pricing,
    required this.selectedPlanSku,
    required this.onPlanSelected,
  });

  final OnboardingTrialPricing pricing;
  final String selectedPlanSku;
  final ValueChanged<String> onPlanSelected;

  @override
  Widget build(BuildContext context) {
    final annualDetail = [
      if (pricing.hasTrial) '${pricing.trialDays}-day free trial',
      if (pricing.annualMonthlyEquivalent != null)
        '≈ ${pricing.annualMonthlyEquivalent}',
    ].join(' · ');
    final annual = TrialPlanCard(
      title: t.onboarding.flow.annual,
      priceLabel: pricing.annualBillingLabel,
      detail: annualDetail,
      badge: pricing.annualSavingsPercent > 0
          ? 'Save ${pricing.annualSavingsPercent}%'
          : null,
      isSelected: selectedPlanSku == OnboardingPlanSku.annual,
      onTap: () => _select(OnboardingPlanSku.annual),
    );
    final monthly = TrialPlanCard(
      title: t.onboarding.flow.monthly,
      priceLabel: pricing.monthlyBillingLabel,
      detail: 'Billed monthly',
      isSelected: selectedPlanSku == OnboardingPlanSku.monthly,
      onTap: () => _select(OnboardingPlanSku.monthly),
    );

    if (MediaQuery.sizeOf(context).width < 400) {
      return Column(children: [annual, const SizedBox(height: 10), monthly]);
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: annual),
          const SizedBox(width: 12),
          Expanded(child: monthly),
        ],
      ),
    );
  }

  void _select(String sku) {
    AppleHaptics.selection();
    if (sku != selectedPlanSku) onPlanSelected(sku);
  }
}

/// A selectable plan card showing the full price and billing cycle.
class TrialPlanCard extends StatelessWidget {
  /// Creates a plan card.
  const TrialPlanCard({
    super.key,
    required this.title,
    required this.priceLabel,
    required this.detail,
    required this.isSelected,
    required this.onTap,
    this.badge,
  });

  /// Plan name, e.g. "Annual".
  final String title;

  /// Billed amount with cycle, e.g. "$9.99/year".
  final String priceLabel;

  /// Subordinate supporting detail.
  final String detail;

  /// Whether this plan is selected.
  final bool isSelected;

  /// Invoked when the card is tapped.
  final VoidCallback onTap;

  /// Optional factual savings label.
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Semantics(
      button: true,
      selected: isSelected,
      label: '$title, $priceLabel. $detail',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: OnboardingMotion.quick,
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isSelected
                ? Color.alphaBlend(
                    colorScheme.primary.withValues(alpha: 0.08),
                    colorScheme.surface,
                  )
                : colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected
                  ? colorScheme.primary
                  : colorScheme.outlineVariant.withValues(alpha: 0.6),
              width: isSelected ? 1.5 : 0.5,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (badge != null)
                    Text(
                      badge!,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                priceLabel,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: 2),
              Text(
                detail,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PurchaseActions extends StatelessWidget {
  const _PurchaseActions({
    required this.pricing,
    required this.selectedPlanSku,
    required this.isBusy,
    required this.onStartTrial,
    required this.onContinueFree,
  });

  final OnboardingTrialPricing pricing;
  final String selectedPlanSku;
  final bool isBusy;
  final VoidCallback onStartTrial;
  final VoidCallback onContinueFree;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasTrial = pricing.hasTrialFor(selectedPlanSku);
    final ctaLabel = hasTrial
        ? 'Start ${pricing.trialDays}-Day Free Trial'
        : 'Subscribe for ${pricing.billingLabelFor(selectedPlanSku)}';
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          pricing.disclosureFor(selectedPlanSku),
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
            height: 1.35,
          ),
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: isBusy ? null : () => _startTrial(),
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
            shape: shape,
          ),
          child: isBusy
              ? const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(
                  ctaLabel,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
        ),
        const SizedBox(height: 10),
        OutlinedButton(
          onPressed: isBusy ? null : onContinueFree,
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
            shape: shape,
          ),
          child: Text(
            OnboardingTrialStep.continueFreeLabel,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
          ),
        ),
      ],
    );
  }

  void _startTrial() {
    AppleHaptics.medium();
    onStartTrial();
  }
}

class _LegalFooter extends StatelessWidget {
  const _LegalFooter({
    required this.store,
    required this.isBusy,
    required this.hasTrial,
    this.onRestorePurchases,
    this.onOpenTerms,
    this.onOpenPrivacy,
  });

  final TrialStoreCopy store;
  final bool isBusy;
  final bool hasTrial;
  final VoidCallback? onRestorePurchases;
  final VoidCallback? onOpenTerms;
  final VoidCallback? onOpenPrivacy;

  static const _termsLabel = 'Terms of Use';
  static const _privacyLabel = 'Privacy Policy';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final linkStyle = TextButton.styleFrom(
      minimumSize: const Size(44, 44),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      textStyle: theme.textTheme.labelLarge,
    );

    return Column(
      children: [
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            TextButton(
              onPressed: isBusy ? null : (onRestorePurchases ?? () {}),
              style: linkStyle,
              child: Text(t.onboarding.flow.restorePurchases),
            ),
            TextButton(
              onPressed: onOpenTerms ?? () {},
              style: linkStyle,
              child: const Text(_termsLabel),
            ),
            TextButton(
              onPressed: onOpenPrivacy ?? () {},
              style: linkStyle,
              child: const Text(_privacyLabel),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Payment is charged to your ${store.account} '
          '${hasTrial ? 'when the free trial ends' : 'at confirmation of purchase'}. '
          'The subscription renews '
          'automatically unless canceled at least 24 hours before the end of '
          'the current period. Manage or cancel anytime in '
          '${store.cancelLocation}.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}

class _GroupedCard extends StatelessWidget {
  const _GroupedCard({required this.child, required this.padding});

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.5),
          width: 0.5,
        ),
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}
