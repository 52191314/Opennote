/// 🤖 Generated wholely or partially with Claude Code; Google Antigravity
library;

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:perfect_freehand/perfect_freehand.dart';
import 'package:saber/components/canvas/_stroke.dart';
import 'package:saber/data/editor/page.dart';
import 'package:saber/data/prefs.dart';
import 'package:saber/data/tools/_tool.dart';
import 'package:saber/data/tools/highlighter.dart';
import 'package:saber/data/tools/pencil.dart';
import 'package:saber/i18n/strings.g.dart';
import 'package:sbn/canvas_background_pattern.dart';
import 'package:sbn/tool_id.dart';

/// Extension on [EditorPage] providing live background pattern and line height
/// access for grid and angle snapping.
extension EditorPageSnapExtension on EditorPage {
  static final _patternExpando = Expando<CanvasBackgroundPattern>();
  static final _lineHeightExpando = Expando<int>();

  /// Effective background pattern for snapping: `none` when a full-page
  /// background image obscures paper patterns, otherwise the page's
  /// [paperPattern] override or the notebook pattern synced from [InnerCanvas].
  CanvasBackgroundPattern? get backgroundPattern => backgroundImage != null
      ? CanvasBackgroundPattern.none
      : (paperPattern ?? _patternExpando[this]);

  set backgroundPattern(CanvasBackgroundPattern? pattern) =>
      _patternExpando[this] = pattern;

  /// Effective line spacing for snapping: positive [paperLineHeight] override
  /// first, otherwise the positive notebook line height synced from
  /// [InnerCanvas].
  int? get lineHeight {
    final override = paperLineHeight;
    if (override != null && override > 0) return override;
    final synced = _lineHeightExpando[this];
    if (synced != null && synced > 0) return synced;
    return override ?? synced;
  }

  set lineHeight(int? height) => _lineHeightExpando[this] = height;

  /// Whether this page currently displays an isometric triangular grid.
  bool get isIsometricPattern =>
      backgroundPattern == CanvasBackgroundPattern.isometric;

  /// Effective grid spacing in logical pixels for snapping, falling back to
  /// [stows.gridSize] only when neither the page nor notebook specifies a
  /// positive line height.
  double get effectiveSnapGridSize {
    final lh = lineHeight;
    if (lh != null && lh > 0) return lh.toDouble();
    return stows.gridSize.value;
  }
}

class Pen extends Tool {
  @protected
  @visibleForTesting
  Pen({
    required this.name,
    required this.sizeMin,
    required this.sizeMax,
    required this.sizeStep,
    required this.icon,
    required this.options,
    required this.pressureEnabled,
    required this.color,
    required this.toolId,
  });

  Pen.fountainPen()
    : name = t.editor.pens.fountainPen,
      sizeMin = 1,
      sizeMax = 25,
      sizeStep = 1,
      icon = fountainPenIcon,
      options = stows.lastFountainPenOptions.value,
      pressureEnabled = true,
      color = Color(stows.lastFountainPenColor.value),
      toolId = .fountainPen;

  Pen.ballpointPen()
    : name = t.editor.pens.ballpointPen,
      sizeMin = 1,
      sizeMax = 25,
      sizeStep = 1,
      icon = ballpointPenIcon,
      options = stows.lastBallpointPenOptions.value,
      pressureEnabled = false,
      color = Color(stows.lastBallpointPenColor.value),
      toolId = .ballpointPen;

  final String name;
  final double sizeMin, sizeMax, sizeStep;
  late final int sizeStepsBetweenMinAndMax = ((sizeMax - sizeMin) / sizeStep)
      .round();
  final IconData icon;

  @override
  final ToolId toolId;

  static const fountainPenIcon = Icons.draw_rounded;
  static const ballpointPenIcon = Icons.edit_rounded;

  static Stroke? currentStroke;
  Color color;
  bool pressureEnabled;
  StrokeOptions options;

  static var _currentPen = Pen.fountainPen();
  static Pen get currentPen => _currentPen;
  static set currentPen(Pen currentPen) {
    assert(
      currentPen is! Highlighter,
      'Use Highlighter.currentHighlighter instead',
    );
    assert(currentPen is! Pencil, 'Use Pencil.currentPencil instead');
    assert(
      isWritingPen(currentPen),
      'Only standard writing pens (fountain, ballpoint, shape) can be assigned to Pen.currentPen, got ${currentPen.runtimeType}',
    );
    if (!isWritingPen(currentPen)) return;
    _currentPen = currentPen;
  }

  /// Whether [tool] is a standard writing pen (Fountain Pen, Ballpoint Pen, Shape Pen).
  /// Excludes Highlighters, Pencils, Rulers, Connectors/Arrows, Dimension lines, and Study Tape.
  static bool isWritingPen(Tool? tool) {
    if (tool is! Pen) return false;
    return tool.toolId == ToolId.fountainPen ||
        tool.toolId == ToolId.ballpointPen ||
        tool.toolId == ToolId.shapePen;
  }

  /// Whether this pen is a standard writing pen (Fountain Pen, Ballpoint Pen, Shape Pen).
  bool get isWriting => isWritingPen(this);

  EditorPage? _activePage;

  void onDragStart(
    Offset position,
    EditorPage page,
    int pageIndex,
    double? pressure,
  ) {
    _activePage = page;
    final lineStyle = (this is! Highlighter && this is! Pencil)
        ? switch (stows.penLineStyle.value) {
            'dashed' => LineStyle.dashed,
            'dotted' => LineStyle.dotted,
            _ => LineStyle.solid,
          }
        : LineStyle.solid;
    currentStroke = Stroke(
      color: color,
      pressureEnabled: pressureEnabled,
      options: options.copyWith(isComplete: false),
      pageIndex: pageIndex,
      page: page,
      toolId: toolId,
      lineStyle: lineStyle,
    );
    onDragUpdate(position, pressure);
  }

  /// Snaps [position] to the active Cartesian or isometric grid for [page]
  /// when [stows.snapToGrid] is enabled.
  static Offset snapPointForPage(Offset position, EditorPage? page) {
    if (!stows.snapToGrid.value) return position;
    final gridSize = page?.effectiveSnapGridSize ?? stows.gridSize.value;
    if (gridSize <= 0) return position;
    if (page?.isIsometricPattern ?? false) {
      return Stroke.snapPointToIsometricGrid(position, gridSize);
    }
    return Stroke.snapPointToGrid(position, gridSize);
  }

  /// Whether angle snapping should use 3-axis isometric directions (`±30°`,
  /// `±90°`, `±150°`) for [page] and the active [stows.snapAngleStep].
  static bool isIsometricAngleSnap(EditorPage? page) =>
      (page?.isIsometricPattern ?? false) ||
      stows.snapAngleStep.value == Stows.snapAngleStepIso30;

  /// Snaps the segment endpoint [end] around [start] using the active
  /// [stows.snapToAngle], [stows.snapAngleStep], and [page] pattern.
  static Offset snapLineEndForPage(Offset start, Offset end, EditorPage? page) {
    final isIso = isIsometricAngleSnap(page);
    final step = stows.snapAngleStep.value;
    if (!stows.snapToAngle.value || (step <= 0 && !isIso)) {
      return end;
    }
    final (_, snappedLast) = Stroke.snapLineToAngle(
      PointVector.fromOffset(offset: start),
      PointVector.fromOffset(offset: end),
      step.toDouble(),
      isIsometric: isIso,
    );
    return Offset(snappedLast.dx, snappedLast.dy);
  }

  void onDragUpdate(Offset position, double? pressure) {
    Offset snappedPosition = position;
    if (toolId == ToolId.shapePen) {
      snappedPosition = snapPointForPage(position, _activePage);
    }
    if (pressure != null && stows.penPressureCurve.value != 1.0) {
      pressure = pow(pressure, stows.penPressureCurve.value).toDouble();
    }
    currentStroke?.addPoint(snappedPosition, pressure);
  }

  Stroke? onDragEnd() {
    final stroke = currentStroke;
    currentStroke = null;
    _activePage = null;
    if (stroke == null) return null;

    return stroke
      ..options.isComplete = true
      ..markPolygonNeedsUpdating();
  }

  /// The default stroke options.
  ///
  /// Note that these are different to the default options in [StrokeOptions]
  /// e.g. [StrokeOptions.defaultSize] for historical reasons
  /// (i.e. [StrokeOptions.toJson] does not include default values.)
  static final defaultOptions = StrokeOptions(size: 5);

  static StrokeOptions get fountainPenOptions => defaultOptions.copyWith();
  static StrokeOptions get ballpointPenOptions => defaultOptions.copyWith();
  static StrokeOptions get shapePenOptions =>
      defaultOptions.copyWith(smoothing: 0, streamline: 0);
  static StrokeOptions get highlighterOptions =>
      defaultOptions.copyWith(size: 50);
  static StrokeOptions get pencilOptions => defaultOptions.copyWith(
    streamline: 0.1,
    start: StrokeEndOptions.start(taperEnabled: true, customTaper: 1),
    end: StrokeEndOptions.end(taperEnabled: true, customTaper: 1),
  );
}
