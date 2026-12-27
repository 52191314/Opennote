/// Modified with GPT-6 Codex.
/// 🤖 Generated wholely or partially with Gemini 4 Neon (Medium); Google Antigravity
/// 🤖 Modified with Claude Opus 4.5; Google Antigravity
/// 🤖 Modified with Antigravity; Google DeepMind
library;

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:saber/components/design_system/opennote_tokens.dart';
import 'package:saber/components/monetization/monetization_apple_style.dart';
import 'package:saber/components/monetization/paywall_models.dart';
import 'package:saber/components/monetization/pro_badge.dart';
import 'package:saber/data/haptics/apple_haptics.dart';

/// Flagship responsive subscription and IAP paywall for Opennote Pro.
///
/// Designed for calm, transparent Apple-native comfort across compact phone
/// portrait, landscape, and iPad/desktop viewports in light and dark modes,
/// with full App Store Guideline 3.1.1 & 3.1.2 disclosures.
class OpennotePaywallSheet extends StatefulWidget {
  /// Creates an [OpennotePaywallSheet].
  const OpennotePaywallSheet({
    super.key,
    required this.paywallContext,
    this.plans = OpennotePaywallDefaults.defaultPlans,
    this.initialSelectedPlanId,
    this.purchaseState = PaywallPurchaseState.idle,
    this.errorMessage,
    this.statusMessage,
    this.activePlanLabel,
    this.onSelectPlan,
    this.onPurchase,
    this.onRestore,
    this.onDismiss,
    this.onOpenTerms,
    this.onOpenPrivacy,
    this.onStudentDiscount,
    this.onManageSubscription,
    this.onRedeemOfferCode,
  });

  /// Contextual headline, subheadline, and feature highlights for this trigger.
  final PaywallContext paywallContext;

  /// Available subscription and lifetime plans.
  final List<PaywallPlanViewModel> plans;

  /// Optional plan ID to pre-select; defaults to the first recommended plan.
  final String? initialSelectedPlanId;

  /// Current purchase or restore lifecycle state.
  final PaywallPurchaseState purchaseState;

  /// Optional inline error or pending message displayed above the CTA button.
  final String? errorMessage;

  /// Optional calm informational message (e.g. restore feedback or Ask to Buy).
  final String? statusMessage;

  /// Optional active plan summary rendered when [purchaseState] is
  /// [PaywallPurchaseState.alreadyPro].
  final String? activePlanLabel;

  /// Invoked whenever the user taps a plan card.
  final ValueChanged<PaywallPlanViewModel>? onSelectPlan;

  /// Invoked when the user taps the primary purchase CTA button.
  final ValueChanged<PaywallPlanViewModel>? onPurchase;

  /// Invoked when the user taps "Restore Purchases".
  final VoidCallback? onRestore;

  /// Invoked when the user taps the close button.
  final VoidCallback? onDismiss;

  /// Invoked when the user taps "Terms of Use".
  final VoidCallback? onOpenTerms;

  /// Invoked when the user taps "Privacy Policy".
  final VoidCallback? onOpenPrivacy;

  /// Invoked when the user taps the subtle student discount link.
  final VoidCallback? onStudentDiscount;

  /// Optional callback invoked from the active Pro state to manage billing.
  final VoidCallback? onManageSubscription;

  /// Optional callback to open StoreKit's offer code redemption sheet.
  final VoidCallback? onRedeemOfferCode;

  /// Presents [OpennotePaywallSheet] as a responsive full-screen sheet on
  /// phones and a centered studio dialog on tablets and desktops.
  static Future<void> show(
    BuildContext context, {
    required PaywallContext paywallContext,
    List<PaywallPlanViewModel> plans = OpennotePaywallDefaults.defaultPlans,
    String? initialSelectedPlanId,
    PaywallPurchaseState purchaseState = PaywallPurchaseState.idle,
    String? errorMessage,
    String? statusMessage,
    String? activePlanLabel,
    ValueChanged<PaywallPlanViewModel>? onSelectPlan,
    ValueChanged<PaywallPlanViewModel>? onPurchase,
    VoidCallback? onRestore,
    VoidCallback? onOpenTerms,
    VoidCallback? onOpenPrivacy,
    VoidCallback? onStudentDiscount,
    VoidCallback? onManageSubscription,
    VoidCallback? onRedeemOfferCode,
  }) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    if (screenWidth >= 680) {
      return showDialog<void>(
        context: context,
        barrierDismissible: true,
        builder: (dialogContext) => Dialog(
          clipBehavior: Clip.antiAlias,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(
              Radius.circular(OpennoteTokens.radiusLg),
            ),
          ),
          insetPadding: const EdgeInsets.all(OpennoteTokens.s6),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 880, maxHeight: 760),
            child: OpennotePaywallSheet(
              paywallContext: paywallContext,
              plans: plans,
              initialSelectedPlanId: initialSelectedPlanId,
              purchaseState: purchaseState,
              errorMessage: errorMessage,
              statusMessage: statusMessage,
              activePlanLabel: activePlanLabel,
              onSelectPlan: onSelectPlan,
              onPurchase: onPurchase,
              onRestore: onRestore,
              onDismiss: () => Navigator.of(dialogContext).maybePop(),
              onOpenTerms: onOpenTerms,
              onOpenPrivacy: onOpenPrivacy,
              onStudentDiscount: onStudentDiscount,
              onManageSubscription: onManageSubscription,
              onRedeemOfferCode: onRedeemOfferCode,
            ),
          ),
        ),
      );
    }

    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      enableDrag: true,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(OpennoteTokens.radiusLg),
        ),
      ),
      builder: (sheetContext) => FractionallySizedBox(
        heightFactor: 0.96,
        child: OpennotePaywallSheet(
          paywallContext: paywallContext,
          plans: plans,
          initialSelectedPlanId: initialSelectedPlanId,
          purchaseState: purchaseState,
          errorMessage: errorMessage,
          statusMessage: statusMessage,
          activePlanLabel: activePlanLabel,
          onSelectPlan: onSelectPlan,
          onPurchase: onPurchase,
          onRestore: onRestore,
          onDismiss: () => Navigator.of(sheetContext).maybePop(),
          onOpenTerms: onOpenTerms,
          onOpenPrivacy: onOpenPrivacy,
          onStudentDiscount: onStudentDiscount,
          onManageSubscription: onManageSubscription,
          onRedeemOfferCode: onRedeemOfferCode,
        ),
      ),
    );
  }

  @override
  State<OpennotePaywallSheet> createState() => _OpennotePaywallSheetState();
}

class _OpennotePaywallSheetState extends State<OpennotePaywallSheet> {
  late String _selectedPlanId;

  @override
  void initState() {
    super.initState();
    _selectedPlanId = _resolveInitialPlanId();
  }

  @override
  void didUpdateWidget(covariant OpennotePaywallSheet oldWidget) {
    super.didUpdateWidget(oldWidget);
    final stillExists = widget.plans.any((p) => p.id == _selectedPlanId);
    if (!stillExists) {
      _selectedPlanId = _resolveInitialPlanId();
    }
    if (oldWidget.purchaseState != PaywallPurchaseState.success &&
        widget.purchaseState == PaywallPurchaseState.success) {
      unawaited(AppleHaptics.success());
    }
  }

  String _resolveInitialPlanId() {
    if (widget.initialSelectedPlanId != null &&
        widget.plans.any((p) => p.id == widget.initialSelectedPlanId)) {
      return widget.initialSelectedPlanId!;
    }
    for (final plan in widget.plans) {
      if (plan.isRecommended) return plan.id;
    }
    return widget.plans.isNotEmpty
        ? widget.plans.first.id
        : OpennotePaywallDefaults.defaultAnnualPlan.id;
  }

  PaywallPlanViewModel get _selectedPlan {
    for (final plan in widget.plans) {
      if (plan.id == _selectedPlanId) return plan;
    }
    return widget.plans.isNotEmpty
        ? widget.plans.first
        : OpennotePaywallDefaults.defaultAnnualPlan;
  }

  void _selectPlan(PaywallPlanViewModel plan) {
    if (plan.id == _selectedPlanId ||
        widget.purchaseState == PaywallPurchaseState.purchasing ||
        widget.purchaseState == PaywallPurchaseState.restoring ||
        widget.purchaseState == PaywallPurchaseState.pending)
      return;
    unawaited(AppleHaptics.selection());
    setState(() => _selectedPlanId = plan.id);
    widget.onSelectPlan?.call(plan);
  }

  void _handleDismiss() {
    if (widget.onDismiss != null) {
      widget.onDismiss!();
    } else {
      Navigator.of(context).maybePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final surfaceBg = MonetizationAppleStyle.sheetBackground(brightness);
    final isAlreadyPro =
        widget.purchaseState == PaywallPurchaseState.alreadyPro;

    return ColoredBox(
      color: surfaceBg,
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isSplitTablet =
                !isAlreadyPro &&
                constraints.maxWidth >= 760 &&
                constraints.maxHeight >= 520;
            final isCompactHeight = constraints.maxHeight < 500;

            final inlineFooter =
                !isAlreadyPro &&
                (MediaQuery.textScalerOf(context).scale(16) > 20 ||
                    constraints.maxHeight < 360 ||
                    (constraints.maxHeight < 620 &&
                        constraints.maxWidth < 520));
            final footer = _StickyPaywallFooter(
              selectedPlan: _selectedPlan,
              purchaseState: widget.purchaseState,
              errorMessage: widget.errorMessage,
              statusMessage: widget.statusMessage,
              isCompactHeight: isCompactHeight,
              onPurchase: () {
                unawaited(AppleHaptics.medium());
                widget.onPurchase?.call(_selectedPlan);
              },
              onRestore: widget.onRestore == null
                  ? null
                  : () {
                      unawaited(AppleHaptics.light());
                      widget.onRestore!();
                    },
              onOpenTerms: widget.onOpenTerms,
              onOpenPrivacy: widget.onOpenPrivacy,
              onStudentDiscount: widget.onStudentDiscount,
              onRedeemOfferCode: widget.onRedeemOfferCode,
            );
            return Column(
              children: [
                _PaywallTopBar(
                  eyebrow: widget.paywallContext.eyebrow,
                  showGrabber: !isCompactHeight,
                  onDismiss: _handleDismiss,
                ),
                Expanded(
                  child: isAlreadyPro
                      ? _AlreadyProBody(
                          activePlanLabel: widget.activePlanLabel,
                          highlights: widget.paywallContext.highlights,
                          onManageSubscription: widget.onManageSubscription,
                          onDone: _handleDismiss,
                        )
                      : isSplitTablet && !inlineFooter
                      ? _buildSplitTabletBody(context)
                      : _buildSingleColumnBody(
                          context,
                          footer: inlineFooter ? footer : null,
                          maxContentWidth: constraints.maxWidth >= 600
                              ? 540
                              : double.infinity,
                          isCompactHeight: isCompactHeight,
                        ),
                ),
                if (!isAlreadyPro && !inlineFooter) footer,
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildSingleColumnBody(
    BuildContext context, {
    Widget? footer,
    required double maxContentWidth,
    required bool isCompactHeight,
  }) {
    final selectedPlan = _selectedPlan;
    return SingleChildScrollView(
      physics: MonetizationAppleStyle.scrollPhysics(context),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              OpennoteTokens.s5,
              isCompactHeight ? OpennoteTokens.s2 : OpennoteTokens.s4,
              OpennoteTokens.s5,
              OpennoteTokens.s5,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxContentWidth),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _PaywallHeroHeader(
                      paywallContext: widget.paywallContext,
                      compact: isCompactHeight,
                    ),
                    SizedBox(
                      height: isCompactHeight
                          ? OpennoteTokens.s4
                          : OpennoteTokens.s5,
                    ),
                    _PlanSelectorList(
                      plans: widget.plans,
                      selectedPlanId: selectedPlan.id,
                      onSelect: _selectPlan,
                    ),
                    const SizedBox(height: OpennoteTokens.s4),
                    _BenefitShowcase(
                      highlights: widget.paywallContext.highlights,
                    ),
                    const SizedBox(height: OpennoteTokens.s4),
                    AnimatedSize(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      child: selectedPlan.hasFreeTrial
                          ? Padding(
                              padding: const EdgeInsets.only(
                                bottom: OpennoteTokens.s4,
                              ),
                              child: _TrialTimelineCard(
                                trialDays: selectedPlan.freeTrialDays,
                                planTitle: selectedPlan.title,
                                priceDisplay: selectedPlan.priceDisplay,
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                    const SizedBox(height: OpennoteTokens.s4),
                    _AutoRenewalDisclosureNote(selectedPlan: selectedPlan),
                  ],
                ),
              ),
            ),
          ),
          ?footer,
        ],
      ),
    );
  }

  Widget _buildSplitTabletBody(BuildContext context) {
    final selectedPlan = _selectedPlan;
    return SingleChildScrollView(
      physics: MonetizationAppleStyle.scrollPhysics(context),
      padding: const EdgeInsets.fromLTRB(
        OpennoteTokens.s6,
        OpennoteTokens.s4,
        OpennoteTokens.s6,
        OpennoteTokens.s5,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 11,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _PaywallHeroHeader(
                  paywallContext: widget.paywallContext,
                  compact: false,
                  alignStart: true,
                ),
                const SizedBox(height: OpennoteTokens.s5),
                _BenefitShowcase(highlights: widget.paywallContext.highlights),
              ],
            ),
          ),
          const SizedBox(width: OpennoteTokens.s6),
          Expanded(
            flex: 10,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AnimatedSize(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  child: selectedPlan.hasFreeTrial
                      ? Padding(
                          padding: const EdgeInsets.only(
                            bottom: OpennoteTokens.s4,
                          ),
                          child: _TrialTimelineCard(
                            trialDays: selectedPlan.freeTrialDays,
                            planTitle: selectedPlan.title,
                            priceDisplay: selectedPlan.priceDisplay,
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
                _PlanSelectorList(
                  plans: widget.plans,
                  selectedPlanId: selectedPlan.id,
                  onSelect: _selectPlan,
                ),
                const SizedBox(height: OpennoteTokens.s4),
                _AutoRenewalDisclosureNote(selectedPlan: selectedPlan),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PaywallTopBar extends StatelessWidget {
  const _PaywallTopBar({
    required this.eyebrow,
    required this.showGrabber,
    required this.onDismiss,
  });

  final String eyebrow;
  final bool showGrabber;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final headerBg = MonetizationAppleStyle.sheetBackground(
      brightness,
    ).withValues(alpha: isDark ? 0.84 : 0.88);

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: headerBg,
            border: Border(
              bottom: BorderSide(
                color: MonetizationAppleStyle.hairlineColor(
                  brightness,
                ).withValues(alpha: 0.72),
                width: MonetizationAppleStyle.hairlineWidth(context),
              ),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (showGrabber) ...[
                const SizedBox(height: OpennoteTokens.s2),
                const MonetizationSheetGrabber(
                  key: Key('paywall_sheet_grabber'),
                ),
              ],
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  OpennoteTokens.s5,
                  OpennoteTokens.s1,
                  OpennoteTokens.s2,
                  OpennoteTokens.s1,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: ProBadge(label: eyebrow, showIcon: true),
                      ),
                    ),
                    MonetizationCloseButton(
                      key: const Key('paywall_close_button'),
                      onPressed: onDismiss,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PaywallHeroHeader extends StatelessWidget {
  const _PaywallHeroHeader({
    required this.paywallContext,
    required this.compact,
    this.alignStart = false,
  });

  final PaywallContext paywallContext;
  final bool compact;
  final bool alignStart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final alignment = alignStart
        ? CrossAxisAlignment.start
        : CrossAxisAlignment.center;
    final textAlign = alignStart ? TextAlign.start : TextAlign.center;

    return Column(
      crossAxisAlignment: alignment,
      children: [
        if (!compact) ...[
          const _OpennoteProCrest(size: 64),
          const SizedBox(height: OpennoteTokens.s4),
        ],
        Text(
          paywallContext.headline,
          textAlign: textAlign,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
            height: 1.15,
            color: scheme.onSurface,
          ),
        ),
        const SizedBox(height: OpennoteTokens.s2),
        Text(
          paywallContext.subheadline,
          textAlign: textAlign,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
            height: 1.45,
          ),
        ),
      ],
    );
  }
}

/// Crisp custom-painted geometric crest for Opennote Pro.
class _OpennoteProCrest extends StatelessWidget {
  const _OpennoteProCrest({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Semantics(
      label: 'Opennote Pro emblem',
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(painter: _OpennoteProCrestPainter(isDark: isDark)),
      ),
    );
  }
}

class _OpennoteProCrestPainter extends CustomPainter {
  const _OpennoteProCrestPainter({required this.isDark});

  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide / 2;

    final bgPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isDark
            ? const [Color(0xFF263159), Color(0xFF171B2C)]
            : const [Color(0xFFF3F5FF), Color(0xFFE3E9FF)],
      ).createShader(Rect.fromCircle(center: center, radius: radius));

    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(size.shortestSide * 0.28),
    );
    canvas.drawRRect(rrect, bgPaint);

    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..color = isDark
          ? const Color(0xFF8FA5FF).withValues(alpha: 0.36)
          : OpennoteTokens.brandSeed.withValues(alpha: 0.22);
    canvas.drawRRect(rrect.deflate(0.5), borderPaint);

    final gridPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.75
      ..color = (isDark ? Colors.white : OpennoteTokens.brandSeed).withValues(
        alpha: 0.13,
      );
    canvas.drawCircle(center, radius * 0.68, gridPaint);

    final accentColor = isDark
        ? const Color(0xFF8FA5FF)
        : OpennoteTokens.brandSeed;
    final prismPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.9
      ..strokeJoin = StrokeJoin.round
      ..color = accentColor;

    final hexPath = Path();
    final hexRadius = radius * 0.46;
    for (var i = 0; i < 6; i++) {
      final angle = (math.pi / 3) * i - math.pi / 2;
      final point = Offset(
        center.dx + hexRadius * math.cos(angle),
        center.dy + hexRadius * math.sin(angle),
      );
      if (i == 0) {
        hexPath.moveTo(point.dx, point.dy);
      } else {
        hexPath.lineTo(point.dx, point.dy);
      }
    }
    hexPath.close();
    canvas.drawPath(hexPath, prismPaint);

    final nibColor = isDark
        ? const Color(0xFFF5B74F)
        : OpennoteTokens.proAccent;
    final nibPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..color = nibColor;

    canvas.drawLine(
      Offset(center.dx, center.dy - hexRadius * 0.65),
      Offset(center.dx, center.dy + hexRadius * 0.65),
      nibPaint,
    );
    canvas.drawCircle(center, radius * 0.09, Paint()..color = nibColor);
  }

  @override
  bool shouldRepaint(covariant _OpennoteProCrestPainter oldDelegate) {
    return oldDelegate.isDark != isDark;
  }
}

class _BenefitShowcase extends StatelessWidget {
  const _BenefitShowcase({required this.highlights});

  final List<ProFeatureHighlight> highlights;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final hairline = MonetizationAppleStyle.hairlineColor(brightness);
    final hairlineWidth = MonetizationAppleStyle.hairlineWidth(context);

    return DecoratedBox(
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
          vertical: OpennoteTokens.s3 + 2,
        ),
        child: Column(
          children: [
            for (var i = 0; i < highlights.length; i++) ...[
              _BenefitRow(highlight: highlights[i]),
              if (i < highlights.length - 1)
                Padding(
                  padding: const EdgeInsets.only(
                    left: 46,
                    top: OpennoteTokens.s3,
                    bottom: OpennoteTokens.s3,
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
    );
  }
}

class _BenefitRow extends StatelessWidget {
  const _BenefitRow({required this.highlight});

  final ProFeatureHighlight highlight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final brightness = scheme.brightness;
    final accent = MonetizationAppleStyle.accentColor(brightness);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: accent.withValues(
              alpha: highlight.isPrimaryHighlight ? 0.16 : 0.09,
            ),
            borderRadius: const BorderRadius.all(
              Radius.circular(OpennoteTokens.radiusSm),
            ),
          ),
          child: SizedBox(
            width: 34,
            height: 34,
            child: Icon(highlight.icon, size: 18, color: accent),
          ),
        ),
        const SizedBox(width: OpennoteTokens.s3),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                highlight.title,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.15,
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                highlight.subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.38,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TrialTimelineCard extends StatelessWidget {
  const _TrialTimelineCard({
    required this.trialDays,
    required this.planTitle,
    required this.priceDisplay,
  });

  final int trialDays;
  final String planTitle;
  final String priceDisplay;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final brightness = scheme.brightness;
    final midpointDay = math.max(1, trialDays - 2);
    final isGooglePlay = MonetizationAppleStyle.usesGooglePlayCopy(context);
    final settingsLabel = isGooglePlay
        ? 'Google Play Settings'
        : 'Apple Settings';

    return DecoratedBox(
      key: const Key('paywall_trial_timeline'),
      decoration: BoxDecoration(
        color: MonetizationAppleStyle.cardSurface(brightness),
        borderRadius: const BorderRadius.all(
          Radius.circular(OpennoteTokens.radiusMd + 2),
        ),
        border: Border.all(
          color: MonetizationAppleStyle.hairlineColor(brightness),
          width: MonetizationAppleStyle.hairlineWidth(context),
        ),
        boxShadow: OpennoteTokens.cardShadow(brightness),
      ),
      child: Padding(
        padding: const EdgeInsets.all(OpennoteTokens.s4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'How your free trial works',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: -0.1,
                color: scheme.onSurface,
              ),
            ),
            const SizedBox(height: OpennoteTokens.s3),
            _TimelineStepRow(
              icon: Icons.lock_open_rounded,
              accent: MonetizationAppleStyle.accentColor(brightness),
              title: 'Today: Unlock all Pro tools',
              subtitle:
                  'No charge today. Try every template, drafting tool and export option.',
              showConnector: true,
            ),
            _TimelineStepRow(
              icon: Icons.event_available_rounded,
              accent: MonetizationAppleStyle.warmGold(brightness),
              title: 'Days 1–$midpointDay: Decide at your pace',
              subtitle: isGooglePlay
                  ? 'To avoid a charge, cancel in $settingsLabel before the trial ends.'
                  : 'To avoid a charge, cancel in Settings at least 24 hours before the trial ends.',
              showConnector: true,
            ),
            _TimelineStepRow(
              icon: Icons.verified_rounded,
              accent: MonetizationAppleStyle.successColor(brightness),
              title:
                  'Day $trialDays: $planTitle plan begins ($priceDisplay) · Cancel anytime',
              subtitle: 'Manage your subscription in $settingsLabel.',
              showConnector: false,
            ),
          ],
        ),
      ),
    );
  }
}

class _TimelineStepRow extends StatelessWidget {
  const _TimelineStepRow({
    required this.icon,
    required this.accent,
    required this.title,
    required this.subtitle,
    required this.showConnector,
  });

  final IconData icon;
  final Color accent;
  final String title;
  final String subtitle;
  final bool showConnector;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 26,
            child: Column(
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                  ),
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: Icon(icon, size: 14, color: accent),
                  ),
                ),
                if (showConnector)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: ColoredBox(
                        color: MonetizationAppleStyle.hairlineColor(
                          scheme.brightness,
                        ),
                        child: const SizedBox(width: 1.5, height: 18),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: OpennoteTokens.s3),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                bottom: showConnector ? OpennoteTokens.s3 : 0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: scheme.onSurface,
                      fontFeatures: MonetizationAppleStyle.tabularFigures,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlanSelectorList extends StatelessWidget {
  const _PlanSelectorList({
    required this.plans,
    required this.selectedPlanId,
    required this.onSelect,
  });

  final List<PaywallPlanViewModel> plans;
  final String selectedPlanId;
  final ValueChanged<PaywallPlanViewModel> onSelect;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < plans.length; i++) ...[
          _PlanCard(
            plan: plans[i],
            isSelected: plans[i].id == selectedPlanId,
            onTap: () => onSelect(plans[i]),
          ),
          if (i < plans.length - 1) const SizedBox(height: OpennoteTokens.s3),
        ],
      ],
    );
  }
}

class _PlanCard extends StatefulWidget {
  const _PlanCard({
    required this.plan,
    required this.isSelected,
    required this.onTap,
  });

  final PaywallPlanViewModel plan;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  State<_PlanCard> createState() => _PlanCardState();
}

class _PlanCardState extends State<_PlanCard> {
  var _pressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final brightness = scheme.brightness;
    final isDark = brightness == Brightness.dark;
    final isApple = MonetizationAppleStyle.isApplePlatform(context);
    final accent = MonetizationAppleStyle.accentColor(brightness);
    final success = MonetizationAppleStyle.successColor(brightness);
    final warmGold = MonetizationAppleStyle.warmGold(brightness);

    final plan = widget.plan;
    final isSelected = widget.isSelected;
    final cardBg = isSelected
        ? accent.withValues(alpha: isDark ? 0.15 : 0.065)
        : MonetizationAppleStyle.cardSurface(brightness);
    final borderColor = isSelected
        ? accent
        : MonetizationAppleStyle.hairlineColor(brightness);
    final borderWidth = isSelected
        ? 1.8
        : MonetizationAppleStyle.hairlineWidth(context);
    final showDistinctEquivalent =
        plan.equivalentMonthlyDisplay != null &&
        plan.equivalentMonthlyDisplay!.toLowerCase() !=
            plan.billingPeriodLabel.toLowerCase();

    return Semantics(
      button: true,
      selected: isSelected,
      label:
          '${plan.title}, ${plan.priceDisplay}, ${plan.billingPeriodLabel}'
          '${plan.hasFreeTrial ? ', ${plan.freeTrialDays}-day free trial' : ''}',
      child: AnimatedScale(
        scale: _pressed ? 0.988 : 1.0,
        duration: OpennoteTokens.durationInstant,
        curve: Curves.easeOutCubic,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            key: Key('paywall_plan_${plan.id}'),
            onTap: widget.onTap,
            onHighlightChanged: (pressed) => setState(() => _pressed = pressed),
            splashFactory: MonetizationAppleStyle.splashFactory(context),
            splashColor: isApple ? Colors.transparent : null,
            borderRadius: const BorderRadius.all(
              Radius.circular(OpennoteTokens.radiusMd + 2),
            ),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              constraints: const BoxConstraints(minHeight: 68),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: const BorderRadius.all(
                  Radius.circular(OpennoteTokens.radiusMd + 2),
                ),
                border: Border.all(color: borderColor, width: borderWidth),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: accent.withValues(alpha: isDark ? 0.22 : 0.10),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : OpennoteTokens.cardShadow(brightness),
              ),
              padding: const EdgeInsets.all(OpennoteTokens.s4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (plan.badgeText != null) ...[
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: plan.isRecommended
                            ? (isSelected
                                  ? accent
                                  : warmGold.withValues(
                                      alpha: isDark ? 0.20 : 0.13,
                                    ))
                            : accent.withValues(alpha: isDark ? 0.20 : 0.10),
                        borderRadius: const BorderRadius.all(
                          Radius.circular(OpennoteTokens.radiusPill),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 3,
                        ),
                        child: Text(
                          plan.badgeText!,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.3,
                            color: plan.isRecommended
                                ? (isSelected
                                      ? (isDark
                                            ? const Color(0xFF0A1024)
                                            : Colors.white)
                                      : warmGold)
                                : accent,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: OpennoteTokens.s2),
                  ],
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final stackPrice =
                          constraints.maxWidth <
                          MediaQuery.textScalerOf(context).scale(300);
                      final price = Column(
                        crossAxisAlignment: stackPrice
                            ? CrossAxisAlignment.start
                            : CrossAxisAlignment.end,
                        children: [
                          Text(
                            plan.priceDisplay,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.2,
                              color: scheme.onSurface,
                              fontFeatures:
                                  MonetizationAppleStyle.tabularFigures,
                            ),
                          ),
                          if (showDistinctEquivalent)
                            Text(
                              plan.equivalentMonthlyDisplay!,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                                fontWeight: FontWeight.w500,
                                fontFeatures:
                                    MonetizationAppleStyle.tabularFigures,
                              ),
                            ),
                          if (plan.hasFreeTrial)
                            Text(
                              plan.billingPeriodLabel,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: scheme.onSurfaceVariant.withValues(
                                  alpha: 0.85,
                                ),
                              ),
                            ),
                        ],
                      );
                      return Row(
                        children: [
                          _SelectionIndicator(
                            isSelected: isSelected,
                            accent: accent,
                          ),
                          const SizedBox(width: OpennoteTokens.s3),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  spacing: OpennoteTokens.s2,
                                  runSpacing: 4,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text(
                                      plan.title,
                                      style: theme.textTheme.titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: -0.2,
                                            color: scheme.onSurface,
                                          ),
                                    ),
                                    if (plan.savingsPill != null)
                                      DecoratedBox(
                                        decoration: BoxDecoration(
                                          color: success.withValues(
                                            alpha: 0.13,
                                          ),
                                          borderRadius: const BorderRadius.all(
                                            Radius.circular(
                                              OpennoteTokens.radiusPill,
                                            ),
                                          ),
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 7,
                                            vertical: 2,
                                          ),
                                          child: Text(
                                            plan.savingsPill!,
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              color: success,
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                if (plan.hasFreeTrial) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    '${plan.freeTrialDays}-day free trial included',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: accent,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ] else ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    plan.billingPeriodLabel,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                                if (stackPrice) ...[
                                  const SizedBox(height: 6),
                                  price,
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(width: OpennoteTokens.s2),
                          if (!stackPrice) Flexible(child: price),
                        ],
                      );
                    },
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

class _SelectionIndicator extends StatelessWidget {
  const _SelectionIndicator({required this.isSelected, required this.accent});

  final bool isSelected;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isSelected ? accent : Colors.transparent,
        border: Border.all(
          color: isSelected
              ? accent
              : MonetizationAppleStyle.hairlineColor(brightness),
          width: isSelected ? 2 : 1.5,
        ),
      ),
      child: isSelected
          ? Icon(
              Icons.check_rounded,
              size: 14,
              color: isDark ? const Color(0xFF0A1024) : Colors.white,
            )
          : null,
    );
  }
}

class _AutoRenewalDisclosureNote extends StatelessWidget {
  const _AutoRenewalDisclosureNote({required this.selectedPlan});

  final PaywallPlanViewModel selectedPlan;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isGooglePlay = MonetizationAppleStyle.usesGooglePlayCopy(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: OpennoteTokens.s1),
      child: Text(
        selectedPlan.autoRenewalDisclosure(isGooglePlay: isGooglePlay),
        key: const Key('paywall_auto_renewal_disclosure'),
        textAlign: TextAlign.center,
        style: theme.textTheme.labelSmall?.copyWith(
          color: scheme.onSurfaceVariant.withValues(alpha: 0.82),
          height: 1.48,
          fontSize: 11.5,
        ),
      ),
    );
  }
}

class _AlreadyProBody extends StatelessWidget {
  const _AlreadyProBody({
    required this.activePlanLabel,
    required this.highlights,
    required this.onManageSubscription,
    required this.onDone,
  });

  final String? activePlanLabel;
  final List<ProFeatureHighlight> highlights;
  final VoidCallback? onManageSubscription;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final brightness = scheme.brightness;
    final success = MonetizationAppleStyle.successColor(brightness);
    final isApple = MonetizationAppleStyle.isApplePlatform(context);

    return SingleChildScrollView(
      key: const Key('paywall_already_pro_view'),
      physics: MonetizationAppleStyle.scrollPhysics(context),
      padding: const EdgeInsets.all(OpennoteTokens.s6),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: success.withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                  ),
                  child: SizedBox(
                    width: 64,
                    height: 64,
                    child: Icon(
                      Icons.verified_rounded,
                      size: 32,
                      color: success,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: OpennoteTokens.s4),
              Text(
                'Opennote Pro is Active',
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.4,
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: OpennoteTokens.s2),
              Text(
                activePlanLabel ??
                    'Thank you for supporting independent, private note-taking. Every Pro studio tool is unlocked.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: OpennoteTokens.s5),
              _BenefitShowcase(highlights: highlights),
              const SizedBox(height: OpennoteTokens.s5),
              SizedBox(
                height: 50,
                child: FilledButton(
                  key: const Key('paywall_done_button'),
                  onPressed: () {
                    unawaited(AppleHaptics.light());
                    onDone();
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
                  child: const Text(
                    'Done',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              if (onManageSubscription != null) ...[
                const SizedBox(height: OpennoteTokens.s2),
                TextButton(
                  key: const Key('paywall_manage_subscription_button'),
                  onPressed: onManageSubscription,
                  style: TextButton.styleFrom(
                    minimumSize: const Size(44, 44),
                    splashFactory: MonetizationAppleStyle.splashFactory(
                      context,
                    ),
                    foregroundColor: isApple
                        ? MonetizationAppleStyle.accentColor(brightness)
                        : scheme.primary,
                  ),
                  child: const Text('Manage Subscription'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StickyPaywallFooter extends StatelessWidget {
  const _StickyPaywallFooter({
    required this.selectedPlan,
    required this.purchaseState,
    required this.errorMessage,
    required this.statusMessage,
    required this.isCompactHeight,
    required this.onPurchase,
    required this.onRestore,
    required this.onOpenTerms,
    required this.onOpenPrivacy,
    required this.onStudentDiscount,
    required this.onRedeemOfferCode,
  });

  final PaywallPlanViewModel selectedPlan;
  final PaywallPurchaseState purchaseState;
  final String? errorMessage;
  final String? statusMessage;
  final bool isCompactHeight;
  final VoidCallback onPurchase;
  final VoidCallback? onRestore;
  final VoidCallback? onOpenTerms;
  final VoidCallback? onOpenPrivacy;
  final VoidCallback? onStudentDiscount;
  final VoidCallback? onRedeemOfferCode;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final brightness = scheme.brightness;
    final isDark = brightness == Brightness.dark;
    final isGooglePlay = MonetizationAppleStyle.usesGooglePlayCopy(context);

    final isBusy =
        purchaseState == PaywallPurchaseState.purchasing ||
        purchaseState == PaywallPurchaseState.restoring;
    final isSuccess = purchaseState == PaywallPurchaseState.success;
    final isPending = purchaseState == PaywallPurchaseState.pending;
    final isCancelled = purchaseState == PaywallPurchaseState.cancelled;
    final isLegacyPending =
        purchaseState == PaywallPurchaseState.idle &&
        errorMessage != null &&
        errorMessage!.isNotEmpty;

    final footerBg = MonetizationAppleStyle.cardSurface(
      brightness,
    ).withValues(alpha: isDark ? 0.90 : 0.94);

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: footerBg,
            border: Border(
              top: BorderSide(
                color: MonetizationAppleStyle.hairlineColor(brightness),
                width: MonetizationAppleStyle.hairlineWidth(context),
              ),
            ),
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              OpennoteTokens.s5,
              isCompactHeight ? OpennoteTokens.s2 : OpennoteTokens.s3,
              OpennoteTokens.s5,
              isCompactHeight ? OpennoteTokens.s2 : OpennoteTokens.s3,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 540),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (isPending || isLegacyPending)
                      _CalmFeedbackBanner(
                        key: const Key('paywall_pending_banner'),
                        icon: Icons.schedule_rounded,
                        accent: MonetizationAppleStyle.pendingColor(brightness),
                        message:
                            statusMessage ??
                            errorMessage ??
                            'Waiting for approval (Ask to Buy). Opennote Pro will unlock automatically once approved.',
                      )
                    else if (!isCancelled &&
                        purchaseState == PaywallPurchaseState.error &&
                        errorMessage != null &&
                        errorMessage!.isNotEmpty)
                      _CalmFeedbackBanner(
                        key: const Key('paywall_error_banner'),
                        icon: Icons.info_outline_rounded,
                        accent: MonetizationAppleStyle.calmErrorColor(
                          brightness,
                        ),
                        message: errorMessage!,
                      )
                    else if (!isCancelled &&
                        statusMessage != null &&
                        statusMessage!.isNotEmpty)
                      _CalmFeedbackBanner(
                        key: const Key('paywall_status_banner'),
                        icon: Icons.info_outline_rounded,
                        accent: MonetizationAppleStyle.accentColor(brightness),
                        message: statusMessage!,
                      ),
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: isCompactHeight ? 44 : 52,
                      ),
                      child: FilledButton(
                        key: const Key('paywall_primary_cta'),
                        onPressed: isBusy || isSuccess || isPending
                            ? null
                            : onPurchase,
                        style: FilledButton.styleFrom(
                          backgroundColor: isSuccess
                              ? const Color(0xFF15803D)
                              : OpennoteTokens.brandSeed,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: isSuccess
                              ? const Color(0xFF15803D)
                              : OpennoteTokens.brandSeed.withValues(
                                  alpha: 0.62,
                                ),
                          disabledForegroundColor: Colors.white,
                          splashFactory: MonetizationAppleStyle.splashFactory(
                            context,
                          ),
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.all(
                              Radius.circular(OpennoteTokens.radiusMd),
                            ),
                          ),
                        ),
                        child: _CtaButtonContent(
                          label: selectedPlan.ctaLabel,
                          purchaseState: purchaseState,
                        ),
                      ),
                    ),
                    const SizedBox(height: OpennoteTokens.s2),
                    Text(
                      selectedPlan.effectiveFootnote,
                      key: const Key('paywall_billing_footnote'),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                        height: 1.35,
                        fontFeatures: MonetizationAppleStyle.tabularFigures,
                      ),
                    ),
                    if (!isCompactHeight) ...[
                      const SizedBox(height: 2),
                      Text(
                        selectedPlan.reassuranceStrip(
                          isGooglePlay: isGooglePlay,
                        ),
                        key: const Key('paywall_reassurance_strip'),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant.withValues(
                            alpha: 0.84,
                          ),
                          fontWeight: FontWeight.w500,
                          height: 1.35,
                        ),
                      ),
                    ],
                    const SizedBox(height: OpennoteTokens.s1),
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: OpennoteTokens.s2,
                      runSpacing: 2,
                      children: [
                        _FooterTextLink(
                          key: const Key('paywall_restore_button'),
                          label: purchaseState == PaywallPurchaseState.restoring
                              ? 'Restoring...'
                              : 'Restore Purchases',
                          isLoading:
                              purchaseState == PaywallPurchaseState.restoring,
                          compact: isCompactHeight,
                          onPressed: isBusy || isSuccess ? null : onRestore,
                        ),
                        _FooterTextLink(
                          key: const Key('paywall_terms_button'),
                          label: 'Terms of Use',
                          compact: isCompactHeight,
                          onPressed: onOpenTerms,
                        ),
                        _FooterTextLink(
                          key: const Key('paywall_privacy_button'),
                          label: 'Privacy Policy',
                          compact: isCompactHeight,
                          onPressed: onOpenPrivacy,
                        ),
                        if (onRedeemOfferCode != null)
                          _FooterTextLink(
                            key: const Key('paywall_redeem_button'),
                            label: 'Redeem Code',
                            compact: isCompactHeight,
                            onPressed: isBusy || isSuccess
                                ? null
                                : onRedeemOfferCode,
                          ),
                        if (onStudentDiscount != null)
                          _FooterTextLink(
                            key: const Key('paywall_student_button'),
                            label: 'Student? Get 50% off',
                            compact: isCompactHeight,
                            onPressed: isBusy || isSuccess
                                ? null
                                : onStudentDiscount,
                            emphasized: true,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CalmFeedbackBanner extends StatelessWidget {
  const _CalmFeedbackBanner({
    super.key,
    required this.icon,
    required this.accent,
    required this.message,
  });

  final IconData icon;
  final Color accent;
  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(bottom: OpennoteTokens.s2),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: accent.withValues(alpha: isDark ? 0.16 : 0.09),
          borderRadius: const BorderRadius.all(
            Radius.circular(OpennoteTokens.radiusSm),
          ),
          border: Border.all(
            color: accent.withValues(alpha: isDark ? 0.34 : 0.22),
            width: MonetizationAppleStyle.hairlineWidth(context),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: OpennoteTokens.s3,
            vertical: OpennoteTokens.s2,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: accent),
              const SizedBox(width: OpennoteTokens.s2),
              Flexible(
                child: Text(
                  message,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: accent,
                    fontWeight: FontWeight.w600,
                    height: 1.3,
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

class _CtaButtonContent extends StatelessWidget {
  const _CtaButtonContent({required this.label, required this.purchaseState});

  final String label;
  final PaywallPurchaseState purchaseState;

  @override
  Widget build(BuildContext context) {
    if (purchaseState == PaywallPurchaseState.purchasing) {
      return const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          MonetizationLoadingIndicator(color: Colors.white, size: 18),
          SizedBox(width: 10),
          Flexible(
            child: Text(
              'Processing...',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      );
    }

    if (purchaseState == PaywallPurchaseState.pending) {
      return const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.schedule_rounded, size: 18, color: Colors.white),
          SizedBox(width: 8),
          Flexible(
            child: Text(
              'Waiting for Approval',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      );
    }

    if (purchaseState == PaywallPurchaseState.success) {
      return const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_circle_rounded, size: 20, color: Colors.white),
          SizedBox(width: 8),
          Flexible(
            child: Text(
              'Welcome to Opennote Pro!',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      );
    }

    return Text(
      label,
      textAlign: TextAlign.center,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.1,
      ),
    );
  }
}

class _FooterTextLink extends StatelessWidget {
  const _FooterTextLink({
    super.key,
    required this.label,
    required this.onPressed,
    this.emphasized = false,
    this.isLoading = false,
    this.compact = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool emphasized;
  final bool isLoading;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final brightness = scheme.brightness;
    final textColor = emphasized
        ? MonetizationAppleStyle.accentColor(brightness)
        : scheme.onSurfaceVariant;

    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: textColor,
        splashFactory: MonetizationAppleStyle.splashFactory(context),
        padding: EdgeInsets.symmetric(horizontal: 8, vertical: compact ? 4 : 8),
        minimumSize: Size(44, compact ? 32 : 44),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        textStyle: Theme.of(context).textTheme.labelMedium?.copyWith(
          fontSize: 12,
          fontWeight: emphasized ? FontWeight.w600 : FontWeight.w500,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isLoading) ...[
            MonetizationLoadingIndicator(color: textColor, size: 12),
            const SizedBox(width: 6),
          ],
          Flexible(child: Text(label, textAlign: TextAlign.center)),
        ],
      ),
    );
  }
}
