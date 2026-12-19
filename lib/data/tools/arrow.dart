/// 🤖 Generated wholely or partially with Claude Code; Google Antigravity
library;

import 'package:flutter/material.dart';
import 'package:saber/components/canvas/_arrow_stroke.dart';
import 'package:saber/components/canvas/_stroke.dart';
import 'package:saber/data/editor/page.dart';
import 'package:saber/data/prefs.dart';
import 'package:saber/data/tools/pen.dart';

/// A tool that constructs and places an [ArrowStroke] between two points.
class ArrowTool extends Pen {
  ArrowTool({
    this.arrowheadStyle = ArrowheadStyle.single,
    this.connectorStyle = ConnectorStyle.straight,
  }) : super(
         name: switch (connectorStyle) {
           ConnectorStyle.elbow => 'Elbow Connector',
           ConnectorStyle.curved => 'Curved Connector',
           ConnectorStyle.straight => 'Arrow',
         },
         sizeMin: 1,
         sizeMax: 25,
         sizeStep: 1,
         icon: switch (connectorStyle) {
           ConnectorStyle.elbow => Icons.turn_right_rounded,
           ConnectorStyle.curved => Icons.gesture,
           ConnectorStyle.straight => arrowIcon,
         },
         options: stows.lastBallpointPenOptions.value,
         pressureEnabled: false,
         color: Color(stows.lastBallpointPenColor.value),
         toolId: .arrow,
       );

  static const arrowIcon = Icons.arrow_right_alt;
  final ArrowheadStyle arrowheadStyle;
  final ConnectorStyle connectorStyle;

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
    Pen.currentStroke = ArrowStroke(
      color: color,
      pressureEnabled: false,
      options: options.copyWith(isComplete: false),
      pageIndex: pageIndex,
      page: page,
      toolId: toolId,
      start: _dragStart!,
      end: _dragStart!,
      arrowheadStyle: arrowheadStyle,
      connectorStyle: connectorStyle,
    );
  }

  @override
  void onDragUpdate(Offset position, double? pressure) {
    if (_dragStart == null || Pen.currentStroke is! ArrowStroke) return;

    var snappedEnd = Pen.snapPointForPage(position, _activePage);
    snappedEnd = Pen.snapLineEndForPage(_dragStart!, snappedEnd, _activePage);

    final arrow = Pen.currentStroke as ArrowStroke;
    arrow.end = snappedEnd;
    arrow.markPolygonNeedsUpdating();
  }

  @override
  Stroke? onDragEnd() {
    final stroke = Pen.currentStroke;
    Pen.currentStroke = null;
    _dragStart = null;
    _activePage = null;
    if (stroke is! ArrowStroke) return null;
    if (stroke.start == stroke.end) return null;

    return stroke
      ..options.isComplete = true
      ..markPolygonNeedsUpdating();
  }
}
