/// 🤖 Generated wholely or partially with Gemini 4 Neon (High); Google Antigravity
/// 🤖 Modified with Claude Opus 4.5; Google Antigravity
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saber/components/editor/layer_manager.dart';
import 'package:saber/components/editor/template_picker_dialog.dart';
import 'package:saber/components/monetization/monetization_ui.dart';
import 'package:saber/components/onboarding/onboarding_models.dart';
import 'package:saber/components/settings/app_info.dart';
import 'package:saber/data/editor/editor_core_info.dart';
import 'package:saber/data/editor/page.dart';
import 'package:saber/data/flavor_config.dart';
import 'package:saber/data/monetization/monetization.dart';
import 'package:saber/data/tools/page_templates.dart';
import 'package:saber/i18n/strings.g.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  FlavorConfig.setup();

  group('Google Play Store IAP Native Readiness', () {
    test(
      'Android Gradle, Manifest, ProGuard, and MainActivity wire Play Billing v7',
      () {
        final gradle = File('android/app/build.gradle.kts').readAsStringSync();
        expect(
          gradle,
          contains('com.android.billingclient:billing-ktx:8.'),
          reason: 'Android build must depend on Google Play Billing Library v8',
        );
        expect(gradle, contains('applicationId = "com.woaiyj1314.opennote"'));

        final manifest = File(
          'android/app/src/main/AndroidManifest.xml',
        ).readAsStringSync();
        expect(
          manifest,
          contains('com.android.vending.BILLING'),
          reason: 'AndroidManifest must declare Google Play BILLING permission',
        );

        final proguard = File(
          'android/app/proguard-rules.pro',
        ).readAsStringSync();
        expect(
          proguard,
          contains('com.android.billingclient.api.**'),
          reason: 'ProGuard must preserve Play Billing client classes under R8',
        );

        final mainActivity = File(
          'android/app/src/main/kotlin/com/woaiyj1314/opennote/MainActivity.kt',
        ).readAsStringSync();
        expect(
          mainActivity,
          contains('PlayBillingManager('),
          reason:
              'MainActivity must register PlayBillingManager on FlutterEngine',
        );
        expect(
          mainActivity,
          contains('playBillingManager?.dispose()'),
          reason: 'MainActivity must clean up BillingClient in onDestroy',
        );
      },
    );

    test(
      'PlayBillingManager implements full channel contract, acknowledgment, and catalog SKUs',
      () {
        final billingKt = File(
          'android/app/src/main/kotlin/com/woaiyj1314/opennote/PlayBillingManager.kt',
        ).readAsStringSync();

        expect(
          billingKt,
          contains(StoreKitPlayBillingBridge.defaultChannelName),
        );
        for (final method in const [
          '"fetchCatalog"',
          '"purchase"',
          '"restorePurchases"',
          '"verifyEntitlement"',
          '"openManageSubscriptions"',
        ]) {
          expect(billingKt, contains(method));
        }

        expect(
          billingKt,
          contains('acknowledgePurchase'),
          reason:
              'Play Billing must acknowledge purchases to prevent 3-day auto-refunds',
        );
        expect(
          billingKt,
          contains('enableOneTimeProducts'),
          reason:
              'Billing v7 requires PendingPurchasesParams with one-time products',
        );
        expect(
          billingKt,
          contains('onEntitlementUpdated'),
          reason: 'Out-of-band pending/external purchases must notify Dart',
        );

        final catalogJson =
            jsonDecode(
                  File(
                    'docs/monetization/iap_product_catalog.json',
                  ).readAsStringSync(),
                )
                as Map<String, dynamic>;
        final products = catalogJson['products'] as List<dynamic>;
        for (final entry in products.cast<Map<String, dynamic>>()) {
          final skuId = entry['skuId'] as String;
          expect(
            billingKt,
            contains(skuId),
            reason: 'PlayBillingManager must support canonical SKU $skuId',
          );
          final playConfig = entry['googlePlayConsole'] as Map<String, dynamic>;
          final basePlanId = playConfig['basePlanId'] as String?;
          if (basePlanId != null) {
            expect(
              billingKt,
              contains(basePlanId),
              reason: 'PlayBillingManager must map Play basePlanId $basePlanId',
            );
          }
        }
      },
    );

    test(
      'Store legal URLs and Play Store listing ID match release configuration',
      () {
        expect(
          AppInfo.playStoreUrl.toString(),
          contains('id=com.woaiyj1314.opennote'),
        );
        expect(AppInfo.termsOfUseUrl.toString(), endsWith('/terms.html'));
        expect(File('docs/terms.html').existsSync(), isTrue);
        expect(
          File('docs/monetization/PLAY_STORE_IAP_CHECKLIST.md').existsSync(),
          isTrue,
        );
      },
    );
  });

  group('Play Billing Dart Lifecycle & Edge Cases', () {
    const channel = MethodChannel('com.opennote.test/play_billing_lifecycle');

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    test(
      'applies out-of-band native purchase update and revokes when store confirms free',
      () async {
        Map<String, Object?>? verifyResponse;
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, (call) async {
              switch (call.method) {
                case 'fetchCatalog':
                  return <Object?>[];
                case 'verifyEntitlement':
                  return verifyResponse;
                default:
                  return null;
              }
            });

        final bridge = StoreKitPlayBillingBridge(channel: channel);
        final service = EntitlementService(gateway: bridge);
        await service.initialize(verifyStore: false);
        expect(service.isPro, isFalse);

        // Simulate Google Play background approval pushing onEntitlementUpdated.
        await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .handlePlatformMessage(
              channel.name,
              const StandardMethodCodec().encodeMethodCall(
                const MethodCall('onEntitlementUpdated', {
                  'status': 'purchased',
                  'skuId': OpennoteSubscriptionCatalog.annualSkuId,
                  'tier': 'pro_annual',
                  'transactionId': 'GPA.1234-5678-9012-34567',
                  'isInTrial': true,
                }),
              ),
              (_) {},
            );
        await Future<void>.delayed(Duration.zero);

        expect(service.isPro, isTrue);
        expect(service.state.tier, SubscriptionTier.proAnnual);

        // Store unreachable (null) preserves cached offline Pro entitlement.
        verifyResponse = null;
        await service.verifyWithStore();
        expect(service.isPro, isTrue);

        // Store reachable and confirms zero active purchases -> revokes Pro.
        verifyResponse = {
          'tier': 'free',
          'activeSkuId': '',
          'verifiedAt': '2026-11-28T12:00:00Z',
          'isInTrial': false,
        };
        await service.verifyWithStore();
        expect(service.isPro, isFalse);
        expect(service.state.tier, SubscriptionTier.free);
      },
    );

    testWidgets(
      'paywall handles user cancellation without showing an error banner',
      (tester) async {
        tester.view.physicalSize = const Size(430, 932);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final gateway = LocalSimulationPurchaseGateway()
          ..cancelNextPurchase = true;
        final service = EntitlementService(gateway: gateway);
        final coordinator = MonetizationCoordinator(
          entitlementService: service,
        );
        await coordinator.initialize(verifyStore: false);

        late BuildContext hostContext;
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (context) {
                  hostContext = context;
                  return const SizedBox.shrink();
                },
              ),
            ),
          ),
        );

        final paywallFuture = coordinator.showPaywall(
          hostContext,
          trigger: PaywallTriggerContext.generalUpgrade,
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('paywall_primary_cta')));
        await tester.pumpAndSettle();

        expect(coordinator.isPro, isFalse);
        expect(find.text('Purchase could not be completed.'), findsNothing);
        expect(find.byType(OpennotePaywallSheet), findsOneWidget);

        await tester.tap(find.byKey(const Key('paywall_close_button')));
        await tester.pumpAndSettle();
        expect(await paywallFuture, isFalse);
      },
    );

    testWidgets(
      'pending paywall purchase shows status and auto-unlocks when onEntitlementUpdated fires',
      (tester) async {
        tester.view.physicalSize = const Size(430, 932);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, (call) async {
              switch (call.method) {
                case 'fetchCatalog':
                  return <Object?>[];
                case 'purchase':
                  return {
                    'status': 'pending',
                    'skuId': OpennoteSubscriptionCatalog.annualSkuId,
                    'tier': 'pro_annual',
                    'transactionId': 'GPA.PENDING.1',
                    'errorMessage':
                        'Purchase is pending approval in Google Play.',
                  };
                default:
                  return null;
              }
            });

        final bridge = StoreKitPlayBillingBridge(channel: channel);
        final service = EntitlementService(gateway: bridge);
        final coordinator = MonetizationCoordinator(
          entitlementService: service,
        );
        await coordinator.initialize(verifyStore: false);

        late BuildContext hostContext;
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (context) {
                  hostContext = context;
                  return const SizedBox.shrink();
                },
              ),
            ),
          ),
        );

        final paywallFuture = coordinator.showPaywall(
          hostContext,
          trigger: PaywallTriggerContext.generalUpgrade,
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('paywall_primary_cta')));
        await tester.pumpAndSettle();

        expect(coordinator.isPro, isFalse);
        expect(
          find.text('Purchase is pending approval in Google Play.'),
          findsOneWidget,
        );
        expect(find.byType(OpennotePaywallSheet), findsOneWidget);

        // Now simulate Google Play approving the pending transaction out-of-band.
        await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .handlePlatformMessage(
              channel.name,
              const StandardMethodCodec().encodeMethodCall(
                const MethodCall('onEntitlementUpdated', {
                  'status': 'purchased',
                  'skuId': OpennoteSubscriptionCatalog.annualSkuId,
                  'tier': 'pro_annual',
                  'transactionId': 'GPA.PENDING.1',
                  'purchasedAt': '2026-12-01T10:00:00Z',
                  'isInTrial': true,
                }),
              ),
              (_) {},
            );
        await tester.pumpAndSettle();

        expect(await paywallFuture, isTrue);
        expect(coordinator.isPro, isTrue);
        expect(find.byType(OpennotePaywallSheet), findsNothing);
      },
    );

    testWidgets(
      'OpennotePaywallSheet disables restore and student buttons while busy',
      (tester) async {
        tester.view.physicalSize = const Size(430, 932);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        var restoreTapped = false;
        var studentTapped = false;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: OpennotePaywallSheet(
                paywallContext: PaywallContext.forTrigger(
                  PaywallTriggerContext.generalUpgrade,
                ),
                purchaseState: PaywallPurchaseState.purchasing,
                onRestore: () => restoreTapped = true,
                onStudentDiscount: () => studentTapped = true,
              ),
            ),
          ),
        );
        await tester.pump();

        await tester.tap(find.byKey(const Key('paywall_restore_button')));
        await tester.tap(find.byKey(const Key('paywall_student_button')));
        await tester.pump();

        expect(restoreTapped, isFalse);
        expect(studentTapped, isFalse);
      },
    );

    testWidgets(
      'coordinator surfaces restore error, manage-subscriptions guidance, and onboarding trial alerts',
      (tester) async {
        tester.view.physicalSize = const Size(430, 932);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, (call) async {
              switch (call.method) {
                case 'fetchCatalog':
                  return [
                    {
                      'skuId': OpennoteSubscriptionCatalog.annualSkuId,
                      'localizedPrice': '£24.99',
                      'currencyCode': 'GBP',
                      'currencySymbol': '£',
                      'price': 24.99,
                      'trialDays': 0,
                    },
                  ];
                case 'restorePurchases':
                  throw PlatformException(
                    code: 'billing_unavailable',
                    message: 'Google Play Billing unavailable.',
                  );
                case 'openManageSubscriptions':
                  return false;
                case 'purchase':
                  return {
                    'status': 'failed',
                    'skuId': OpennoteSubscriptionCatalog.annualSkuId,
                    'errorCode': 'product_not_found',
                    'errorMessage': 'Product not configured.',
                  };
                default:
                  return null;
              }
            });

        final bridge = StoreKitPlayBillingBridge(channel: channel);
        final service = EntitlementService(gateway: bridge);
        final coordinator = MonetizationCoordinator(
          entitlementService: service,
        );
        await coordinator.initialize(verifyStore: false);

        late BuildContext hostContext;
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (context) {
                  hostContext = context;
                  return const SizedBox.shrink();
                },
              ),
            ),
          ),
        );

        // 1. Restore error surfaces real PlatformException message in dialog mode.
        final restoreFuture = coordinator.restorePurchasesWithFeedback(
          hostContext,
          presentAsDialog: true,
        );
        await tester.pumpAndSettle();
        expect(find.text('Google Play Billing unavailable.'), findsOneWidget);
        await tester.tap(find.text('OK'));
        await tester.pumpAndSettle();
        expect(await restoreFuture, isFalse);

        // 2. Onboarding trial failure shows alert instead of failing silently.
        final trialFuture = coordinator.startTrialFromOnboardingWithFeedback(
          hostContext,
          OnboardingPlanSku.annual,
          OnboardingPersona.engineeringDiagrams,
        );
        await tester.pumpAndSettle();
        expect(find.text('Subscription Unavailable'), findsOneWidget);
        expect(find.text('Product not configured.'), findsOneWidget);
        await tester.tap(find.text('OK'));
        await tester.pumpAndSettle();
        expect(await trialFuture, isFalse);

        // 3. Manage subscriptions fallback shows guidance SnackBar when native returns false.
        final managed = await coordinator.openManageSubscriptionsWithFeedback(
          hostContext,
        );
        await tester.pump();
        expect(managed, isFalse);
        expect(find.textContaining('Payments & subscriptions'), findsOneWidget);

        // 4. ProFeatureGateSheet reflects localized non-trial pricing from catalog.
        final gateFuture = coordinator.showFeatureGate(
          hostContext,
          trigger: PaywallTriggerContext.vectorBatchExport,
        );
        await tester.pumpAndSettle();
        expect(find.text('Continue with Annual'), findsOneWidget);
        expect(find.textContaining('£24.99/yr'), findsOneWidget);
        await tester.tap(find.byKey(const Key('pro_gate_dismiss_button')));
        await tester.pumpAndSettle();
        expect(await gateFuture, isFalse);

        // 5. Lifetime entitlement shows lifetime message on Manage Subscription tap.
        await service.applyExternalPurchase(
          const PurchaseResult(
            status: PurchaseStatus.purchased,
            skuId: OpennoteSubscriptionCatalog.lifetimeSkuId,
            tier: SubscriptionTier.proLifetime,
          ),
        );
        final managedLifetime = await coordinator
            .openManageSubscriptionsWithFeedback(hostContext);
        await tester.pumpAndSettle();
        expect(managedLifetime, isTrue);
        expect(find.textContaining('Opennote Pro Lifetime'), findsOneWidget);
      },
    );
  });

  group('Pro Feature Gates (Layers & Templates)', () {
    testWidgets('LayerManager gates adding a 2nd layer when isPro is false', (
      tester,
    ) async {
      final page = EditorPage();
      String? requestedFeature;

      await tester.pumpWidget(
        TranslationProvider(
          child: MaterialApp(
            home: LayerManager(
              page: page,
              onChanged: () {},
              isPro: false,
              onProFeatureRequested: (id) => requestedFeature = id,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(page.layers.length, 1);
      await tester.tap(find.byIcon(Icons.add));
      await tester.pump();

      expect(page.layers.length, 1);
      expect(requestedFeature, 'precision_drafting_layers');
    });

    testWidgets(
      'TemplatePickerDialog gates Pro templates when isPro is false and allows free templates',
      (tester) async {
        final coreInfo = EditorCoreInfo(filePath: '/test');
        coreInfo.pages.add(EditorPage());
        String? requestedFeature;
        PageTemplate? selectedTemplate;

        await tester.pumpWidget(
          TranslationProvider(
            child: MaterialApp(
              home: TemplatePickerDialog(
                coreInfo: coreInfo,
                currentPageIndex: 0,
                invert: false,
                isPro: false,
                onProFeatureRequested: (id) => requestedFeature = id,
                onTemplateSelected: (template) => selectedTemplate = template,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('PRO'), findsWidgets);

        final cornellFinder = find.text('Cornell Notes');
        await tester.ensureVisible(cornellFinder);
        await tester.tap(cornellFinder);
        await tester.pump();

        expect(selectedTemplate, isNull);
        expect(requestedFeature, 'paper_pattern_cornell');
      },
    );
  });
}
