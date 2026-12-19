/// 🤖 Generated wholely or partially with Gemini 4 Neon (High); Google Antigravity
library;

import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart' show QuillEditor;
import 'package:flutter_test/flutter_test.dart';
import 'package:golden_screenshot/golden_screenshot.dart';
import 'package:perfect_freehand/perfect_freehand.dart';
import 'package:saber/components/canvas/_canvas_painter.dart';
import 'package:saber/components/canvas/_stroke.dart';
import 'package:saber/components/canvas/gesture_detector/canvas_viewport_projection.dart';
import 'package:saber/components/canvas/interactive_canvas.dart';
import 'package:saber/components/canvas/lasso_callout_menu.dart';
import 'package:saber/components/canvas/lasso_callout_overlay.dart';
import 'package:saber/components/toolbar/editor_toolbar_actions.dart';
import 'package:saber/data/editor/gestures/select_gesture.dart';
import 'package:saber/data/editor/gestures/tool_gesture.dart';
import 'package:saber/data/editor/page.dart';
import 'package:saber/data/editor/selection_handles.dart';
import 'package:saber/data/extensions/matrix4_extensions.dart';
import 'package:saber/data/file_manager/file_manager.dart';
import 'package:saber/data/flavor_config.dart';
import 'package:saber/data/tools/select.dart';
import 'package:saber/i18n/strings.g.dart';
import 'package:saber/pages/editor/editor.dart';

import 'utils/fake_gesture_host.dart';
import 'utils/test_mock_channel_handlers.dart';

EditorToolbarActions _fakeActions({
  VoidCallback? onCopy,
  VoidCallback? onDelete,
}) => EditorToolbarActions(
  readOnly: false,
  setTool: (_) {},
  currentTool: Select.currentSelect,
  setColor: (_) {},
  quillFocus: ValueNotifier(null),
  textEditing: false,
  toggleTextEditing: () {},
  pickPhoto: () {},
  pickShape: () {},
  paste: () {},
  cutSelection: () {},
  copySelection: onCopy ?? () {},
  pasteSelection: () {},
  duplicateSelection: () {},
  deleteSelection: onDelete ?? () {},
  onSetColor: (_) {},
  toggleResize: () {},
  takeScreenshot: () {},
);

Matrix4 _zoomAndPan(double scale, [Offset translation = Offset.zero]) =>
    Matrix4.identity()
      ..translateByDouble(translation.dx, translation.dy, 0, 1)
      ..scaleByDouble(scale, scale, 1, 1);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  FlavorConfig.setup();

  tearDown(Select.currentSelect.unselect);

  group('LassoCalloutMenu counter-scaling across full zoom range', () {
    test('counterScaleFor neutralizes both zoom-in and zoom-out cleanly', () {
      expect(LassoCalloutMenu.counterScaleFor(1.0), closeTo(1.0, 1e-6));
      expect(LassoCalloutMenu.counterScaleFor(4.0), closeTo(0.25, 1e-6));
      expect(LassoCalloutMenu.counterScaleFor(10.0), closeTo(0.1, 1e-6));
      expect(LassoCalloutMenu.counterScaleFor(0.2), closeTo(5.0, 1e-6));
      expect(LassoCalloutMenu.counterScaleFor(0.05), closeTo(20.0, 1e-6));
      expect(LassoCalloutMenu.counterScaleFor(0.0), equals(1.0));
      expect(LassoCalloutMenu.counterScaleFor(-2.0), equals(1.0));
      expect(LassoCalloutMenu.counterScaleFor(double.nan), equals(1.0));
      expect(LassoCalloutMenu.counterScaleFor(double.infinity), equals(1.0));
    });

    testWidgets(
      'standalone LassoCalloutMenu applies unclamped inverse Transform.scale',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Center(
                child: LassoCalloutMenu(
                  onCut: () {},
                  onCopy: () {},
                  onDuplicate: () {},
                  onDelete: () {},
                  onSetColor: (_) {},
                  currentScale: 4.0,
                ),
              ),
            ),
          ),
        );

        final transform = tester.widget<Transform>(
          find
              .descendant(
                of: find.byType(LassoCalloutMenu),
                matching: find.byType(Transform),
              )
              .first,
        );
        expect(transform.transform.maxScale2D, closeTo(0.25, 1e-6));
      },
    );
  });

  group('CanvasViewportProjection.projectPageRectToViewport', () {
    test('projects infinite canvas rects directly through transform', () {
      final pages = [EditorPage(size: const Size(1000, 1400))];
      const localRect = Rect.fromLTWH(100, 200, 150, 80);

      final projected = CanvasViewportProjection.projectPageRectToViewport(
        pageLocalRect: localRect,
        pageIndex: 0,
        pages: pages,
        containerWidth: 400,
        isInfiniteCanvas: true,
        transform: _zoomAndPan(3.0, const Offset(-50, 20)),
      );

      expect(projected, isNotNull);
      expect(projected!.left, closeTo(250, 1e-4));
      expect(projected.top, closeTo(620, 1e-4));
      expect(projected.width, closeTo(450, 1e-4));
      expect(projected.height, closeTo(240, 1e-4));
    });

    test('projects paged canvas rects with FittedBox ratio and page gaps', () {
      final pages = [
        EditorPage(size: const Size(1000, 1400)),
        EditorPage(size: const Size(1000, 1400)),
      ];
      const localRect = Rect.fromLTWH(100, 200, 200, 100);
      const containerWidth = 500.0; // fitRatio = 0.5

      final page0Projected = CanvasViewportProjection.projectPageRectToViewport(
        pageLocalRect: localRect,
        pageIndex: 0,
        pages: pages,
        containerWidth: containerWidth,
        isInfiniteCanvas: false,
        transform: _zoomAndPan(2.0),
      );
      expect(page0Projected, isNotNull);
      // sceneX = 0 + 100 * 0.5 = 50 -> * 2.0 = 100
      // sceneY = 32 + 200 * 0.5 = 132 -> * 2.0 = 264
      expect(page0Projected!.left, closeTo(100, 1e-4));
      expect(page0Projected.top, closeTo(264, 1e-4));
      expect(page0Projected.width, closeTo(200, 1e-4));
      expect(page0Projected.height, closeTo(100, 1e-4));

      final page1Projected = CanvasViewportProjection.projectPageRectToViewport(
        pageLocalRect: localRect,
        pageIndex: 1,
        pages: pages,
        containerWidth: containerWidth,
        isInfiniteCanvas: false,
        transform: Matrix4.identity(),
      );
      expect(page1Projected, isNotNull);
      // page 0 top = 32, fitted height = 700, gap = 16 -> page 1 top = 748
      // sceneY = 748 + 200 * 0.5 = 848
      expect(page1Projected!.top, closeTo(848, 1e-4));
    });
  });

  group('LassoCalloutOverlay live screen-space zoom behavior', () {
    testWidgets(
      'keeps constant screen size and repositions live across zoom levels',
      (tester) async {
        tester.view.physicalSize = const Size(900, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final page = EditorPage(size: const Size(1000, 1400));
        addTearDown(page.dispose);
        final controller = TransformationController();
        addTearDown(controller.dispose);

        final stroke =
            Stroke(
                color: Colors.black,
                pressureEnabled: false,
                options: StrokeOptions(),
                pageIndex: 0,
                page: page,
                toolId: .fountainPen,
              )
              ..addPoint(const Offset(200, 300))
              ..addPoint(const Offset(320, 380));
        page.insertStroke(stroke);

        final select = Select.currentSelect
          ..selectStrokes([stroke], 0)
          ..isResizeActive = false;

        var copyCount = 0;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Stack(
                children: [
                  const SizedBox.expand(),
                  LassoCalloutOverlay(
                    pages: [page],
                    isInfiniteCanvas: true,
                    transformationListenable: controller,
                    currentTool: select,
                    actions: _fakeActions(onCopy: () => copyCount++),
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pump();

        final menuFinder = find.byType(LassoCalloutMenu);
        expect(menuFinder, findsOneWidget);

        final sizeAt1x = tester.getSize(menuFinder);
        final topLeftAt1x = tester.getTopLeft(menuFinder);

        // Zoom within the old frozen bucket (1.3x) — must reposition live
        controller.value = _zoomAndPan(1.3);
        await tester.pump();

        final sizeAt1_3x = tester.getSize(menuFinder);
        final topLeftAt1_3x = tester.getTopLeft(menuFinder);
        expect(sizeAt1_3x.width, closeTo(sizeAt1x.width, 0.5));
        expect(sizeAt1_3x.height, closeTo(sizeAt1x.height, 0.5));
        expect(topLeftAt1_3x.dy, isNot(closeTo(topLeftAt1x.dy, 2.0)));

        // Zoom in to 4.0x (well above old 1.54x clamp ceiling)
        controller.value = _zoomAndPan(4.0, const Offset(-600, -1000));
        await tester.pump();

        final sizeAt4x = tester.getSize(menuFinder);
        expect(sizeAt4x.width, closeTo(sizeAt1x.width, 0.5));
        expect(sizeAt4x.height, closeTo(sizeAt1x.height, 0.5));

        // Zoom out to 0.2x (well below old 0.71x clamp floor)
        controller.value = _zoomAndPan(0.2, const Offset(300, 300));
        await tester.pump();

        final sizeAt0_2x = tester.getSize(menuFinder);
        expect(sizeAt0_2x.width, closeTo(sizeAt1x.width, 0.5));
        expect(sizeAt0_2x.height, closeTo(sizeAt1x.height, 0.5));

        // Actions remain tappable at extreme zoom-out
        await tester.tap(find.text('Copy'));
        await tester.pump();
        expect(copyCount, equals(1));

        // Pan selection completely offscreen -> overlay hides cleanly
        controller.value = _zoomAndPan(1.0, const Offset(-5000, -5000));
        await tester.pump();
        expect(menuFinder, findsNothing);
      },
    );

    testWidgets(
      'adds vertical clearance above selection when resize handles are active',
      (tester) async {
        tester.view.physicalSize = const Size(900, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final page = EditorPage(size: const Size(1000, 1400));
        addTearDown(page.dispose);
        final controller = TransformationController();
        addTearDown(controller.dispose);

        final select = Select.currentSelect
          ..selectResult = SelectResult(
            pageIndex: 0,
            strokes: const [],
            images: const [],
            path: Path()..addRect(const Rect.fromLTWH(300, 300, 120, 80)),
            textSelected: true,
          )
          ..doneSelecting = true
          ..isResizeActive = false;

        Widget buildOverlay() => MaterialApp(
          home: Scaffold(
            body: Stack(
              children: [
                const SizedBox.expand(),
                LassoCalloutOverlay(
                  pages: [page],
                  isInfiniteCanvas: true,
                  transformationListenable: controller,
                  currentTool: select,
                  actions: _fakeActions(),
                ),
              ],
            ),
          ),
        );

        await tester.pumpWidget(buildOverlay());
        await tester.pump();
        final topNormal = tester.getTopLeft(find.byType(LassoCalloutMenu)).dy;

        select.isResizeActive = true;
        await tester.pumpWidget(buildOverlay());
        await tester.pump();
        final topWithResize = tester
            .getTopLeft(find.byType(LassoCalloutMenu))
            .dy;

        expect(
          topNormal - topWithResize,
          closeTo(30.0, 1.0),
          reason:
              'Resize mode should lift the callout strip above the rotation handle',
        );
      },
    );
  });

  group('SelectionOverlayPainter & CanvasPainter zoom-proportional visuals', () {
    test('invSelectionScale counter-scales both zoom-out and zoom-in', () {
      expect(CanvasPainter.invSelectionScale(1.0), closeTo(1.0, 1e-6));
      expect(CanvasPainter.invSelectionScale(0.2), closeTo(5.0, 1e-6));
      expect(CanvasPainter.invSelectionScale(4.0), closeTo(0.25, 1e-6));
      expect(CanvasPainter.invSelectionScale(10.0), closeTo(0.1, 1e-6));
      expect(CanvasPainter.invSelectionScale(0.0), equals(1.0));
      expect(CanvasPainter.invSelectionScale(double.nan), equals(1.0));
    });

    test(
      'SelectionOverlayPainter scales handle geometry inversely with live zoom',
      () {
        final page = EditorPage(size: const Size(1000, 1400));
        addTearDown(page.dispose);
        final controller = TransformationController();
        addTearDown(controller.dispose);

        const bounds = Rect.fromLTWH(200, 300, 100, 60);
        final select = Select.currentSelect
          ..selectResult = SelectResult(
            pageIndex: 0,
            strokes: const [],
            images: const [],
            path: Path()..addRect(bounds),
            textSelected: true,
          )
          ..doneSelecting = true
          ..isResizeActive = true;

        final painter = SelectionOverlayPainter(
          repaint: controller,
          currentSelection: select.selectResult,
          isDoneSelecting: true,
          primaryColor: Colors.blue,
          page: page,
          currentScale: 1.0,
          transformationListenable: controller,
          pageFitRatio: 1.0,
        );

        void paintAt(double zoom) {
          controller.value = _zoomAndPan(zoom);
          final recorder = ui.PictureRecorder();
          final canvas = Canvas(recorder);
          painter.paint(canvas, const Size(1000, 1400));
          recorder.endRecording().dispose();
        }

        // At 1.0x: padded = bounds.inflate(6), rotation offset = 20 -> 26 above bounds.top
        paintAt(1.0);
        expect(page.selectionRotationHandleCenter!.dy, closeTo(274.0, 1e-4));
        expect(page.selectionResizeHandles![0], equals(const Offset(194, 294)));

        // At 4.0x (zoomed in): invScale = 0.25 -> (6 + 20) * 0.25 = 6.5 above bounds.top
        paintAt(4.0);
        expect(page.selectionRotationHandleCenter!.dy, closeTo(293.5, 1e-4));
        expect(
          page.selectionResizeHandles![0],
          equals(const Offset(198.5, 298.5)),
        );

        // At 0.2x (zoomed out): invScale = 5.0 -> (6 + 20) * 5 = 130 above bounds.top
        paintAt(0.2);
        expect(page.selectionRotationHandleCenter!.dy, closeTo(170.0, 1e-4));
        expect(page.selectionResizeHandles![0], equals(const Offset(170, 270)));

        // At 10.0x (extreme zoom-in): does not collapse dashes to 0
        paintAt(10.0);
        expect(page.selectionRotationHandleCenter!.dy, closeTo(297.4, 1e-4));
      },
    );

    test(
      'SelectionOverlayPainter paints in-progress lasso at extreme zoom',
      () {
        final page = EditorPage(size: const Size(1000, 1400));
        addTearDown(page.dispose);
        final controller = TransformationController(_zoomAndPan(8.0));
        addTearDown(controller.dispose);

        final path = Path()
          ..moveTo(100, 100)
          ..lineTo(150, 100)
          ..lineTo(150, 150)
          ..close();
        final selection = SelectResult(
          pageIndex: 0,
          strokes: const [],
          images: const [],
          path: path,
        );

        final painter = SelectionOverlayPainter(
          repaint: controller,
          currentSelection: selection,
          isDoneSelecting: false,
          primaryColor: Colors.blue,
          page: page,
          currentScale: 1.0,
          transformationListenable: controller,
        );

        final recorder = ui.PictureRecorder();
        painter.paint(Canvas(recorder), const Size(1000, 1400));
        recorder.endRecording().dispose();

        expect(page.selectionResizeHandles, isNull);
        expect(page.selectionRotationHandleCenter, isNull);
      },
    );
  });

  group('SelectGesture zoom-proportional handle hit-testing', () {
    test('expands handle hit radius in canvas space when zoomed out', () {
      final host = FakeGestureHost()..currentScale = 0.2;
      final gesture = SelectGesture(host);
      final page = EditorPage();
      final stroke =
          Stroke(
              color: Colors.black,
              pressureEnabled: false,
              options: StrokeOptions(),
              pageIndex: 0,
              page: page,
              toolId: .fountainPen,
            )
            ..addPoint(const Offset(100, 200))
            ..addPoint(const Offset(300, 400));
      page.insertStroke(stroke);

      final select = Select.currentSelect..selectStrokes([stroke], 0);
      page.placeSelectionHandles(select.selectResult, scale: host.currentScale);
      final bottomRight = select.selectResult.path.getBounds().bottomRight;

      // 50 canvas units away = 10 screen px at 0.2x zoom (< 16 screen px hit radius)
      final grabbed = gesture.start(
        GesturePointer(
          page: page,
          pageIndex: 0,
          position: bottomRight + const Offset(50, 0),
        ),
      );
      expect(grabbed, isFalse, reason: 'Should grab resize handle at 0.2x');
    });

    test('tightens handle hit radius in canvas space when zoomed in', () {
      final host = FakeGestureHost()..currentScale = 5.0;
      final gesture = SelectGesture(host);
      final page = EditorPage();
      final stroke =
          Stroke(
              color: Colors.black,
              pressureEnabled: false,
              options: StrokeOptions(),
              pageIndex: 0,
              page: page,
              toolId: .fountainPen,
            )
            ..addPoint(const Offset(100, 200))
            ..addPoint(const Offset(300, 400));
      page.insertStroke(stroke);

      final select = Select.currentSelect..selectStrokes([stroke], 0);
      page.placeSelectionHandles(select.selectResult, scale: host.currentScale);
      final bounds = select.selectResult.path.getBounds();

      // 10 canvas units inside bottomRight = 50 screen px away at 5x zoom (> 16 screen px)
      final ordinaryDrag = gesture.start(
        GesturePointer(
          page: page,
          pageIndex: 0,
          position: bounds.bottomRight - const Offset(10, 10),
        ),
      );
      expect(
        ordinaryDrag,
        isTrue,
        reason: 'Should move selection rather than falsely grabbing handle',
      );
    });
  });

  group('Editor integration: lasso callout auto-resizes live on zoom', () {
    testGoldens(
      'callout strip stays constant screen size and tracks zoom without rebuilding QuillEditor',
      (tester) async {
        setupMockPathProvider();
        setupMockPrinting();
        await tester.runAsync(FileManager.init);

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
        final page = editorState.coreInfo.pages.first;
        final stroke =
            Stroke(
                color: Stroke.defaultColor,
                pressureEnabled: false,
                options: StrokeOptions(),
                pageIndex: 0,
                page: page,
                toolId: .fountainPen,
              )
              ..addPoint(const Offset(200, 300))
              ..addPoint(const Offset(360, 400));
        page.insertStroke(stroke);
        editorState.currentTool = Select.currentSelect;
        await tester.pump();

        // Select the stroke
        Offset global(Offset local) => page.renderBox!.localToGlobal(local);
        editorState.dragPageIndex = 0;
        editorState.onDrawStart(
          ScaleStartDetails(focalPoint: global(const Offset(150, 260))),
        );
        for (final corner in const [
          Offset(400, 260),
          Offset(400, 440),
          Offset(150, 440),
        ]) {
          editorState.onDrawUpdate(
            ScaleUpdateDetails(focalPoint: global(corner)),
          );
        }
        editorState.onDrawEnd(ScaleEndDetails());
        await tester.pump();

        final menuFinder = find.byType(LassoCalloutMenu);
        expect(menuFinder, findsOneWidget);
        final initialSize = tester.getSize(menuFinder);
        final quillBefore = tester.widget<QuillEditor>(
          find.byType(QuillEditor).first,
        );

        final viewer = tester.widget<InteractiveCanvasViewer>(
          find.byType(InteractiveCanvasViewer),
        );
        final controller = viewer.transformationController!;

        // Zoom within the same scale bucket (1.35x)
        controller.value = _zoomAndPan(1.35);
        await tester.pump();

        expect(tester.getSize(menuFinder).width, closeTo(initialSize.width, 1));
        expect(
          tester.getSize(menuFinder).height,
          closeTo(initialSize.height, 1),
        );
        expect(
          tester.widget<QuillEditor>(find.byType(QuillEditor).first),
          same(quillBefore),
          reason:
              'Zooming within a bucket should update the callout without rebuilding page widgets',
        );

        // Zoom in to 3.5x (anchored near stroke so it stays on screen)
        controller.value = _zoomAndPan(3.5, const Offset(-200, -350));
        await tester.pump();

        expect(menuFinder, findsOneWidget);
        expect(tester.getSize(menuFinder).width, closeTo(initialSize.width, 1));
        expect(
          tester.getSize(menuFinder).height,
          closeTo(initialSize.height, 1),
        );

        // Zoom out to 0.4x
        controller.value = _zoomAndPan(0.4, const Offset(100, 100));
        await tester.pump();

        expect(menuFinder, findsOneWidget);
        expect(tester.getSize(menuFinder).width, closeTo(initialSize.width, 1));
        expect(
          tester.getSize(menuFinder).height,
          closeTo(initialSize.height, 1),
        );
      },
    );
  });
}
