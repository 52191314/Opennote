/// Modified with GPT-6 Codex.
/// 🤖 Generated wholely or partially with Antigravity; Google DeepMind
library;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saber/components/monetization/monetization_ui.dart';
import 'package:saber/data/haptics/apple_haptics.dart';

void main() {
  Widget wrapAppleTheme(
    Widget child, {
    Brightness brightness = Brightness.light,
    TargetPlatform platform = TargetPlatform.iOS,
  }) {
    return MaterialApp(
      theme: ThemeData(
        useMaterial3: true,
        platform: platform,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF3B5BDB),
          brightness: brightness,
        ),
      ),
      home: Scaffold(body: child),
    );
  }

  void setSurfaceSize(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  }

  setUp(() {
    AppleHaptics.resetForTesting();
    AppleHaptics.debugPlatformOverride = TargetPlatform.iOS;
  });

  tearDown(AppleHaptics.resetForTesting);

  group('Apple Guideline 3.1.1 & 3.1.2 Paywall Compliance', () {
    testWidgets(
      'close button is immediately visible, >=44pt, and tappable on first frame',
      (tester) async {
        setSurfaceSize(tester, const Size(393, 852));
        final haptics = <AppleHapticType>[];
        AppleHaptics.debugHandler = haptics.add;
        var dismissed = false;

        await tester.pumpWidget(
          wrapAppleTheme(
            OpennotePaywallSheet(
              paywallContext: PaywallContext.forTrigger(
                PaywallTriggerContext.generalUpgrade,
              ),
              onDismiss: () => dismissed = true,
            ),
          ),
        );

        final closeFinder = find.byKey(const Key('paywall_close_button'));
        expect(closeFinder, findsOneWidget);
        expect(find.byKey(const Key('paywall_sheet_grabber')), findsOneWidget);

        final closeSize = tester.getSize(closeFinder);
        expect(closeSize.width, greaterThanOrEqualTo(44));
        expect(closeSize.height, greaterThanOrEqualTo(44));

        await tester.tap(closeFinder);
        await tester.pump();

        expect(dismissed, isTrue);
        expect(haptics, contains(AppleHapticType.light));
      },
    );

    testWidgets(
      'displays prominent total price, monthly equivalent, billing period, and triggers selection haptics',
      (tester) async {
        setSurfaceSize(tester, const Size(430, 932));
        final haptics = <AppleHapticType>[];
        AppleHaptics.debugHandler = haptics.add;
        PaywallPlanViewModel? selectedPlan;

        await tester.pumpWidget(
          wrapAppleTheme(
            OpennotePaywallSheet(
              paywallContext: PaywallContext.forTrigger(
                PaywallTriggerContext.onboardingTrial,
              ),
              onSelectPlan: (plan) => selectedPlan = plan,
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Annual plan displays Best Value pill, total annual price, monthly equivalent, and cadence.
        expect(find.text('Best Value · Save 50%'), findsOneWidget);
        expect(find.text(r'$9.99/yr'), findsOneWidget);
        expect(find.text(r'$0.83/mo'), findsOneWidget);
        expect(find.text('Billed annually'), findsOneWidget);

        expect(
          find.textContaining('at least 24 hours before the trial ends'),
          findsOneWidget,
        );
        expect(find.textContaining(r'($0)'), findsNothing);
        // Reassurance strip beneath CTA.
        expect(
          find.text(
            '7-day free trial · Cancel anytime in Apple Settings · Private & ad-free',
          ),
          findsOneWidget,
        );

        // Switch to Monthly plan and verify haptic + updated disclosure.
        final monthlyCard = find.byKey(
          const Key('paywall_plan_opennote_pro_monthly'),
        );
        await tester.ensureVisible(monthlyCard);
        await tester.tap(monthlyCard);
        await tester.pumpAndSettle();

        expect(selectedPlan?.id, 'opennote_pro_monthly');
        expect(haptics, contains(AppleHapticType.selection));
        expect(find.text(r'$1.69/mo'), findsOneWidget);
        expect(find.text('Billed monthly'), findsWidgets);
        expect(
          find.text('Cancel anytime in Apple Settings · Private & ad-free'),
          findsOneWidget,
        );

        // Switch to Lifetime plan and verify one-time disclosure.
        final lifetimeCard = find.byKey(
          const Key('paywall_plan_opennote_pro_lifetime'),
        );
        await tester.ensureVisible(lifetimeCard);
        await tester.tap(lifetimeCard);
        await tester.pumpAndSettle();

        expect(selectedPlan?.id, 'opennote_pro_lifetime');
        expect(find.text(r'$23.99'), findsOneWidget);
        expect(find.text('One-time purchase'), findsOneWidget);
        expect(
          find.text('One-time purchase · Yours forever · Private & ad-free'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'displays Apple Guideline 3.1.2 auto-renewal disclosure, Restore Purchases, Terms of Use, and Privacy Policy without Play Store leakage',
      (tester) async {
        setSurfaceSize(tester, const Size(430, 932));
        var restored = false;
        var termsOpened = false;
        var privacyOpened = false;
        var redeemOpened = false;

        await tester.pumpWidget(
          wrapAppleTheme(
            OpennotePaywallSheet(
              paywallContext: PaywallContext.forTrigger(
                PaywallTriggerContext.generalUpgrade,
              ),
              onRestore: () => restored = true,
              onOpenTerms: () => termsOpened = true,
              onOpenPrivacy: () => privacyOpened = true,
              onRedeemOfferCode: () => redeemOpened = true,
            ),
          ),
        );
        await tester.pumpAndSettle();

        final disclosureFinder = find.byKey(
          const Key('paywall_auto_renewal_disclosure'),
        );
        expect(disclosureFinder, findsOneWidget);
        final disclosureText = tester.widget<Text>(disclosureFinder).data!;
        expect(disclosureText, contains('Apple ID account'));
        expect(disclosureText, contains('automatically renews'));
        expect(
          disclosureText,
          contains('24 hours before the end of the current period'),
        );
        expect(disclosureText, contains('Apple Account Settings'));
        expect(disclosureText, contains(r'$9.99/yr'));
        expect(disclosureText.toLowerCase(), isNot(contains('play store')));
        expect(disclosureText.toLowerCase(), isNot(contains('google play')));

        // No Play Store leakage anywhere on iOS paywall.
        expect(find.textContaining('Play Store'), findsNothing);
        expect(find.textContaining('Google Play'), findsNothing);

        // Mandatory links present and wired.
        expect(find.text('Restore Purchases'), findsOneWidget);
        expect(find.text('Terms of Use'), findsOneWidget);
        expect(find.text('Privacy Policy'), findsOneWidget);
        expect(find.text('Redeem Code'), findsOneWidget);

        await tester.tap(find.byKey(const Key('paywall_restore_button')));
        await tester.tap(find.byKey(const Key('paywall_terms_button')));
        await tester.tap(find.byKey(const Key('paywall_privacy_button')));
        await tester.tap(find.byKey(const Key('paywall_redeem_button')));
        await tester.pump();

        expect(restored, isTrue);
        expect(termsOpened, isTrue);
        expect(privacyOpened, isTrue);
        expect(redeemOpened, isTrue);
      },
    );

    testWidgets(
      'handles trial-ineligible annual plan cleanly without trial copy',
      (tester) async {
        setSurfaceSize(tester, const Size(430, 932));
        final nonTrialAnnual = OpennotePaywallDefaults.defaultAnnualPlan
            .copyWith(
              freeTrialDays: 0,
              billingFootnote: r'Billed annually at $9.99/yr · Cancel anytime',
            );

        await tester.pumpWidget(
          wrapAppleTheme(
            OpennotePaywallSheet(
              paywallContext: PaywallContext.forTrigger(
                PaywallTriggerContext.generalUpgrade,
              ),
              plans: [
                nonTrialAnnual,
                OpennotePaywallDefaults.defaultMonthlyPlan,
              ],
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('paywall_trial_timeline')), findsNothing);
        expect(find.text('Continue with Annual'), findsOneWidget);
        expect(
          find.text('Cancel anytime in Apple Settings · Private & ad-free'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'handles user-cancelled silently, Ask-to-Buy pending calmly, restoring spinner on iOS, and active Pro state',
      (tester) async {
        setSurfaceSize(tester, const Size(430, 932));

        // 1. User cancelled: zero error banner, CTA remains enabled.
        await tester.pumpWidget(
          wrapAppleTheme(
            OpennotePaywallSheet(
              paywallContext: PaywallContext.forTrigger(
                PaywallTriggerContext.generalUpgrade,
              ),
              purchaseState: PaywallPurchaseState.cancelled,
              errorMessage: 'Should not appear on cancel',
              onPurchase: (_) {},
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('paywall_error_banner')), findsNothing);
        expect(find.byKey(const Key('paywall_pending_banner')), findsNothing);
        expect(find.text('Should not appear on cancel'), findsNothing);
        final ctaButton = tester.widget<FilledButton>(
          find.byKey(const Key('paywall_primary_cta')),
        );
        expect(ctaButton.onPressed, isNotNull);

        // 2. Ask to Buy pending: calm pending banner + close button stays active.
        var closedWhilePending = false;
        await tester.pumpWidget(
          wrapAppleTheme(
            OpennotePaywallSheet(
              paywallContext: PaywallContext.forTrigger(
                PaywallTriggerContext.generalUpgrade,
              ),
              purchaseState: PaywallPurchaseState.pending,
              onDismiss: () => closedWhilePending = true,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('paywall_pending_banner')), findsOneWidget);
        expect(find.byKey(const Key('paywall_error_banner')), findsNothing);
        expect(find.textContaining('Ask to Buy'), findsOneWidget);
        expect(find.text('Waiting for Approval'), findsOneWidget);

        await tester.tap(find.byKey(const Key('paywall_close_button')));
        await tester.pump();
        expect(closedWhilePending, isTrue);

        // 3. Restoring state renders CupertinoActivityIndicator on iOS.
        await tester.pumpWidget(
          wrapAppleTheme(
            OpennotePaywallSheet(
              paywallContext: PaywallContext.forTrigger(
                PaywallTriggerContext.generalUpgrade,
              ),
              purchaseState: PaywallPurchaseState.restoring,
              onRestore: () {},
            ),
          ),
        );
        await tester.pump();

        expect(find.text('Restoring...'), findsOneWidget);
        expect(find.byType(CupertinoActivityIndicator), findsOneWidget);

        // 4. Calm status message after restore with no purchases found.
        await tester.pumpWidget(
          wrapAppleTheme(
            OpennotePaywallSheet(
              paywallContext: PaywallContext.forTrigger(
                PaywallTriggerContext.generalUpgrade,
              ),
              purchaseState: PaywallPurchaseState.idle,
              statusMessage:
                  'No active Pro subscription found on this Apple ID.',
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('paywall_status_banner')), findsOneWidget);
        expect(find.byKey(const Key('paywall_error_banner')), findsNothing);
        expect(
          find.text('No active Pro subscription found on this Apple ID.'),
          findsOneWidget,
        );

        // 5. Already Pro state shows active summary, Manage Subscription, and Done.
        var managed = false;
        var doneTapped = false;
        await tester.pumpWidget(
          wrapAppleTheme(
            OpennotePaywallSheet(
              paywallContext: PaywallContext.forTrigger(
                PaywallTriggerContext.generalUpgrade,
              ),
              purchaseState: PaywallPurchaseState.alreadyPro,
              activePlanLabel: 'Annual Plan · Active',
              onManageSubscription: () => managed = true,
              onDismiss: () => doneTapped = true,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('paywall_already_pro_view')),
          findsOneWidget,
        );
        expect(find.text('Opennote Pro is Active'), findsOneWidget);
        expect(find.text('Annual Plan · Active'), findsOneWidget);

        await tester.tap(
          find.byKey(const Key('paywall_manage_subscription_button')),
        );
        await tester.tap(find.byKey(const Key('paywall_done_button')));
        await tester.pump();

        expect(managed, isTrue);
        expect(doneTapped, isTrue);
      },
    );

    testWidgets(
      'suppresses Material ripples on iOS and renders split iPad layout in light and dark themes',
      (tester) async {
        setSurfaceSize(tester, const Size(1024, 768));

        for (final brightness in Brightness.values) {
          await tester.pumpWidget(
            wrapAppleTheme(
              OpennotePaywallSheet(
                paywallContext: PaywallContext.forTrigger(
                  PaywallTriggerContext.generalUpgrade,
                ),
                onPurchase: (_) {},
                onRestore: () {},
              ),
              brightness: brightness,
            ),
          );
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
          expect(
            find.byKey(const Key('paywall_auto_renewal_disclosure')),
            findsOneWidget,
          );

          final planInkWell = tester.widget<InkWell>(
            find.byKey(const Key('paywall_plan_opennote_pro_annual')),
          );
          expect(planInkWell.splashFactory, NoSplash.splashFactory);
        }
      },
    );

    testWidgets(
      'keeps post-trial billed price and period visible alongside primary CTA in compact landscape viewport (844x390)',
      (tester) async {
        const viewport = Size(844, 390);
        setSurfaceSize(tester, viewport);

        await tester.pumpWidget(
          wrapAppleTheme(
            OpennotePaywallSheet(
              paywallContext: PaywallContext.forTrigger(
                PaywallTriggerContext.generalUpgrade,
              ),
              onPurchase: (_) {},
              onRestore: () {},
              onOpenTerms: () {},
              onOpenPrivacy: () {},
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);

        final ctaFinder = find.byKey(const Key('paywall_primary_cta'));
        final footnoteFinder = find.byKey(
          const Key('paywall_billing_footnote'),
        );
        expect(ctaFinder, findsOneWidget);
        expect(footnoteFinder, findsOneWidget);
        expect(find.textContaining(r'then $9.99/yr'), findsOneWidget);

        final viewportRect = Offset.zero & viewport;
        final ctaRect = tester.getRect(ctaFinder);
        final footnoteRect = tester.getRect(footnoteFinder);
        expect(ctaRect.top, greaterThanOrEqualTo(viewportRect.top));
        expect(ctaRect.bottom, lessThanOrEqualTo(viewportRect.bottom));
        expect(footnoteRect.top, greaterThanOrEqualTo(viewportRect.top));
        expect(footnoteRect.bottom, lessThanOrEqualTo(viewportRect.bottom));
      },
    );
  });

  group('Empathetic Feature Gate, Banner & Review Comfort UX (Light & Dark)', () {
    testWidgets(
      'ProFeatureGateSheet renders warm feature showcases in Light and Dark iOS themes',
      (tester) async {
        setSurfaceSize(tester, const Size(393, 852));

        final showcases = <PaywallContext>[
          PaywallContext.infinitePaper(),
          PaywallContext.unlimitedLayers(),
          PaywallContext.studyTapePro(),
          PaywallContext.pdfStudio(),
        ];

        for (final showcase in showcases) {
          for (final brightness in Brightness.values) {
            var tried = false;
            var dismissed = false;
            var restored = false;

            await tester.pumpWidget(
              wrapAppleTheme(
                ProFeatureGateSheet(
                  paywallContext: showcase,
                  onTryPro: () => tried = true,
                  onRestore: () => restored = true,
                  onDismiss: () => dismissed = true,
                ),
                brightness: brightness,
              ),
            );
            await tester.pumpAndSettle();

            expect(tester.takeException(), isNull);
            expect(
              find.byKey(const Key('pro_gate_showcase_card')),
              findsOneWidget,
            );
            expect(find.text(showcase.lockedFeatureName!), findsOneWidget);
            expect(find.text('Not Now'), findsOneWidget);
            expect(find.textContaining('Play Store'), findsNothing);

            final closeSize = tester.getSize(
              find.byKey(const Key('pro_gate_close_button')),
            );
            expect(closeSize.width, greaterThanOrEqualTo(44));
            expect(closeSize.height, greaterThanOrEqualTo(44));

            await tester.tap(find.byKey(const Key('pro_gate_try_button')));
            await tester.tap(find.byKey(const Key('pro_gate_restore_button')));
            await tester.tap(find.byKey(const Key('pro_gate_dismiss_button')));
            await tester.pump();

            expect(tried, isTrue);
            expect(restored, isTrue);
            expect(dismissed, isTrue);
          }
        }
      },
    );

    testWidgets(
      'ProUpgradeBanner renders warm dismissible card cleanly in Light and Dark iOS themes',
      (tester) async {
        setSurfaceSize(tester, const Size(375, 812));

        for (final brightness in Brightness.values) {
          var tapped = false;
          var dismissed = false;

          await tester.pumpWidget(
            wrapAppleTheme(
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ProUpgradeBanner(
                      onTap: () => tapped = true,
                      onDismiss: () => dismissed = true,
                    ),
                    const SizedBox(height: 12),
                    const ProUpgradeBanner(isPro: true, trialDaysRemaining: 5),
                    const SizedBox(height: 12),
                    const ProUpgradeBanner(
                      isPro: true,
                      activePlanLabel: 'Annual Plan · Active',
                    ),
                  ],
                ),
              ),
              brightness: brightness,
            ),
          );
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);

          final dismissFinder = find.byKey(
            const Key('pro_banner_dismiss_button'),
          );
          final dismissSize = tester.getSize(dismissFinder);
          expect(dismissSize.width, greaterThanOrEqualTo(44));
          expect(dismissSize.height, greaterThanOrEqualTo(44));

          final bannerInk = tester.widget<InkWell>(
            find.byKey(const Key('pro_upgrade_banner')).first,
          );
          expect(bannerInk.splashFactory, NoSplash.splashFactory);

          await tester.tap(find.byKey(const Key('pro_upgrade_banner')).first);
          await tester.tap(dismissFinder);
          await tester.pump();

          expect(tapped, isTrue);
          expect(dismissed, isTrue);
        }
      },
    );

    testWidgets(
      'ReviewPromptSheet uses App Store copy with zero Play Store leakage on iOS in Light and Dark themes',
      (tester) async {
        setSurfaceSize(tester, const Size(393, 852));

        for (final brightness in Brightness.values) {
          var reviewRequested = false;
          var dismissed = false;

          await tester.pumpWidget(
            wrapAppleTheme(
              ReviewPromptSheet(
                key: ValueKey(brightness),
                onRequestStoreReview: () => reviewRequested = true,
                onDismiss: () => dismissed = true,
              ),
              brightness: brightness,
            ),
          );
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
          expect(find.byKey(const Key('review_close_button')), findsOneWidget);

          await tester.tap(find.byKey(const Key('review_love_it_button')));
          await tester.pumpAndSettle();

          expect(reviewRequested, isTrue);
          expect(find.textContaining('App Store'), findsOneWidget);
          expect(find.textContaining('Play Store'), findsNothing);
          expect(find.textContaining('Google Play'), findsNothing);

          await tester.tap(find.byKey(const Key('review_done_button')));
          await tester.pump();
          expect(dismissed, isTrue);
        }
      },
    );
  });
}
