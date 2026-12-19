/// 🤖 Generated wholely or partially with Claude Opus / Google Antigravity
library;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saber/components/canvas/_pencil_hover_cursor_painter.dart';
import 'package:saber/data/file_manager/file_manager.dart';
import 'package:saber/data/flavor_config.dart';
import 'package:saber/data/haptics/apple_haptics.dart';
import 'package:saber/data/input/apple_pencil_service.dart';
import 'package:saber/data/prefs.dart';
import 'package:saber/data/tools/eraser.dart';
import 'package:saber/data/tools/highlighter.dart';
import 'package:saber/data/tools/pen.dart';
import 'package:saber/data/tools/select.dart';
import 'package:saber/i18n/strings.g.dart';
import 'package:saber/pages/editor/editor.dart';

import '../utils/test_mock_channel_handlers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    setupMockPathProvider();
    setupMockPrinting();
    FlavorConfig.setup();
    await FileManager.init();
  });

  setUp(() {
    AppleHaptics.resetForTesting();
    ApplePencilService.instance.resetStylusDetection();
    ApplePencilService.instance.isHoverEnabled = true;
    ApplePencilService.instance.isAutoPencilModeEnabled = true;
    stows.editorFingerDrawing.value = true;
  });

  tearDown(() {
    AppleHaptics.resetForTesting();
    ApplePencilService.instance.resetStylusDetection();
    ApplePencilService.instance.isHoverEnabled = true;
    ApplePencilService.instance.isAutoPencilModeEnabled = true;
  });

  group('ApplePencilService unit contract', () {
    test(
      'refreshCapabilities parses native Channel B response on iOS',
      () async {
        const channel = MethodChannel('com.opennote.test/apple_pencil_caps');
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, (call) async {
              expect(call.method, equals('getCapabilities'));
              return <String, Object?>{
                'preferredTapAction': 'switchPrevious',
                'prefersPencilOnlyDrawing': true,
                'supportsSqueeze': true,
              };
            });
        addTearDown(
          () => TestDefaultBinaryMessengerBinding
              .instance
              .defaultBinaryMessenger
              .setMockMethodCallHandler(channel, null),
        );

        final service = ApplePencilService(
          channel: channel,
          platformResolver: () => TargetPlatform.iOS,
        );
        addTearDown(service.dispose);

        final caps = await service.refreshCapabilities();
        expect(
          caps.preferredTapAction,
          equals(ApplePencilPreferredAction.switchPrevious),
        );
        expect(caps.prefersPencilOnlyDrawing, isTrue);
        expect(caps.supportsSqueeze, isTrue);
        expect(service.capabilities.value, equals(caps));
      },
    );

    test(
      'refreshCapabilities gracefully falls back on non-Apple and MissingPluginException',
      () async {
        var invoked = false;
        const channel = MethodChannel(
          'com.opennote.test/apple_pencil_non_apple',
        );
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, (call) async {
              invoked = true;
              throw MissingPluginException();
            });
        addTearDown(
          () => TestDefaultBinaryMessengerBinding
              .instance
              .defaultBinaryMessenger
              .setMockMethodCallHandler(channel, null),
        );

        final androidService = ApplePencilService(
          channel: channel,
          platformResolver: () => TargetPlatform.android,
        );
        addTearDown(androidService.dispose);

        final androidCaps = await androidService.refreshCapabilities();
        expect(invoked, isFalse);
        expect(androidCaps, equals(const ApplePencilCapabilities()));

        final iosMissingService = ApplePencilService(
          channel: channel,
          platformResolver: () => TargetPlatform.iOS,
        );
        addTearDown(iosMissingService.dispose);

        final fallbackCaps = await iosMissingService.refreshCapabilities();
        expect(invoked, isTrue);
        expect(fallbackCaps, equals(const ApplePencilCapabilities()));
      },
    );

    test(
      'handles native onPencilDoubleTap and onPencilSqueeze calls',
      () async {
        const channel = MethodChannel('com.opennote.test/apple_pencil_events');
        final service = ApplePencilService(
          channel: channel,
          platformResolver: () => TargetPlatform.iOS,
        );
        addTearDown(service.dispose);

        final received = <ApplePencilEvent>[];
        final sub = service.events.listen(received.add);
        addTearDown(sub.cancel);

        const codec = StandardMethodCodec();
        final messenger =
            TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

        await messenger.handlePlatformMessage(
          channel.name,
          codec.encodeMethodCall(
            const MethodCall('onPencilDoubleTap', {
              'preferredAction': 'switchEraser',
            }),
          ),
          (_) {},
        );

        await messenger.handlePlatformMessage(
          channel.name,
          codec.encodeMethodCall(
            const MethodCall('onPencilSqueeze', {
              'phase': 'ended',
              'preferredAction': 'showColorPalette',
              'x': 240.0,
              'y': 320.0,
            }),
          ),
          (_) {},
        );

        await pumpEventQueue();

        expect(service.stylusDetectedInSession.value, isTrue);
        expect(received, hasLength(2));

        final doubleTap = received[0] as ApplePencilDoubleTapEvent;
        expect(
          doubleTap.preferredAction,
          equals(ApplePencilPreferredAction.switchEraser),
        );

        final squeeze = received[1] as ApplePencilSqueezeEvent;
        expect(squeeze.phase, equals(ApplePencilSqueezePhase.ended));
        expect(
          squeeze.preferredAction,
          equals(ApplePencilPreferredAction.showColorPalette),
        );
        expect(squeeze.hoverPosition, equals(const Offset(240, 320)));
      },
    );

    test('preferred action parsing and display labels cover all cases', () {
      for (final action in ApplePencilPreferredAction.values) {
        expect(
          ApplePencilPreferredAction.parse(action.wireName),
          equals(action),
        );
        expect(action.displayLabel, isNotEmpty);
      }
      expect(
        ApplePencilPreferredAction.parse('unknown_value'),
        equals(ApplePencilPreferredAction.switchEraser),
      );
    });

    test(
      'shouldPreferPencilOnlyDrawing respects stylus detection and auto mode',
      () {
        final service = ApplePencilService(
          channel: const MethodChannel('com.opennote.test/apple_pencil_auto'),
          platformResolver: () => TargetPlatform.iOS,
        );
        addTearDown(service.dispose);

        expect(service.shouldPreferPencilOnlyDrawing, isFalse);

        service.markStylusDetected();
        expect(service.shouldPreferPencilOnlyDrawing, isTrue);

        service.isAutoPencilModeEnabled = false;
        expect(service.shouldPreferPencilOnlyDrawing, isFalse);

        service.isAutoPencilModeEnabled = true;
        service.resetStylusDetection();
        expect(service.shouldPreferPencilOnlyDrawing, isFalse);
      },
    );
  });

  group('PencilHoverCursorOverlay', () {
    testWidgets(
      'paints pen, highlighter, and eraser states cleanly in light and dark mode',
      (tester) async {
        final hoverState = ValueNotifier<PencilHoverState?>(null);
        addTearDown(hoverState.dispose);

        for (final brightness in [Brightness.light, Brightness.dark]) {
          await tester.pumpWidget(
            MaterialApp(
              theme: ThemeData(brightness: brightness),
              home: Scaffold(
                body: SizedBox(
                  width: 400,
                  height: 400,
                  child: PencilHoverCursorOverlay(hoverState: hoverState),
                ),
              ),
            ),
          );

          expect(
            find.byKey(const ValueKey('apple_pencil_hover_cursor')),
            findsNothing,
          );

          hoverState.value = const PencilHoverState(
            position: Offset(120, 140),
            nibDiameter: 10,
            color: Color(0xFF3B5BDB),
            tilt: 0.4,
            orientation: 0.8,
          );
          await tester.pump();
          expect(
            find.byKey(const ValueKey('apple_pencil_hover_cursor')),
            findsOneWidget,
          );

          hoverState.value = const PencilHoverState(
            position: Offset(160, 180),
            nibDiameter: 28,
            color: Color(0xFFFFEB3B),
            isHighlighter: true,
          );
          await tester.pump();
          expect(
            find.byKey(const ValueKey('apple_pencil_hover_cursor')),
            findsOneWidget,
          );

          hoverState.value = const PencilHoverState(
            position: Offset(200, 220),
            nibDiameter: 36,
            color: Colors.black,
            isEraser: true,
          );
          await tester.pump();
          expect(
            find.byKey(const ValueKey('apple_pencil_hover_cursor')),
            findsOneWidget,
          );

          hoverState.value = null;
          await tester.pump();
          expect(
            find.byKey(const ValueKey('apple_pencil_hover_cursor')),
            findsNothing,
          );
        }
      },
    );
  });

  group('Editor Apple Pencil Pro & Hover integration', () {
    Future<EditorState> pumpEditor(WidgetTester tester) async {
      await tester.pumpWidget(
        TranslationProvider(
          child: MaterialApp(home: Editor(path: '/apple_pencil_test_note')),
        ),
      );
      await tester.pump();
      final state = tester.state<EditorState>(find.byType(Editor));
      addTearDown(state.cancelAutosaveAndMarkSaved);
      return state;
    }

    testWidgets(
      'double-tap toggles Pen/Eraser and previous tool while preserving singleton identity',
      (tester) async {
        final editorState = await pumpEditor(tester);
        final penSingleton = Pen.currentPen;
        final highlighterSingleton = Highlighter.currentHighlighter;

        editorState.currentTool = penSingleton;
        await tester.pump();

        // Double-tap switchEraser -> Eraser
        ApplePencilService.instance.emitEventForTesting(
          const ApplePencilDoubleTapEvent(
            preferredAction: ApplePencilPreferredAction.switchEraser,
          ),
        );
        await tester.pump();
        expect(editorState.currentTool, isA<Eraser>());

        // Double-tap again -> exact Pen.currentPen singleton restored
        ApplePencilService.instance.emitEventForTesting(
          const ApplePencilDoubleTapEvent(
            preferredAction: ApplePencilPreferredAction.switchEraser,
          ),
        );
        await tester.pump();
        expect(identical(editorState.currentTool, penSingleton), isTrue);

        // Switch to Highlighter singleton, then double-tap switchPrevious -> back to Pen singleton
        editorState.currentTool = highlighterSingleton;
        await tester.pump();
        ApplePencilService.instance.emitEventForTesting(
          const ApplePencilDoubleTapEvent(
            preferredAction: ApplePencilPreferredAction.switchPrevious,
          ),
        );
        await tester.pump();
        expect(identical(editorState.currentTool, penSingleton), isTrue);

        // Double-tap ignore does nothing
        ApplePencilService.instance.emitEventForTesting(
          const ApplePencilDoubleTapEvent(
            preferredAction: ApplePencilPreferredAction.ignore,
          ),
        );
        await tester.pump();
        expect(identical(editorState.currentTool, penSingleton), isTrue);
      },
    );

    testWidgets(
      'Apple Pencil Pro squeeze toggles quick palette and preserves tool singletons',
      (tester) async {
        final editorState = await pumpEditor(tester);
        editorState.currentTool = Pen.currentPen;
        await tester.pump();

        expect(
          find.byKey(const ValueKey('apple_pencil_squeeze_palette')),
          findsNothing,
        );

        // Squeeze began does not open yet
        ApplePencilService.instance.emitEventForTesting(
          const ApplePencilSqueezeEvent(
            phase: ApplePencilSqueezePhase.began,
            preferredAction: ApplePencilPreferredAction.showColorPalette,
            hoverPosition: Offset(300, 300),
          ),
        );
        await tester.pump();
        expect(
          find.byKey(const ValueKey('apple_pencil_squeeze_palette')),
          findsNothing,
        );

        // Squeeze ended opens the frosted quick palette
        ApplePencilService.instance.emitEventForTesting(
          const ApplePencilSqueezeEvent(
            phase: ApplePencilSqueezePhase.ended,
            preferredAction: ApplePencilPreferredAction.showColorPalette,
            hoverPosition: Offset(300, 300),
          ),
        );
        await tester.pump();
        expect(
          find.byKey(const ValueKey('apple_pencil_squeeze_palette')),
          findsOneWidget,
        );

        // Tapping Select inside squeeze palette switches to Select.currentSelect singleton
        await tester.tap(
          find.descendant(
            of: find.byKey(const ValueKey('apple_pencil_squeeze_palette')),
            matching: find.byTooltip(t.editor.toolbar.select),
          ),
        );
        await tester.pump();
        expect(
          identical(editorState.currentTool, Select.currentSelect),
          isTrue,
        );
        expect(
          find.byKey(const ValueKey('apple_pencil_squeeze_palette')),
          findsNothing,
        );

        // Re-open squeeze palette and verify starting a direct Pen stroke
        // dismisses it immediately on onDrawStart (even on the direct-draw fast path)
        editorState.currentTool = Pen.currentPen;
        await tester.pump();
        ApplePencilService.instance.emitEventForTesting(
          const ApplePencilSqueezeEvent(
            phase: ApplePencilSqueezePhase.ended,
            preferredAction: ApplePencilPreferredAction.showColorPalette,
            hoverPosition: Offset(300, 300),
          ),
        );
        await tester.pump();
        expect(
          find.byKey(const ValueKey('apple_pencil_squeeze_palette')),
          findsOneWidget,
        );

        final center = tester.getCenter(find.byType(Editor));
        editorState.updatePointerData(PointerDeviceKind.stylus, 0.5);
        final details = ScaleStartDetails(focalPoint: center, pointerCount: 1);
        expect(editorState.isDrawGesture(details), isTrue);
        editorState.onDrawStart(details);
        await tester.pump();
        expect(
          find.byKey(const ValueKey('apple_pencil_squeeze_palette')),
          findsNothing,
        );
      },
    );

    testWidgets(
      'stylus hover shows hover cursor when enabled and auto-pencil mode treats finger as pan',
      (tester) async {
        final editorState = await pumpEditor(tester);
        editorState.currentTool = Pen.currentPen;
        stows.editorFingerDrawing.value = true;
        await tester.pump();

        final center = tester.getCenter(find.byType(Editor));

        // Send a stylus hover event -> hover cursor appears
        final hoverGesture = await tester.createGesture(
          kind: PointerDeviceKind.stylus,
        );
        await hoverGesture.addPointer(location: center);
        await hoverGesture.moveTo(center + const Offset(10, 10));
        await tester.pump();

        expect(
          find.byKey(const ValueKey('apple_pencil_hover_cursor')),
          findsOneWidget,
        );

        // Auto Apple Pencil Mode: finger touch now returns false from isDrawGesture (pans/zooms)
        editorState.updatePointerData(PointerDeviceKind.touch, null);
        expect(
          editorState.isDrawGesture(
            ScaleStartDetails(focalPoint: center, pointerCount: 1),
          ),
          isFalse,
        );

        // Stylus still draws cleanly
        editorState.updatePointerData(PointerDeviceKind.stylus, 0.5);
        expect(
          editorState.isDrawGesture(
            ScaleStartDetails(focalPoint: center, pointerCount: 1),
          ),
          isTrue,
        );

        // Disabling Auto Apple Pencil Mode allows finger drawing again
        ApplePencilService.instance.isAutoPencilModeEnabled = false;
        editorState.updatePointerData(PointerDeviceKind.touch, null);
        expect(
          editorState.isDrawGesture(
            ScaleStartDetails(focalPoint: center, pointerCount: 1),
          ),
          isTrue,
        );

        // Disabling Hover Preview hides hover cursor on next hover
        ApplePencilService.instance.isHoverEnabled = false;
        await hoverGesture.moveTo(center + const Offset(20, 20));
        await tester.pump();
        expect(
          find.byKey(const ValueKey('apple_pencil_hover_cursor')),
          findsNothing,
        );
      },
    );
  });
}
