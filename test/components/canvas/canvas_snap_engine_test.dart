/// 🤖 Generated wholely or partially with Google Antigravity
library;

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:perfect_freehand/perfect_freehand.dart';
import 'package:saber/components/canvas/_arrow_stroke.dart';
import 'package:saber/components/canvas/_dimension_stroke.dart';
import 'package:saber/components/canvas/_stroke.dart';
import 'package:saber/components/canvas/inner_canvas.dart';
import 'package:saber/data/editor/editor_core_info.dart';
import 'package:saber/data/editor/gestures/pen_gesture.dart';
import 'package:saber/data/editor/gestures/tool_gesture.dart';
import 'package:saber/data/editor/page.dart';
import 'package:saber/data/flavor_config.dart';
import 'package:saber/data/prefs.dart';
import 'package:saber/data/tools/arrow.dart';
import 'package:saber/data/tools/dimension.dart';
import 'package:saber/data/tools/highlighter.dart';
import 'package:saber/data/tools/pen.dart';
import 'package:saber/data/tools/pencil.dart';
import 'package:saber/data/tools/ruler.dart';
import 'package:saber/data/tools/shape_pen.dart';
import 'package:saber/i18n/strings.g.dart';
import 'package:sbn/canvas_background_pattern.dart';
import 'package:sbn/tool_id.dart';

import '../../utils/fake_gesture_host.dart';

/// Generates collinear points along the ray from [start] at [angleDegrees]
/// with [length], suitable for triggering unistroke line recognition
/// (`>= Unistroke.numPoints`).
List<Offset> _linePoints({
  required Offset start,
  required double angleDegrees,
  double length = 300,
  int steps = 70,
}) {
  final rad = angleDegrees * pi / 180;
  final dx = length * cos(rad);
  final dy = length * sin(rad);
  return [
    for (int i = 0; i <= steps; i++)
      Offset(start.dx + dx * (i / steps), start.dy + dy * (i / steps)),
  ];
}

double _angleDegrees(Offset start, Offset end) =>
    atan2(end.dy - start.dy, end.dx - start.dx) * 180 / pi;

/// Runs a full [PenGesture] drag across [points] and returns the stroke
/// inserted onto [page].
Stroke _drawWithPenGesture({
  required Pen pen,
  required EditorPage page,
  required List<Offset> points,
}) {
  final host = FakeGestureHost()..currentTool = pen;
  final gesture = PenGesture(host, onCircleDetected: (_) {});

  gesture.start(
    GesturePointer(page: page, pageIndex: 0, position: points.first),
  );
  for (int i = 1; i < points.length; i++) {
    gesture.update(
      GesturePointer(page: page, pageIndex: 0, position: points[i]),
    );
  }
  gesture.end(GesturePointer(page: page, pageIndex: 0, position: points.last));

  expect(page.strokes, isNotEmpty);
  return page.strokes.last;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    FlavorConfig.setup();
  });

  setUp(() {
    stows.snapToGrid.value = false;
    stows.gridSize.value = 20.0;
    stows.snapToAngle.value = false;
    stows.snapAngleStep.value = 15;
    stows.autoStraightenLines.value = true;
    stows.highlighterDrawInStraightLine.value = false;
    stows.scribbleToErase.value = false;
    stows.circleToSelect.value = false;
    Pen.currentStroke = null;
    ShapePen.detectedShape = null;
  });

  group('1. Live Page Pattern & LineHeight Sync', () {
    test(
      'EditorPageSnapExtension reads direct paperPattern and paperLineHeight overrides',
      () {
        final page = EditorPage(
          paperPattern: CanvasBackgroundPattern.isometric,
          paperLineHeight: 48,
        );

        expect(
          page.backgroundPattern,
          equals(CanvasBackgroundPattern.isometric),
        );
        expect(page.isIsometricPattern, isTrue);
        expect(page.lineHeight, equals(48));
        expect(page.effectiveSnapGridSize, equals(48.0));
      },
    );

    test(
      'EditorPageSnapExtension falls back to stows.gridSize only when unset',
      () {
        stows.gridSize.value = 35.0;
        final page = EditorPage();

        expect(page.backgroundPattern, isNull);
        expect(page.lineHeight, isNull);
        expect(page.effectiveSnapGridSize, equals(35.0));
      },
    );

    testWidgets(
      'InnerCanvas syncs coreInfo backgroundPattern and lineHeight to page on build and update',
      (tester) async {
        final page = EditorPage(size: const Size(600, 800));
        final coreInfo = EditorCoreInfo(filePath: '/snap_sync_test')
          ..backgroundPattern = CanvasBackgroundPattern.dots
          ..lineHeight = 44
          ..pages = [page];
        addTearDown(coreInfo.dispose);

        Widget buildCanvas(EditorCoreInfo info) => TranslationProvider(
          child: MaterialApp(
            home: Scaffold(
              body: OverflowBox(
                alignment: Alignment.topLeft,
                minWidth: 0,
                maxWidth: double.infinity,
                minHeight: 0,
                maxHeight: double.infinity,
                child: InnerCanvas(
                  pageIndex: 0,
                  width: 600,
                  height: 800,
                  coreInfo: info,
                  currentStroke: null,
                  currentStrokeDetectedShape: null,
                  currentSelection: null,
                  currentToolIsSelect: false,
                  currentScale: 1.0,
                ),
              ),
            ),
          ),
        );

        await tester.pumpWidget(buildCanvas(coreInfo));

        expect(page.backgroundPattern, equals(CanvasBackgroundPattern.dots));
        expect(page.isIsometricPattern, isFalse);
        expect(page.lineHeight, equals(44));
        expect(page.effectiveSnapGridSize, equals(44.0));

        // Update notebook pattern to isometric and lineHeight to 60.
        final updatedCoreInfo = EditorCoreInfo(filePath: '/snap_sync_test')
          ..backgroundPattern = CanvasBackgroundPattern.isometric
          ..lineHeight = 60
          ..pages = [page];
        await tester.pumpWidget(buildCanvas(updatedCoreInfo));

        expect(
          page.backgroundPattern,
          equals(CanvasBackgroundPattern.isometric),
        );
        expect(page.isIsometricPattern, isTrue);
        expect(page.lineHeight, equals(60));
        expect(page.effectiveSnapGridSize, equals(60.0));

        // Per-page override wins over notebook coreInfo.
        page.paperPattern = CanvasBackgroundPattern.lined;
        page.paperLineHeight = 32;
        await tester.pumpWidget(buildCanvas(updatedCoreInfo));

        expect(page.backgroundPattern, equals(CanvasBackgroundPattern.lined));
        expect(page.isIsometricPattern, isFalse);
        expect(page.lineHeight, equals(32));
        expect(page.effectiveSnapGridSize, equals(32.0));
      },
    );
  });

  group('2. Grid Snapping (Cartesian & Isometric) Across All Tools', () {
    test(
      'Ruler, ArrowTool, and DimensionTool snap to page Cartesian lineHeight',
      () {
        stows.snapToGrid.value = true;
        stows.gridSize.value =
            20.0; // Deliberately different from page lineHeight
        final page = EditorPage(
          paperPattern: CanvasBackgroundPattern.dots,
          paperLineHeight: 50,
        );

        // Ruler
        final ruler = Ruler();
        ruler.onDragStart(const Offset(42, 61), page, 0, null);
        ruler.onDragUpdate(const Offset(143, 191), null);
        final rulerStroke = ruler.onDragEnd()!;
        expect(rulerStroke.firstPoint, equals(const Offset(50, 50)));
        expect(rulerStroke.lastPoint, equals(const Offset(150, 200)));

        // ArrowTool
        final arrowTool = ArrowTool();
        arrowTool.onDragStart(const Offset(42, 61), page, 0, null);
        arrowTool.onDragUpdate(const Offset(143, 191), null);
        final arrowStroke = arrowTool.onDragEnd()! as ArrowStroke;
        expect(arrowStroke.start, equals(const Offset(50, 50)));
        expect(arrowStroke.end, equals(const Offset(150, 200)));

        // DimensionTool
        final dimTool = DimensionTool();
        dimTool.onDragStart(const Offset(42, 61), page, 0, null);
        dimTool.onDragUpdate(const Offset(143, 191), null);
        final dimStroke = dimTool.onDragEnd()! as DimensionStroke;
        expect(dimStroke.start, equals(const Offset(50, 50)));
        expect(dimStroke.end, equals(const Offset(150, 200)));
      },
    );

    test(
      'Ruler, ArrowTool, DimensionTool, and ShapePen snap to Isometric grid vertices',
      () {
        stows.snapToGrid.value = true;
        stows.gridSize.value = 20.0;
        const lineHeight = 40;
        final page = EditorPage(
          paperPattern: CanvasBackgroundPattern.isometric,
          paperLineHeight: lineHeight,
        );

        const rawStart = Offset(38, 22);
        const rawEnd = Offset(170, 145);
        final expectedStart = Stroke.snapPointToIsometricGrid(
          rawStart,
          lineHeight.toDouble(),
        );
        final expectedEnd = Stroke.snapPointToIsometricGrid(
          rawEnd,
          lineHeight.toDouble(),
        );

        // Verify isometric vertex differs from Cartesian 40px grid
        expect(
          expectedStart,
          isNot(
            equals(Stroke.snapPointToGrid(rawStart, lineHeight.toDouble())),
          ),
        );

        // Ruler
        final ruler = Ruler();
        ruler.onDragStart(rawStart, page, 0, null);
        ruler.onDragUpdate(rawEnd, null);
        final rulerStroke = ruler.onDragEnd()!;
        expect(rulerStroke.firstPoint!.dx, closeTo(expectedStart.dx, 1e-6));
        expect(rulerStroke.firstPoint!.dy, closeTo(expectedStart.dy, 1e-6));
        expect(rulerStroke.lastPoint!.dx, closeTo(expectedEnd.dx, 1e-6));
        expect(rulerStroke.lastPoint!.dy, closeTo(expectedEnd.dy, 1e-6));

        // ArrowTool
        final arrowTool = ArrowTool();
        arrowTool.onDragStart(rawStart, page, 0, null);
        arrowTool.onDragUpdate(rawEnd, null);
        final arrowStroke = arrowTool.onDragEnd()! as ArrowStroke;
        expect(arrowStroke.start.dx, closeTo(expectedStart.dx, 1e-6));
        expect(arrowStroke.start.dy, closeTo(expectedStart.dy, 1e-6));
        expect(arrowStroke.end.dx, closeTo(expectedEnd.dx, 1e-6));
        expect(arrowStroke.end.dy, closeTo(expectedEnd.dy, 1e-6));

        // DimensionTool
        final dimTool = DimensionTool();
        dimTool.onDragStart(rawStart, page, 0, null);
        dimTool.onDragUpdate(rawEnd, null);
        final dimStroke = dimTool.onDragEnd()! as DimensionStroke;
        expect(dimStroke.start.dx, closeTo(expectedStart.dx, 1e-6));
        expect(dimStroke.start.dy, closeTo(expectedStart.dy, 1e-6));
        expect(dimStroke.end.dx, closeTo(expectedEnd.dx, 1e-6));
        expect(dimStroke.end.dy, closeTo(expectedEnd.dy, 1e-6));

        // ShapePen
        final shapePen = ShapePen();
        shapePen.onDragStart(rawStart, page, 0, null);
        shapePen.onDragUpdate(rawEnd, null);
        final inFlight = Pen.currentStroke!;
        expect(inFlight.firstPoint!.dx, closeTo(expectedStart.dx, 1e-6));
        expect(inFlight.firstPoint!.dy, closeTo(expectedStart.dy, 1e-6));
        expect(inFlight.lastPoint!.dx, closeTo(expectedEnd.dx, 1e-6));
        expect(inFlight.lastPoint!.dy, closeTo(expectedEnd.dy, 1e-6));
        shapePen.onDragEnd();
      },
    );

    test(
      'PenGesture auto-straightened lines snap endpoints to Cartesian & Isometric grids for standard writing pens',
      () {
        stows.snapToGrid.value = true;
        stows.gridSize.value = 20.0;

        // Cartesian page with 40px lineHeight
        final cartesianPage = EditorPage(
          paperPattern: CanvasBackgroundPattern.dots,
          paperLineHeight: 40,
        );
        final pens = <Pen>[
          Pen.fountainPen()..options = StrokeOptions(size: 5),
          Pen.ballpointPen()..options = StrokeOptions(size: 5),
          Pencil()..options = StrokeOptions(size: 5),
          Highlighter()..options = StrokeOptions(size: 10),
        ];

        final cartesianPts = _linePoints(
          start: const Offset(43, 77),
          angleDegrees: 37,
          length: 250,
        );
        final expectedCartStart = Stroke.snapPointToGrid(
          cartesianPts.first,
          40,
        );
        final expectedCartEnd = Stroke.snapPointToGrid(cartesianPts.last, 40);

        for (final pen in pens) {
          final stroke = _drawWithPenGesture(
            pen: pen,
            page: cartesianPage,
            points: cartesianPts,
          );
          expect(
            stroke.firstPoint,
            equals(expectedCartStart),
            reason: '${pen.toolId} start should snap to 40px Cartesian grid',
          );
          expect(
            stroke.lastPoint,
            equals(expectedCartEnd),
            reason: '${pen.toolId} end should snap to 40px Cartesian grid',
          );
        }

        // Isometric page with 40px lineHeight
        final isoPage = EditorPage(
          paperPattern: CanvasBackgroundPattern.isometric,
          paperLineHeight: 40,
        );
        final expectedIsoStart = Stroke.snapPointToIsometricGrid(
          cartesianPts.first,
          40,
        );
        final expectedIsoEnd = Stroke.snapPointToIsometricGrid(
          cartesianPts.last,
          40,
        );

        for (final pen in pens) {
          final stroke = _drawWithPenGesture(
            pen: pen,
            page: isoPage,
            points: cartesianPts,
          );
          expect(
            stroke.firstPoint!.dx,
            closeTo(expectedIsoStart.dx, 1e-6),
            reason: '${pen.toolId} start X should snap to isometric vertex',
          );
          expect(
            stroke.firstPoint!.dy,
            closeTo(expectedIsoStart.dy, 1e-6),
            reason: '${pen.toolId} start Y should snap to isometric vertex',
          );
          expect(
            stroke.lastPoint!.dx,
            closeTo(expectedIsoEnd.dx, 1e-6),
            reason: '${pen.toolId} end X should snap to isometric vertex',
          );
          expect(
            stroke.lastPoint!.dy,
            closeTo(expectedIsoEnd.dy, 1e-6),
            reason: '${pen.toolId} end Y should snap to isometric vertex',
          );
        }
      },
    );
  });

  group('3. Angle Snapping (15°, 30°, 45°, ISO -30) Across ALL Tools', () {
    final stepCases = <(int step, double inputDeg, double expectedDeg)>[
      (15, 19.0, 15.0),
      (30, 26.0, 30.0),
      (45, 41.0, 45.0),
      (Stows.snapAngleStepIso30, 22.0, 30.0),
      (Stows.snapAngleStepIso30, 82.0, 90.0),
      (Stows.snapAngleStepIso30, 144.0, 150.0),
    ];

    test(
      'Ruler, ArrowTool, and DimensionTool snap at 15°, 30°, 45°, and ISO (-30)',
      () {
        stows.snapToAngle.value = true;
        final page = EditorPage();

        for (final (step, inputDeg, expectedDeg) in stepCases) {
          stows.snapAngleStep.value = step;
          final pts = _linePoints(
            start: const Offset(200, 200),
            angleDegrees: inputDeg,
            length: 200,
          );

          // Ruler
          final ruler = Ruler();
          ruler.onDragStart(pts.first, page, 0, null);
          ruler.onDragUpdate(pts.last, null);
          final rulerStroke = ruler.onDragEnd()!;
          expect(
            _angleDegrees(rulerStroke.firstPoint!, rulerStroke.lastPoint!),
            closeTo(expectedDeg, 0.05),
            reason: 'Ruler step=$step input=$inputDeg',
          );

          // ArrowTool
          final arrow = ArrowTool();
          arrow.onDragStart(pts.first, page, 0, null);
          arrow.onDragUpdate(pts.last, null);
          final arrowStroke = arrow.onDragEnd()! as ArrowStroke;
          expect(
            _angleDegrees(arrowStroke.start, arrowStroke.end),
            closeTo(expectedDeg, 0.05),
            reason: 'ArrowTool step=$step input=$inputDeg',
          );

          // DimensionTool
          final dim = DimensionTool();
          dim.onDragStart(pts.first, page, 0, null);
          dim.onDragUpdate(pts.last, null);
          final dimStroke = dim.onDragEnd()! as DimensionStroke;
          expect(
            _angleDegrees(dimStroke.start, dimStroke.end),
            closeTo(expectedDeg, 0.05),
            reason: 'DimensionTool step=$step input=$inputDeg',
          );
        }
      },
    );

    test('ShapePen snaps detected lines at 15°, 30°, 45°, and ISO (-30)', () {
      stows.snapToAngle.value = true;
      final page = EditorPage();
      final shapePen = ShapePen();

      for (final (step, inputDeg, expectedDeg) in stepCases) {
        stows.snapAngleStep.value = step;
        final pts = _linePoints(
          start: const Offset(200, 200),
          angleDegrees: inputDeg,
          length: 240,
        );

        shapePen.onDragStart(pts.first, page, 0, null);
        for (int i = 1; i < pts.length; i++) {
          shapePen.onDragUpdate(pts[i], null);
        }
        final stroke = shapePen.onDragEnd()!;
        expect(
          _angleDegrees(stroke.firstPoint!, stroke.lastPoint!),
          closeTo(expectedDeg, 0.05),
          reason: 'ShapePen step=$step input=$inputDeg',
        );
      }
    });

    test(
      'Stroke.convertToLine snaps at 15°, 30°, 45°, and ISO (-30) for Fountain, Ballpoint, Pencil, and Highlighter',
      () {
        stows.snapToAngle.value = true;
        final page = EditorPage();
        const toolIds = [
          ToolId.fountainPen,
          ToolId.ballpointPen,
          ToolId.pencil,
          ToolId.highlighter,
        ];

        for (final (step, inputDeg, expectedDeg) in stepCases) {
          stows.snapAngleStep.value = step;
          final pts = _linePoints(
            start: const Offset(150, 150),
            angleDegrees: inputDeg,
            length: 220,
          );

          for (final toolId in toolIds) {
            final stroke = Stroke(
              color: Colors.black,
              pressureEnabled: toolId == ToolId.fountainPen,
              options: StrokeOptions(size: 5),
              pageIndex: 0,
              page: page,
              toolId: toolId,
            )..addPoints(pts);

            stroke.convertToLine();

            expect(
              _angleDegrees(stroke.firstPoint!, stroke.lastPoint!),
              closeTo(expectedDeg, 0.05),
              reason: '$toolId convertToLine step=$step input=$inputDeg',
            );
          }
        }
      },
    );

    test(
      'PenGesture end-to-end snaps straightened lines at 15°, 30°, 45°, and ISO (-30) for all standard writing pens',
      () {
        stows.snapToAngle.value = true;
        final page = EditorPage();
        final pens = <Pen>[
          Pen.fountainPen()..options = StrokeOptions(size: 5),
          Pen.ballpointPen()..options = StrokeOptions(size: 5),
          Pencil()..options = StrokeOptions(size: 5),
          Highlighter()..options = StrokeOptions(size: 10),
        ];

        for (final (step, inputDeg, expectedDeg) in stepCases) {
          stows.snapAngleStep.value = step;
          final pts = _linePoints(
            start: const Offset(200, 200),
            angleDegrees: inputDeg,
            length: 240,
          );

          for (final pen in pens) {
            final stroke = _drawWithPenGesture(
              pen: pen,
              page: page,
              points: pts,
            );
            expect(
              _angleDegrees(stroke.firstPoint!, stroke.lastPoint!),
              closeTo(expectedDeg, 0.05),
              reason: 'PenGesture ${pen.toolId} step=$step input=$inputDeg',
            );
          }
        }
      },
    );

    test(
      'Isometric paper auto-detects isometric angles across Ruler, Arrow, Dimension, ShapePen, and standard pens',
      () {
        stows.snapToAngle.value = true;
        stows.snapAngleStep.value =
            15; // Non-ISO step; paper pattern triggers ISO
        final isoPage = EditorPage(
          paperPattern: CanvasBackgroundPattern.isometric,
          paperLineHeight: 40,
        );

        // 12° is closer to 15° on Cartesian 15° step, but MUST snap to 30° on isometric paper!
        final pts = _linePoints(
          start: const Offset(200, 200),
          angleDegrees: 12.0,
          length: 240,
        );

        // Ruler
        final ruler = Ruler();
        ruler.onDragStart(pts.first, isoPage, 0, null);
        ruler.onDragUpdate(pts.last, null);
        final rulerStroke = ruler.onDragEnd()!;
        expect(
          _angleDegrees(rulerStroke.firstPoint!, rulerStroke.lastPoint!),
          closeTo(30.0, 0.05),
        );

        // ArrowTool
        final arrow = ArrowTool();
        arrow.onDragStart(pts.first, isoPage, 0, null);
        arrow.onDragUpdate(pts.last, null);
        final arrowStroke = arrow.onDragEnd()! as ArrowStroke;
        expect(
          _angleDegrees(arrowStroke.start, arrowStroke.end),
          closeTo(30.0, 0.05),
        );

        // DimensionTool
        final dim = DimensionTool();
        dim.onDragStart(pts.first, isoPage, 0, null);
        dim.onDragUpdate(pts.last, null);
        final dimStroke = dim.onDragEnd()! as DimensionStroke;
        expect(
          _angleDegrees(dimStroke.start, dimStroke.end),
          closeTo(30.0, 0.05),
        );

        // ShapePen
        final shapePen = ShapePen();
        shapePen.onDragStart(pts.first, isoPage, 0, null);
        for (int i = 1; i < pts.length; i++) {
          shapePen.onDragUpdate(pts[i], null);
        }
        final shapeStroke = shapePen.onDragEnd()!;
        expect(
          _angleDegrees(shapeStroke.firstPoint!, shapeStroke.lastPoint!),
          closeTo(30.0, 0.05),
        );

        // Standard FountainPen via PenGesture
        final pen = Pen.fountainPen()..options = StrokeOptions(size: 5);
        final penStroke = _drawWithPenGesture(
          pen: pen,
          page: isoPage,
          points: pts,
        );
        expect(
          _angleDegrees(penStroke.firstPoint!, penStroke.lastPoint!),
          closeTo(30.0, 0.05),
        );
      },
    );

    test(
      'InnerCanvas-synced isometric pattern drives Ruler and PenGesture snapping without page overrides',
      () {
        // Simulates InnerCanvas syncing coreInfo.backgroundPattern/lineHeight
        final page = EditorPage();
        page.backgroundPattern = CanvasBackgroundPattern.isometric;
        page.lineHeight = 40;

        stows.snapToGrid.value = true;
        stows.snapToAngle.value = true;
        stows.snapAngleStep.value = 15;

        final pts = _linePoints(
          start: const Offset(37, 21),
          angleDegrees: 10.0,
          length: 220,
        );
        final expectedStart = Stroke.snapPointToIsometricGrid(pts.first, 40);

        final pen = Pen.ballpointPen()..options = StrokeOptions(size: 5);
        final stroke = _drawWithPenGesture(pen: pen, page: page, points: pts);

        expect(stroke.firstPoint!.dx, closeTo(expectedStart.dx, 1e-6));
        expect(stroke.firstPoint!.dy, closeTo(expectedStart.dy, 1e-6));
        expect(
          _angleDegrees(stroke.firstPoint!, stroke.lastPoint!),
          closeTo(30.0, 0.05),
        );
      },
    );
  });
}
