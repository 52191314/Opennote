/// Modified with GPT-6 Codex.
/// 🤖 Generated wholely or partially with Gemini 4 Neon (Medium); Google Antigravity
/// 🤖 Modified with Claude Opus 4.5; Google Antigravity
/// 🤖 Modified with Claude Opus 5.5; Google Antigravity
/// 🤖 Modified with Gemini 4 Neon (High); Google Antigravity
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saber/components/onboarding/onboarding_trial_step.dart';
import 'package:saber/components/onboarding/onboarding_welcome_step.dart';
import 'package:saber/components/onboarding/welcome_onboarding_dialog.dart';
import 'package:saber/data/flavor_config.dart';
import 'package:saber/data/haptics/apple_haptics.dart';
import 'package:saber/data/monetization/subscription_plan.dart';
import 'package:saber/data/prefs.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  FlavorConfig.setup();

  late List<AppleHapticType> haptics;

  setUp(() {
    stows.hasSeenOnboarding.value = false;
    haptics = [];
    AppleHaptics.resetForTesting();
    AppleHaptics.debugHandler = haptics.add;
  });

  tearDown(AppleHaptics.resetForTesting);

  Widget buildHarness({
    required Widget child,
    Brightness brightness = Brightness.light,
    TargetPlatform platform = TargetPlatform.iOS,
    bool reduceMotion = false,
    double textScale = 1,
  }) {
    return MaterialApp(
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF1D4ED8),
        brightness: brightness,
        platform: platform,
      ),
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          disableAnimations: reduceMotion,
          textScaler: TextScaler.linear(textScale),
        ),
        child: app!,
      ),
      home: Scaffold(body: child),
    );
  }

  Future<void> setViewport(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  }

  Finder stepIndicator(int step) => find.byWidgetPredicate(
    (widget) =>
        widget is Semantics && widget.properties.label == 'Step $step of 4',
  );

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> advanceToTrialStep(WidgetTester tester) async {
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(stepIndicator(4), findsOneWidget);
  }

  group('OnboardingTrialPricing', () {
    test('fallback mirrors the bundled catalog', () {
      final pricing = OnboardingTrialPricing.fallback;
      expect(pricing.annualPrice, r'$9.99');
      expect(pricing.monthlyPrice, r'$1.69');
      expect(pricing.annualBillingLabel, r'$9.99/year');
      expect(pricing.monthlyBillingLabel, r'$1.69/month');
      expect(pricing.annualMonthlyEquivalent, r'$0.83/mo');
      expect(pricing.trialDays, 7);
      expect(pricing.reminderDay, 5);
      expect(pricing.annualSavingsPercent, 51);
    });

    test('uses StoreKit localized prices and trial eligibility', () {
      final pricing = OnboardingTrialPricing.fromCatalog([
        OpennoteSubscriptionCatalog.proAnnual.copyWith(
          localizedPrice: '€10,99',
          trialDays: 14,
        ),
        OpennoteSubscriptionCatalog.proMonthly.copyWith(
          localizedPrice: '€1,99',
        ),
      ]);
      expect(pricing.annualBillingLabel, '€10,99/year');
      expect(pricing.monthlyBillingLabel, '€1,99/month');
      expect(pricing.trialDays, 14);
      expect(pricing.reminderDay, 12);
      expect(
        pricing.disclosureFor(OnboardingPlanSku.annual),
        'Free for 14 days, then €10,99/year. Auto-renews until canceled.',
      );
      expect(
        pricing.disclosureFor(OnboardingPlanSku.monthly),
        '€1,99/month, billed today. Auto-renews until canceled.',
      );
    });

    test('falls back to defaults for missing plans', () {
      expect(
        OnboardingTrialPricing.fromCatalog(const []),
        OnboardingTrialPricing.fallback,
      );
    });
  });

  group('OnboardingPersona', () {
    test('offers three calm featured personas', () {
      expect(OnboardingPersona.featured.map((p) => p.title), [
        'Student & Researcher',
        'Creative & Architect',
        'Daily Journal & Work',
      ]);
    });

    test('legacy personas map to a featured family', () {
      expect(
        OnboardingPersona.pdfAnnotation.family,
        OnboardingPersona.universityNotes,
      );
      expect(
        OnboardingPersona.visualBrainstorming.family,
        OnboardingPersona.engineeringDiagrams,
      );
      for (final persona in OnboardingPersona.values) {
        expect(OnboardingPersona.featured, contains(persona.family));
        expect(persona.superpowers, hasLength(5));
      }
    });
  });

  group('OpennoteOnboardingFlow', () {
    testWidgets('full journey: welcome, persona, superpowers and trial start', (
      tester,
    ) async {
      await setViewport(tester, const Size(390, 844));
      OnboardingCompletionResult? completion;
      String? startedSku;
      OnboardingPersona? startedPersona;

      await tester.pumpWidget(
        buildHarness(
          child: OpennoteOnboardingFlow(
            onStartTrial: (sku, persona) async {
              startedSku = sku;
              startedPersona = persona;
              return true;
            },
            onCompleted: (result) => completion = result,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(stepIndicator(1), findsOneWidget);
      expect(find.text('Welcome to Opennote'), findsOneWidget);
      expect(find.text(OnboardingWelcomeStep.headline), findsOneWidget);
      expect(
        find.text('Private by design. Zero ads. Works offline.'),
        findsOneWidget,
      );
      expect(find.byType(PaperInkPreview), findsOneWidget);
      expect(find.byTooltip('Back'), findsNothing);

      await tester.tap(find.text('Get Started'));
      await tester.pumpAndSettle();
      expect(haptics, contains(AppleHapticType.light));

      expect(stepIndicator(2), findsOneWidget);
      expect(find.text('Personalize your studio'), findsOneWidget);
      expect(find.text('Student & Researcher'), findsOneWidget);
      expect(find.text('Creative & Architect'), findsOneWidget);
      expect(find.text('Daily Journal & Work'), findsOneWidget);
      expect(find.text('Ready for you: Blueprint Grid'), findsOneWidget);

      haptics.clear();
      await tester.tap(find.text('Student & Researcher'));
      await tester.pumpAndSettle();
      expect(haptics, [AppleHapticType.selection]);
      expect(find.text('Ready for you: Cornell Notes'), findsOneWidget);
      expect(find.text('Ready for you: Blueprint Grid'), findsNothing);

      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      expect(stepIndicator(3), findsOneWidget);
      expect(find.text('Feel the superpowers'), findsOneWidget);
      for (final title in [
        'Pencil Flow',
        'Infinite Canvas',
        'Study Tape',
        'Smart Shapes',
        'Private Sync',
      ]) {
        expect(find.text(title), findsOneWidget);
      }
      expect(
        tester.getTopLeft(find.text('Study Tape')).dy,
        lessThan(tester.getTopLeft(find.text('Pencil Flow')).dy),
      );

      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(stepIndicator(2), findsOneWidget);
      expect(find.text('Ready for you: Cornell Notes'), findsOneWidget);

      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      expect(stepIndicator(4), findsOneWidget);
      expect(find.text('Try Opennote Pro free for 7 days'), findsOneWidget);
      expect(find.text('Get Started'), findsNothing);
      expect(find.text('Continue'), findsNothing);

      haptics.clear();
      await tapVisible(tester, find.text('Start 7-Day Free Trial'));

      expect(haptics, contains(AppleHapticType.medium));
      expect(startedSku, OnboardingPlanSku.annual);
      expect(startedPersona, OnboardingPersona.universityNotes);
      expect(
        completion,
        const OnboardingCompletionResult(
          persona: OnboardingPersona.universityNotes,
          startedTrial: true,
          selectedPlanSku: OnboardingPlanSku.annual,
        ),
      );
    });

    testWidgets('trial step shows a transparent 3-milestone timeline on iOS', (
      tester,
    ) async {
      await setViewport(tester, const Size(390, 844));
      await tester.pumpWidget(
        buildHarness(child: const OpennoteOnboardingFlow()),
      );
      await tester.pumpAndSettle();
      await advanceToTrialStep(tester);

      expect(find.byType(TrialTimeline), findsOneWidget);
      expect(find.text('Today'), findsOneWidget);
      expect(find.text('Unlock full Opennote Pro Studio'), findsOneWidget);
      expect(find.text('Free for 7 days. No charge today.'), findsOneWidget);
      expect(find.text('Day 5'), findsOneWidget);
      expect(find.text('Decide at your pace'), findsOneWidget);
      expect(
        find.text(
          'To avoid a charge, cancel in Settings at least 24 hours before the trial ends.',
        ),
        findsOneWidget,
      );
      expect(find.text('Day 7'), findsOneWidget);
      expect(find.text('Billing starts'), findsOneWidget);
      expect(
        find.text(r'$9.99/year. Cancel anytime in Apple Settings.'),
        findsOneWidget,
      );
      expect(find.textContaining('with 1 tap'), findsNothing);
      expect(find.textContaining("We'll remind you"), findsNothing);

      expect(find.text('No charge today'), findsOneWidget);
      expect(find.text('Cancel anytime in Apple ID Settings'), findsOneWidget);
      expect(find.text('Your notes remain yours forever'), findsOneWidget);

      expect(find.text(r'$9.99/year'), findsOneWidget);
      expect(find.text(r'$1.69/month'), findsOneWidget);
      expect(find.text('Save 51%'), findsOneWidget);
      expect(
        find.text(
          r'Free for 7 days, then $9.99/year. Auto-renews until canceled.',
        ),
        findsOneWidget,
      );
      expect(find.textContaining('charged to your Apple ID'), findsOneWidget);
    });

    testWidgets(
      'price disclosure shares the viewport with the CTA in landscape',
      (tester) async {
        await setViewport(tester, const Size(844, 390));
        await tester.pumpWidget(
          buildHarness(child: const OpennoteOnboardingFlow()),
        );
        await tester.pumpAndSettle();
        await advanceToTrialStep(tester);

        final cta = find.text('Start 7-Day Free Trial');
        await tester.ensureVisible(cta);
        await tester.pumpAndSettle();
        final disclosure = find.text(
          r'Free for 7 days, then $9.99/year. Auto-renews until canceled.',
        );
        final viewport = Offset.zero & tester.view.physicalSize;
        expect(viewport.contains(tester.getCenter(cta)), isTrue);
        expect(viewport.contains(tester.getCenter(disclosure)), isTrue);
      },
    );

    testWidgets('uses Google Play wording on Android', (tester) async {
      await setViewport(tester, const Size(390, 844));
      await tester.pumpWidget(
        buildHarness(
          platform: TargetPlatform.android,
          child: const OpennoteOnboardingFlow(),
        ),
      );
      await tester.pumpAndSettle();
      await advanceToTrialStep(tester);

      expect(
        find.text('Cancel anytime in Google Play Subscriptions'),
        findsOneWidget,
      );
      expect(find.textContaining('Apple'), findsNothing);
    });

    testWidgets('free plan escape hatch is an equally sized button', (
      tester,
    ) async {
      await setViewport(tester, const Size(390, 844));
      await tester.pumpWidget(
        buildHarness(child: const OpennoteOnboardingFlow()),
      );
      await tester.pumpAndSettle();
      await advanceToTrialStep(tester);

      final cta = find.ancestor(
        of: find.text('Start 7-Day Free Trial'),
        matching: find.byType(FilledButton),
      );
      final free = find.ancestor(
        of: find.text('Continue with Free'),
        matching: find.byType(OutlinedButton),
      );
      expect(cta, findsOneWidget);
      expect(free, findsOneWidget);
      expect(tester.getSize(free), tester.getSize(cta));
      expect(tester.getSize(free).height, greaterThanOrEqualTo(44));
      expect(find.textContaining(RegExp(r'\d+:\d+')), findsNothing);
    });

    testWidgets(
      'Monthly plan updates disclosure, then Continue with Free completes',
      (tester) async {
        await setViewport(tester, const Size(1024, 768));
        OnboardingCompletionResult? result;
        var restoreTapped = false;

        await tester.pumpWidget(
          buildHarness(
            child: OpennoteOnboardingFlow(
              initialPersona: OnboardingPersona.pdfAnnotation,
              onRestorePurchases: () async {
                restoreTapped = true;
                return false;
              },
              onCompleted: (value) => result = value,
            ),
          ),
        );
        await tester.pumpAndSettle();
        await advanceToTrialStep(tester);

        haptics.clear();
        await tapVisible(tester, find.text('Monthly'));
        expect(haptics, [AppleHapticType.selection]);

        expect(find.text(r'Subscribe for $1.69/month'), findsOneWidget);
        expect(
          find.text(r'$1.69/month, billed today. Auto-renews until canceled.'),
          findsOneWidget,
        );
        expect(find.byType(TrialTimeline), findsNothing);
        expect(find.text('No charge today'), findsNothing);

        await tapVisible(tester, find.text('Restore Purchases'));
        expect(restoreTapped, isTrue);
        expect(result, isNull);

        await tapVisible(tester, find.text('Continue with Free'));
        expect(
          result,
          const OnboardingCompletionResult(
            persona: OnboardingPersona.pdfAnnotation,
            startedTrial: false,
          ),
        );
      },
    );

    testWidgets('successful Restore Purchases completes the flow', (
      tester,
    ) async {
      await setViewport(tester, const Size(390, 844));
      OnboardingCompletionResult? result;

      await tester.pumpWidget(
        buildHarness(
          child: OpennoteOnboardingFlow(
            onRestorePurchases: () async => true,
            onCompleted: (value) => result = value,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await advanceToTrialStep(tester);

      haptics.clear();
      await tapVisible(tester, find.text('Restore Purchases'));
      expect(haptics, contains(AppleHapticType.success));
      expect(result?.restoredPurchases, isTrue);
      expect(result?.startedTrial, isFalse);
    });

    testWidgets('Terms of Use and Privacy Policy links are tappable', (
      tester,
    ) async {
      await setViewport(tester, const Size(390, 844));
      var termsOpened = 0;
      var privacyOpened = 0;

      await tester.pumpWidget(
        buildHarness(
          child: OpennoteOnboardingFlow(
            onOpenTerms: () => termsOpened++,
            onOpenPrivacy: () => privacyOpened++,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await advanceToTrialStep(tester);

      await tapVisible(tester, find.text('Terms of Use'));
      await tapVisible(tester, find.text('Privacy Policy'));
      expect(termsOpened, 1);
      expect(privacyOpened, 1);
      expect(
        tester.getSize(find.widgetWithText(TextButton, 'Terms of Use')).height,
        greaterThanOrEqualTo(44),
      );
    });

    testWidgets('live localized pricing without trial eligibility', (
      tester,
    ) async {
      await setViewport(tester, const Size(390, 844));
      final pricing = OnboardingTrialPricing.fromCatalog([
        OpennoteSubscriptionCatalog.proAnnual.copyWith(
          localizedPrice: '¥1,500',
          trialDays: 0,
        ),
        OpennoteSubscriptionCatalog.proMonthly.copyWith(localizedPrice: '¥250'),
      ]);

      await tester.pumpWidget(
        buildHarness(child: OpennoteOnboardingFlow(pricing: pricing)),
      );
      await tester.pumpAndSettle();
      await advanceToTrialStep(tester);

      expect(find.text('Unlock Opennote Pro'), findsOneWidget);
      expect(find.byType(TrialTimeline), findsNothing);
      expect(find.text('No charge today'), findsNothing);
      expect(find.text('¥1,500/year'), findsOneWidget);
      expect(find.text('¥250/month'), findsOneWidget);
      expect(find.text('Subscribe for ¥1,500/year'), findsOneWidget);
      expect(find.textContaining('free trial'), findsNothing);
    });

    testWidgets('failed trial keeps the user on the step, calmly', (
      tester,
    ) async {
      await setViewport(tester, const Size(390, 844));
      final purchase = Completer<bool>();
      OnboardingCompletionResult? result;

      await tester.pumpWidget(
        buildHarness(
          child: OpennoteOnboardingFlow(
            onStartTrial: (_, _) => purchase.future,
            onCompleted: (value) => result = value,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await advanceToTrialStep(tester);

      final ctaFinder = find.text('Start 7-Day Free Trial');
      await tester.ensureVisible(ctaFinder);
      await tester.pumpAndSettle();
      await tester.tap(ctaFinder);
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      purchase.complete(false);
      await tester.pumpAndSettle();
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('Start 7-Day Free Trial'), findsOneWidget);
      expect(result, isNull);
    });

    testWidgets('Close on the trial step continues on the Free plan', (
      tester,
    ) async {
      await setViewport(tester, const Size(390, 844));
      OnboardingCompletionResult? result;

      await tester.pumpWidget(
        buildHarness(
          child: OpennoteOnboardingFlow(onCompleted: (value) => result = value),
        ),
      );
      await tester.pumpAndSettle();
      await advanceToTrialStep(tester);

      expect(find.text('Skip'), findsNothing);
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(
        result,
        const OnboardingCompletionResult(
          persona: OnboardingPersona.engineeringDiagrams,
          startedTrial: false,
        ),
      );
    });

    testWidgets('Skip completes immediately with skipped=true', (tester) async {
      await setViewport(tester, const Size(390, 844));
      OnboardingCompletionResult? result;

      await tester.pumpWidget(
        buildHarness(
          child: OpennoteOnboardingFlow(
            initialPersona: OnboardingPersona.dailyJournal,
            onCompleted: (value) => result = value,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();

      expect(
        result,
        const OnboardingCompletionResult(
          persona: OnboardingPersona.dailyJournal,
          startedTrial: false,
          skipped: true,
        ),
      );
    });

    testWidgets('legacy persona highlights its featured family card', (
      tester,
    ) async {
      await setViewport(tester, const Size(390, 844));
      final semantics = tester.ensureSemantics();

      await tester.pumpWidget(
        buildHarness(
          child: const OpennoteOnboardingFlow(
            initialPersona: OnboardingPersona.visualBrainstorming,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Get Started'));
      await tester.pumpAndSettle();

      expect(
        find.bySemanticsLabel(RegExp('^Creative & Architect')),
        findsOneWidget,
      );
      expect(
        tester.getSemantics(
          find.bySemanticsLabel(RegExp('^Creative & Architect')),
        ),
        isSemantics(isSelected: true, isButton: true),
      );
      expect(
        tester.getSemantics(
          find.bySemanticsLabel(RegExp('^Student & Researcher')),
        ),
        isSemantics(isSelected: false),
      );
      semantics.dispose();
    });

    testWidgets('works with Reduce Motion enabled', (tester) async {
      await setViewport(tester, const Size(390, 844));
      await tester.pumpWidget(
        buildHarness(reduceMotion: true, child: const OpennoteOnboardingFlow()),
      );
      await tester.pump();
      expect(find.text(OnboardingWelcomeStep.headline), findsOneWidget);

      await tester.tap(find.text('Get Started'));
      await tester.pump();
      expect(stepIndicator(2), findsOneWidget);
    });

    testWidgets(
      'renders all steps without overflow on phone and iPad, light and dark',
      (tester) async {
        final configs = <(Size, Brightness, double)>[
          (const Size(320, 568), Brightness.light, 1),
          (const Size(390, 844), Brightness.light, 1),
          (const Size(390, 844), Brightness.dark, 1.3),
          (const Size(1024, 768), Brightness.light, 1),
          (const Size(1366, 1024), Brightness.dark, 1),
        ];

        for (final (size, brightness, textScale) in configs) {
          await setViewport(tester, size);
          await tester.pumpWidget(
            buildHarness(
              brightness: brightness,
              textScale: textScale,
              child: OpennoteOnboardingFlow(key: ValueKey('$size-$brightness')),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);

          await tester.tap(find.text('Get Started'));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);

          await tester.tap(find.text('Continue'));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);

          await tester.tap(find.text('Continue'));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(stepIndicator(4), findsOneWidget);
        }
      },
    );

    testWidgets(
      'WelcomeOnboardingDialog.showFlow returns the result and marks onboarding seen',
      (tester) async {
        await setViewport(tester, const Size(1024, 768));
        OnboardingCompletionResult? flowResult;

        await tester.pumpWidget(
          buildHarness(
            child: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () async {
                  flowResult = await WelcomeOnboardingDialog.showFlow(
                    context,
                    pricing: OnboardingTrialPricing.fallback,
                  );
                },
                child: const Text('Launch Flow'),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Launch Flow'));
        await tester.pumpAndSettle();
        expect(find.text(OnboardingWelcomeStep.headline), findsOneWidget);

        await tester.tap(find.text('Skip'));
        await tester.pumpAndSettle();

        expect(flowResult?.skipped, isTrue);
        expect(stows.hasSeenOnboarding.value, isTrue);
      },
    );

    testWidgets('showFlow legal links work without explicit callbacks', (
      tester,
    ) async {
      await setViewport(tester, const Size(390, 844));

      await tester.pumpWidget(
        buildHarness(
          child: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => WelcomeOnboardingDialog.showFlow(context),
              child: const Text('Launch Flow'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Launch Flow'));
      await tester.pumpAndSettle();
      await advanceToTrialStep(tester);

      final terms = tester.widget<TextButton>(
        find.widgetWithText(TextButton, 'Terms of Use'),
      );
      final privacy = tester.widget<TextButton>(
        find.widgetWithText(TextButton, 'Privacy Policy'),
      );
      expect(terms.onPressed, isNotNull);
      expect(privacy.onPressed, isNotNull);
      await tapVisible(tester, find.text('Terms of Use'));
      expect(tester.takeException(), isNull);
    });
  });
}
