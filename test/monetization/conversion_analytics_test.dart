/// 🤖 Generated wholely or partially with Gemini 4 Neon (Medium); Google Antigravity
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:saber/data/monetization/monetization.dart';

void main() {
  group('ConversionAnalytics', () {
    test('enforces bounded ring buffer size', () {
      var tick = DateTime.utc(2026, 6, 1);
      final analytics = ConversionAnalytics(
        maxEvents: 3,
        clock: () => tick = tick.add(const Duration(seconds: 1)),
      );

      analytics.log(ConversionEventType.onboardingStarted);
      analytics.log(ConversionEventType.personaSelected);
      analytics.log(ConversionEventType.onboardingCompleted);
      analytics.log(ConversionEventType.paywallViewed);

      expect(analytics.events, hasLength(3));
      expect(analytics.events.first.type, ConversionEventType.personaSelected);
      expect(analytics.events.last.type, ConversionEventType.paywallViewed);
    });

    test('strips sensitive PII keys from event properties', () {
      final analytics = ConversionAnalytics(
        clock: () => DateTime.utc(2026, 6, 1),
      );
      final event = analytics.log(
        ConversionEventType.planSelected,
        properties: {
          'skuId': OpennoteSubscriptionCatalog.annualSkuId,
          'email': 'user@example.com',
          'userToken': 'secret',
          'receiptData': 'raw_receipt',
          'isRecommended': true,
        },
      );

      expect(
        event.properties['skuId'],
        OpennoteSubscriptionCatalog.annualSkuId,
      );
      expect(event.properties['isRecommended'], isTrue);
      expect(event.properties.containsKey('email'), isFalse);
      expect(event.properties.containsKey('userToken'), isFalse);
      expect(event.properties.containsKey('receiptData'), isFalse);

      final roundtripped = ConversionEvent.fromJson(event.toJson());
      expect(roundtripped.type, ConversionEventType.planSelected);
      expect(
        roundtripped.properties['skuId'],
        OpennoteSubscriptionCatalog.annualSkuId,
      );
    });

    test('computes funnel conversion rates and exports JSON summary', () {
      final analytics = ConversionAnalytics(
        clock: () => DateTime.utc(2026, 6, 1),
      );

      // Empty summary should have zero rates without NaN.
      final emptySummary = analytics.summarize();
      expect(emptySummary.totalEvents, 0);
      expect(emptySummary.onboardingCompletionRate, 0.0);
      expect(emptySummary.paywallToPurchaseRate, 0.0);

      analytics.log(ConversionEventType.onboardingStarted);
      analytics.log(ConversionEventType.onboardingStarted);
      analytics.log(ConversionEventType.onboardingCompleted);
      analytics.log(ConversionEventType.proGateTriggered);
      analytics.log(ConversionEventType.proGateTriggered);
      analytics.log(ConversionEventType.paywallViewed);
      analytics.log(ConversionEventType.paywallViewed);
      analytics.log(ConversionEventType.trialStarted);
      analytics.log(ConversionEventType.purchaseSucceeded);
      analytics.log(ConversionEventType.reviewPromptShown);
      analytics.log(ConversionEventType.reviewPromptShown);
      analytics.log(ConversionEventType.reviewPromptAccepted);

      final summary = analytics.summarize();
      expect(summary.totalEvents, 12);
      expect(summary.onboardingCompletionRate, closeTo(0.5, 0.001));
      expect(summary.proGateToPaywallRate, closeTo(1.0, 0.001));
      expect(summary.paywallToTrialRate, closeTo(0.5, 0.001));
      expect(summary.paywallToPurchaseRate, closeTo(0.5, 0.001));
      expect(summary.reviewAcceptanceRate, closeTo(0.5, 0.001));

      final exported = analytics.exportSummaryJson(includeEvents: true);
      expect(exported['maxEvents'], 250);
      expect((exported['events'] as List<dynamic>), hasLength(12));
      expect((exported['summary'] as Map<String, dynamic>)['totalEvents'], 12);
    });

    test('maps funnel events to BigQuery names and sanitized parameters', () {
      final dispatched = <({String name, Map<String, Object> params})>[];
      final analytics = ConversionAnalytics(
        clock: () => DateTime.utc(2026, 6, 1),
        onEvent: (name, params) => dispatched.add((name: name, params: params)),
      );

      analytics.log(ConversionEventType.onboardingStarted);
      analytics.log(
        ConversionEventType.onboardingCompleted,
        properties: {
          'persona': 'engineer',
          'startedTrial': true,
          'skipped': false,
        },
      );
      analytics.log(
        ConversionEventType.paywallViewed,
        properties: {'trigger': 'infiniteCanvas'},
      );
      analytics.log(
        ConversionEventType.purchaseSucceeded,
        properties: {
          'skuId': OpennoteSubscriptionCatalog.annualSkuId,
          'tier': 'pro_annual',
          'isInTrial': true,
        },
      );
      analytics.log(
        ConversionEventType.purchaseFailed,
        properties: {
          'skuId': OpennoteSubscriptionCatalog.monthlySkuId,
          'errorCode': 'billing_unavailable',
        },
      );

      expect(dispatched.map((e) => e.name).toList(), [
        'onboarding_started',
        'onboarding_completed',
        'pro_upsell_viewed',
        'purchase_completed',
        'purchase_failed',
      ]);

      expect(dispatched[1].params, {
        'persona': 'engineer',
        'started_trial': 1,
        'skipped': 0,
      });
      expect(dispatched[2].params, {'trigger': 'infiniteCanvas'});
      expect(dispatched[3].params, {
        'product_id': OpennoteSubscriptionCatalog.annualSkuId,
        'granted_tier': 'pro_annual',
        'is_in_trial': 1,
      });
      expect(dispatched[4].params, {
        'product_id': OpennoteSubscriptionCatalog.monthlySkuId,
        'error_reason': 'billing_unavailable',
      });
    });

    test('enforces Firebase parameter limits and fail-open dispatch', () {
      final dispatched = <({String name, Map<String, Object> params})>[];
      final analytics = ConversionAnalytics(
        clock: () => DateTime.utc(2026, 6, 1),
        onEvent: (name, params) => dispatched.add((name: name, params: params)),
      );

      const longKey = 'veryLongCustomPropertyKeyExceedingFortyCharactersLimit';
      final longValue = 'x' * 120;
      analytics.log(
        ConversionEventType.proGateTriggered,
        properties: {
          longKey: '  $longValue  ',
          'firebase_custom': 'ok',
          'ignoredNull': null,
          'ignoredNaN': double.nan,
          'ip': '1.2.3.4',
          'userIp': '5.6.7.8',
          'ipAddress': '9.10.11.12',
        },
      );

      final params = dispatched.single.params;
      expect(params.keys.every((k) => k.length <= 40), isTrue);
      expect(params.containsKey('opennote_firebase_custom'), isTrue);
      expect(params.containsKey('ignored_null'), isFalse);
      expect(params.containsKey('ignored_na_n'), isFalse);
      expect(params.containsKey('ip'), isFalse);
      expect(params.containsKey('user_ip'), isFalse);
      expect(params.containsKey('ip_address'), isFalse);
      final longEntry = params.entries.firstWhere(
        (e) => e.key.startsWith('very_long_'),
      );
      expect((longEntry.value as String).length, 95);

      // Failing or default Firebase dispatcher never throws when uninitialized.
      final failing = ConversionAnalytics(
        onEvent: (_, _) => throw StateError('sink down'),
      );
      expect(
        () => failing.log(ConversionEventType.reviewPromptAccepted),
        returnsNormally,
      );
      final defaultSink = ConversionAnalytics();
      expect(
        () => defaultSink.log(ConversionEventType.trialStarted),
        returnsNormally,
      );
    });
  });
}
