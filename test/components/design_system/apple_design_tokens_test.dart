/// 🤖 Generated wholely or partially with Gemini 4 Neon (Medium); Google Antigravity
library;

import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:saber/components/design_system/design_system.dart';
import 'package:saber/components/theming/dynamic_material_app.dart';
import 'package:saber/components/theming/saber_theme.dart';
import 'package:saber/i18n/strings.g.dart';

double _contrastRatio(Color a, Color b) {
  final l1 = a.computeLuminance();
  final l2 = b.computeLuminance();
  return (math.max(l1, l2) + 0.05) / (math.min(l1, l2) + 0.05);
}

ThemeData _theme(Brightness brightness, TargetPlatform platform) =>
    SaberTheme.createThemeFromSeed(
      OpennoteTokens.brandSeed,
      brightness,
      platform,
    );

Widget _wrap(
  Widget child, {
  Brightness brightness = Brightness.light,
  TargetPlatform platform = TargetPlatform.iOS,
}) {
  return MaterialApp(
    theme: _theme(brightness, platform),
    home: Scaffold(body: Center(child: child)),
  );
}

void main() {
  group('OpennoteAppleTokens', () {
    test('defines Apple HIG surface hierarchy', () {
      expect(OpennoteAppleTokens.paperLight, const Color(0xFFFBFBFD));
      expect(
        OpennoteAppleTokens.groupedBackgroundLight,
        const Color(0xFFF2F2F7),
      );
      expect(OpennoteAppleTokens.cardLight, const Color(0xFFFFFFFF));
      expect(OpennoteAppleTokens.separatorLight, const Color(0xFFE5E5EA));
      expect(OpennoteAppleTokens.paperDark, const Color(0xFF000000));
      expect(OpennoteAppleTokens.cardDark, const Color(0xFF1C1C1E));
      expect(OpennoteAppleTokens.elevatedDark, const Color(0xFF2C2C2E));
      expect(OpennoteAppleTokens.separatorDark, const Color(0xFF38383A));
      expect(OpennoteAppleTokens.hairlineWidth, 0.5);
      expect(OpennoteAppleTokens.grabberSize, const Size(36, 5));
    });

    test('maintains accessible contrast on light and OLED dark surfaces', () {
      expect(
        _contrastRatio(
          OpennoteAppleTokens.labelLight,
          OpennoteAppleTokens.paperLight,
        ),
        greaterThanOrEqualTo(12.0),
      );
      expect(
        _contrastRatio(
          OpennoteAppleTokens.secondaryLabelLight,
          OpennoteAppleTokens.cardLight,
        ),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(
          OpennoteAppleTokens.labelDark,
          OpennoteAppleTokens.cardDark,
        ),
        greaterThanOrEqualTo(12.0),
      );
      expect(
        _contrastRatio(
          OpennoteAppleTokens.secondaryLabelDark,
          OpennoteAppleTokens.cardDark,
        ),
        greaterThanOrEqualTo(6.0),
      );
      expect(
        _contrastRatio(
          OpennoteAppleTokens.cobaltLight,
          OpennoteAppleTokens.cardLight,
        ),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(
          OpennoteAppleTokens.cobaltDark,
          OpennoteAppleTokens.cardDark,
        ),
        greaterThanOrEqualTo(5.0),
      );
    });

    test('optical tracking tightens large type and opens small type', () {
      expect(OpennoteAppleTokens.opticalTracking(34), lessThan(-0.6));
      expect(OpennoteAppleTokens.opticalTracking(17), lessThan(0));
      expect(OpennoteAppleTokens.opticalTracking(11), greaterThan(0));
    });

    test('tabular helper preserves existing font features', () {
      final style = OpennoteAppleTokens.tabular(
        const TextStyle(fontFeatures: [FontFeature.enable('ss01')]),
      );
      expect(style.fontFeatures, hasLength(2));
      expect(style.fontFeatures, contains(const FontFeature.tabularFigures()));
    });
  });

  group('SaberTheme Apple refinement', () {
    for (final platform in const [TargetPlatform.iOS, TargetPlatform.macOS]) {
      for (final brightness in Brightness.values) {
        test('applies Apple surfaces, SF fallbacks, and silent taps '
            '(${platform.name}/${brightness.name})', () {
          final theme = _theme(brightness, platform);

          expect(theme.splashFactory, NoSplash.splashFactory);
          expect(theme.splashColor, Colors.transparent);
          expect(
            theme.scaffoldBackgroundColor,
            OpennoteAppleTokens.paper(brightness),
          );
          expect(theme.cardTheme.color, OpennoteAppleTokens.card(brightness));
          expect(theme.cardTheme.shape, isA<RoundedSuperellipseBorder>());
          expect(
            theme.dividerTheme.thickness,
            OpennoteAppleTokens.hairlineWidth,
          );
          expect(
            theme.colorScheme.outlineVariant,
            OpennoteAppleTokens.separator(brightness),
          );
          expect(
            theme.bottomSheetTheme.dragHandleSize,
            OpennoteAppleTokens.grabberSize,
          );
          expect(
            theme.bottomSheetTheme.shape,
            isA<RoundedSuperellipseBorder>(),
          );
          expect(
            theme.pageTransitionsTheme.builders[platform],
            isA<CupertinoPageTransitionsBuilder>(),
          );
          expect(theme.textTheme.displaySmall?.letterSpacing, lessThan(-0.5));
          expect(
            theme.textTheme.displaySmall?.fontFamilyFallback,
            contains('.SF Pro Display'),
          );
          expect(
            theme.textTheme.bodyMedium?.fontFamilyFallback,
            contains('.SF Pro Text'),
          );
        });
      }
    }

    test('keeps Material ink and studio surfaces on Android', () {
      final theme = _theme(Brightness.light, TargetPlatform.android);
      expect(theme.splashFactory, isNot(NoSplash.splashFactory));
      expect(theme.cardTheme.color, OpennoteTokens.cardLightSurface);
      expect(theme.dividerTheme.thickness, OpennoteTokens.hairlineWidth);
    });
  });

  group('ExplicitlyThemedApp scroll physics', () {
    testWidgets('uses BouncingScrollPhysics on iOS', (tester) async {
      late ScrollPhysics iosPhysics;
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (context, _) {
              iosPhysics = ScrollConfiguration.of(
                context,
              ).getScrollPhysics(context);
              return const SizedBox.shrink();
            },
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        TranslationProvider(
          child: ExplicitlyThemedApp(
            title: 'Opennote',
            router: router,
            themeMode: ThemeMode.light,
            theme: _theme(Brightness.light, TargetPlatform.iOS),
            darkTheme: _theme(Brightness.dark, TargetPlatform.iOS),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(iosPhysics, isA<BouncingScrollPhysics>());
    });
  });

  group('OpennoteSurfaces', () {
    testWidgets('resolves Apple tokens on iOS and studio on Android', (
      tester,
    ) async {
      late Color iosCard, androidCard;
      late BorderSide iosHairline;
      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (context) {
              iosCard = OpennoteSurfaces.card(context);
              iosHairline = OpennoteSurfaces.hairline(context);
              return const SizedBox();
            },
          ),
          brightness: Brightness.dark,
        ),
      );
      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (context) {
              androidCard = OpennoteSurfaces.card(context);
              return const SizedBox();
            },
          ),
          brightness: Brightness.dark,
          platform: TargetPlatform.android,
        ),
      );
      await tester.pumpAndSettle();

      expect(iosCard, OpennoteAppleTokens.cardDark);
      expect(iosHairline.width, OpennoteAppleTokens.hairlineWidth);
      expect(androidCard, OpennoteTokens.cardDarkSurface);
    });
  });

  group('Apple components', () {
    testWidgets('glass pill, card, button, segments, section header, and sheet '
        'meet Apple HIG polish on iOS', (tester) async {
      var taps = 0;
      var segment = 'a';
      var closed = false;
      var actionTapped = false;

      for (final brightness in Brightness.values) {
        await tester.pumpWidget(
          _wrap(
            StatefulBuilder(
              builder: (context, setState) => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const OpennoteGlassPill(child: Text('Glass')),
                  OpennoteCard(onTap: () => taps++, child: const Text('Card')),
                  OpennoteCtaButton(label: 'Go', onPressed: () => taps++),
                  OpennoteSegmentedBar<String>(
                    selectedValue: segment,
                    onChanged: (value) => setState(() => segment = value),
                    segments: const [
                      OpennoteSegmentItem(value: 'a', label: 'A'),
                      OpennoteSegmentItem(value: 'b', label: 'B'),
                    ],
                  ),
                  OpennoteSectionHeader(
                    title: 'Library',
                    actionLabel: 'See all',
                    onAction: () => actionTapped = true,
                  ),
                  OpennoteSheetHeader(
                    title: 'Sheet',
                    onClose: () => closed = true,
                  ),
                ],
              ),
            ),
            brightness: brightness,
          ),
        );

        expect(find.byType(BackdropFilter), findsOneWidget);
        for (final inkWell in tester.widgetList<InkWell>(
          find.byType(InkWell),
        )) {
          expect(inkWell.splashFactory, NoSplash.splashFactory);
          expect(
            inkWell.splashColor,
            anyOf(isNull, equals(Colors.transparent)),
          );
        }

        await tester.tap(find.text('Card'));
        await tester.tap(find.text('Go'));
        await tester.tap(find.text('B'));
        await tester.tap(find.text('See all'));
        await tester.tap(find.byIcon(Icons.close_rounded));
        await tester.pumpAndSettle();
      }

      expect(taps, 4);
      expect(segment, 'b');
      expect(actionTapped, isTrue);
      expect(closed, isTrue);

      final grabber = tester.getSize(
        find
            .descendant(
              of: find.byType(OpennoteSheetHeader),
              matching: find.byType(Container),
            )
            .first,
      );
      expect(grabber, OpennoteAppleTokens.grabberSize);

      final closeHitTarget = tester.getSize(
        find.descendant(
          of: find.byType(OpennoteSheetHeader),
          matching: find.byType(InkResponse),
        ),
      );
      expect(closeHitTarget.width, greaterThanOrEqualTo(44));
      expect(closeHitTarget.height, greaterThanOrEqualTo(44));

      final sectionActionSize = tester.getSize(
        find.descendant(
          of: find.byType(OpennoteSectionHeader),
          matching: find.byType(TextButton),
        ),
      );
      expect(sectionActionSize.height, greaterThanOrEqualTo(44));
    });

    testWidgets(
      'OpennoteCtaButton uses CupertinoActivityIndicator when loading on iOS',
      (tester) async {
        var tapped = false;
        await tester.pumpWidget(
          _wrap(
            OpennoteCtaButton(
              label: 'Saving',
              isLoading: true,
              onPressed: () => tapped = true,
            ),
          ),
        );

        expect(find.byType(CupertinoActivityIndicator), findsOneWidget);
        expect(find.byType(CircularProgressIndicator), findsNothing);
        await tester.tap(find.text('Saving'));
        await tester.pump();
        expect(tapped, isFalse);
      },
    );
  });
}
