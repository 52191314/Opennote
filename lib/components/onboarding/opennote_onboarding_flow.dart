/// Modified with GPT-6 Codex.
/// 🤖 Generated wholely or partially with Gemini 4 Neon (Medium); Google Antigravity
/// 🤖 Modified with Claude Opus 5.5; Google Antigravity
library;

import 'package:flutter/material.dart';
import 'package:saber/components/onboarding/onboarding_models.dart';
import 'package:saber/components/onboarding/onboarding_motion.dart';
import 'package:saber/components/onboarding/onboarding_persona_step.dart';
import 'package:saber/components/onboarding/onboarding_superpowers_step.dart';
import 'package:saber/components/onboarding/onboarding_trial_step.dart';
import 'package:saber/components/onboarding/onboarding_welcome_step.dart';
import 'package:saber/data/haptics/apple_haptics.dart';
import 'package:saber/data/monetization/entitlement_service.dart';
import 'package:saber/data/monetization/subscription_plan.dart';
import 'package:saber/i18n/strings.g.dart';

/// Callback invoked when the user starts a trial or subscription in Step 4.
///
/// Returns `true` if the purchase or trial initiation succeeded.
typedef OnboardingTrialStarter =
    Future<bool> Function(String planSku, OnboardingPersona persona);

/// Callback invoked when the user taps Restore Purchases in Step 4.
///
/// Returns `true` if an existing Pro entitlement was restored.
typedef OnboardingPurchaseRestorer = Future<bool> Function();

/// Calm, four-step first-run journey: welcome, personalize, superpowers and a
/// transparent, zero-pressure free trial.
class OpennoteOnboardingFlow extends StatefulWidget {
  /// Creates the 4-step onboarding flow widget.
  const OpennoteOnboardingFlow({
    super.key,
    this.initialPersona = OnboardingPersona.engineeringDiagrams,
    this.onCompleted,
    this.onStartTrial,
    this.onRestorePurchases,
    this.onOpenTerms,
    this.onOpenPrivacy,
    this.pricing,
    this.store,
  });

  /// Persona pre-selected on Step 2.
  final OnboardingPersona initialPersona;

  /// Invoked with the final [OnboardingCompletionResult] when the flow finishes.
  final ValueChanged<OnboardingCompletionResult>? onCompleted;

  /// Optional async handler for starting the selected plan SKU.
  final OnboardingTrialStarter? onStartTrial;

  /// Optional async handler for restoring previous store purchases.
  final OnboardingPurchaseRestorer? onRestorePurchases;

  /// Optional callback for viewing the Terms of Use.
  final VoidCallback? onOpenTerms;

  /// Optional callback for viewing the Privacy Policy.
  final VoidCallback? onOpenPrivacy;

  /// Live localized pricing; defaults to [OnboardingTrialPricing.fallback].
  final OnboardingTrialPricing? pricing;

  /// Optional live storefront used by the app during first launch.
  final EntitlementService? store;

  /// Total number of steps in the onboarding flow.
  static const stepCount = 4;

  /// Presents the flow full-screen on phones and as a centered sheet on
  /// tablets and desktops.
  static Future<OnboardingCompletionResult?> show(
    BuildContext context, {
    OnboardingPersona initialPersona = OnboardingPersona.engineeringDiagrams,
    OnboardingTrialStarter? onStartTrial,
    OnboardingPurchaseRestorer? onRestorePurchases,
    VoidCallback? onOpenTerms,
    VoidCallback? onOpenPrivacy,
    OnboardingTrialPricing? pricing,
    EntitlementService? store,
  }) {
    return showDialog<OnboardingCompletionResult>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        final flow = OpennoteOnboardingFlow(
          initialPersona: initialPersona,
          onStartTrial: onStartTrial,
          onRestorePurchases: onRestorePurchases,
          onOpenTerms: onOpenTerms,
          onOpenPrivacy: onOpenPrivacy,
          pricing: pricing,
          store: store,
          onCompleted: (result) {
            if (Navigator.of(dialogContext).canPop()) {
              Navigator.of(dialogContext).pop(result);
            }
          },
        );

        final size = MediaQuery.sizeOf(dialogContext);
        if (size.shortestSide < 600) return Dialog.fullscreen(child: flow);

        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          clipBehavior: Clip.antiAlias,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640, maxHeight: 820),
            child: flow,
          ),
        );
      },
    );
  }

  @override
  State<OpennoteOnboardingFlow> createState() => _OpennoteOnboardingFlowState();
}

class _OpennoteOnboardingFlowState extends State<OpennoteOnboardingFlow> {
  final _pageController = PageController();
  var _currentStep = 0;
  late var _selectedPersona = widget.initialPersona;
  var _selectedPlanSku = OnboardingPlanSku.annual;
  var _isBusy = false;

  bool get _isLastStep => _currentStep == OpennoteOnboardingFlow.stepCount - 1;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToStep(int index) {
    if (index < 0 || index >= OpennoteOnboardingFlow.stepCount) return;
    if (OnboardingMotion.reduceMotion(context)) {
      _pageController.jumpToPage(index);
      return;
    }
    _pageController.animateToPage(
      index,
      duration: OnboardingMotion.pageDuration,
      curve: OnboardingMotion.pageCurve,
    );
  }

  void _advance() {
    AppleHaptics.light();
    _goToStep(_currentStep + 1);
  }

  void _complete(OnboardingCompletionResult result) {
    widget.onCompleted?.call(result);
  }

  Future<bool> _runBusy(Future<bool> Function()? action) async {
    if (action == null) return true;
    setState(() => _isBusy = true);
    try {
      return await action();
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _handleStartTrial() async {
    if (_isBusy) return;
    final starter = widget.onStartTrial;
    final succeeded = await _runBusy(
      starter == null
          ? null
          : () => starter(_selectedPlanSku, _selectedPersona),
    );
    if (!mounted || !succeeded) return;
    AppleHaptics.success();
    _complete(
      OnboardingCompletionResult(
        persona: _selectedPersona,
        startedTrial: true,
        selectedPlanSku: _selectedPlanSku,
      ),
    );
  }

  Future<void> _handleRestorePurchases() async {
    if (_isBusy) return;
    final restorer = widget.onRestorePurchases;
    if (restorer == null) return;
    final restored = await _runBusy(restorer);
    if (!mounted || !restored) return;
    AppleHaptics.success();
    _complete(
      OnboardingCompletionResult(
        persona: _selectedPersona,
        startedTrial: false,
        restoredPurchases: true,
      ),
    );
  }

  void _handleContinueFree() {
    AppleHaptics.light();
    _complete(
      OnboardingCompletionResult(
        persona: _selectedPersona,
        startedTrial: false,
      ),
    );
  }

  void _handleSkip() {
    AppleHaptics.light();
    _complete(
      OnboardingCompletionResult(
        persona: _selectedPersona,
        startedTrial: false,
        skipped: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Theme.of(context).colorScheme.surface,
      child: SafeArea(
        child: PopScope(
          canPop: !_isBusy,
          child: AbsorbPointer(
            absorbing: _isBusy,
            child: Column(
              children: [
                _OnboardingTopBar(
                  currentStep: _currentStep,
                  onBack: _currentStep > 0
                      ? () => _goToStep(_currentStep - 1)
                      : null,
                  onSkip: _handleSkip,
                  onClose: _handleContinueFree,
                ),
                Expanded(child: _buildPages()),
                if (!_isLastStep)
                  _OnboardingContinueBar(
                    isFirstStep: _currentStep == 0,
                    onContinue: _advance,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _offer(OnboardingTrialPricing? pricing) => OnboardingTrialStep(
    persona: _selectedPersona,
    selectedPlanSku: _selectedPlanSku,
    pricing: pricing,
    onPlanSelected: (sku) => setState(() => _selectedPlanSku = sku),
    onStartTrial: _handleStartTrial,
    onContinueFree: _handleContinueFree,
    onRestorePurchases: _handleRestorePurchases,
    onOpenTerms: widget.onOpenTerms,
    onOpenPrivacy: widget.onOpenPrivacy,
    isBusy: _isBusy,
  );

  Widget _buildPages() {
    return PageView(
      controller: _pageController,
      physics: const BouncingScrollPhysics(),
      onPageChanged: (index) => setState(() => _currentStep = index),
      children: [
        const OnboardingWelcomeStep(),
        OnboardingPersonaStep(
          selectedPersona: _selectedPersona,
          onPersonaSelected: (persona) {
            setState(() => _selectedPersona = persona);
          },
        ),
        OnboardingSuperpowersStep(persona: _selectedPersona),
        if (widget.store case final store?)
          ListenableBuilder(
            listenable: store,
            builder: (context, _) {
              final plans = store.availablePlans;
              if (store.isPro ||
                  !plans.any((p) => p.tier == SubscriptionTier.proAnnual) ||
                  !plans.any((p) => p.tier == SubscriptionTier.proMonthly)) {
                return Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.menu_book_rounded,
                          size: 52,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          t.onboarding.flow.ready,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 24),
                        FilledButton(
                          onPressed: _handleContinueFree,
                          child: Text(t.common.done),
                        ),
                        if (!store.isPro)
                          TextButton(
                            onPressed: _handleRestorePurchases,
                            child: Text(t.onboarding.flow.restorePurchases),
                          ),
                      ],
                    ),
                  ),
                );
              }
              return _offer(OnboardingTrialPricing.fromCatalog(plans));
            },
          )
        else
          _offer(widget.pricing),
      ],
    );
  }
}

class _OnboardingTopBar extends StatelessWidget {
  const _OnboardingTopBar({
    required this.currentStep,
    required this.onSkip,
    required this.onClose,
    this.onBack,
  });

  final int currentStep;
  final VoidCallback? onBack;
  final VoidCallback onSkip;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final isLastStep = currentStep == OpennoteOnboardingFlow.stepCount - 1;

    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 2),
      child: SizedBox(
        height: 48,
        child: Row(
          children: [
            SizedBox(
              width: 88,
              child: Align(
                alignment: Alignment.centerLeft,
                child: onBack == null
                    ? null
                    : IconButton(
                        onPressed: onBack,
                        tooltip: t.onboarding.flow.back,
                        icon: const Icon(Icons.arrow_back_ios_new_rounded),
                        iconSize: 20,
                      ),
              ),
            ),
            Expanded(child: _StepDots(currentStep: currentStep)),
            SizedBox(
              width: 88,
              child: Align(
                alignment: Alignment.centerRight,
                child: isLastStep
                    ? IconButton(
                        onPressed: onClose,
                        tooltip: MaterialLocalizations.of(
                          context,
                        ).closeButtonLabel,
                        icon: const Icon(Icons.close_rounded),
                      )
                    : TextButton(
                        onPressed: onSkip,
                        style: TextButton.styleFrom(
                          minimumSize: const Size(44, 44),
                        ),
                        child: Text(t.onboarding.flow.skip),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepDots extends StatelessWidget {
  const _StepDots({required this.currentStep});

  final int currentStep;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    const count = OpennoteOnboardingFlow.stepCount;

    return Semantics(
      label: 'Step ${currentStep + 1} of $count',
      excludeSemantics: true,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < count; i++)
            AnimatedContainer(
              duration: OnboardingMotion.quick,
              curve: Curves.easeOutCubic,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: i == currentStep ? 20 : 7,
              height: 7,
              decoration: BoxDecoration(
                color: i <= currentStep
                    ? colorScheme.primary
                    : colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
        ],
      ),
    );
  }
}

class _OnboardingContinueBar extends StatelessWidget {
  const _OnboardingContinueBar({
    required this.isFirstStep,
    required this.onContinue,
  });

  final bool isFirstStep;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: OnboardingMotion.contentMaxWidth,
          ),
          child: FilledButton(
            onPressed: onContinue,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: AnimatedSwitcher(
              duration: OnboardingMotion.quick,
              child: Text(
                isFirstStep ? 'Get Started' : 'Continue',
                key: ValueKey(isFirstStep),
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
