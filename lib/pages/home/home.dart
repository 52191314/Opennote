/// 🤖 Generated wholely or partially with Claude Code; Gemini 4 Neon (Medium); Google Antigravity
/// 🤖 Modified with Gemini 4 Neon (High); Google Antigravity
/// 🤖 Modified with Claude Opus 4.5; Google Antigravity
/// 🤖 Modified with Claude Opus 4.6; Google Antigravity
library;

import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:saber/components/design_system/opennote_tokens.dart';
import 'package:saber/components/home/home_studio_ergonomics.dart';
import 'package:saber/components/home/quick_template_strip.dart';
import 'package:saber/components/home/sentry_consent_dialog.dart';
import 'package:saber/components/monetization/paywall_models.dart';
import 'package:saber/components/navbar/responsive_navbar.dart';
import 'package:saber/components/onboarding/welcome_onboarding_dialog.dart';
import 'package:saber/components/settings/update_manager.dart';
import 'package:saber/components/theming/dynamic_material_app.dart';
import 'package:saber/components/theming/saber_theme.dart';
import 'package:saber/data/file_manager/file_manager.dart';
import 'package:saber/data/file_manager/starter_notebook_seeder.dart';
import 'package:saber/data/haptics/apple_haptics.dart';
import 'package:saber/data/is_this_a_test.dart';
import 'package:saber/data/monetization/monetization_coordinator.dart';
import 'package:saber/data/routes.dart';
import 'package:saber/data/sync/icloud_sync_service.dart';
import 'package:saber/pages/home/browse.dart';
import 'package:saber/pages/home/recent_notes.dart';
import 'package:saber/pages/home/settings.dart';
import 'package:saber/pages/home/whiteboard.dart';

/// Top-level studio shell hosting Recent Notes, Browse, Whiteboard, and
/// Settings behind [ResponsiveNavbar].
class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    required this.subpage,
    required this.path,
    this.topBanner,
    this.proBannerBuilder,
    this.onCreateTemplate,
    this.onProTemplateTap,
  });

  final String subpage;
  final String? path;

  /// Optional banner widget rendered at the top of Recent and Browse pages.
  final Widget? topBanner;

  /// Optional builder for a contextual Pro upgrade banner on Home/Browse.
  final WidgetBuilder? proBannerBuilder;

  /// Optional callback invoked when a user taps a free quick-start template.
  final ValueChanged<QuickTemplateKind>? onCreateTemplate;

  /// Optional callback invoked when a user taps a Pro-badged template.
  final ValueChanged<QuickTemplateKind>? onProTemplateTap;

  @override
  State<HomePage> createState() => _HomePageState();

  static const recentSubpage = 'recent';
  static const browseSubpage = 'browse';
  static const whiteboardSubpage = 'whiteboard';
  static const settingsSubpage = 'settings';
  static const List<String> subpages = [
    recentSubpage,
    browseSubpage,
    whiteboardSubpage,
    settingsSubpage,
  ];
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    DynamicMaterialApp.addFullscreenListener(_setState);
    super.initState();
    unawaited(StarterNotebookSeeder.seedIfFirstRun());
    if (!isThisATest) {
      unawaited(ICloudSyncService.instance.initialize());
    }
    _showDialogs();
  }

  Future<void> _showDialogs() async {
    await null; // initState must be completed before using context
    if (!mounted) return;
    final coordinator = MonetizationCoordinator.instance;
    final onboardingResult = await WelcomeOnboardingDialog.showIfNeeded(
      context,
      pricing: OnboardingTrialPricing.fromCatalog(
        coordinator.entitlementService.catalog,
      ),
      onStartTrial: (sku, persona) => coordinator
          .startTrialFromOnboardingWithFeedback(context, sku, persona),
      onRestorePurchases: () => coordinator.restorePurchasesWithFeedback(
        context,
        presentAsDialog: true,
      ),
      onOpenTerms: () => unawaited(coordinator.openTermsOfUse()),
      onOpenPrivacy: () => unawaited(coordinator.openPrivacyPolicy()),
    );
    if (onboardingResult != null && mounted) {
      await coordinator.handleOnboardingCompletion(context, onboardingResult);
    }
    if (!mounted) return;
    await SentryConsentDialog.showIfNeeded(context);
    if (!mounted) return;
    await UpdateManager.showUpdateDialog(context);
  }

  void _setState() {
    if (mounted) setState(() {});
  }

  WidgetBuilder? _wrapWithICloudStatusPill(
    BuildContext context,
    WidgetBuilder? proBannerBuilder,
    ICloudSyncSnapshot snapshot,
  ) {
    final isCupertino = Theme.of(context).platform.isCupertino;
    final showPill =
        isCupertino &&
        snapshot.isEnabled &&
        snapshot.status != ICloudSyncStatus.disabled &&
        snapshot.status != ICloudSyncStatus.unavailable;

    if (!showPill) return proBannerBuilder;

    return (builderContext) {
      final proBanner = proBannerBuilder?.call(builderContext);
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ICloudHomeStatusPill(snapshot: snapshot),
          if (proBanner != null) ...[const SizedBox(height: 10), proBanner],
        ],
      );
    };
  }

  Widget get body {
    final coordinator = MonetizationCoordinator.instance;
    final baseProBannerBuilder =
        widget.proBannerBuilder ??
        (isThisATest ? null : coordinator.buildHomeProBanner);
    final effectiveProTemplateTap =
        widget.onProTemplateTap ??
        (kind) => unawaited(() async {
          final unlocked = await coordinator.handleProTemplateTap(
            context,
            kind,
          );
          if (unlocked && mounted && kind == QuickTemplateKind.infiniteCanvas) {
            context.go(HomeRoutes.getRoute(2));
          }
        }());

    return ValueListenableBuilder<ICloudSyncSnapshot>(
      valueListenable: ICloudSyncService.instance,
      builder: (context, icloudSnapshot, _) {
        final effectiveProBannerBuilder = _wrapWithICloudStatusPill(
          context,
          baseProBannerBuilder,
          icloudSnapshot,
        );

        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          child: KeyedSubtree(
            key: ValueKey(widget.subpage),
            child: switch (widget.subpage) {
              HomePage.browseSubpage => BrowsePage(
                path: widget.path,
                topBanner: widget.topBanner,
                proBannerBuilder: effectiveProBannerBuilder,
                onCreateTemplate: widget.onCreateTemplate,
                onProTemplateTap: effectiveProTemplateTap,
              ),
              HomePage.whiteboardSubpage => const Whiteboard(),
              HomePage.settingsSubpage => ListenableBuilder(
                listenable: coordinator.entitlementService,
                builder: (context, _) => SettingsPage(
                  isPro: coordinator.isPro,
                  planSummary: coordinator.planSummary,
                  onUpgradeTap: () => unawaited(
                    coordinator.isPro
                        ? coordinator.openManageSubscriptionsWithFeedback(
                            context,
                          )
                        : coordinator.showPaywall(
                            context,
                            trigger: PaywallTriggerContext.generalUpgrade,
                          ),
                  ),
                  onRestorePurchasesTap: () => unawaited(
                    coordinator.restorePurchasesWithFeedback(context),
                  ),
                  onRateAppTap: () => unawaited(
                    coordinator.showReviewPrompt(context, force: true),
                  ),
                  onRevisitWelcomeTourTap: () => unawaited(
                    WelcomeOnboardingDialog.showFlow(
                      context,
                      pricing: OnboardingTrialPricing.fromCatalog(
                        coordinator.entitlementService.catalog,
                      ),
                      onStartTrial: (sku, persona) =>
                          coordinator.startTrialFromOnboardingWithFeedback(
                            context,
                            sku,
                            persona,
                          ),
                      onRestorePurchases: () =>
                          coordinator.restorePurchasesWithFeedback(
                            context,
                            presentAsDialog: true,
                          ),
                      onOpenTerms: () =>
                          unawaited(coordinator.openTermsOfUse()),
                      onOpenPrivacy: () =>
                          unawaited(coordinator.openPrivacyPolicy()),
                    ).then((result) {
                      if (result != null && context.mounted) {
                        return coordinator.handleOnboardingCompletion(
                          context,
                          result,
                        );
                      }
                    }),
                  ),
                ),
              ),
              _ => RecentPage(
                topBanner: widget.topBanner,
                proBannerBuilder: effectiveProBannerBuilder,
                onCreateTemplate: widget.onCreateTemplate,
                onProTemplateTap: effectiveProTemplateTap,
              ),
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // hide navbar in fullscreen whiteboard
    if (widget.subpage == HomePage.whiteboardSubpage &&
        DynamicMaterialApp.isFullscreen) {
      return body;
    }

    return ResponsiveNavbar(
      selectedIndex: HomePage.subpages.indexOf(widget.subpage),
      body: body,
    );
  }

  @override
  void dispose() {
    DynamicMaterialApp.removeFullscreenListener(_setState);
    super.dispose();
  }
}

/// Subtle, whisper-quiet Apple-style iCloud Drive sync status pill displayed
/// on Home & Browse when iCloud sync is enabled on iOS/macOS.
class _ICloudHomeStatusPill extends StatelessWidget {
  const _ICloudHomeStatusPill({required this.snapshot});

  final ICloudSyncSnapshot snapshot;

  String _statusLabel() {
    switch (snapshot.status) {
      case ICloudSyncStatus.syncing:
        return 'Syncing with iCloud…';
      case ICloudSyncStatus.synced:
        final syncedAt = snapshot.lastSyncedAt;
        if (syncedAt == null) return 'iCloud Synced';
        final relative = HomeStudioErgonomics.formatRelativeTimestamp(syncedAt);
        return 'iCloud Synced · $relative';
      case ICloudSyncStatus.error:
        return snapshot.needsICloudSignIn
            ? 'Sign in to iCloud'
            : 'iCloud Sync Paused';
      case ICloudSyncStatus.idle:
        return 'iCloud Drive Ready';
      case ICloudSyncStatus.disabled:
      case ICloudSyncStatus.unavailable:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final isError = snapshot.status == ICloudSyncStatus.error;
    final isSynced = snapshot.status == ICloudSyncStatus.synced;
    final accentColor = isError
        ? (isDark ? OpennoteTokens.dangerDark : OpennoteTokens.dangerLight)
        : isSynced
        ? (isDark ? OpennoteTokens.successDark : OpennoteTokens.successLight)
        : scheme.primary;
    final label = _statusLabel();

    return Semantics(
      button: !snapshot.isSyncing,
      label: label,
      child: TactilePressScale(
        pressedScale: 0.97,
        enabled: !snapshot.isSyncing,
        child: Material(
          key: const ValueKey('icloud-home-status-pill'),
          type: MaterialType.transparency,
          child: InkWell(
            splashFactory: HomeStudioErgonomics.splashFactoryFor(
              theme.platform,
            ),
            borderRadius: BorderRadius.circular(OpennoteTokens.radiusPill),
            onTap: snapshot.isSyncing
                ? null
                : () {
                    unawaited(AppleHaptics.light());
                    unawaited(
                      ICloudSyncService.instance.syncNow(
                        localRootPath: FileManager.documentsDirectory,
                      ),
                    );
                  },
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: OpennoteTokens.cardSurface(
                      scheme.brightness,
                    ).withValues(alpha: isDark ? 0.88 : 0.92),
                    borderRadius: BorderRadius.circular(
                      OpennoteTokens.radiusPill,
                    ),
                    border: Border.fromBorderSide(
                      HomeStudioErgonomics.cardHairlineBorder(scheme),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (snapshot.isSyncing)
                          const CupertinoActivityIndicator(radius: 7)
                        else
                          Icon(
                            isError
                                ? CupertinoIcons.exclamationmark_circle_fill
                                : CupertinoIcons.cloud_fill,
                            size: 15,
                            color: accentColor,
                          ),
                        const SizedBox(width: 7),
                        Text(
                          label,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.1,
                            fontFeatures: const [FontFeature.tabularFigures()],
                            color: scheme.onSurface.withValues(alpha: 0.86),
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
    );
  }
}
