/// Modified with GPT-6 Codex.
/// 🤖 Generated wholely or partially with Gemini 4 Neon (Medium); Google Antigravity
/// 🤖 Modified with Claude Opus 4.5; Google Antigravity
/// 🤖 Modified with Antigravity; Google DeepMind
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:saber/components/design_system/opennote_tokens.dart';
import 'package:saber/components/monetization/monetization_apple_style.dart';
import 'package:saber/components/monetization/paywall_models.dart';
import 'package:saber/components/monetization/pro_badge.dart';
import 'package:saber/data/haptics/apple_haptics.dart';

/// Warm contextual showcase sheet for in-flow Opennote Pro feature discovery.
///
/// Presents a serene mini-showcase of what the requested feature unlocks,
/// paired with a single inviting free-trial CTA and guilt-free "Not Now"
/// dismissal.
class ProFeatureGateSheet extends StatelessWidget {
  /// Creates a [ProFeatureGateSheet].
  const ProFeatureGateSheet({
    super.key,
    required this.paywallContext,
    this.ctaLabel = 'Try Pro Free for 7 Days',
    this.trialDisclosure = r'7 days free, then $9.99/yr · Cancel anytime',
    this.reassuranceText,
    this.onTryPro,
    this.onComparePlans,
    this.onRestore,
    this.onDismiss,
  });

  /// Contextual copy and benefits describing the showcased Pro capability.
  final PaywallContext paywallContext;

  /// Primary call-to-action label.
  final String ctaLabel;

  /// Transparent billing disclosure shown below the CTA.
  final String trialDisclosure;

  /// Optional calm reassurance strip rendered below [trialDisclosure].
  final String? reassuranceText;

  /// Invoked when the user taps the primary "Try Pro Free" CTA.
  final VoidCallback? onTryPro;

  /// Optional callback to open the full plan comparison paywall.
  final VoidCallback? onComparePlans;

  /// Optional callback to restore prior purchases directly from the gate.
  final VoidCallback? onRestore;

  /// Invoked when the user taps "Not Now" or closes the sheet.
  final VoidCallback? onDismiss;

  /// Presents [ProFeatureGateSheet] as a calm Apple-style modal bottom sheet.
  static Future<void> show(
    BuildContext context, {
    required PaywallContext paywallContext,
    String ctaLabel = 'Try Pro Free for 7 Days',
    String trialDisclosure = r'7 days free, then $9.99/yr · Cancel anytime',
    String? reassuranceText,
    VoidCallback? onTryPro,
    VoidCallback? onComparePlans,
    VoidCallback? onRestore,
    VoidCallback? onDismiss,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(OpennoteTokens.radiusLg),
        ),
      ),
      builder: (sheetContext) => ProFeatureGateSheet(
        paywallContext: paywallContext,
        ctaLabel: ctaLabel,
        trialDisclosure: trialDisclosure,
        reassuranceText: reassuranceText,
        onTryPro: () {
          Navigator.of(sheetContext).pop();
          onTryPro?.call();
        },
        onComparePlans: onComparePlans == null
            ? null
            : () {
                Navigator.of(sheetContext).pop();
                onComparePlans();
              },
        onRestore: onRestore == null
            ? null
            : () {
                Navigator.of(sheetContext).pop();
                onRestore();
              },
        onDismiss: () {
          Navigator.of(sheetContext).pop();
          onDismiss?.call();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final brightness = scheme.brightness;
    final isDark = brightness == Brightness.dark;
    final accent = MonetizationAppleStyle.accentColor(brightness);
    final warmGold = MonetizationAppleStyle.warmGold(brightness);
    final hairline = MonetizationAppleStyle.hairlineColor(brightness);
    final hairlineWidth = MonetizationAppleStyle.hairlineWidth(context);
    final isGooglePlay = MonetizationAppleStyle.usesGooglePlayCopy(context);
    final previewBenefits = paywallContext.highlights.take(3).toList();
    final effectiveReassurance =
        reassuranceText ??
        (isGooglePlay
            ? 'Cancel anytime in Google Play Settings · Private & ad-free'
            : 'Cancel anytime in Apple Settings · Private & ad-free');
    final dismissAction = onDismiss ?? () => Navigator.of(context).maybePop();

    return ColoredBox(
      color: MonetizationAppleStyle.sheetBackground(brightness),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          physics: MonetizationAppleStyle.scrollPhysics(context),
          padding: const EdgeInsets.fromLTRB(
            OpennoteTokens.s5,
            OpennoteTokens.s2,
            OpennoteTokens.s5,
            OpennoteTokens.s4,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const MonetizationSheetGrabber(),
                  const SizedBox(height: OpennoteTokens.s1),
                  Row(
                    children: [
                      const Expanded(
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: ProBadge(
                            label: 'OPENNOTE PRO',
                            showIcon: true,
                          ),
                        ),
                      ),
                      MonetizationCloseButton(
                        key: const Key('pro_gate_close_button'),
                        onPressed: dismissAction,
                      ),
                    ],
                  ),
                  const SizedBox(height: OpennoteTokens.s2),
                  DecoratedBox(
                    key: const Key('pro_gate_showcase_card'),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: isDark
                            ? [
                                accent.withValues(alpha: 0.16),
                                warmGold.withValues(alpha: 0.08),
                              ]
                            : [
                                accent.withValues(alpha: 0.08),
                                warmGold.withValues(alpha: 0.06),
                              ],
                      ),
                      borderRadius: const BorderRadius.all(
                        Radius.circular(OpennoteTokens.radiusMd + 2),
                      ),
                      border: Border.all(
                        color: accent.withValues(alpha: isDark ? 0.28 : 0.18),
                        width: hairlineWidth,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(OpennoteTokens.s3 + 2),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          DecoratedBox(
                            decoration: BoxDecoration(
                              color: MonetizationAppleStyle.cardSurface(
                                brightness,
                              ),
                              borderRadius: const BorderRadius.all(
                                Radius.circular(OpennoteTokens.radiusMd),
                              ),
                              border: Border.all(
                                color: hairline,
                                width: hairlineWidth,
                              ),
                              boxShadow: OpennoteTokens.cardShadow(brightness),
                            ),
                            child: SizedBox(
                              width: 46,
                              height: 46,
                              child: Icon(
                                paywallContext.lockedFeatureIcon ??
                                    Icons.workspace_premium_rounded,
                                color: accent,
                                size: 23,
                              ),
                            ),
                          ),
                          const SizedBox(width: OpennoteTokens.s3),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  paywallContext.lockedFeatureName ??
                                      paywallContext.headline,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: -0.3,
                                    height: 1.18,
                                    color: scheme.onSurface,
                                  ),
                                ),
                                const SizedBox(height: OpennoteTokens.s1),
                                Text(
                                  paywallContext.subheadline,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    fontSize: 13,
                                    color: scheme.onSurfaceVariant,
                                    height: 1.38,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: OpennoteTokens.s3),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: MonetizationAppleStyle.cardSurface(brightness),
                      borderRadius: const BorderRadius.all(
                        Radius.circular(OpennoteTokens.radiusMd + 2),
                      ),
                      border: Border.all(color: hairline, width: hairlineWidth),
                      boxShadow: OpennoteTokens.cardShadow(brightness),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: OpennoteTokens.s4,
                        vertical: OpennoteTokens.s3,
                      ),
                      child: Column(
                        children: [
                          for (var i = 0; i < previewBenefits.length; i++) ...[
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(top: 1),
                                  child: Icon(
                                    Icons.check_circle_rounded,
                                    size: 18,
                                    color: accent,
                                  ),
                                ),
                                const SizedBox(width: OpennoteTokens.s3),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        previewBenefits[i].title,
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.w600,
                                              letterSpacing: -0.1,
                                              color: scheme.onSurface,
                                            ),
                                      ),
                                      Text(
                                        previewBenefits[i].subtitle,
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color: scheme.onSurfaceVariant,
                                              height: 1.32,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            if (i < previewBenefits.length - 1)
                              Padding(
                                padding: const EdgeInsets.only(
                                  left: 30,
                                  top: OpennoteTokens.s2,
                                  bottom: OpennoteTokens.s2,
                                ),
                                child: Divider(
                                  height: 1,
                                  thickness: hairlineWidth,
                                  color: hairline.withValues(alpha: 0.72),
                                ),
                              ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: OpennoteTokens.s4),
                  SizedBox(
                    height: 50,
                    child: FilledButton(
                      key: const Key('pro_gate_try_button'),
                      onPressed: onTryPro == null
                          ? null
                          : () {
                              unawaited(AppleHaptics.medium());
                              onTryPro!();
                            },
                      style: FilledButton.styleFrom(
                        backgroundColor: OpennoteTokens.brandSeed,
                        foregroundColor: Colors.white,
                        splashFactory: MonetizationAppleStyle.splashFactory(
                          context,
                        ),
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.all(
                            Radius.circular(OpennoteTokens.radiusMd),
                          ),
                        ),
                      ),
                      child: Text(
                        ctaLabel,
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.1,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: OpennoteTokens.s2),
                  Text(
                    trialDisclosure,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w500,
                      fontFeatures: MonetizationAppleStyle.tabularFigures,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    effectiveReassurance,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant.withValues(alpha: 0.80),
                    ),
                  ),
                  const SizedBox(height: OpennoteTokens.s2),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: OpennoteTokens.s2,
                    runSpacing: OpennoteTokens.s1,
                    children: [
                      if (onComparePlans != null)
                        TextButton(
                          key: const Key('pro_gate_compare_button'),
                          onPressed: () {
                            unawaited(AppleHaptics.selection());
                            onComparePlans!();
                          },
                          style: TextButton.styleFrom(
                            minimumSize: const Size(44, 44),
                            splashFactory: MonetizationAppleStyle.splashFactory(
                              context,
                            ),
                          ),
                          child: const Text('Compare all plans'),
                        ),
                      if (onRestore != null)
                        TextButton(
                          key: const Key('pro_gate_restore_button'),
                          onPressed: () {
                            unawaited(AppleHaptics.light());
                            onRestore!();
                          },
                          style: TextButton.styleFrom(
                            minimumSize: const Size(44, 44),
                            splashFactory: MonetizationAppleStyle.splashFactory(
                              context,
                            ),
                          ),
                          child: const Text('Restore Purchases'),
                        ),
                      TextButton(
                        key: const Key('pro_gate_dismiss_button'),
                        onPressed: () {
                          unawaited(AppleHaptics.light());
                          dismissAction();
                        },
                        style: TextButton.styleFrom(
                          minimumSize: const Size(44, 44),
                          foregroundColor: scheme.onSurfaceVariant,
                          splashFactory: MonetizationAppleStyle.splashFactory(
                            context,
                          ),
                        ),
                        child: const Text('Not Now'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
