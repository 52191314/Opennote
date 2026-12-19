/// 🤖 Generated wholely or partially with Claude Code; Google Antigravity
library;

import 'package:flutter/material.dart';
import 'package:saber/components/canvas/_stroke.dart';
import 'package:saber/data/editor/page.dart';
import 'package:saber/data/prefs.dart';
import 'package:saber/data/tools/pen.dart';

/// A tool that draws a perfectly straight line between two points.
///
/// Unlike [Pen] which records freehand points, this tool only records
/// the start and end points and draws a straight line between them.
/// Optionally snaps to the nearest angle if [snapToAngle] is enabled.
class Ruler extends Pen {
  Ruler()
    : super(
        name: 'Ruler',
        sizeMin: 1,
        sizeMax: 25,
        sizeStep: 1,
        icon: rulerIcon,
        options: stows.lastBallpointPenOptions.value,
        pressureEnabled: false,
        color: Color(stows.lastBallpointPenColor.value),
        toolId: .ruler,
      );

  static const rulerIcon = Icons.straighten_rounded;

  Offset? _dragStart;
  EditorPage? _activePage;

  @override
  void onDragStart(
    Offset position,
    EditorPage page,
    int pageIndex,
    double? pressure,
  ) {
    _activePage = page;
    _dragStart = Pen.snapPointForPage(position, page);
    super.onDragStart(_dragStart!, page, pageIndex, pressure);
    super.onDragUpdate(_dragStart!, pressure);
  }

  @override
  void onDragUpdate(Offset position, double? pressure) {
    if (_dragStart == null) return;

    var snappedEnd = Pen.snapPointForPage(position, _activePage);
    snappedEnd = Pen.snapLineEndForPage(_dragStart!, snappedEnd, _activePage);

    // Replace stroke points by rebuilding: pop first, add new point
    if (Pen.currentStroke != null) {
      while (Pen.currentStroke!.length > 0) {
        Pen.currentStroke!.popFirstPoint();
      }
      Pen.currentStroke!.addPoint(_dragStart!);
      Pen.currentStroke!.addPoint(snappedEnd);
    }
  }

  @override
  Stroke? onDragEnd() {
    final stroke = Pen.currentStroke;
    Pen.currentStroke = null;
    _dragStart = null;
    _activePage = null;
    if (stroke == null) return null;

    return stroke
      ..options.isComplete = true
      ..options.start.taperEnabled = false
      ..options.end.taperEnabled = false
      ..markPolygonNeedsUpdating();
  }
}
