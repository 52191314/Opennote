/// Modified with GPT-6 Codex.
/// 🤖 Generated wholely or partially with Gemini 4 Neon (Medium); Google Antigravity
/// 🤖 Modified with Gemini 4 Neon (High); Google Antigravity
/// 🤖 Modified with Claude Opus 4.5; Google Antigravity
/// 🤖 Modified with Google Antigravity (storekit-dart-bridge agent)
library;

import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:saber/components/home/quick_template_strip.dart';
import 'package:saber/components/monetization/monetization_ui.dart';
import 'package:saber/components/onboarding/welcome_onboarding_dialog.dart';
import 'package:saber/components/settings/app_info.dart';
import 'package:saber/components/settings/legal_document.dart';
import 'package:saber/data/is_this_a_test.dart';
import 'package:saber/data/monetization/conversion_analytics.dart';
import 'package:saber/data/monetization/entitlement_service.dart';
import 'package:saber/data/monetization/purchase_gateway.dart';
import 'package:saber/data/monetization/review_prompt_service.dart';
import 'package:saber/data/monetization/storekit_purchase_gateway.dart';
import 'package:saber/data/monetization/subscription_plan.dart';
import 'package:saber/data/prefs.dart';
import 'package:saber/data/prefs/stow_helpers.dart';
import 'package:sbn/canvas_background_pattern.dart';
import 'package:stow_plain/stow_plain.dart';
import 'package:url_launcher/url_launcher.dart';

/// Why [MonetizationCoordinator.evaluateSoftPaywall] allowed or blocked an
/// automatic (non-user-initiated) paywall.
enum PaywallComfortDecision {
  show,
  alreadyPro,
  userIsDrawing,
  tooEarly,
  recentError,
  inCooldown,
  impressionCap,
}

/// Comfort-first limits for automatic paywall presentation.
///
/// User-initiated taps (Upgrade banner, Settings) always bypass these.
@immutable
class PaywallComfortPolicy {
  const PaywallComfortPolicy({
    this.minNotesBeforeSoftPaywall = 2,
    this.softPaywallCooldown = const Duration(days: 3),
    this.postErrorQuietPeriod = const Duration(minutes: 30),
    this.maxAutomaticImpressions = 6,
  });

  /// Notes the user must have created before any automatic paywall appears.
  final int minNotesBeforeSoftPaywall;

  /// Minimum gap between automatic paywalls.
  final Duration softPaywallCooldown;

  /// Quiet time after a user-visible error.
  final Duration postErrorQuietPeriod;

  /// Lifetime cap of paywall impressions before automatic ones stop.
  final int maxAutomaticImpressions;
}

/// Application-wide coordinator binding [EntitlementService],
/// [ReviewPromptService], `stows` growth preferences, and monetization UI
/// surfaces ([OpennotePaywallSheet], [ProFeatureGateSheet],
/// [ReviewPromptSheet], [OpennoteOnboardingFlow]).
class MonetizationCoordinator {
  /// Creates a [MonetizationCoordinator] with optional injectable services.
  MonetizationCoordinator({
    EntitlementService? entitlementService,
    ReviewPromptService? reviewPromptService,
    this.comfortPolicy = const PaywallComfortPolicy(),
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now,
       entitlementService =
           entitlementService ?? _createStowBoundEntitlementService(),
       reviewPromptService =
           reviewPromptService ?? _createStowBoundReviewPromptService();

  static MonetizationCoordinator? _instance;

  /// Shared application-wide [MonetizationCoordinator] singleton.
  static MonetizationCoordinator get instance =>
      _instance ??= MonetizationCoordinator();

  /// Replaces the shared singleton in tests.
  @visibleForTesting
  static void setInstanceForTesting(MonetizationCoordinator coordinator) {
    _instance = coordinator;
  }

  /// Resets the shared singleton so tests start from a clean state.
  @visibleForTesting
  static void resetInstanceForTesting() {
    _instance = null;
  }

  /// Reactive subscription & entitlement state controller.
  final EntitlementService entitlementService;

  /// Smart ASO rating velocity & Aha-moment review prompt engine.
  final ReviewPromptService reviewPromptService;

  /// Default snooze window when a free user dismisses the Home Pro banner.
  static const homeBannerSnoozeDuration = Duration(days: 7);

  static final _homeBannerSnoozedUntilEpochMs = PlainStow<int>(
    'homeProBannerSnoozedUntilEpochMs',
    0,
    volatile: StowIsolate.isVolatile,
  );

  /// Limits applied to automatic paywall presentation.
  final PaywallComfortPolicy comfortPolicy;

  final DateTime Function() _clock;
  var _initialized = false;
  var _isCanvasInteractionActive = false;
  DateTime? _lastSoftPaywallAt;
  DateTime? _lastErrorAt;

  /// Whether the user currently holds an active Opennote Pro entitlement.
  bool get isPro => entitlementService.isPro;

  /// Whether the user is currently in an active free trial window.
  bool get isInTrial => entitlementService.isInTrial;

  /// Whole days remaining in an active trial, or `null` when not in trial.
  int? get trialDaysRemainingOrNull =>
      isInTrial ? entitlementService.trialDaysRemaining : null;

  /// Human-readable plan summary for Settings & Home Pro status banners.
  String? get planSummary {
    if (!isPro) return null;
    if (isInTrial) {
      final days = entitlementService.trialDaysRemaining;
      final unit = days == 1 ? 'day' : 'days';
      final activeSku = entitlementService.state.activeSkuId;
      final duration = activeSku == null
          ? null
          : _planFor(activeSku)?.trialDays;
      final trial = duration != null && duration > 0
          ? '$duration-Day Free Trial'
          : 'Free Trial';
      return '$trial · $days $unit left';
    }
    return switch (entitlementService.state.tier) {
      SubscriptionTier.proAnnual => 'Annual Plan · Active',
      SubscriptionTier.proMonthly => 'Monthly Plan · Active',
      SubscriptionTier.proStudentAnnual => 'Student Annual · Active',
      SubscriptionTier.proLifetime => 'Lifetime Pro · Active',
      SubscriptionTier.free => null,
    };
  }

  /// Loads growth stows and hydrates [entitlementService] and
  /// [reviewPromptService] at application startup.
  Future<void> initialize({bool verifyStore = true}) async {
    if (_initialized) return;
    _initialized = true;

    final growthStows = [
      stows.onboardingCompleted,
      stows.onboardingPersona,
      stows.proTierCached,
      stows.proTrialStartEpochMs,
      stows.proExpirationEpochMs,
      stows.notesCreatedCount,
      stows.exportsCompletedCount,
      stows.lastReviewPromptEpochMs,
      stows.hasRatedApp,
      stows.paywallImpressionsCount,
      _homeBannerSnoozedUntilEpochMs,
    ];
    await Future.wait([
      for (final stow in growthStows)
        if (!stow.volatile && !stow.loaded) stow.waitUntilRead(),
    ]);

    _hydrateReviewStateFromStows();
    await entitlementService.initialize(verifyStore: verifyStore);
  }

  /// Re-verifies active store entitlements (e.g. when returning to the app
  /// after managing subscriptions or approving a pending Google Play purchase).
  Future<void> refreshEntitlements() async {
    if (!_initialized) return;
    await entitlementService.verifyWithStore(notifyOnUnchanged: false);
  }

  /// Store-localized price for [skuId] (e.g. "€9,99"), or null if unknown.
  String? localizedPriceFor(String skuId) => _planFor(skuId)?.formattedPrice;

  /// Store-localized price with cadence for [skuId] (e.g. "$9.99/yr").
  String? localizedPriceWithPeriodFor(String skuId) =>
      _planFor(skuId)?.formattedPriceWithPeriod;

  /// Transparent trial disclosure for [skuId], or null when the account has no
  /// trial available (e.g. already used) or the plan has none.
  String? introTrialSummaryFor(String skuId) {
    final plan = _planFor(skuId);
    if (plan == null || !plan.hasFreeTrial) return null;
    final period = switch (plan.billingPeriod) {
      BillingPeriod.annual => 'year',
      BillingPeriod.monthly => 'month',
      BillingPeriod.lifetime || BillingPeriod.none => null,
    };
    if (period == null) return null;
    return '${plan.trialDays}-day free trial, then '
        '${plan.formattedPrice} per $period. Cancel anytime in Settings.';
  }

  /// Length of the annual introductory offer for this account.
  int get annualOfferDays =>
      _planFor(OpennoteSubscriptionCatalog.annualSkuId)?.trialDays ?? 0;

  SubscriptionPlan? _planFor(String skuId) {
    final canonical = OpennoteSubscriptionCatalog.canonicalizeSkuId(skuId);
    for (final plan in entitlementService.availablePlans) {
      if (plan.skuId == canonical) return plan;
    }
    return null;
  }

  /// Restores purchases from the store and classifies the outcome (no UI).
  Future<RestoreOutcome> restorePurchases() async {
    final results = await entitlementService.restorePurchases();
    return RestoreOutcome.fromResults(results, alreadyPro: isPro);
  }

  /// Opens native subscription management (App Store sheet on iOS).
  Future<bool> openManageSubscriptions() =>
      entitlementService.openManageSubscriptions();

  /// Presents Apple's offer-code redemption sheet (iOS only).
  Future<bool> presentOfferCodeRedeemSheet() =>
      entitlementService.presentOfferCodeRedeemSheet();

  /// Whether the user is mid-stroke or otherwise interacting with the canvas.
  bool get isCanvasInteractionActive => _isCanvasInteractionActive;

  /// Canvas/editor code calls this on stroke start/end so no automatic
  /// paywall or review prompt ever interrupts drawing.
  void setCanvasInteractionActive({required bool active}) {
    _isCanvasInteractionActive = active;
    reviewPromptService.isUserDrawing = active;
  }

  /// Records a user-visible error to keep automatic prompts quiet afterwards.
  void recordUserVisibleError() {
    _lastErrorAt = _clock().toUtc();
    unawaited(reviewPromptService.recordError());
  }

  /// Evaluates whether an *automatic* paywall may appear right now.
  PaywallComfortDecision evaluateSoftPaywall() {
    final now = _clock().toUtc();
    if (isPro) return PaywallComfortDecision.alreadyPro;
    if (_isCanvasInteractionActive) return PaywallComfortDecision.userIsDrawing;
    if (stows.notesCreatedCount.value <
        comfortPolicy.minNotesBeforeSoftPaywall) {
      return PaywallComfortDecision.tooEarly;
    }
    final errorAt = _lastErrorAt;
    if (errorAt != null &&
        now.difference(errorAt) < comfortPolicy.postErrorQuietPeriod) {
      return PaywallComfortDecision.recentError;
    }
    final last = _lastSoftPaywallAt;
    if (last != null &&
        now.difference(last) < comfortPolicy.softPaywallCooldown) {
      return PaywallComfortDecision.inCooldown;
    }
    if (stows.paywallImpressionsCount.value >=
        comfortPolicy.maxAutomaticImpressions) {
      return PaywallComfortDecision.impressionCap;
    }
    return PaywallComfortDecision.show;
  }

  /// Shows the paywall for a soft, value-aligned trigger only when comfort
  /// guardrails allow it. Returns whether the paywall was presented.
  Future<bool> showPaywallIfComfortable(
    BuildContext context, {
    required PaywallTriggerContext trigger,
  }) async {
    if (evaluateSoftPaywall() != PaywallComfortDecision.show) return false;
    _lastSoftPaywallAt = _clock().toUtc();
    await showPaywall(context, trigger: trigger);
    return true;
  }

  /// Maps the active [EntitlementService.catalog] into paywall view models.
  List<PaywallPlanViewModel> buildPlanViewModels() {
    final catalog = entitlementService.availablePlans;

    final monthlyPlan = catalog
        .where((p) => p.tier == SubscriptionTier.proMonthly)
        .firstOrNull;
    final viewModels = <PaywallPlanViewModel>[];

    for (final plan in catalog) {
      if (plan.billingPeriod == BillingPeriod.none) continue;
      final period = switch (plan.billingPeriod) {
        BillingPeriod.annual => PaywallBillingPeriod.annual,
        BillingPeriod.monthly => PaywallBillingPeriod.monthly,
        BillingPeriod.lifetime => PaywallBillingPeriod.lifetime,
        BillingPeriod.none => PaywallBillingPeriod.annual,
      };
      final savings =
          monthlyPlan == null || monthlyPlan.currencyCode != plan.currencyCode
          ? 0
          : plan.savingsPercentAgainst(monthlyPlan);
      viewModels.add(
        PaywallPlanViewModel(
          id: plan.skuId,
          title: switch (period) {
            PaywallBillingPeriod.annual =>
              plan.tier.isStudent ? 'Student Annual' : 'Annual',
            PaywallBillingPeriod.monthly => 'Monthly',
            PaywallBillingPeriod.lifetime => 'Lifetime',
          },
          billingPeriod: period,
          priceDisplay: plan.formattedPriceWithPeriod,
          equivalentMonthlyDisplay: plan.formattedMonthlyEquivalent,
          badgeText: plan.tier.isStudent
              ? 'STUDENTS & EDUCATORS'
              : plan.isRecommended
              ? 'RECOMMENDED'
              : plan.badgeText,
          savingsPill: savings > 0 ? 'Save $savings%' : null,
          freeTrialDays: plan.trialDays,
          isRecommended: plan.isRecommended,
        ),
      );
    }

    return viewModels;
  }

  /// Whether a free user has temporarily snoozed the Home Pro banner.
  bool get isHomeProBannerSnoozed {
    if (isPro) return false;
    final untilMs = _homeBannerSnoozedUntilEpochMs.value;
    return untilMs > _clock().toUtc().millisecondsSinceEpoch;
  }

  /// Snoozes the Home Pro banner for [duration] (default 7 days) so free
  /// users can dismiss it without guilt.
  void snoozeHomeProBanner({Duration duration = homeBannerSnoozeDuration}) {
    _homeBannerSnoozedUntilEpochMs.value = _clock()
        .toUtc()
        .add(duration)
        .millisecondsSinceEpoch;
  }

  /// Clears any active Home Pro banner snooze (for tests).
  @visibleForTesting
  static void resetHomeProBannerSnoozeForTesting() {
    _homeBannerSnoozedUntilEpochMs.value = 0;
  }

  /// Builds a reactive [ProUpgradeBanner] suitable for Home/Browse slots.
  ///
  /// Free users can dismiss the banner to snooze it for 7 days without guilt.
  Widget buildHomeProBanner(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        entitlementService,
        _homeBannerSnoozedUntilEpochMs,
      ]),
      builder: (context, _) {
        if (isHomeProBannerSnoozed) return const SizedBox.shrink();
        return ProUpgradeBanner(
          isPro: isPro,
          trialDaysRemaining: trialDaysRemainingOrNull,
          activePlanLabel: planSummary,
          isCompact: true,
          offerDays: annualOfferDays,
          onTap: () => unawaited(
            isPro
                ? openManageSubscriptionsWithFeedback(context)
                : showPaywall(
                    context,
                    trigger: PaywallTriggerContext.generalUpgrade,
                  ),
          ),
          onDismiss: isPro ? null : snoozeHomeProBanner,
        );
      },
    );
  }

  /// Opens native subscription management, falling back to store subscription
  /// URLs or user guidance if unavailable or for permanent Lifetime unlocks.
  Future<bool> openManageSubscriptionsWithFeedback(BuildContext context) async {
    if (entitlementService.state.tier.isLifetime) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text(
                'You own Opennote Pro Lifetime — no recurring subscription to manage.',
              ),
            ),
          );
      }
      return true;
    }

    final openedNative = await entitlementService.openManageSubscriptions();
    if (openedNative) return true;

    if (!isThisATest &&
        (Platform.isAndroid || Platform.isIOS || Platform.isMacOS)) {
      final fallbackUri = (Platform.isIOS || Platform.isMacOS)
          ? Uri.parse('https://apps.apple.com/account/subscriptions')
          : Uri.parse('https://play.google.com/store/account/subscriptions');
      try {
        if (await launchUrl(
          fallbackUri,
          mode: LaunchMode.externalApplication,
        )) {
          return true;
        }
      } catch (_) {
        // Fall through to user-facing guidance snackbar.
      }
    }

    if (context.mounted) {
      final storeGuidance =
          (!isThisATest && (Platform.isIOS || Platform.isMacOS))
          ? 'Manage your subscription in Settings → Apple Account → Subscriptions.'
          : 'Manage your subscription in Google Play Store → Payments & subscriptions.';
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(storeGuidance)));
    }
    return false;
  }

  /// Presents the flagship [OpennotePaywallSheet] bound to [entitlementService].
  ///
  /// Returns `true` if the user holds an active Pro entitlement when the sheet
  /// closes.
  Future<bool> showPaywall(
    BuildContext context, {
    PaywallTriggerContext trigger = PaywallTriggerContext.generalUpgrade,
    String? initialSelectedPlanId,
  }) async {
    stows.paywallImpressionsCount.value =
        stows.paywallImpressionsCount.value + 1;
    entitlementService.analytics.log(
      ConversionEventType.paywallViewed,
      properties: {'trigger': trigger.name},
    );

    final paywallContext = PaywallContext.forTrigger(trigger);
    final screenWidth = MediaQuery.sizeOf(context).width;

    Widget buildReactiveSheet(BuildContext sheetContext) {
      void closeSheet() {
        if (!sheetContext.mounted) return;
        final route = ModalRoute.of(sheetContext);
        if (route == null || !route.isActive) return;
        final navigator = Navigator.of(sheetContext);
        if (route.isCurrent) {
          navigator.pop();
        } else {
          navigator.removeRoute(route);
        }
      }

      return _LivePaywallSheetHost(
        entitlementService: entitlementService,
        paywallContext: paywallContext,
        plansBuilder: buildPlanViewModels,
        initialSelectedPlanId: initialSelectedPlanId,
        onDismiss: () {
          entitlementService.analytics.log(
            ConversionEventType.paywallDismissed,
            properties: {'trigger': trigger.name},
          );
          closeSheet();
        },
        onUnlocked: closeSheet,
        onOpenTerms: () => unawaited(LegalDocument.terms.show(sheetContext)),
        onOpenPrivacy: () =>
            unawaited(LegalDocument.privacy.show(sheetContext)),
      );
    }

    if (screenWidth >= 680) {
      await showDialog<void>(
        context: context,
        barrierDismissible: true,
        builder: (dialogContext) => Dialog(
          clipBehavior: Clip.antiAlias,
          insetPadding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 880, maxHeight: 740),
            child: buildReactiveSheet(dialogContext),
          ),
        ),
      );
    } else {
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        enableDrag: true,
        builder: (sheetContext) => FractionallySizedBox(
          heightFactor: 0.94,
          child: buildReactiveSheet(sheetContext),
        ),
      );
    }

    return isPro;
  }

  /// Presents the lightweight contextual [ProFeatureGateSheet] for a locked
  /// Pro feature and routes "Try Pro Free" / "Compare Plans" to [showPaywall].
  ///
  /// Returns `true` immediately if the user is already Pro or after unlocking.
  Future<bool> showFeatureGate(
    BuildContext context, {
    required PaywallTriggerContext trigger,
  }) async {
    if (isPro) return true;

    entitlementService.analytics.log(
      ConversionEventType.proGateTriggered,
      properties: {'trigger': trigger.name},
    );

    final plans = buildPlanViewModels();
    if (plans.isEmpty) return showPaywall(context, trigger: trigger);
    final recommended = plans.firstWhere(
      (p) => p.isRecommended,
      orElse: () => plans.first,
    );
    final ctaLabel = recommended.hasFreeTrial
        ? 'Try Pro Free for ${recommended.freeTrialDays} Days'
        : recommended.ctaLabel;

    var openFullPaywall = false;
    var restore = false;
    await ProFeatureGateSheet.show(
      context,
      paywallContext: PaywallContext.forTrigger(trigger),
      ctaLabel: ctaLabel,
      trialDisclosure: recommended.effectiveFootnote,
      onTryPro: () => openFullPaywall = true,
      onComparePlans: () => openFullPaywall = true,
      onRestore: () => restore = true,
    );

    if (restore && context.mounted)
      return restorePurchasesWithFeedback(context);
    if (openFullPaywall && context.mounted) {
      return showPaywall(context, trigger: trigger);
    }
    return isPro;
  }

  /// Maps a string feature identifier (e.g. from [EditorBottomSheet]) to a
  /// contextual [ProFeatureGateSheet] trigger.
  Future<bool> handleFeatureRequest(
    BuildContext context,
    String featureId,
  ) async {
    final normalized = featureId.toLowerCase();
    final trigger = switch (normalized) {
      _
          when normalized.contains('vector') ||
              normalized.contains('svg') ||
              normalized.contains('export') =>
        PaywallTriggerContext.vectorBatchExport,
      _ when normalized.contains('sync') || normalized.contains('cloud') =>
        PaywallTriggerContext.infiniteCloudSync,
      _
          when normalized.contains('draft') ||
              normalized.contains('ruler') ||
              normalized.contains('protractor') =>
        PaywallTriggerContext.precisionDrafting,
      _
          when normalized.contains('notebook') ||
              normalized.contains('limit') ||
              normalized.contains('infinite') =>
        PaywallTriggerContext.unlimitedNotebooks,
      _ => PaywallTriggerContext.engineeringTemplates,
    };
    return showFeatureGate(context, trigger: trigger);
  }

  /// Handles a Pro-badged quick template tap on Home/Browse.
  Future<bool> handleProTemplateTap(
    BuildContext context,
    QuickTemplateKind kind,
  ) {
    final trigger = kind == QuickTemplateKind.infiniteCanvas
        ? PaywallTriggerContext.unlimitedNotebooks
        : PaywallTriggerContext.engineeringTemplates;
    return showFeatureGate(context, trigger: trigger);
  }

  /// Persists onboarding persona/template choices and opens [OpennotePaywallSheet]
  /// if the user requested a free trial without yet unlocking Pro.
  Future<void> handleOnboardingCompletion(
    BuildContext context,
    OnboardingCompletionResult result,
  ) async {
    stows.hasSeenOnboarding.value = true;
    stows.onboardingCompleted.value = true;
    if (!result.skipped) {
      stows.onboardingPersona.value = result.persona.name;

      final recommendedPattern = _patternForTemplateId(
        result.persona.recommendedTemplateId,
      );
      if (recommendedPattern != null) {
        stows.lastBackgroundPattern.value = recommendedPattern;
      }

      entitlementService.analytics.log(
        ConversionEventType.personaSelected,
        properties: {'persona': result.persona.name},
      );
    }
    entitlementService.analytics.log(
      ConversionEventType.onboardingCompleted,
      properties: {
        'persona': result.persona.name,
        'startedTrial': result.startedTrial,
        'skipped': result.skipped,
      },
    );

    if (result.startedTrial && !isPro && context.mounted) {
      final sku = _mapOnboardingSkuToCatalogSku(result.selectedPlanSku);
      await showPaywall(
        context,
        trigger: PaywallTriggerContext.onboardingTrial,
        initialSelectedPlanId: sku,
      );
    }
  }

  /// Handles Step-4 trial start directly inside [OpennoteOnboardingFlow].
  Future<bool> startTrialFromOnboarding(
    String onboardingSku,
    OnboardingPersona persona,
  ) async {
    final skuId = _mapOnboardingSkuToCatalogSku(onboardingSku);
    final result = await entitlementService.purchasePlan(skuId);
    return result.isSuccess || isPro;
  }

  /// Handles Step-4 trial start and surfaces pending/failure alerts above the
  /// onboarding dialog so users never see silent failures.
  Future<bool> startTrialFromOnboardingWithFeedback(
    BuildContext context,
    String onboardingSku,
    OnboardingPersona persona,
  ) async {
    final skuId = _mapOnboardingSkuToCatalogSku(onboardingSku);
    final result = await entitlementService.purchasePlan(skuId);
    if (result.isSuccess || isPro) return true;
    if (result.status == PurchaseStatus.cancelled || !context.mounted) {
      return false;
    }

    final title = result.status == PurchaseStatus.pending
        ? 'Purchase Pending'
        : 'Subscription Unavailable';
    final message = result.status == PurchaseStatus.pending
        ? (result.errorMessage ?? _pendingApprovalCopy())
        : (result.errorMessage ??
              'Could not start subscription. Please try again.');
    await _showFeedbackDialog(context, title: title, message: message);
    return false;
  }

  /// Restores purchases and shows user-friendly confirmation feedback.
  ///
  /// Pass [presentAsDialog] `true` when invoked from inside a full-screen modal
  /// such as [OpennoteOnboardingFlow] where a root [SnackBar] would be hidden.
  Future<bool> restorePurchasesWithFeedback(
    BuildContext context, {
    bool presentAsDialog = false,
  }) async {
    final outcome = await restorePurchases();
    final restored = outcome.didRestore;
    if (!context.mounted) return restored;

    final message = restored
        ? 'Opennote Pro purchases restored!'
        : outcome.message;
    if (presentAsDialog) {
      await _showFeedbackDialog(
        context,
        title: restored ? 'Purchases Restored' : 'Restore Purchases',
        message: message,
      );
    } else {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }
    return restored;
  }

  Future<void> _showFeedbackDialog(
    BuildContext context, {
    required String title,
    required String message,
  }) {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  /// Records a completed note milestone and triggers [ReviewPromptSheet] if
  /// the user reached an Aha moment and passed cooldown guards.
  Future<void> recordNoteCreated(BuildContext context) async {
    stows.notesCreatedCount.value = stows.notesCreatedCount.value + 1;
    await reviewPromptService.recordNoteCompleted();
    if (reviewPromptService.shouldPromptReview() && context.mounted) {
      await showReviewPrompt(context);
    }
  }

  /// Records a completed study session (a positive comfort milestone) and
  /// requests a review only if every guardrail passes.
  Future<void> recordStudySessionCompleted(BuildContext context) async {
    await reviewPromptService.recordStudySessionCompleted();
    if (reviewPromptService.shouldPromptReview() && context.mounted) {
      await showReviewPrompt(context);
    }
  }

  /// Records a successfully exported note (a positive comfort milestone).
  Future<void> recordNoteExported(BuildContext context) =>
      recordPdfExportCompleted(context);

  /// Records a completed PDF export milestone and triggers [ReviewPromptSheet]
  /// when eligible.
  Future<void> recordPdfExportCompleted(BuildContext context) async {
    stows.exportsCompletedCount.value = stows.exportsCompletedCount.value + 1;
    await reviewPromptService.recordPdfExportCompleted();
    if (reviewPromptService.shouldPromptReview() && context.mounted) {
      await showReviewPrompt(context);
    }
  }

  /// Opens the two-step ASO [ReviewPromptSheet] and persists rating outcome.
  Future<void> showReviewPrompt(
    BuildContext context, {
    bool force = false,
  }) async {
    if (!force && !reviewPromptService.shouldPromptReview()) return;

    if (_isIos) {
      await _requestIosReview(force: force);
      return;
    }

    await reviewPromptService.recordPromptShown();
    if (!context.mounted) return;

    await ReviewPromptSheet.show(
      context,
      onRequestStoreReview: () {
        unawaited(reviewPromptService.recordUserRated());
        if (!isThisATest) {
          final storeUri = Platform.isIOS
              ? AppInfo.appStoreUrlOrNull
              : AppInfo.playStoreUrl;
          if (storeUri != null) {
            unawaited(
              launchUrl(storeUri, mode: LaunchMode.externalApplication),
            );
          }
        }
      },
      onSubmitFeedback: (message, topics) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Thanks for helping make Opennote better!'),
          ),
        );
      },
    );
  }

  bool get _isIos => defaultTargetPlatform == TargetPlatform.iOS;

  Future<void> _requestIosReview({required bool force}) async {
    if (!force) {
      await reviewPromptService.requestNativeReviewIfEligible();
      return;
    }
    final appStoreUrl = AppInfo.appStoreUrlOrNull;
    if (appStoreUrl == null) {
      await reviewPromptService.requestNativeReviewIfEligible();
      return;
    }
    if (isThisATest) return;
    final writeReview = appStoreUrl.replace(
      queryParameters: {'action': 'write-review'},
    );
    await launchUrl(writeReview, mode: LaunchMode.externalApplication);
  }

  void _hydrateReviewStateFromStows() {
    final lastPromptMs = stows.lastReviewPromptEpochMs.value;
    reviewPromptService.hydrateFromJson({
      'completedNotesCount': stows.notesCreatedCount.value,
      'completedPdfExportsCount': stows.exportsCompletedCount.value,
      'lastPromptedAt': lastPromptMs > 0
          ? DateTime.fromMillisecondsSinceEpoch(
              lastPromptMs,
              isUtc: true,
            ).toIso8601String()
          : null,
      'hasRated': stows.hasRatedApp.value,
      'promptCount': lastPromptMs > 0 ? 1 : 0,
    });
  }

  static CanvasBackgroundPattern? _patternForTemplateId(String templateId) =>
      switch (templateId) {
        'grid' => CanvasBackgroundPattern.engineeringGrid,
        'cornell' => CanvasBackgroundPattern.cornell,
        'dots' => CanvasBackgroundPattern.dots,
        'lined' => CanvasBackgroundPattern.lined,
        'blank' => CanvasBackgroundPattern.none,
        _ => null,
      };

  static String _mapOnboardingSkuToCatalogSku(String? onboardingSku) =>
      switch (onboardingSku) {
        OnboardingPlanSku.monthly => OpennoteSubscriptionCatalog.monthlySkuId,
        OnboardingPlanSku.annual => OpennoteSubscriptionCatalog.annualSkuId,
        _ => OpennoteSubscriptionCatalog.annualSkuId,
      };

  static EntitlementService _createStowBoundEntitlementService() {
    return EntitlementService(
      persistence: CallbackEntitlementPersistence(
        onRead: () {
          final tierKey = stows.proTierCached.value;
          if (tierKey.isEmpty || tierKey == SubscriptionTier.free.storageKey) {
            return null;
          }
          final tier = SubscriptionTier.fromStorageKey(tierKey);
          final expiresMs = stows.proExpirationEpochMs.value;
          final trialStartMs = stows.proTrialStartEpochMs.value;
          return {
            'tier': tierKey,
            'activeSkuId': OpennoteSubscriptionCatalog.planForTier(tier)?.skuId,
            'isInTrial': trialStartMs > 0,
            'trialStartedAt': trialStartMs > 0
                ? DateTime.fromMillisecondsSinceEpoch(
                    trialStartMs,
                    isUtc: true,
                  ).toIso8601String()
                : null,
            'expiresAt': expiresMs > 0
                ? DateTime.fromMillisecondsSinceEpoch(
                    expiresMs,
                    isUtc: true,
                  ).toIso8601String()
                : null,
          };
        },
        onWrite: (json) {
          stows.proTierCached.value =
              (json['tier'] as String?) ?? SubscriptionTier.free.storageKey;
          final isTrial = json['isInTrial'] as bool? ?? false;
          if (isTrial) {
            final trialStartIso = json['trialStartedAt'] as String?;
            final trialStart = trialStartIso == null
                ? null
                : DateTime.tryParse(trialStartIso)?.toUtc();
            if (trialStart != null) {
              stows.proTrialStartEpochMs.value =
                  trialStart.millisecondsSinceEpoch;
            } else if (stows.proTrialStartEpochMs.value == 0) {
              stows.proTrialStartEpochMs.value = DateTime.now()
                  .toUtc()
                  .millisecondsSinceEpoch;
            }
          } else {
            stows.proTrialStartEpochMs.value = 0;
          }
          final expiresIso = json['expiresAt'] as String?;
          final expiresAt = expiresIso == null
              ? null
              : DateTime.tryParse(expiresIso)?.toUtc();
          stows.proExpirationEpochMs.value =
              expiresAt?.millisecondsSinceEpoch ?? 0;
        },
        onClear: () {
          stows.proTierCached.value = SubscriptionTier.free.storageKey;
          stows.proTrialStartEpochMs.value = 0;
          stows.proExpirationEpochMs.value = 0;
        },
      ),
    );
  }

  static ReviewPromptService _createStowBoundReviewPromptService() {
    return ReviewPromptService(
      onStateChanged: (state) {
        stows.notesCreatedCount.value = state.completedNotesCount;
        stows.exportsCompletedCount.value = state.completedPdfExportsCount;
        stows.hasRatedApp.value = state.hasRated;
        if (state.lastPromptedAt != null) {
          stows.lastReviewPromptEpochMs.value =
              state.lastPromptedAt!.millisecondsSinceEpoch;
        }
      },
    );
  }
}

String _pendingApprovalCopy() => defaultTargetPlatform == TargetPlatform.iOS
    ? StoreKitCopy.pending
    : 'Purchase is pending approval in Google Play. Pro unlocks automatically once confirmed.';

class _LivePaywallSheetHost extends StatefulWidget {
  const _LivePaywallSheetHost({
    required this.entitlementService,
    required this.paywallContext,
    required this.plansBuilder,
    this.initialSelectedPlanId,
    required this.onDismiss,
    required this.onUnlocked,
    required this.onOpenTerms,
    required this.onOpenPrivacy,
  });

  final EntitlementService entitlementService;
  final PaywallContext paywallContext;
  final List<PaywallPlanViewModel> Function() plansBuilder;
  final String? initialSelectedPlanId;
  final VoidCallback onDismiss;
  final VoidCallback onUnlocked;
  final VoidCallback onOpenTerms;
  final VoidCallback onOpenPrivacy;

  @override
  State<_LivePaywallSheetHost> createState() => _LivePaywallSheetHostState();
}

class _LivePaywallSheetHostState extends State<_LivePaywallSheetHost> {
  var _purchaseState = PaywallPurchaseState.idle;
  var _didNotifyUnlocked = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    widget.entitlementService.addListener(_handleEntitlementChanged);
    unawaited(_retry());
  }

  @override
  void didUpdateWidget(covariant _LivePaywallSheetHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.entitlementService != widget.entitlementService) {
      oldWidget.entitlementService.removeListener(_handleEntitlementChanged);
      widget.entitlementService.addListener(_handleEntitlementChanged);
      unawaited(_retry());
    }
  }

  @override
  void dispose() {
    widget.entitlementService.removeListener(_handleEntitlementChanged);
    super.dispose();
  }

  void _handleEntitlementChanged() {
    if (!mounted || _didNotifyUnlocked || !widget.entitlementService.isPro) {
      return;
    }
    if (_purchaseState == PaywallPurchaseState.purchasing ||
        _purchaseState == PaywallPurchaseState.restoring) {
      return;
    }
    _markUnlocked();
  }

  void _markUnlocked() {
    if (_didNotifyUnlocked) return;
    _didNotifyUnlocked = true;
    setState(() {
      _purchaseState = PaywallPurchaseState.success;
      _errorMessage = null;
    });
    widget.onUnlocked();
  }

  Future<void> _runPurchase(
    String skuId, {
    required String pendingFallback,
    required String errorFallback,
  }) async {
    setState(() {
      _purchaseState = PaywallPurchaseState.purchasing;
      _errorMessage = null;
    });

    final result = await widget.entitlementService.purchasePlan(
      OpennoteSubscriptionCatalog.canonicalizeSkuId(skuId),
    );
    if (!mounted) return;

    if (result.isSuccess || widget.entitlementService.isPro) {
      _markUnlocked();
      return;
    }

    if (result.status == PurchaseStatus.cancelled) {
      setState(() {
        _purchaseState = PaywallPurchaseState.idle;
        _errorMessage = null;
      });
      return;
    }

    if (result.status == PurchaseStatus.pending) {
      setState(() {
        _purchaseState = PaywallPurchaseState.pending;
        _errorMessage = result.errorMessage ?? pendingFallback;
      });
      return;
    }

    setState(() {
      _purchaseState = PaywallPurchaseState.error;
      _errorMessage = result.errorMessage ?? errorFallback;
    });
  }

  Future<void> _handlePurchase(PaywallPlanViewModel plan) => _runPurchase(
    plan.id,
    pendingFallback: _pendingApprovalCopy(),
    errorFallback: 'Purchase could not be completed.',
  );

  Future<void> _handleRestore() async {
    setState(() {
      _purchaseState = PaywallPurchaseState.restoring;
      _errorMessage = null;
    });

    final results = await widget.entitlementService.restorePurchases();
    if (!mounted) return;

    final restored =
        results.any((r) => r.isSuccess) || widget.entitlementService.isPro;
    if (restored) {
      _markUnlocked();
      return;
    }

    final firstError = results
        .where((r) => !r.isSuccess && r.errorMessage != null)
        .map((r) => r.errorMessage!)
        .firstOrNull;
    setState(() {
      _purchaseState = PaywallPurchaseState.error;
      _errorMessage =
          firstError ?? 'No active Pro subscription found to restore.';
    });
  }

  var _loading = false;

  Future<void> _retry() async {
    setState(() {
      _loading = true;
      _errorMessage = null;
    });
    try {
      await widget.entitlementService.loadCatalog();
    } on Exception {
      if (mounted) _errorMessage = 'Could not load prices. Please try again.';
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _storeUnavailable() => Material(
    child: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: CloseButton(onPressed: widget.onDismiss),
          ),
          const Icon(Icons.storefront_outlined, size: 44),
          const SizedBox(height: 16),
          Text(
            'Opennote Pro',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 12),
          Text(
            _loading
                ? 'Getting prices from the App Store...'
                : _errorMessage ??
                      'App Store prices are unavailable. Check your connection and try again. You can keep using your notebooks offline.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _loading ? null : _retry,
            child: Text(_loading ? 'Checking prices...' : 'Try Again'),
          ),
          TextButton(
            onPressed: _purchaseState == PaywallPurchaseState.restoring
                ? null
                : _handleRestore,
            child: const Text('Restore Purchases'),
          ),
          TextButton(
            onPressed: widget.onOpenTerms,
            child: const Text('Terms of Use'),
          ),
          TextButton(
            onPressed: widget.onOpenPrivacy,
            child: const Text('Privacy Policy'),
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.entitlementService,
      builder: (context, _) {
        final plans = widget.plansBuilder();
        if (plans.isEmpty) return _storeUnavailable();
        return OpennotePaywallSheet(
          paywallContext: widget.paywallContext,
          plans: plans,
          initialSelectedPlanId: widget.initialSelectedPlanId,
          purchaseState: _purchaseState,
          errorMessage: _errorMessage,
          onSelectPlan: (plan) {
            widget.entitlementService.analytics.log(
              ConversionEventType.planSelected,
              properties: {'skuId': plan.id},
            );
          },
          onPurchase: _handlePurchase,
          onRestore: _handleRestore,
          onDismiss: widget.onDismiss,
          onOpenTerms: widget.onOpenTerms,
          onOpenPrivacy: widget.onOpenPrivacy,
        );
      },
    );
  }
}
