/// 🤖 Generated wholely or partially with Google Antigravity
library;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golden_screenshot/golden_screenshot.dart';
import 'package:saber/components/canvas/canvas_gesture_detector.dart';
import 'package:saber/components/canvas/hud/canvas_hud.dart';
import 'package:saber/components/canvas/hud/floating_layers_overlay.dart';
import 'package:saber/components/canvas/hud/protractor_overlay.dart';
import 'package:saber/components/canvas/interactive/canvas_matrix_math.dart';
import 'package:saber/components/canvas/interactive_canvas.dart';
import 'package:saber/data/editor/page.dart';
import 'package:saber/data/extensions/matrix4_extensions.dart';
import 'package:saber/data/file_manager/file_manager.dart';
import 'package:saber/data/flavor_config.dart';
import 'package:saber/data/prefs.dart';
import 'package:saber/i18n/strings.g.dart';
import 'package:saber/pages/editor/editor.dart';
import 'package:sbn/tool_id.dart';

import '../../utils/test_mock_channel_handlers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    stows.lastZoomLock.value = false;
    stows.lastSingleFingerPanLock.value = false;
    stows.lastAxisAlignedPanLock.value = false;
    stows.lastTool.value = ToolId.fountainPen;
    stows.showFloatingLayersHud.value = true;
    stows.editorFingerDrawing.value = false;
  });

  group('canvasGetPanAxis deadzone', () {
    test('returns null for equal points and sub-deadzone jitter', () {
      expect(
        canvasGetPanAxis(const Offset(100, 100), const Offset(100, 100)),
        isNull,
      );
      expect(
        canvasGetPanAxis(const Offset(100, 100), const Offset(100.5, 100.2)),
        isNull,
      );
      expect(
        canvasGetPanAxis(const Offset(100, 100), const Offset(100, 105.9)),
        isNull,
      );
      expect(
        canvasGetPanAxis(const Offset(100, 100), const Offset(104.0, 104.0)),
        isNull,
      );
    });

    test('locks to dominant axis once movement reaches deadzone', () {
      expect(
        canvasGetPanAxis(const Offset(100, 100), const Offset(106.0, 100.0)),
        Axis.horizontal,
      );
      expect(
        canvasGetPanAxis(const Offset(100, 100), const Offset(100.0, 106.0)),
        Axis.vertical,
      );
      expect(
        canvasGetPanAxis(const Offset(100, 100), const Offset(106.0, 106.0)),
        Axis.vertical,
      );
      expect(
        canvasGetPanAxis(
          const Offset(100, 100),
          const Offset(102.0, 100.0),
          deadzone: 2.0,
        ),
        Axis.horizontal,
      );
    });
  });

  group('Button 1 — Zoom Lock', () {
    testWidgets(
      'passes scaleEnabled=false, blocks pinch zoom, and still allows 2-finger pan',
      (tester) async {
        final controller = TransformationController(
          Matrix4.identity()..scaleByDouble(2.0, 2.0, 1.0, 1.0),
        );
        addTearDown(controller.dispose);
        stows.lastZoomLock.value = true;

        await _pumpCanvasDetector(
          tester,
          controller: controller,
          isInfiniteCanvas: true,
        );

        final viewer = tester.widget<InteractiveCanvasViewer>(
          find.byType(InteractiveCanvasViewer),
        );
        expect(viewer.scaleEnabled, isFalse);

        final initialTranslation = controller.value.getTranslation();
        final p1 = await tester.startGesture(
          const Offset(260, 250),
          pointer: 1,
        );
        final p2 = await tester.startGesture(
          const Offset(340, 250),
          pointer: 2,
        );
        await tester.pump();

        // Pinch apart AND drag horizontally/vertically (simulating 2-finger pan
        // with finger-distance drift).
        await p1.moveBy(const Offset(60, 20));
        await p2.moveBy(const Offset(120, 20));
        await tester.pump();

        await p1.up();
        await p2.up();
        await tester.pump();

        expect(controller.value.maxScale2D, closeTo(2.0, 1e-6));
        final nextTranslation = controller.value.getTranslation();
        expect(
          (nextTranslation.x - initialTranslation.x).abs(),
          greaterThan(20.0),
          reason:
              '2-finger pan must still translate smoothly while zoom locked',
        );
      },
    );

    testWidgets(
      'blocks Ctrl+scroll and PointerScaleEvent zoom when zoom locked',
      (tester) async {
        final controller = TransformationController(
          Matrix4.identity()..scaleByDouble(1.5, 1.5, 1.0, 1.0),
        );
        addTearDown(controller.dispose);
        stows.lastZoomLock.value = true;

        await _pumpCanvasDetector(
          tester,
          controller: controller,
          isInfiniteCanvas: true,
        );

        final center = tester.getCenter(find.byType(InteractiveCanvasViewer));

        await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
        addTearDown(
          () => tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft),
        );
        tester.binding.handlePointerEvent(
          PointerScrollEvent(
            position: center,
            scrollDelta: const Offset(0, -120),
          ),
        );
        await tester.pump();
        expect(controller.value.maxScale2D, closeTo(1.5, 1e-6));

        tester.binding.handlePointerEvent(
          PointerScaleEvent(position: center, scale: 1.5),
        );
        await tester.pump();
        expect(controller.value.maxScale2D, closeTo(1.5, 1e-6));
      },
    );

    testWidgets(
      'blocks zoomIn, zoomOut, resetZoom, and 200ms snap-to-1.0x timer while locked',
      (tester) async {
        final controller = TransformationController(
          Matrix4.identity()..scaleByDouble(1.03, 1.03, 1.0, 1.0),
        );
        addTearDown(controller.dispose);
        stows.lastZoomLock.value = true;

        final key = GlobalKey<CanvasGestureDetectorState>();
        await _pumpCanvasDetector(
          tester,
          detectorKey: key,
          controller: controller,
          isInfiniteCanvas: true,
        );

        final state = key.currentState!;
        expect(state.zoomLockedValue, closeTo(1.03, 1e-6));

        state.zoomIn();
        await tester.pump();
        expect(controller.value.maxScale2D, closeTo(1.03, 1e-6));

        state.zoomOut();
        await tester.pump();
        expect(controller.value.maxScale2D, closeTo(1.03, 1e-6));

        state.resetZoom();
        await tester.pump();
        expect(controller.value.maxScale2D, closeTo(1.03, 1e-6));

        // Trigger transform listener (as happens after panning while locked at 1.03x)
        // and verify the 200ms snap-to-1.0x timer does NOT snap back.
        controller.value = controller.value.clone()
          ..leftTranslateByDouble(10, 0, 0, 1);
        await tester.pump(const Duration(milliseconds: 350));
        expect(controller.value.maxScale2D, closeTo(1.03, 1e-6));
      },
    );

    testWidgets(
      'cancels an already-pending 200ms snap-to-1.0x timer when locking zoom',
      (tester) async {
        final controller = TransformationController();
        addTearDown(controller.dispose);

        final key = GlobalKey<CanvasGestureDetectorState>();
        await _pumpCanvasDetector(
          tester,
          detectorKey: key,
          controller: controller,
          isInfiniteCanvas: true,
        );

        // Move to 1.03x while unlocked -> schedules 200ms snap-to-1.0x timer.
        controller.value = Matrix4.identity()
          ..scaleByDouble(1.03, 1.03, 1.0, 1.0);
        await tester.pump(const Duration(milliseconds: 50));

        // Lock zoom via CanvasHud callback before 200ms elapses.
        final hud = tester.widget<CanvasHud>(find.byType(CanvasHud));
        hud.setZoomLock(true);
        await tester.pump(const Duration(milliseconds: 300));

        expect(controller.value.maxScale2D, closeTo(1.03, 1e-6));
      },
    );
  });

  group('Button 2 — Single-Finger Pan Lock', () {
    testWidgets(
      'blocks 1-finger touch pan while allowing 2-finger pan and mouse-wheel scroll',
      (tester) async {
        final controller = TransformationController();
        addTearDown(controller.dispose);
        stows.lastSingleFingerPanLock.value = true;

        await _pumpCanvasDetector(
          tester,
          controller: controller,
          isInfiniteCanvas: true,
        );

        final center = tester.getCenter(find.byType(InteractiveCanvasViewer));

        // 1-finger drag should be blocked.
        final singleFinger = await tester.startGesture(center, pointer: 10);
        await singleFinger.moveBy(const Offset(80, 40));
        await tester.pump();
        await singleFinger.up();
        await tester.pump();
        expect(controller.value.getTranslation().x, closeTo(0, 1e-6));
        expect(controller.value.getTranslation().y, closeTo(0, 1e-6));

        // Mouse-wheel scroll (without Ctrl) must NOT be blocked.
        tester.binding.handlePointerEvent(
          PointerScrollEvent(
            position: center,
            scrollDelta: const Offset(0, 50),
          ),
        );
        await tester.pump();
        expect(controller.value.getTranslation().y, closeTo(-50, 1e-4));

        // 2-finger touch pan must NOT be blocked.
        final beforeTwoFinger = controller.value.getTranslation();
        final f1 = await tester.startGesture(
          center + const Offset(-30, 0),
          pointer: 11,
        );
        final f2 = await tester.startGesture(
          center + const Offset(30, 0),
          pointer: 12,
        );
        await tester.pump();
        for (var i = 0; i < 4; i++) {
          await f1.moveBy(const Offset(20, 0));
          await f2.moveBy(const Offset(20, 0));
          await tester.pump();
        }
        await f1.up();
        await f2.up();
        await tester.pump();

        final afterTwoFinger = controller.value.getTranslation();
        expect(
          afterTwoFinger.x - beforeTwoFinger.x,
          greaterThan(30.0),
          reason: '2-finger pan must work even with singleFingerPanLock ON',
        );
      },
    );

    testWidgets(
      'Hand Scroll Mode overrides singleFingerPanLock so 1-finger panning never deadlocks',
      (tester) async {
        final controller = TransformationController();
        addTearDown(controller.dispose);
        stows.lastSingleFingerPanLock.value = true;

        await _pumpCanvasDetector(
          tester,
          controller: controller,
          isInfiniteCanvas: true,
          isHandScrollMode: true,
        );

        final viewer = tester.widget<InteractiveCanvasViewer>(
          find.byType(InteractiveCanvasViewer),
        );
        expect(viewer.panEnabled, isTrue);

        final center = tester.getCenter(find.byType(InteractiveCanvasViewer));
        final drag = await tester.startGesture(center, pointer: 20);
        await drag.moveBy(const Offset(70, 30));
        await tester.pump();
        await drag.up();
        await tester.pump();

        expect(controller.value.getTranslation().x, greaterThan(40.0));
      },
    );

    testWidgets(
      'Editor Hand Scroll Mode enables panEnabled even when singleFingerPanLock is ON',
      (tester) async {
        setupMockPathProvider();
        setupMockPrinting();
        FlavorConfig.setup();
        await tester.runAsync(FileManager.init);
        stows.lastSingleFingerPanLock.value = true;

        await tester.pumpWidget(
          TranslationProvider(
            child: ScreenshotApp(
              device: GoldenScreenshotDevices.androidPhone.device,
              home: Editor(),
            ),
          ),
        );
        await tester.pump();

        final editorState = tester.state<EditorState>(find.byType(Editor));
        addTearDown(editorState.cancelAutosaveAndMarkSaved);

        var viewer = tester.widget<InteractiveCanvasViewer>(
          find.byType(InteractiveCanvasViewer),
        );
        expect(viewer.panEnabled, isFalse);

        editorState.setHandScrollMode(true);
        await tester.pump();

        expect(editorState.isHandScrollMode, isTrue);
        expect(
          editorState.isDrawGesture(
            ScaleStartDetails(focalPoint: const Offset(200, 200)),
          ),
          isFalse,
        );
        viewer = tester.widget<InteractiveCanvasViewer>(
          find.byType(InteractiveCanvasViewer),
        );
        expect(viewer.panEnabled, isTrue);
      },
    );
  });

  group('Button 3 — Axis-Aligned Pan Lock', () {
    testWidgets(
      '2-finger pan with minor finger spacing drift (scale ~ 1.01) stays axis-aligned',
      (tester) async {
        final controller = TransformationController();
        addTearDown(controller.dispose);
        stows.lastAxisAlignedPanLock.value = true;

        await _pumpCanvasDetector(
          tester,
          controller: controller,
          isInfiniteCanvas: true,
        );

        // Start 2 fingers 200px apart (distance = 200).
        final f1 = await tester.startGesture(
          const Offset(200, 250),
          pointer: 30,
        );
        final f2 = await tester.startGesture(
          const Offset(400, 250),
          pointer: 31,
        );
        await tester.pump();

        // Drag mostly horizontally (+60x, +12y) in realistic 60-120Hz steps with
        // slight finger spread (~1% scale drift, inside 0.025 scale deadzone).
        for (var i = 0; i < 20; i++) {
          await f1.moveBy(const Offset(3.0, 0.6));
          await f2.moveBy(const Offset(3.1, 0.6));
          await tester.pump();
        }

        await f1.up();
        await f2.up();
        await tester.pump();

        final translation = controller.value.getTranslation();
        expect(translation.x, greaterThan(40.0));
        expect(
          translation.y,
          closeTo(0.0, 1e-6),
          reason: 'Axis-aligned 2-finger pan must suppress off-axis drift',
        );
        expect(controller.value.maxScale2D, closeTo(1.0, 1e-6));
      },
    );

    testWidgets(
      '2-finger simultaneous pinch-zoom and pan enforces axis alignment on pan',
      (tester) async {
        final controller = TransformationController();
        addTearDown(controller.dispose);
        stows.lastAxisAlignedPanLock.value = true;

        await _pumpCanvasDetector(
          tester,
          controller: controller,
          isInfiniteCanvas: true,
        );

        // Two fingers centered at (300, 250), 100px apart.
        final f1 = await tester.startGesture(
          const Offset(250, 250),
          pointer: 32,
        );
        final f2 = await tester.startGesture(
          const Offset(350, 250),
          pointer: 33,
        );
        await tester.pump();

        // First frame: zoom to 1.5x (distance 150) centered at (300, 250), no pan.
        await f1.moveTo(const Offset(225, 250));
        await f2.moveTo(const Offset(375, 250));
        await tester.pump();

        final scaleAfterZoom = controller.value.maxScale2D;
        expect(scaleAfterZoom, greaterThan(1.3));
        final xAfterPureZoom = controller.value.getTranslation().x;
        final yAfterPureZoom = controller.value.getTranslation().y;

        // Second frame: drag diagonally (+60x, +15y) in simultaneous steps while
        // still in scale gesture. Horizontal is dominant, so pan must lock to
        // horizontal (no vertical pan drift).
        for (var i = 0; i < 6; i++) {
          await f1.moveBy(const Offset(10, 2.5));
          await f2.moveBy(const Offset(10, 2.5));
          await tester.pump();
        }

        await f1.up();
        await f2.up();
        await tester.pump();

        final translation = controller.value.getTranslation();
        expect(translation.x, greaterThan(xAfterPureZoom + 30.0));
        expect(
          translation.y,
          closeTo(yAfterPureZoom, 1e-4),
          reason: 'Diagonal pan during scale must stay aligned to locked axis',
        );
      },
    );

    testWidgets(
      '1-finger pan deadzone ignores initial sub-6px jitter before locking axis',
      (tester) async {
        final controller = TransformationController();
        addTearDown(controller.dispose);
        stows.lastAxisAlignedPanLock.value = true;

        await _pumpCanvasDetector(
          tester,
          controller: controller,
          isInfiniteCanvas: true,
        );

        final center = tester.getCenter(find.byType(InteractiveCanvasViewer));
        final g = await tester.startGesture(center, pointer: 40);
        await tester.pump();

        // Tiny initial vertical jitter (2px) should NOT lock vertical axis.
        await g.moveBy(const Offset(0, 2));
        await tester.pump();
        expect(controller.value.getTranslation().x, closeTo(0.0, 1e-6));
        expect(controller.value.getTranslation().y, closeTo(0.0, 1e-6));

        // Now drag clearly horizontally (+40x).
        await g.moveBy(const Offset(40, 2));
        await tester.pump();

        await g.up();
        await tester.pump();

        final translation = controller.value.getTranslation();
        expect(translation.x, greaterThan(30.0));
        expect(
          translation.y,
          closeTo(0.0, 1e-6),
          reason:
              'Horizontal drag after 2px vertical jitter must lock horizontal',
        );
      },
    );

    testWidgets(
      'pointer-signal diagonal scroll aligns to dominant axis when axis-aligned',
      (tester) async {
        final controller = TransformationController();
        addTearDown(controller.dispose);
        stows.lastAxisAlignedPanLock.value = true;

        await _pumpCanvasDetector(
          tester,
          controller: controller,
          isInfiniteCanvas: true,
        );

        final center = tester.getCenter(find.byType(InteractiveCanvasViewer));

        // Vertical-dominant diagonal scroll -> only Y translates.
        tester.binding.handlePointerEvent(
          PointerScrollEvent(
            position: center,
            scrollDelta: const Offset(12, 48),
          ),
        );
        await tester.pump();
        expect(controller.value.getTranslation().x, closeTo(0.0, 1e-6));
        expect(controller.value.getTranslation().y, closeTo(-48.0, 1e-4));

        // Horizontal-dominant diagonal scroll -> only X translates.
        tester.binding.handlePointerEvent(
          PointerScrollEvent(
            position: center,
            scrollDelta: const Offset(60, 15),
          ),
        );
        await tester.pump();
        expect(controller.value.getTranslation().x, closeTo(-60.0, 1e-4));
        expect(controller.value.getTranslation().y, closeTo(-48.0, 1e-4));
      },
    );
  });

  group('Canvas HUD & Overlay Wiring', () {
    testWidgets(
      'passes accurate isDrafting to CanvasHud for ruler, arrow, dimension, shapePen',
      (tester) async {
        final controller = TransformationController();
        addTearDown(controller.dispose);

        await _pumpCanvasDetector(
          tester,
          controller: controller,
          isInfiniteCanvas: true,
        );

        expect(
          tester.widget<CanvasHud>(find.byType(CanvasHud)).isDrafting,
          isFalse,
        );

        for (final tool in const [
          ToolId.ruler,
          ToolId.arrow,
          ToolId.dimension,
          ToolId.shapePen,
        ]) {
          stows.lastTool.value = tool;
          await tester.pump();
          expect(
            tester.widget<CanvasHud>(find.byType(CanvasHud)).isDrafting,
            isTrue,
            reason: '$tool should set isDrafting=true',
          );
        }

        stows.lastTool.value = ToolId.ballpointPen;
        await tester.pump();
        expect(
          tester.widget<CanvasHud>(find.byType(CanvasHud)).isDrafting,
          isFalse,
        );
      },
    );

    testWidgets('ProtractorOverlay onClose hides the protractor overlay', (
      tester,
    ) async {
      final controller = TransformationController();
      addTearDown(controller.dispose);
      final key = GlobalKey<CanvasGestureDetectorState>();

      await _pumpCanvasDetector(
        tester,
        detectorKey: key,
        controller: controller,
        isInfiniteCanvas: true,
      );

      final hud = tester.widget<CanvasHud>(find.byType(CanvasHud));
      hud.setShowProtractor!(true);
      await tester.pump();

      expect(find.byType(ProtractorOverlay), findsOneWidget);
      final protractor = tester.widget<ProtractorOverlay>(
        find.byType(ProtractorOverlay),
      );
      expect(protractor.onClose, isNotNull);

      protractor.onClose!();
      await tester.pump();

      expect(find.byType(ProtractorOverlay), findsNothing);
      expect(key.currentState!.showProtractor, isFalse);
    });

    testWidgets(
      'FloatingLayersOverlay positioning clears Android padding and systemGestureInsets',
      (tester) async {
        final controller = TransformationController();
        addTearDown(controller.dispose);
        final page = EditorPage(size: const Size(1000, 1400));

        await _pumpCanvasDetector(
          tester,
          controller: controller,
          activePage: page,
          readOnly: true,
          mediaQueryData: const MediaQueryData(
            size: Size(600, 800),
            padding: EdgeInsets.only(left: 12, bottom: 24),
            systemGestureInsets: EdgeInsets.only(left: 32, bottom: 30),
          ),
        );

        final positioned = tester.widget<Positioned>(
          find.ancestor(
            of: find.byType(FloatingLayersOverlay),
            matching: find.byType(Positioned),
          ),
        );
        expect(positioned.left, greaterThanOrEqualTo(32.0));
        expect(positioned.bottom, greaterThanOrEqualTo(30.0));
        expect(
          tester
              .widget<FloatingLayersOverlay>(find.byType(FloatingLayersOverlay))
              .readOnly,
          isTrue,
        );
        expect(
          tester.widget<CanvasHud>(find.byType(CanvasHud)).readOnly,
          isTrue,
        );
      },
    );
  });
}

Future<void> _pumpCanvasDetector(
  WidgetTester tester, {
  GlobalKey<CanvasGestureDetectorState>? detectorKey,
  required TransformationController controller,
  bool isInfiniteCanvas = false,
  bool? isHandScrollMode,
  bool? isDrafting,
  bool? readOnly,
  EditorPage? activePage,
  MediaQueryData? mediaQueryData,
}) async {
  final page = activePage ?? EditorPage(size: const Size(1000, 1400));
  Widget body = SizedBox(
    width: 600,
    height: 800,
    child: CanvasGestureDetector(
      key: detectorKey,
      filePath: '',
      isDrawGesture: (_) => false,
      onDrawStart: (_) {},
      onDrawUpdate: (_) {},
      onDrawEnd: (_) {},
      updatePointerData: (_, _) {},
      onHovering: () {},
      onHoveringEnd: () {},
      onStylusButtonChanged: (_) {},
      undo: () {},
      redo: () {},
      pages: [page],
      initialPageIndex: null,
      isTextEditing: () => false,
      isInfiniteCanvas: isInfiniteCanvas,
      isHandScrollMode: isHandScrollMode,
      isDrafting: isDrafting,
      readOnly: readOnly,
      activePage: activePage,
      transformationController: controller,
      placeholderPageBuilder: (_, _) =>
          const SizedBox(width: 1000, height: 1400),
      pageBuilder: (_, _, [viewportRect]) =>
          const SizedBox(width: 1000, height: 1400),
    ),
  );

  if (mediaQueryData != null) {
    body = MediaQuery(data: mediaQueryData, child: body);
  }

  await tester.pumpWidget(
    TranslationProvider(
      child: MaterialApp(home: Scaffold(body: body)),
    ),
  );
  await tester.pump();
}
