/// 🤖 Generated wholely or partially with Google Antigravity
library;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saber/components/theming/adaptive_alert_dialog.dart';
import 'package:saber/components/theming/adaptive_circular_progress_indicator.dart';
import 'package:saber/components/theming/adaptive_icon.dart';
import 'package:saber/components/theming/adaptive_linear_progress_indicator.dart';
import 'package:saber/components/theming/adaptive_switch.dart';
import 'package:saber/components/theming/adaptive_switch_list_tile.dart';
import 'package:saber/components/theming/adaptive_text_field.dart';
import 'package:saber/components/theming/adaptive_toggle_buttons.dart';
import 'package:saber/data/haptics/apple_haptics.dart';

Widget _buildTestApp({
  required TargetPlatform platform,
  required Widget child,
  Brightness brightness = Brightness.light,
  Color seedColor = const Color(0xFF3B5BDB),
}) {
  return MaterialApp(
    theme: ThemeData(
      useMaterial3: true,
      platform: platform,
      colorScheme: ColorScheme.fromSeed(
        seedColor: seedColor,
        brightness: brightness,
      ),
    ),
    home: Scaffold(body: Center(child: child)),
  );
}

void main() {
  tearDown(AppleHaptics.resetForTesting);

  group('AppleHaptics', () {
    test('dispatches all haptic categories on iOS via debugHandler', () async {
      final events = <AppleHapticType>[];
      AppleHaptics.debugPlatformOverride = TargetPlatform.iOS;
      AppleHaptics.debugHandler = events.add;

      await AppleHaptics.selection();
      await AppleHaptics.light();
      await AppleHaptics.medium();
      await AppleHaptics.success();
      await AppleHaptics.softWarning();

      expect(events, const [
        AppleHapticType.selection,
        AppleHapticType.light,
        AppleHapticType.medium,
        AppleHapticType.success,
        AppleHapticType.softWarning,
      ]);
    });

    test('safely no-ops when disabled or on desktop platforms', () async {
      final events = <AppleHapticType>[];
      AppleHaptics.debugHandler = events.add;

      AppleHaptics.debugPlatformOverride = TargetPlatform.iOS;
      AppleHaptics.enabled = false;
      await AppleHaptics.selection();
      await AppleHaptics.medium();
      expect(events, isEmpty);

      AppleHaptics.enabled = true;
      for (final desktop in const [
        TargetPlatform.macOS,
        TargetPlatform.windows,
        TargetPlatform.linux,
        TargetPlatform.fuchsia,
      ]) {
        AppleHaptics.debugPlatformOverride = desktop;
        expect(AppleHaptics.isSupportedPlatform(desktop), isFalse);
        await AppleHaptics.selection();
        await AppleHaptics.light();
        await AppleHaptics.success();
        await AppleHaptics.softWarning();
      }
      expect(events, isEmpty);
    });

    testWidgets(
      'safely no-ops in widget tests without leaving pending delayed timers',
      (tester) async {
        AppleHaptics.debugPlatformOverride = TargetPlatform.iOS;
        await tester.pumpWidget(
          _buildTestApp(
            platform: TargetPlatform.iOS,
            child: ElevatedButton(
              onPressed: () {
                AppleHaptics.selection();
                AppleHaptics.success();
                AppleHaptics.softWarning();
              },
              child: const Text('Trigger'),
            ),
          ),
        );

        await tester.tap(find.text('Trigger'));
        await tester.pump();
      },
    );

    testWidgets(
      'invokes SystemChannels.platform HapticFeedback methods when opted in',
      (tester) async {
        final channelCalls = <String?>[];
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          (call) async {
            if (call.method == 'HapticFeedback.vibrate') {
              channelCalls.add(call.arguments as String?);
            }
            return null;
          },
        );
        addTearDown(() {
          tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            SystemChannels.platform,
            null,
          );
        });

        AppleHaptics.debugPlatformOverride = TargetPlatform.iOS;
        AppleHaptics.debugAllowPlatformChannelInTests = true;

        await AppleHaptics.selection();
        await AppleHaptics.light();
        await AppleHaptics.medium();

        expect(channelCalls, const [
          'HapticFeedbackType.selectionClick',
          'HapticFeedbackType.lightImpact',
          'HapticFeedbackType.mediumImpact',
        ]);
      },
    );
  });

  group('AdaptiveAlertDialog', () {
    testWidgets(
      'renders CupertinoAlertDialog on iOS with destructive & default action haptics',
      (tester) async {
        final events = <AppleHapticType>[];
        AppleHaptics.debugPlatformOverride = TargetPlatform.iOS;
        AppleHaptics.debugHandler = events.add;

        var confirmed = false;
        var cancelled = false;

        await tester.pumpWidget(
          _buildTestApp(
            platform: TargetPlatform.iOS,
            brightness: Brightness.dark,
            child: AdaptiveAlertDialog(
              title: const Text('Delete Notebook'),
              content: const Text('This notebook will be permanently removed.'),
              actions: [
                CupertinoDialogAction(
                  isDefaultAction: true,
                  onPressed: () => cancelled = true,
                  child: const Text('Cancel'),
                ),
                CupertinoDialogAction(
                  isDestructiveAction: true,
                  onPressed: () => confirmed = true,
                  child: const Text('Delete'),
                ),
              ],
            ),
          ),
        );

        expect(find.byType(CupertinoAlertDialog), findsOneWidget);
        expect(find.byType(AlertDialog), findsNothing);

        await tester.tap(find.text('Cancel'));
        await tester.pump();
        expect(cancelled, isTrue);
        expect(events, [AppleHapticType.light]);

        await tester.tap(find.text('Delete'));
        await tester.pump();
        expect(confirmed, isTrue);
        expect(events, [AppleHapticType.light, AppleHapticType.medium]);
      },
    );

    testWidgets('renders Material AlertDialog on Android', (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        _buildTestApp(
          platform: TargetPlatform.android,
          child: AdaptiveAlertDialog(
            title: const Text('Discard Draft'),
            content: const Text('Unsaved strokes will be lost.'),
            actions: [
              CupertinoDialogAction(
                isDestructiveAction: true,
                onPressed: () => tapped = true,
                child: const Text('Discard'),
              ),
            ],
          ),
        ),
      );

      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.byType(CupertinoAlertDialog), findsNothing);
      expect(find.byType(TextButton), findsOneWidget);

      await tester.tap(find.text('Discard'));
      await tester.pump();
      expect(tapped, isTrue);
    });
  });

  group('AdaptiveSwitch & AdaptiveSwitchListTile', () {
    testWidgets(
      'renders CupertinoSwitch with studio accent tint, semantics, and haptics on iOS',
      (tester) async {
        final semanticsHandle = tester.ensureSemantics();
        try {
          final events = <AppleHapticType>[];
          AppleHaptics.debugPlatformOverride = TargetPlatform.iOS;
          AppleHaptics.debugHandler = events.add;

          const seed = Color(0xFF3B5BDB);
          var switchValue = false;

          await tester.pumpWidget(
            StatefulBuilder(
              builder: (context, setState) {
                return _buildTestApp(
                  platform: TargetPlatform.iOS,
                  seedColor: seed,
                  child: AdaptiveSwitchListTile(
                    title: const Text('Apple Pencil Only'),
                    subtitle: const Text('Ignore finger drawing gestures'),
                    value: switchValue,
                    onChanged: (next) => setState(() => switchValue = next),
                  ),
                );
              },
            ),
          );

          expect(find.byType(CupertinoSwitch), findsOneWidget);
          final tileSize = tester.getSize(find.byType(ListTile));
          expect(tileSize.height, greaterThanOrEqualTo(44));

          final cupertinoSwitch = tester.widget<CupertinoSwitch>(
            find.byType(CupertinoSwitch),
          );
          expect(cupertinoSwitch.activeTrackColor, isNotNull);

          final switchSemantics = tester.getSemantics(
            find.byType(CupertinoSwitch),
          );
          expect(
            switchSemantics
                .getSemanticsData()
                .flagsCollection
                .isToggled
                .toBoolOrNull(),
            isFalse,
          );

          await tester.tap(find.text('Apple Pencil Only'));
          await tester.pumpAndSettle();

          expect(switchValue, isTrue);
          expect(
            tester
                .getSemantics(find.byType(CupertinoSwitch))
                .getSemanticsData()
                .flagsCollection
                .isToggled
                .toBoolOrNull(),
            isTrue,
          );
          expect(events, [AppleHapticType.selection]);
        } finally {
          semanticsHandle.dispose();
        }
      },
    );

    testWidgets('renders Material Switch on Android', (tester) async {
      var switchValue = true;
      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) {
            return _buildTestApp(
              platform: TargetPlatform.android,
              child: AdaptiveSwitch(
                value: switchValue,
                onChanged: (next) => setState(() => switchValue = next),
              ),
            );
          },
        ),
      );

      expect(find.byType(CupertinoSwitch), findsNothing);
      expect(find.byType(AdaptiveSwitch), findsOneWidget);

      await tester.tap(find.byType(AdaptiveSwitch));
      await tester.pumpAndSettle();
      expect(switchValue, isFalse);
    });
  });

  group('AdaptiveProgressIndicators & AdaptiveIcon', () {
    testWidgets(
      'renders CupertinoActivityIndicator with refined radius and capsule linear bar on iOS',
      (tester) async {
        await tester.pumpWidget(
          _buildTestApp(
            platform: TargetPlatform.iOS,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const AdaptiveCircularProgressIndicator(
                  semanticsLabel: 'Syncing notes',
                ),
                AdaptiveCircularProgressIndicator.textStyled(value: 0.5),
                const AdaptiveLinearProgressIndicator(
                  value: 0.65,
                  semanticsLabel: 'Export progress',
                ),
                const AdaptiveIcon(
                  icon: Icons.folder,
                  cupertinoIcon: CupertinoIcons.folder,
                  semanticLabel: 'Notebook folder',
                ),
              ],
            ),
          ),
        );

        expect(find.byType(CupertinoActivityIndicator), findsNWidgets(2));
        final primarySpinner = tester.widget<CupertinoActivityIndicator>(
          find.byType(CupertinoActivityIndicator).first,
        );
        expect(primarySpinner.radius, 11.0);

        final linearBar = tester.widget<LinearProgressIndicator>(
          find.byWidgetPredicate(
            (w) =>
                w is LinearProgressIndicator &&
                w is! AdaptiveLinearProgressIndicator,
          ),
        );
        expect(
          linearBar.backgroundColor,
          const Color.fromRGBO(0x76, 0x76, 0x80, 0.12),
        );
        expect(
          linearBar.borderRadius,
          const BorderRadius.all(Radius.circular(999)),
        );

        final renderedIcon = tester.widget<Icon>(find.byType(Icon));
        expect(renderedIcon.icon, CupertinoIcons.folder);
        expect(renderedIcon.semanticLabel, 'Notebook folder');
      },
    );

    testWidgets(
      'renders Material progress indicators and Material icon on Android',
      (tester) async {
        await tester.pumpWidget(
          _buildTestApp(
            platform: TargetPlatform.android,
            child: const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AdaptiveCircularProgressIndicator(),
                AdaptiveLinearProgressIndicator(value: 0.4),
                AdaptiveIcon(
                  icon: Icons.folder,
                  cupertinoIcon: CupertinoIcons.folder,
                ),
              ],
            ),
          ),
        );

        expect(find.byType(CupertinoActivityIndicator), findsNothing);
        expect(find.byType(CircularProgressIndicator), findsWidgets);
        final renderedIcon = tester.widget<Icon>(find.byType(Icon));
        expect(renderedIcon.icon, Icons.folder);
      },
    );
  });

  group('AdaptiveTextField', () {
    testWidgets(
      'renders CupertinoTextField with #767680@12% fill, clear button, and Form validation on iOS',
      (tester) async {
        final formKey = GlobalKey<FormState>();
        final controller = TextEditingController();
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          _buildTestApp(
            platform: TargetPlatform.iOS,
            child: Form(
              key: formKey,
              child: AdaptiveTextField(
                controller: controller,
                placeholder: 'Folder name',
                focusOrder: const NumericFocusOrder(1),
                prefixIcon: const Icon(CupertinoIcons.folder_badge_plus),
                validator: (value) =>
                    (value == null || value.trim().isEmpty) ? 'Required' : null,
              ),
            ),
          ),
        );

        expect(find.byType(CupertinoTextField), findsOneWidget);
        expect(find.byType(TextFormField), findsNothing);

        final cupertinoField = tester.widget<CupertinoTextField>(
          find.byType(CupertinoTextField),
        );
        expect(cupertinoField.clearButtonMode, OverlayVisibilityMode.editing);
        expect(
          cupertinoField.decoration?.color,
          const Color.fromRGBO(0x76, 0x76, 0x80, 0.12),
        );

        expect(formKey.currentState!.validate(), isFalse);
        await tester.pump();
        expect(find.text('Required'), findsOneWidget);

        await tester.enterText(find.byType(CupertinoTextField), 'Physics 201');
        await tester.pump();
        expect(formKey.currentState!.validate(), isTrue);
        await tester.pump();
        expect(find.text('Required'), findsNothing);
      },
    );

    testWidgets(
      'supports password visibility toggle on iOS and Material TextFormField on Android',
      (tester) async {
        final events = <AppleHapticType>[];
        AppleHaptics.debugPlatformOverride = TargetPlatform.iOS;
        AppleHaptics.debugHandler = events.add;

        await tester.pumpWidget(
          _buildTestApp(
            platform: TargetPlatform.iOS,
            child: const AdaptiveTextField(
              placeholder: 'Encryption password',
              isPassword: true,
              focusOrder: NumericFocusOrder(1),
            ),
          ),
        );

        var cupertinoField = tester.widget<CupertinoTextField>(
          find.byType(CupertinoTextField),
        );
        expect(cupertinoField.obscureText, isTrue);
        expect(cupertinoField.clearButtonMode, OverlayVisibilityMode.never);

        await tester.tap(find.byIcon(CupertinoIcons.eye_slash));
        await tester.pump();

        cupertinoField = tester.widget<CupertinoTextField>(
          find.byType(CupertinoTextField),
        );
        expect(cupertinoField.obscureText, isFalse);
        expect(events, [AppleHapticType.selection]);
      },
    );

    testWidgets(
      'renders Material TextFormField with visibility toggle on Android',
      (tester) async {
        await tester.pumpWidget(
          _buildTestApp(
            platform: TargetPlatform.android,
            child: const AdaptiveTextField(
              placeholder: 'Encryption password',
              isPassword: true,
              focusOrder: NumericFocusOrder(1),
            ),
          ),
        );
        expect(find.byType(TextFormField), findsOneWidget);
        expect(find.byType(CupertinoTextField), findsNothing);
        expect(find.byIcon(Icons.visibility_off), findsOneWidget);

        await tester.tap(find.byIcon(Icons.visibility_off));
        await tester.pump();
        expect(find.byIcon(Icons.visibility), findsOneWidget);
      },
    );
  });

  group('AdaptiveToggleButtons', () {
    testWidgets(
      'renders CupertinoSlidingSegmentedControl on iOS and triggers haptics on segment change',
      (tester) async {
        final events = <AppleHapticType>[];
        AppleHaptics.debugPlatformOverride = TargetPlatform.iOS;
        AppleHaptics.debugHandler = events.add;

        var selected = 'grid';
        await tester.pumpWidget(
          StatefulBuilder(
            builder: (context, setState) {
              return _buildTestApp(
                platform: TargetPlatform.iOS,
                child: AdaptiveToggleButtons<String>(
                  value: selected,
                  options: const [
                    ToggleButtonsOption('grid', Text('Grid')),
                    ToggleButtonsOption('list', Text('List')),
                  ],
                  onChange: (next) {
                    if (next != null) {
                      setState(() => selected = next);
                    }
                  },
                ),
              );
            },
          ),
        );

        expect(
          find.byType(CupertinoSlidingSegmentedControl<String>),
          findsOneWidget,
        );
        expect(find.byType(ToggleButtons), findsNothing);

        await tester.tap(find.text('List'));
        await tester.pumpAndSettle();

        expect(selected, 'list');
        expect(events, [AppleHapticType.selection]);
      },
    );

    testWidgets('renders Material ToggleButtons on Android', (tester) async {
      var selected = 1;
      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) {
            return _buildTestApp(
              platform: TargetPlatform.android,
              child: AdaptiveToggleButtons<int>(
                value: selected,
                options: const [
                  ToggleButtonsOption(1, Text('Compact')),
                  ToggleButtonsOption(2, Text('Spacious')),
                ],
                onChange: (next) {
                  if (next != null) {
                    setState(() => selected = next);
                  }
                },
              ),
            );
          },
        ),
      );

      expect(find.byType(ToggleButtons), findsOneWidget);
      expect(find.byType(CupertinoSlidingSegmentedControl<int>), findsNothing);

      await tester.tap(find.text('Spacious'));
      await tester.pumpAndSettle();
      expect(selected, 2);
    });
  });
}
