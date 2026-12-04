/// 🤖 Generated wholely or partially with Google Antigravity
library;

import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:perfect_freehand/perfect_freehand.dart';
import 'package:saber/components/canvas/_canvas_background_painter.dart';
import 'package:saber/components/canvas/_canvas_painter.dart';
import 'package:saber/components/canvas/_dimension_stroke.dart';
import 'package:saber/components/canvas/_stroke.dart';
import 'package:saber/components/canvas/canvas_gesture_detector.dart';
import 'package:saber/data/editor/page.dart';
import 'package:saber/data/flavor_config.dart';
import 'package:saber/i18n/strings.g.dart';
import 'package:sbn/tool_id.dart';

const _standardPageSize = Size(1000, 1400);

Stroke _makePenStroke({
  required EditorPage page,
  required List<Offset> points,
  int pageIndex = 0,
  Color color = Colors.black,
  double size = 6.0,
}) {
  final stroke = Stroke(
    color: color,
    pressureEnabled: false,
    options: StrokeOptions(size: size, isComplete: true),
    pageIndex: pageIndex,
    page: page,
    toolId: ToolId.fountainPen,
  );
  for (final pt in points) {
    stroke.addPoint(pt);
  }
  return stroke;
}

CanvasPainter _makePainter({
  required EditorPage page,
  int pageIndex = 0,
  int totalPages = 1,
  double currentScale = 1.0,
  bool isInfiniteCanvas = false,
  Rect? viewportRect,
  Stroke? currentStroke,
}) {
  return CanvasPainter(
    page: page,
    laserStrokes: const [],
    currentStroke: currentStroke,
    currentSelection: null,
    primaryColor: Colors.blue,
    showPageIndicator: false,
    pageIndex: pageIndex,
    totalPages: totalPages,
    currentScale: currentScale,
    defaultTextStyle: const TextStyle(fontSize: 14),
    isInfiniteCanvas: isInfiniteCanvas,
    viewportRect: viewportRect,
  );
}

/// Paints [painter] onto an unbounded recording canvas (matching Flutter's
/// `RepaintBoundary` recorder) shifted so [sampleRegion] lands at the origin,
/// then counts non-transparent pixels inside [sampleRegion].
Future<int> _countPixelsInRegion({
  required CanvasPainter painter,
  required Size pageSize,
  required Rect sampleRegion,
}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)
    ..translate(-sampleRegion.left, -sampleRegion.top);
  painter.paint(canvas, pageSize);
  final picture = recorder.endRecording();
  try {
    final image = await picture.toImage(
      sampleRegion.width.ceil(),
      sampleRegion.height.ceil(),
    );
    try {
      final byteData = await image.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      );
      if (byteData == null) return 0;
      final bytes = byteData.buffer.asUint8List();
      var count = 0;
      for (var i = 3; i < bytes.length; i += 4) {
        if (bytes[i] > 0) count++;
      }
      return count;
    } finally {
      image.dispose();
    }
  } finally {
    picture.dispose();
  }
}

bool _rectContains(Rect outer, Rect inner) =>
    inner.left >= outer.left &&
    inner.top >= outer.top &&
    inner.right <= outer.right &&
    inner.bottom <= outer.bottom;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(FlavorConfig.setup);

  group('1. Paged canvas <= 1.5x viewport culling on iPad', () {
    test(
      'iPad landscape (1180x820) at 1.0x paints y=1200 strokes before pan, '
      'during active stroke, and after pen-up despite stale top-half viewportRect',
      () async {
        final page = EditorPage(size: _standardPageSize);
        addTearDown(page.dispose);

        final lowerStroke = _makePenStroke(
          page: page,
          points: const [Offset(120, 1200), Offset(320, 1200)],
        );
        page.insertStroke(lowerStroke);

        // Initial iPad landscape viewport only covers the upper half of page 0.
        final initialViewport =
            CanvasViewportProjection.computePageLocalViewport(
              pageSize: _standardPageSize,
              pageWidth: 1000,
              topOfPage: 32,
              containerWidth: 1180,
              boundingBox: const Rect.fromLTWH(0, 0, 1180, 820),
            )!;
        expect(initialViewport.bottom, lessThan(900));

        expect(
          CanvasPainter.resolveViewportCullRect(
            viewportRect: initialViewport,
            scale: 1.0,
            isInfiniteCanvas: false,
          ),
          isNull,
        );

        const sampleLower = Rect.fromLTWH(100, 1170, 240, 60);
        final beforePanPixels = await _countPixelsInRegion(
          painter: _makePainter(
            page: page,
            currentScale: 1.0,
            viewportRect: initialViewport,
          ),
          pageSize: _standardPageSize,
          sampleRegion: sampleLower,
        );
        expect(
          beforePanPixels,
          greaterThan(0),
          reason:
              'Strokes at y=1200 must paint at 1.0x even when viewportRect only covers top half',
        );

        // Simulate drawing a new stroke at y=1240 while viewportRect is still stale.
        final inFlight = _makePenStroke(
          page: page,
          points: const [Offset(120, 1240), Offset(320, 1240)],
        );
        final activePixels = await _countPixelsInRegion(
          painter: _makePainter(
            page: page,
            currentScale: 1.0,
            viewportRect: initialViewport,
            currentStroke: inFlight,
          ),
          pageSize: _standardPageSize,
          sampleRegion: const Rect.fromLTWH(100, 1215, 240, 50),
        );
        expect(activePixels, greaterThan(0));

        // Pen-up commits stroke to page.strokes while viewportRect stays unchanged.
        page.insertStroke(inFlight);
        final afterPenUpPixels = await _countPixelsInRegion(
          painter: _makePainter(
            page: page,
            currentScale: 1.0,
            viewportRect: initialViewport,
          ),
          pageSize: _standardPageSize,
          sampleRegion: const Rect.fromLTWH(100, 1215, 240, 50),
        );
        expect(
          afterPenUpPixels,
          greaterThan(0),
          reason: 'Newly committed stroke at y=1240 must not vanish on pen-up',
        );
      },
    );

    test(
      'iPad portrait (834x1194) at 1.0x paints lower-page strokes without zoom or focus',
      () async {
        final page = EditorPage(size: _standardPageSize);
        addTearDown(page.dispose);

        page.insertStroke(
          _makePenStroke(
            page: page,
            points: const [Offset(150, 1200), Offset(350, 1200)],
          ),
        );
        page.insertStroke(
          _makePenStroke(
            page: page,
            points: const [Offset(150, 1340), Offset(350, 1340)],
          ),
        );

        // Portrait iPad with header/toolbar (~1020px canvas height, 834px fitted width).
        final portraitViewport =
            CanvasViewportProjection.computePageLocalViewport(
              pageSize: _standardPageSize,
              pageWidth: 834,
              topOfPage: 32,
              containerWidth: 834,
              boundingBox: const Rect.fromLTWH(0, 0, 834, 1020),
            )!;
        expect(portraitViewport.bottom, lessThan(1200));

        final painter = _makePainter(
          page: page,
          currentScale: 1.0,
          viewportRect: portraitViewport,
        );
        final pixels1200 = await _countPixelsInRegion(
          painter: painter,
          pageSize: _standardPageSize,
          sampleRegion: const Rect.fromLTWH(130, 1170, 240, 60),
        );
        final pixels1340 = await _countPixelsInRegion(
          painter: painter,
          pageSize: _standardPageSize,
          sampleRegion: const Rect.fromLTWH(130, 1310, 240, 60),
        );
        expect(pixels1200, greaterThan(0));
        expect(pixels1340, greaterThan(0));
      },
    );

    testWidgets(
      'multi-page scroll at 1.0x paints Page 1 y=50..1350 after 5px entry without zooming or focusing',
      (tester) async {
        tester.view.physicalSize = const Size(1180, 820);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final page0 = EditorPage(size: _standardPageSize);
        final page1 = EditorPage(size: _standardPageSize);
        addTearDown(() {
          page0.dispose();
          page1.dispose();
        });

        page1.insertStroke(
          _makePenStroke(
            page: page1,
            pageIndex: 1,
            points: const [Offset(120, 50), Offset(320, 50)],
          ),
        );
        page1.insertStroke(
          _makePenStroke(
            page: page1,
            pageIndex: 1,
            points: const [Offset(120, 700), Offset(320, 700)],
          ),
        );
        page1.insertStroke(
          _makePenStroke(
            page: page1,
            pageIndex: 1,
            points: const [Offset(120, 1350), Offset(320, 1350)],
          ),
        );

        final controller = TransformationController();
        addTearDown(controller.dispose);
        final capturedPage1Painters = <CanvasPainter>[];

        await tester.pumpWidget(
          TranslationProvider(
            child: MaterialApp(
              home: Scaffold(
                body: SizedBox(
                  width: 1180,
                  height: 820,
                  child: CanvasGestureDetector(
                    filePath: '/test_ipad_multipage_5px_entry',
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
                    pages: [page0, page1],
                    initialPageIndex: null,
                    isTextEditing: () => false,
                    transformationController: controller,
                    placeholderPageBuilder: (_, idx) => Center(
                      child: FittedBox(
                        child: SizedBox(
                          width: _standardPageSize.width,
                          height: _standardPageSize.height,
                        ),
                      ),
                    ),
                    pageBuilder: (_, idx, [viewportRect]) {
                      final page = idx == 0 ? page0 : page1;
                      final painter = _makePainter(
                        page: page,
                        pageIndex: idx,
                        totalPages: 2,
                        currentScale: 1.0,
                        viewportRect: viewportRect,
                      );
                      if (idx == 1) {
                        capturedPage1Painters.add(painter);
                      }
                      return Center(
                        child: FittedBox(
                          child: SizedBox(
                            width: page.size.width,
                            height: page.size.height,
                            child: CustomPaint(foregroundPainter: painter),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        expect(page1.isRendered, isFalse);

        // Top of page 1 = 32 (top spacers) + 1400 (page 0) + 16 (gap) = 1448.
        // Scroll so only 5px of Page 1 enters the bottom of the 820px viewport.
        controller.value = Matrix4.translationValues(
          0,
          -(1448.0 + 5.0 - 820.0),
          0,
        );
        await tester.pump();
        expect(page1.isRendered, isTrue);
        expect(capturedPage1Painters, isNotEmpty);
        expect(capturedPage1Painters.last.viewportRect!.bottom, closeTo(5, 1));

        // Scroll 500px further down (Page 0 is still visible at the top so
        // _cachedBuiltChild stays cached without rebuilding).
        final buildsAfterEntry = capturedPage1Painters.length;
        controller.value = Matrix4.translationValues(
          0,
          -(1448.0 + 505.0 - 820.0),
          0,
        );
        await tester.pump();
        expect(capturedPage1Painters.length, equals(buildsAfterEntry));

        final activePage1Painter = capturedPage1Painters.last;
        final pixelsTop = await tester.runAsync(
          () => _countPixelsInRegion(
            painter: activePage1Painter,
            pageSize: _standardPageSize,
            sampleRegion: const Rect.fromLTWH(100, 20, 240, 60),
          ),
        );
        final pixelsMid = await tester.runAsync(
          () => _countPixelsInRegion(
            painter: activePage1Painter,
            pageSize: _standardPageSize,
            sampleRegion: const Rect.fromLTWH(100, 670, 240, 60),
          ),
        );
        final pixelsBottom = await tester.runAsync(
          () => _countPixelsInRegion(
            painter: activePage1Painter,
            pageSize: _standardPageSize,
            sampleRegion: const Rect.fromLTWH(100, 1320, 240, 60),
          ),
        );

        expect(pixelsTop, greaterThan(0));
        expect(pixelsMid, greaterThan(0));
        expect(pixelsBottom, greaterThan(0));
      },
    );

    test(
      'CanvasPainter.shouldRepaint skips intra-page viewport changes at <= 1.5x '
      'but repaints when an offscreen focused page (Rect.zero) becomes visible',
      () {
        final page = EditorPage(size: _standardPageSize);
        addTearDown(page.dispose);

        final topHalf = _makePainter(
          page: page,
          currentScale: 1.0,
          viewportRect: const Rect.fromLTWH(0, 0, 1000, 650),
        );
        final bottomHalf = _makePainter(
          page: page,
          currentScale: 1.0,
          viewportRect: const Rect.fromLTWH(0, 650, 1000, 750),
        );
        final offscreenFocused = _makePainter(
          page: page,
          currentScale: 1.0,
          viewportRect: Rect.zero,
        );

        expect(bottomHalf.shouldRepaint(topHalf), isFalse);
        expect(topHalf.shouldRepaint(offscreenFocused), isTrue);
        expect(offscreenFocused.shouldRepaint(topHalf), isTrue);
      },
    );
  });

  group('2. High-zoom (> 1.5x) tile boundaries and active pan gestures', () {
    test('evaluatePageRebuild defers small intra-tile active pan but rebuilds '
        'immediately when live viewport exits painted cull rect mid-pan', () {
      final pages = [EditorPage(size: _standardPageSize)];
      addTearDown(pages.first.dispose);
      const bounds = BoxConstraints(maxWidth: 1180, maxHeight: 820);
      const viewportSize = Size(1180, 820);

      final startMatrix = Matrix4.translationValues(-100, -100, 0)
        ..scaleByDouble(2.0, 2.0, 1.0, 1.0);
      // Small 40px screen drag (20px scene delta) stays well inside the 256px tile margin.
      final smallPanMatrix = Matrix4.translationValues(-100, -140, 0)
        ..scaleByDouble(2.0, 2.0, 1.0, 1.0);
      // Long 900px screen drag (450px scene delta) escapes the painted cull rect.
      final longPanMatrix = Matrix4.translationValues(-100, -1000, 0)
        ..scaleByDouble(2.0, 2.0, 1.0, 1.0);

      final smallResult = CanvasViewportProjection.evaluatePageRebuild(
        oldMatrix: startMatrix,
        newMatrix: smallPanMatrix,
        viewportSize: viewportSize,
        containerBounds: bounds,
        pages: pages,
        isInfiniteCanvas: false,
        isGestureActive: true,
      );
      expect(smallResult.shouldRebuild, isFalse);
      expect(smallResult.markHighZoomRefresh, isTrue);

      final escapeResult = CanvasViewportProjection.evaluatePageRebuild(
        oldMatrix: startMatrix,
        newMatrix: longPanMatrix,
        viewportSize: viewportSize,
        containerBounds: bounds,
        pages: pages,
        isInfiniteCanvas: false,
        isGestureActive: true,
      );
      expect(
        escapeResult.shouldRebuild,
        isTrue,
        reason:
            'Mid-pan escape beyond painted cull rect must rebuild immediately so strokes never blank',
      );
    });

    test(
      'active pinch-out from 6.0x to 1.6x rebuilds immediately when live viewport expands past old cull rect',
      () {
        final pages = [EditorPage(size: _standardPageSize)];
        addTearDown(pages.first.dispose);
        const bounds = BoxConstraints(maxWidth: 1180, maxHeight: 820);
        const viewportSize = Size(1180, 820);

        final zoomedIn = Matrix4.translationValues(-1500, -1500, 0)
          ..scaleByDouble(6.0, 6.0, 1.0, 1.0);
        final zoomedOutStillHigh = Matrix4.translationValues(-200, -200, 0)
          ..scaleByDouble(1.6, 1.6, 1.0, 1.0);

        final result = CanvasViewportProjection.evaluatePageRebuild(
          oldMatrix: zoomedIn,
          newMatrix: zoomedOutStillHigh,
          viewportSize: viewportSize,
          containerBounds: bounds,
          pages: pages,
          isInfiniteCanvas: false,
          isGestureActive: true,
        );
        expect(result.shouldRebuild, isTrue);
      },
    );

    test(
      'non-gesture high-zoom tile shift triggers rebuild and CanvasPainter.shouldRepaint',
      () {
        final page = EditorPage(size: _standardPageSize);
        addTearDown(page.dispose);
        const bounds = BoxConstraints(maxWidth: 1180, maxHeight: 820);
        const viewportSize = Size(1180, 820);

        final m1 = Matrix4.translationValues(-100, -100, 0)
          ..scaleByDouble(2.0, 2.0, 1.0, 1.0);
        final m2 = Matrix4.translationValues(-100, -700, 0)
          ..scaleByDouble(2.0, 2.0, 1.0, 1.0);

        final result = CanvasViewportProjection.evaluatePageRebuild(
          oldMatrix: m1,
          newMatrix: m2,
          viewportSize: viewportSize,
          containerBounds: bounds,
          pages: [page],
          isInfiniteCanvas: false,
          isGestureActive: false,
        );
        expect(result.shouldRebuild, isTrue);

        final p1 = _makePainter(
          page: page,
          currentScale: 2.0,
          viewportRect: const Rect.fromLTWH(50, 50, 500, 400),
        );
        final p2 = _makePainter(
          page: page,
          currentScale: 2.0,
          viewportRect: const Rect.fromLTWH(50, 350, 500, 400),
        );
        expect(p2.shouldRepaint(p1), isTrue);
      },
    );
  });

  group('3. Infinite canvas viewport culling across 0.25x..6.0x', () {
    test(
      'resolveViewportCullRect matches quantizedInfiniteRect at 1.0x/0.5x/0.25x '
      'and live viewport never escapes painted cull rect while rebuild is suppressed',
      () {
        final pages = [EditorPage(size: _standardPageSize)];
        addTearDown(pages.first.dispose);
        const bounds = BoxConstraints(maxWidth: 1180, maxHeight: 820);
        const viewportSize = Size(1180, 820);

        for (final scale in const [1.0, 0.5, 0.25]) {
          final startMatrix = Matrix4.identity()
            ..scaleByDouble(scale, scale, 1.0, 1.0);
          final startViewport = Rect.fromLTWH(
            0,
            0,
            viewportSize.width / scale,
            viewportSize.height / scale,
          );
          final paintedCull = CanvasPainter.resolveViewportCullRect(
            viewportRect: startViewport,
            scale: scale,
            isInfiniteCanvas: true,
          );
          expect(
            paintedCull,
            equals(
              CanvasBackgroundPainter.quantizedInfiniteRect(
                startViewport,
                scale,
              ),
            ),
          );

          for (final panSceneX in const [50.0, 200.0, 450.0, 900.0, 1800.0]) {
            final movedMatrix = Matrix4.translationValues(
              -panSceneX * scale,
              0,
              0,
            )..scaleByDouble(scale, scale, 1.0, 1.0);
            final liveViewport = startViewport.shift(Offset(panSceneX, 0));

            final decision = CanvasViewportProjection.evaluatePageRebuild(
              oldMatrix: startMatrix,
              newMatrix: movedMatrix,
              viewportSize: viewportSize,
              containerBounds: bounds,
              pages: pages,
              isInfiniteCanvas: true,
              isGestureActive: true,
            );
            if (!decision.shouldRebuild) {
              expect(
                _rectContains(paintedCull!, liveViewport),
                isTrue,
                reason:
                    'At scale $scale and pan $panSceneX, suppressed rebuild must keep liveViewport inside paintedCull',
              );
            }
          }
        }
      },
    );

    test(
      'CanvasPainter.shouldRepaint returns true when infinite quantized tile changes at <= 1.5x '
      'and false for tiny intra-tile pans',
      () {
        final page = EditorPage(size: _standardPageSize);
        addTearDown(page.dispose);

        for (final scale in const [1.0, 0.5, 0.25]) {
          final step =
              500.0 / CanvasBackgroundPainter.quantizedScaleForInfinite(scale);
          final baseViewport = Rect.fromLTWH(0, 0, 1180 / scale, 820 / scale);
          final tinyShift = baseViewport.shift(const Offset(5, 5));
          final tileCrossing = baseViewport.shift(Offset(step * 1.5, 0));

          final pBase = _makePainter(
            page: page,
            currentScale: scale,
            isInfiniteCanvas: true,
            viewportRect: baseViewport,
          );
          final pTiny = _makePainter(
            page: page,
            currentScale: scale,
            isInfiniteCanvas: true,
            viewportRect: tinyShift,
          );
          final pCross = _makePainter(
            page: page,
            currentScale: scale,
            isInfiniteCanvas: true,
            viewportRect: tileCrossing,
          );

          expect(
            pTiny.shouldRepaint(pBase),
            isFalse,
            reason: 'Tiny intra-tile pan at $scale should not repaint',
          );
          expect(
            pCross.shouldRepaint(pBase),
            isTrue,
            reason:
                'Quantized tile change at $scale on infinite canvas must repaint',
          );
        }
      },
    );

    test('infinite canvas paints strokes in the quantized tile margin (220px..500px outside viewportRect) '
        'at 1.0x and 0.5x', () async {
      final page = EditorPage(size: _standardPageSize);
      addTearDown(page.dispose);

      // At 1.0x with viewport (0, 0, 1180, 820), quantizedInfiniteRect covers right to 2000.
      // A stroke at x=1450 is 270px outside viewportRect (> old 128px inflate!).
      page.insertStroke(
        _makePenStroke(
          page: page,
          points: const [Offset(1420, 400), Offset(1560, 400)],
        ),
      );
      // At 0.5x with viewport (0, 0, 2360, 1640), quantizedInfiniteRect covers right to 4000.
      // A stroke at x=2900 is 540px outside viewportRect.
      page.insertStroke(
        _makePenStroke(
          page: page,
          points: const [Offset(2860, 400), Offset(3020, 400)],
        ),
      );

      final pixels1x = await _countPixelsInRegion(
        painter: _makePainter(
          page: page,
          currentScale: 1.0,
          isInfiniteCanvas: true,
          viewportRect: const Rect.fromLTWH(0, 0, 1180, 820),
        ),
        pageSize: _standardPageSize,
        sampleRegion: const Rect.fromLTWH(1400, 370, 180, 60),
      );
      expect(pixels1x, greaterThan(0));

      final pixels05x = await _countPixelsInRegion(
        painter: _makePainter(
          page: page,
          currentScale: 0.5,
          isInfiniteCanvas: true,
          viewportRect: const Rect.fromLTWH(0, 0, 2360, 1640),
        ),
        pageSize: _standardPageSize,
        sampleRegion: const Rect.fromLTWH(2840, 370, 200, 60),
      );
      expect(pixels05x, greaterThan(0));
    });

    test(
      'infinite canvas active pan at 2.0x and 6.0x rebuilds immediately when exiting painted cull rect',
      () {
        final pages = [EditorPage(size: _standardPageSize)];
        addTearDown(pages.first.dispose);
        const bounds = BoxConstraints(maxWidth: 1180, maxHeight: 820);
        const viewportSize = Size(1180, 820);

        for (final scale in const [2.0, 6.0]) {
          final start = Matrix4.translationValues(-400 * scale, -400 * scale, 0)
            ..scaleByDouble(scale, scale, 1.0, 1.0);
          final escaped = Matrix4.translationValues(
            -900 * scale,
            -400 * scale,
            0,
          )..scaleByDouble(scale, scale, 1.0, 1.0);

          final result = CanvasViewportProjection.evaluatePageRebuild(
            oldMatrix: start,
            newMatrix: escaped,
            viewportSize: viewportSize,
            containerBounds: bounds,
            pages: pages,
            isInfiniteCanvas: true,
            isGestureActive: true,
          );
          expect(
            result.shouldRebuild,
            isTrue,
            reason:
                'Infinite canvas active pan at $scale must rebuild when escaping painted cull rect',
          );
        }

        // At 6.0x, panning so newBounds exits quantizedHighZoomViewport (right > 768)
        // while quantizedInfiniteRect stays identical (0..1024) must still rebuild mid-pan.
        final start6x = Matrix4.translationValues(-400 * 6.0, -400 * 6.0, 0)
          ..scaleByDouble(6.0, 6.0, 1.0, 1.0);
        final escapedHighZoomOnly = Matrix4.translationValues(
          -590 * 6.0,
          -400 * 6.0,
          0,
        )..scaleByDouble(6.0, 6.0, 1.0, 1.0);
        final result6x = CanvasViewportProjection.evaluatePageRebuild(
          oldMatrix: start6x,
          newMatrix: escapedHighZoomOnly,
          viewportSize: viewportSize,
          containerBounds: bounds,
          pages: pages,
          isInfiniteCanvas: true,
          isGestureActive: true,
        );
        expect(result6x.shouldRebuild, isTrue);
      },
    );
  });

  group('4. Picture cache invalidation and < 0.2x LOD invariants', () {
    test('cachedNonHighlighterPicture invalidates when moving from high-zoom partial cull to full-page 1.0x '
        'and when panning across infinite-canvas regions', () async {
      final page = EditorPage(size: _standardPageSize);
      addTearDown(page.dispose);

      page.insertStroke(
        _makePenStroke(
          page: page,
          points: const [Offset(100, 100), Offset(250, 100)],
        ),
      );
      page.insertStroke(
        _makePenStroke(
          page: page,
          points: const [Offset(100, 1200), Offset(250, 1200)],
        ),
      );
      page.insertStroke(
        _makePenStroke(
          page: page,
          points: const [Offset(2200, 300), Offset(2360, 300)],
        ),
      );

      final activeStroke = _makePenStroke(
        page: page,
        points: const [Offset(10, 10), Offset(20, 20)],
      );

      // 1. Populate picture cache at high zoom (2.5x) covering only upper page.
      await _countPixelsInRegion(
        painter: _makePainter(
          page: page,
          currentScale: 2.5,
          viewportRect: const Rect.fromLTWH(0, 0, 400, 300),
          currentStroke: activeStroke,
        ),
        pageSize: _standardPageSize,
        sampleRegion: const Rect.fromLTWH(80, 70, 200, 60),
      );
      expect(page.cachedNonHighlighterPicture, isNotNull);
      expect(
        page.strokePictureCacheKey!.recordedCullRect.bottom,
        lessThan(1200),
      );

      // 2. Zoom back to 1.0x on paged canvas with active overlay: must invalidate
      //    the partial high-zoom cache and render y=1200.
      final fullPagePixels = await _countPixelsInRegion(
        painter: _makePainter(
          page: page,
          currentScale: 1.0,
          viewportRect: const Rect.fromLTWH(0, 0, 1000, 650),
          currentStroke: activeStroke,
        ),
        pageSize: _standardPageSize,
        sampleRegion: const Rect.fromLTWH(80, 1170, 200, 60),
      );
      expect(fullPagePixels, greaterThan(0));
      expect(
        _rectContains(
          page.strokePictureCacheKey!.recordedCullRect,
          Offset.zero & _standardPageSize,
        ),
        isTrue,
      );

      // 3. On infinite canvas, pan from origin to x=2000 with active overlay:
      //    must invalidate cache and paint the stroke at x=2200.
      await _countPixelsInRegion(
        painter: _makePainter(
          page: page,
          currentScale: 1.0,
          isInfiniteCanvas: true,
          viewportRect: const Rect.fromLTWH(0, 0, 800, 600),
          currentStroke: activeStroke,
        ),
        pageSize: _standardPageSize,
        sampleRegion: const Rect.fromLTWH(80, 70, 200, 60),
      );

      final pannedInfinitePixels = await _countPixelsInRegion(
        painter: _makePainter(
          page: page,
          currentScale: 1.0,
          isInfiniteCanvas: true,
          viewportRect: const Rect.fromLTWH(2000, 0, 800, 600),
          currentStroke: activeStroke,
        ),
        pageSize: _standardPageSize,
        sampleRegion: const Rect.fromLTWH(2180, 270, 200, 60),
      );
      expect(pannedInfinitePixels, greaterThan(0));
    });

    test(
      'cachedNonHighlighterPicture does not reuse < 0.2x sub-pixel LOD picture at 0.35x',
      () async {
        final page = EditorPage(size: _standardPageSize);
        addTearDown(page.dispose);

        // Bounding box expands points by size/2 on each side -> 9x4 (longestSide 9):
        // at 0.05x -> 9 * 0.05 = 0.45 (< 0.6, dropped by LOD),
        // at 0.35x -> must invalidate cachedNonHighlighterPicture and render.
        page.insertStroke(
          _makePenStroke(
            page: page,
            size: 4.0,
            points: const [Offset(200, 200), Offset(205, 200)],
          ),
        );
        final activeStroke = _makePenStroke(
          page: page,
          points: const [Offset(10, 10), Offset(20, 20)],
        );

        final pixelsAt005x = await _countPixelsInRegion(
          painter: _makePainter(
            page: page,
            currentScale: 0.05,
            isInfiniteCanvas: false,
            viewportRect: null,
            currentStroke: activeStroke,
          ),
          pageSize: _standardPageSize,
          sampleRegion: const Rect.fromLTWH(180, 180, 60, 40),
        );
        expect(pixelsAt005x, equals(0));
        final lodCachedPicture = page.cachedNonHighlighterPicture;
        expect(lodCachedPicture, isNotNull);

        final pixelsAt035x = await _countPixelsInRegion(
          painter: _makePainter(
            page: page,
            currentScale: 0.35,
            isInfiniteCanvas: false,
            viewportRect: null,
            currentStroke: activeStroke,
          ),
          pageSize: _standardPageSize,
          sampleRegion: const Rect.fromLTWH(180, 180, 60, 40),
        );
        expect(
          identical(page.cachedNonHighlighterPicture, lodCachedPicture),
          isFalse,
        );
        expect(pixelsAt035x, greaterThan(0));
      },
    );

    test(
      'DimensionStroke labels and zero-thickness straight strokes remain painted below 0.2x',
      () async {
        final page = EditorPage(size: _standardPageSize);
        addTearDown(page.dispose);

        final shortDim = DimensionStroke(
          color: Colors.deepOrange,
          pressureEnabled: false,
          options: StrokeOptions(size: 2.5),
          pageIndex: 0,
          page: page,
          toolId: ToolId.dimension,
          start: const Offset(100, 100),
          end: const Offset(110, 100),
          offset: 8.0,
          text: '10 mm',
        );
        final flatStroke = _makePenStroke(
          page: page,
          size: 4.0,
          points: const [Offset(300, 300), Offset(312, 300)],
        );
        page.insertStroke(shortDim);
        page.insertStroke(flatStroke);

        final painter = _makePainter(
          page: page,
          currentScale: 0.15,
          isInfiniteCanvas: true,
          viewportRect: const Rect.fromLTWH(0, 0, 2000, 2000),
        );

        final dimPixels = await _countPixelsInRegion(
          painter: painter,
          pageSize: _standardPageSize,
          sampleRegion: const Rect.fromLTWH(60, 80, 100, 60),
        );
        final flatPixels = await _countPixelsInRegion(
          painter: painter,
          pageSize: _standardPageSize,
          sampleRegion: const Rect.fromLTWH(290, 285, 40, 30),
        );

        expect(
          dimPixels,
          greaterThan(0),
          reason:
              'DimensionStroke with text must not be dropped/replaced at 0.15x',
        );
        expect(
          flatPixels,
          greaterThan(0),
          reason:
              'Zero-height straight strokes must inflate before LOD rect fill so they never vanish',
        );
      },
    );
  });

  group('5. Container width consistency for docked iPad toolbars', () {
    testWidgets(
      'CanvasGestureDetector uses containerBounds.maxWidth rather than full screen width on initial scrollToPage',
      (tester) async {
        tester.view.physicalSize = const Size(1180, 820);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final pages = [
          EditorPage(size: _standardPageSize),
          EditorPage(size: _standardPageSize),
        ];
        addTearDown(() {
          for (final p in pages) {
            p.dispose();
          }
        });
        final controller = TransformationController();
        addTearDown(controller.dispose);

        Widget buildTree({required String filePath, int? initialPageIndex}) =>
            TranslationProvider(
              child: MaterialApp(
                home: Scaffold(
                  body: Row(
                    children: [
                      const SizedBox(width: 480, height: 820),
                      Expanded(
                        child: CanvasGestureDetector(
                          filePath: filePath,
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
                          pages: pages,
                          initialPageIndex: initialPageIndex,
                          isTextEditing: () => false,
                          transformationController: controller,
                          placeholderPageBuilder: (_, _) =>
                              const SizedBox(width: 1000, height: 1400),
                          pageBuilder: (_, _, [_]) =>
                              const SizedBox(width: 1000, height: 1400),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );

        // Initial unloaded build populates containerBounds.maxWidth = 700.
        await tester.pumpWidget(buildTree(filePath: ''));
        await tester.pump();

        // Loaded note triggers setInitialTransform -> scrollToPage(pageIndex: 1).
        await tester.pumpWidget(
          buildTree(
            filePath: '/test_docked_toolbar_width',
            initialPageIndex: 1,
          ),
        );
        await tester.pump();

        final expectedTop = CanvasGestureDetector.getTopOfPage(
          pageIndex: 1,
          pages: pages,
          screenWidth: 700,
        );
        expect(
          controller.value.getTranslation().y,
          closeTo(-expectedTop + 50, 1e-3),
          reason:
              'Initial scrollToPage must use containerBounds.maxWidth (700) rather than full MediaQuery width (1180)',
        );
      },
    );
  });
}
