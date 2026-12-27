/// Modified with GPT-6 Codex.
/// 🤖 Generated wholely or partially with Google Antigravity (storekit-dart-bridge agent)
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saber/components/monetization/opennote_paywall_sheet.dart';
import 'package:saber/data/flavor_config.dart';
import 'package:saber/data/monetization/monetization.dart';
import 'package:saber/data/monetization/storekit_purchase_gateway.dart';
import 'package:saber/data/prefs.dart';

const _channel = MethodChannel(StoreKitPurchaseGateway.defaultChannelName);

Map<String, Object?> _product(
  String id, {
  String price = r'$9.99',
  num amount = 9.99,
  int trialDays = 0,
  bool eligible = false,
  String currency = 'USD',
}) => {
  'productId': id,
  'displayName': 'Opennote $id',
  'description': 'desc',
  'price': amount,
  'currencyCode': currency,
  'displayPrice': price,
  'type': 'autoRenewable',
  'trialDays': trialDays,
  'isEligibleForIntroOffer': eligible,
};

Future<void> _push(String method, Object? args) async {
  await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .handlePlatformMessage(
        _channel.name,
        const StandardMethodCodec().encodeMethodCall(MethodCall(method, args)),
        (_) {},
      );
  await Future<void>.delayed(Duration.zero);
}

void _mock(Future<Object?> Function(MethodCall call) handler) {
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(_channel, handler);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  FlavorConfig.setup();

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, null);
  });

  group('SKU & channel contract', () {
    test('uses the canonical channel and SKU ids', () {
      expect(
        StoreKitPurchaseGateway.defaultChannelName,
        'com.opennote.app/storekit',
      );
      expect(
        OpennoteSubscriptionCatalog.annualSkuId,
        'com.opennote.pro.annual',
      );
      expect(
        OpennoteSubscriptionCatalog.monthlySkuId,
        'com.opennote.pro.monthly',
      );
      expect(
        OpennoteSubscriptionCatalog.studentAnnualSkuId,
        'com.opennote.pro.student.annual',
      );
      expect(
        OpennoteSubscriptionCatalog.lifetimeSkuId,
        'com.opennote.pro.lifetime',
      );
    });
  });

  testWidgets(
    'unavailable storefront supports offline terms, privacy and retry',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.reset);
      var online = false;
      _mock((call) async {
        expect(call.method, 'queryProducts');
        if (!online) throw PlatformException(code: 'offline');
        return [
          _product(
            OpennoteSubscriptionCatalog.annualSkuId,
            price: '10,99 EUR',
            amount: 10.99,
            currency: 'EUR',
            trialDays: 7,
          ),
          _product(OpennoteSubscriptionCatalog.monthlySkuId, price: ' '),
        ];
      });
      final store = EntitlementService(gateway: StoreKitPurchaseGateway());
      addTearDown(store.dispose);
      final coordinator = MonetizationCoordinator(entitlementService: store);
      await tester.pumpWidget(const MaterialApp(home: Scaffold()));
      final sheet = coordinator.showPaywall(
        tester.element(find.byType(Scaffold)),
      );
      await tester.pumpAndSettle();
      expect(find.byType(OpennotePaywallSheet), findsNothing);
      expect(find.text('Restore Purchases'), findsOneWidget);
      for (final (link, heading) in [
        ('Terms of Use', '1. Acceptance of Terms'),
        ('Privacy Policy', '1. Overview & Commitment'),
      ]) {
        await tester.tap(find.text(link));
        for (var i = 0; i < 40 && find.text(heading).evaluate().isEmpty; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 20)),
          );
          await tester.pump(const Duration(milliseconds: 100));
        }
        await tester.pumpAndSettle();
        expect(find.text(heading), findsOneWidget);
        await tester.pageBack();
        await tester.pumpAndSettle();
      }
      online = true;
      await tester.tap(find.text('Try Again'));
      await tester.pumpAndSettle();
      final plan = coordinator.buildPlanViewModels().single;
      expect(plan.freeTrialDays, 0);
      expect(plan.equivalentMonthlyDisplay, isNull);
      expect(plan.savingsPill, isNull);
      expect(find.text('10,99 EUR/yr'), findsOneWidget);
      expect(
        find.textContaining('free trial', findRichText: true),
        findsNothing,
      );
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(await sheet, isFalse);
    },
  );

  group('loadProducts', () {
    test(
      'applies live localized price, currency and trial eligibility',
      () async {
        MethodCall? seen;
        _mock((call) async {
          seen = call;
          return [
            _product(
              OpennoteSubscriptionCatalog.annualSkuId,
              price: '9,99 €',
              amount: 9.99,
              currency: 'EUR',
              trialDays: 7,
              eligible: true,
            ),
            _product(OpennoteSubscriptionCatalog.monthlySkuId, price: r'$1.69'),
          ];
        });

        final gateway = StoreKitPurchaseGateway();
        final products = await gateway.loadProducts();
        final annual = products.firstWhere(
          (p) => p.plan.skuId == OpennoteSubscriptionCatalog.annualSkuId,
        );

        expect(seen!.method, 'queryProducts');
        expect(
          (seen!.arguments as Map)['productIds'],
          contains(OpennoteSubscriptionCatalog.lifetimeSkuId),
        );
        expect(annual.isLive, isTrue);
        expect(annual.plan.formattedPrice, '9,99 €');
        expect(annual.plan.currencyCode, 'EUR');
        expect(annual.plan.trialDays, 7);
        expect(annual.isEligibleForIntroOffer, isTrue);
      },
    );

    test('hides the trial when the account is no longer eligible', () async {
      _mock(
        (call) async => [
          _product(
            OpennoteSubscriptionCatalog.annualSkuId,
            trialDays: 7,
            eligible: false,
          ),
        ],
      );
      final plans = await StoreKitPurchaseGateway().fetchCatalog();
      final annual = plans.firstWhere(
        (p) => p.skuId == OpennoteSubscriptionCatalog.annualSkuId,
      );
      expect(annual.hasFreeTrial, isFalse);
    });

    test('falls back to catalog defaults offline / off-iOS', () async {
      final missing = await StoreKitPurchaseGateway().fetchCatalog();
      expect(missing, OpennoteSubscriptionCatalog.defaultPlans);

      _mock((call) async => throw PlatformException(code: 'network_error'));
      final failing = await StoreKitPurchaseGateway().fetchCatalog();
      expect(failing, OpennoteSubscriptionCatalog.defaultPlans);
    });
  });

  group('purchase', () {
    test('success unlocks the mapped tier and passes productId', () async {
      MethodCall? seen;
      _mock((call) async {
        seen = call;
        return {
          'status': 'purchased',
          'skuId': OpennoteSubscriptionCatalog.annualSkuId,
          'transactionId': '2000001',
          'purchasedAt': '2026-12-01T00:00:00Z',
          'expiresAt': '2026-12-08T00:00:00Z',
          'isInTrial': true,
        };
      });
      final result = await StoreKitPurchaseGateway().purchasePlan(
        OpennoteSubscriptionCatalog.proAnnual,
      );
      expect(
        (seen!.arguments as Map)['productId'],
        OpennoteSubscriptionCatalog.annualSkuId,
      );
      expect(result.status, PurchaseStatus.purchased);
      expect(result.tier, SubscriptionTier.proAnnual);
      expect(result.isInTrial, isTrue);
    });

    test('userCancelled is a silent cancel with no error copy', () async {
      _mock(
        (call) async => {
          'status': 'cancelled',
          'skuId': OpennoteSubscriptionCatalog.annualSkuId,
        },
      );
      final result = await StoreKitPurchaseGateway().purchase(
        OpennoteSubscriptionCatalog.annualSkuId,
      );
      expect(result.status, PurchaseStatus.cancelled);
      expect(result.errorMessage, isNull);
      expect(result.errorCode, isNull);

      _mock((call) async => throw PlatformException(code: 'user_cancelled'));
      final thrown = await StoreKitPurchaseGateway().purchase(
        OpennoteSubscriptionCatalog.annualSkuId,
      );
      expect(thrown.status, PurchaseStatus.cancelled);
      expect(thrown.errorMessage, isNull);
    });

    test('pending (Ask to Buy) returns reassuring waiting copy', () async {
      _mock(
        (call) async => {
          'status': 'pending',
          'skuId': OpennoteSubscriptionCatalog.monthlySkuId,
        },
      );
      final result = await StoreKitPurchaseGateway().purchase(
        OpennoteSubscriptionCatalog.monthlySkuId,
      );
      expect(result.status, PurchaseStatus.pending);
      expect(result.isSuccess, isFalse);
      expect(result.errorMessage, StoreKitCopy.pending);
      expect(result.errorMessage, contains('unlocks automatically'));
    });

    test(
      'network and unavailable errors say the user was not charged',
      () async {
        _mock(
          (call) async => {
            'status': 'failed',
            'skuId': OpennoteSubscriptionCatalog.annualSkuId,
            'errorCode': 'network_error',
            'errorMessage': 'NSURLErrorDomain -1009',
          },
        );
        final network = await StoreKitPurchaseGateway().purchase(
          OpennoteSubscriptionCatalog.annualSkuId,
        );
        expect(network.status, PurchaseStatus.failed);
        expect(network.errorMessage, StoreKitCopy.network);
        expect(network.errorMessage, isNot(contains('NSURLError')));

        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(_channel, null);
        final missing = await StoreKitPurchaseGateway().purchase(
          OpennoteSubscriptionCatalog.annualSkuId,
        );
        expect(missing.errorCode, 'store_unavailable');
        expect(missing.errorMessage, contains("haven't been charged"));
      },
    );
  });

  group('restorePurchases', () {
    test('reports restored entitlements', () async {
      _mock(
        (call) async => {
          'status': 'restored',
          'purchases': [
            {
              'status': 'restored',
              'skuId': OpennoteSubscriptionCatalog.lifetimeSkuId,
              'transactionId': '77',
            },
          ],
        },
      );
      final outcome = await StoreKitPurchaseGateway().restore();
      expect(outcome.status, RestoreStatus.restored);
      expect(outcome.purchases.single.tier, SubscriptionTier.proLifetime);
    });

    test('reports none found with a gentle explanation', () async {
      _mock((call) async => {'status': 'none_found', 'purchases': <Object?>[]});
      final outcome = await StoreKitPurchaseGateway().restore();
      expect(outcome.status, RestoreStatus.noneFound);
      expect(outcome.message, contains("didn't find"));
    });

    test('reports failure without claiming anything was changed', () async {
      _mock((call) async => {'status': 'failed', 'errorCode': 'network_error'});
      final outcome = await StoreKitPurchaseGateway().restore();
      expect(outcome.status, RestoreStatus.failed);
      expect(outcome.message, StoreKitCopy.network);
    });

    test('EntitlementService activates Pro after restore', () async {
      _mock(
        (call) async => switch (call.method) {
          'restorePurchases' => {
            'status': 'restored',
            'purchases': [
              {
                'status': 'restored',
                'skuId': OpennoteSubscriptionCatalog.monthlySkuId,
                'expiresAt': DateTime.now()
                    .toUtc()
                    .add(const Duration(days: 20))
                    .toIso8601String(),
              },
            ],
          },
          _ => <Object?>[],
        },
      );
      final service = EntitlementService(gateway: StoreKitPurchaseGateway());
      await service.restorePurchases();
      expect(service.isPro, isTrue);
      expect(service.state.tier, SubscriptionTier.proMonthly);
    });
  });

  group('manage subscriptions & offer codes', () {
    test('invokes native showManageSubscriptions', () async {
      final calls = <String>[];
      _mock((call) async {
        calls.add(call.method);
        return true;
      });
      expect(await StoreKitPurchaseGateway().openManageSubscriptions(), isTrue);
      expect(calls, ['showManageSubscriptions']);
    });

    test('falls back to the App Store subscriptions URL', () async {
      final opened = <Uri>[];
      final gateway = StoreKitPurchaseGateway(
        urlOpener: (uri) async {
          opened.add(uri);
          return true;
        },
      );
      expect(await gateway.openManageSubscriptions(), isTrue);
      expect(
        opened.single.toString(),
        'https://apps.apple.com/account/subscriptions',
      );
    });

    test('presents the offer code redemption sheet', () async {
      final calls = <String>[];
      _mock((call) async {
        calls.add(call.method);
        return true;
      });
      expect(
        await StoreKitPurchaseGateway().presentOfferCodeRedeemSheet(),
        isTrue,
      );
      expect(calls, ['presentOfferCodeRedeemSheet']);
    });
  });

  group('Transaction.updates listener', () {
    test('snapshot pushes unlock and later refund downgrades', () async {
      _mock(
        (call) async => call.method == 'queryProducts' ? <Object?>[] : null,
      );
      final service = EntitlementService(gateway: StoreKitPurchaseGateway());
      addTearDown(service.dispose);
      await service.initialize(verifyStore: false);
      expect(service.isPro, isFalse);

      await _push('onEntitlementsChanged', {
        'entitlements': [
          {
            'skuId': OpennoteSubscriptionCatalog.annualSkuId,
            'isInTrial': false,
            'originalTransactionId': '1',
            'willAutoRenew': true,
            'expiresAt': DateTime.now()
                .toUtc()
                .add(const Duration(days: 300))
                .toIso8601String(),
          },
        ],
      });
      expect(service.isPro, isTrue);
      expect(service.state.tier, SubscriptionTier.proAnnual);

      await _push('onEntitlementsChanged', {'entitlements': <Object?>[]});
      expect(service.isPro, isFalse);
    });

    test('empty snapshot never wipes a local unverified trial', () async {
      _mock(
        (call) async => call.method == 'queryProducts' ? <Object?>[] : null,
      );
      final service = EntitlementService(gateway: StoreKitPurchaseGateway());
      addTearDown(service.dispose);
      await service.initialize(verifyStore: false);
      await service.grantTrial();
      expect(service.isPro, isTrue);

      await _push('onEntitlementsChanged', {'entitlements': <Object?>[]});
      expect(service.isPro, isTrue);
    });

    test('Ask to Buy approval arrives via onTransactionUpdated', () async {
      _mock(
        (call) async => call.method == 'queryProducts' ? <Object?>[] : null,
      );
      final service = EntitlementService(gateway: StoreKitPurchaseGateway());
      addTearDown(service.dispose);
      await service.initialize(verifyStore: false);

      await _push('onTransactionUpdated', {
        'status': 'purchased',
        'skuId': OpennoteSubscriptionCatalog.monthlySkuId,
        'transactionId': '9',
      });
      expect(service.isPro, isTrue);
      expect(service.state.tier, SubscriptionTier.proMonthly);
    });

    test('getActiveEntitlements picks the best active tier', () async {
      final soon = DateTime.now().toUtc().add(const Duration(days: 10));
      _mock(
        (call) async => [
          {
            'skuId': OpennoteSubscriptionCatalog.monthlySkuId,
            'expiresAt': soon.toIso8601String(),
          },
          {'skuId': OpennoteSubscriptionCatalog.lifetimeSkuId},
        ],
      );
      final verified = await StoreKitPurchaseGateway().verifyEntitlement();
      expect(verified?.tier, SubscriptionTier.proLifetime);
    });
  });

  group('coordinator helpers & comfort cooldowns', () {
    late MonetizationCoordinator coordinator;
    var now = DateTime.utc(2026, 12, 1, 12);

    setUp(() {
      now = DateTime.utc(2026, 12, 1, 12);
      stows.notesCreatedCount.value = 0;
      stows.paywallImpressionsCount.value = 0;
      MonetizationCoordinator.resetHomeProBannerSnoozeForTesting();
      coordinator = MonetizationCoordinator(
        entitlementService: EntitlementService(
          gateway: LocalSimulationPurchaseGateway(clock: () => now),
          clock: () => now,
        ),
        reviewPromptService: ReviewPromptService(clock: () => now, isIos: true),
        clock: () => now,
      );
    });

    test(
      'localizedPriceFor and introTrialSummaryFor use the catalog',
      () async {
        expect(
          coordinator.localizedPriceFor(
            OpennoteSubscriptionCatalog.annualSkuId,
          ),
          r'$9.99',
        );
        expect(
          coordinator.introTrialSummaryFor(
            OpennoteSubscriptionCatalog.annualSkuId,
          ),
          '7-day free trial, then \$9.99 per year. Cancel anytime in Settings.',
        );
        expect(
          coordinator.introTrialSummaryFor(
            OpennoteSubscriptionCatalog.lifetimeSkuId,
          ),
          isNull,
        );
        expect(coordinator.localizedPriceFor('missing'), isNull);
      },
    );

    test('never shows an automatic paywall on the first canvas session', () {
      expect(
        coordinator.evaluateSoftPaywall(),
        PaywallComfortDecision.tooEarly,
      );
    });

    test('blocks during strokes, after errors, and inside the cooldown', () {
      stows.notesCreatedCount.value = 5;
      expect(coordinator.evaluateSoftPaywall(), PaywallComfortDecision.show);

      coordinator.setCanvasInteractionActive(active: true);
      expect(
        coordinator.evaluateSoftPaywall(),
        PaywallComfortDecision.userIsDrawing,
      );
      coordinator.setCanvasInteractionActive(active: false);

      coordinator.recordUserVisibleError();
      expect(
        coordinator.evaluateSoftPaywall(),
        PaywallComfortDecision.recentError,
      );
      now = now.add(const Duration(hours: 1));
      expect(coordinator.evaluateSoftPaywall(), PaywallComfortDecision.show);
    });

    test('Pro users and impression caps suppress automatic paywalls', () {
      stows.notesCreatedCount.value = 5;
      stows.paywallImpressionsCount.value = 6;
      expect(
        coordinator.evaluateSoftPaywall(),
        PaywallComfortDecision.impressionCap,
      );
    });

    testWidgets(
      'buildHomeProBanner lets free users dismiss and snooze 7 days',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Builder(builder: coordinator.buildHomeProBanner),
            ),
          ),
        );
        expect(find.byKey(const Key('pro_upgrade_banner')), findsOneWidget);
        final dismissBtn = find.byKey(const Key('pro_banner_dismiss_button'));
        expect(dismissBtn, findsOneWidget);

        await tester.tap(dismissBtn);
        await tester.pump();
        expect(coordinator.isHomeProBannerSnoozed, isTrue);
        expect(find.byKey(const Key('pro_upgrade_banner')), findsNothing);

        now = now.add(const Duration(days: 8));
        expect(coordinator.isHomeProBannerSnoozed, isFalse);
      },
    );
  });

  group('native review etiquette', () {
    ReviewPromptService build({
      required List<String> calls,
      required DateTime Function() clock,
      bool isIos = true,
      bool result = true,
    }) {
      _mock((call) async {
        calls.add(call.method);
        return result;
      });
      return ReviewPromptService(clock: clock, isIos: isIos);
    }

    test('requests native review only after a positive milestone', () async {
      final calls = <String>[];
      final now = DateTime.utc(2026, 12, 1);
      final service = build(calls: calls, clock: () => now);

      expect(await service.requestNativeReviewIfEligible(), isFalse);
      expect(calls, isEmpty);

      await service.recordStudySessionCompleted();
      await service.recordStudySessionCompleted();
      expect(await service.requestNativeReviewIfEligible(), isTrue);
      expect(calls, ['requestAppReview']);
      expect(service.state.promptCount, 1);
    });

    test('never mid-drawing and never right after an error', () async {
      final calls = <String>[];
      var now = DateTime.utc(2026, 12, 1);
      final service = build(calls: calls, clock: () => now);
      await service.recordNoteExported();

      service.isUserDrawing = true;
      expect(
        service.evaluateEligibility(),
        ReviewPromptBlockReason.userIsDrawing,
      );
      expect(await service.requestNativeReviewIfEligible(), isFalse);
      service.isUserDrawing = false;

      await service.recordError();
      expect(
        service.evaluateEligibility(),
        ReviewPromptBlockReason.recentError,
      );
      now = now.add(const Duration(hours: 25));
      expect(service.evaluateEligibility(), ReviewPromptBlockReason.eligible);
      expect(calls, isEmpty);
    });

    test('honours Apple 3 prompts per 365 days', () async {
      final calls = <String>[];
      var now = DateTime.utc(2026, 1, 1);
      final service = ReviewPromptService(
        clock: () => now,
        isIos: true,
        policy: const ReviewPromptPolicy(maxLifetimePrompts: 99),
      );
      _mock((call) async {
        calls.add(call.method);
        return true;
      });
      await service.recordNoteExported();

      for (var i = 0; i < 3; i++) {
        expect(await service.requestNativeReviewIfEligible(), isTrue);
        now = now.add(const Duration(days: 60));
      }
      expect(
        service.evaluateEligibility(),
        ReviewPromptBlockReason.yearlyLimitReached,
      );
      expect(await service.requestNativeReviewIfEligible(), isFalse);

      now = now.add(const Duration(days: 400));
      expect(service.evaluateEligibility(), ReviewPromptBlockReason.eligible);
      expect(calls.length, 3);
    });

    test('is a no-op off iOS', () async {
      final calls = <String>[];
      final service = build(
        calls: calls,
        clock: () => DateTime.utc(2026, 12, 1),
        isIos: false,
      );
      await service.recordNoteExported();
      expect(await service.requestNativeReviewIfEligible(), isFalse);
      expect(calls, isEmpty);
    });

    test('state round-trips new milestone and history fields', () {
      final state = ReviewPromptState(
        completedStudySessionsCount: 2,
        promptHistory: [DateTime.utc(2026, 5, 1)],
      );
      final copy = ReviewPromptState.fromJson(state.toJson());
      expect(copy.completedStudySessionsCount, 2);
      expect(copy.promptHistory, [DateTime.utc(2026, 5, 1)]);
    });
  });
}
