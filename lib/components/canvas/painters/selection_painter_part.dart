/// 🤖 Generated wholely or partially with Google Antigravity
/// 🤖 Modified with Gemini 4 Neon (High); Google Antigravity
part of '../_canvas_painter.dart';

typedef _DashPathCacheKey = (
  int pathIdentity,
  Rect bounds,
  double quantizedInvScale,
  double dashOn,
  double dashOff,
);

final Map<_DashPathCacheKey, Path> _dashPathCache = {};
const _dashPathCacheMaxEntries = 8;

double _quantizeSelectionInvScale(double invScale) {
  final safe = invScale.clamp(0.05, 50.0);
  if (safe < 1.0) {
    return max(0.05, (safe * 20).round() / 20.0);
  }
  return (safe * 4).round() / 4.0;
}

Path _getCachedDashPath({
  required int pathIdentity,
  required Rect bounds,
  required Path Function() buildSourcePath,
  required double invScale,
  required double dashOn,
  required double dashOff,
}) {
  final qScale = _quantizeSelectionInvScale(invScale);
  final key = (pathIdentity, bounds, qScale, dashOn, dashOff);
  final cached = _dashPathCache[key];
  if (cached != null) {
    _dashPathCache.remove(key);
    _dashPathCache[key] = cached;
    return cached;
  }

  if (_dashPathCache.length >= _dashPathCacheMaxEntries) {
    _dashPathCache.remove(_dashPathCache.keys.first);
  }
  final dashed = dashPath(
    buildSourcePath(),
    dashArray: CircularIntervalList([dashOn * qScale, dashOff * qScale]),
  );
  _dashPathCache[key] = dashed;
  return dashed;
}

/// Foreground painter dedicated to active lasso contours and transform handles.
///
/// Listening directly to [transformationListenable] lets selection geometry
/// resize live at 120Hz during pinch-zoom without repainting cached page
/// strokes.
class SelectionOverlayPainter extends CustomPainter {
  /// Creates a [SelectionOverlayPainter].
  SelectionOverlayPainter({
    super.repaint,
    required this.currentSelection,
    required this.isDoneSelecting,
    required this.primaryColor,
    required this.page,
    required this.currentScale,
    this.transformationListenable,
    this.pageFitRatio = 1.0,
  });

  final SelectResult? currentSelection;
  final bool isDoneSelecting;
  final Color primaryColor;
  final EditorPage page;
  final double currentScale;
  final ValueListenable<Matrix4>? transformationListenable;
  final double pageFitRatio;

  /// Effective screen-pixels-per-page-unit scale combining viewport zoom and
  /// paged-mode horizontal fitting.
  double get effectiveScale {
    final rawScale = transformationListenable?.value.maxScale2D ?? currentScale;
    final safeScale = (rawScale.isFinite && rawScale > 0) ? rawScale : 1.0;
    final safeFit = (pageFitRatio.isFinite && pageFitRatio > 0)
        ? pageFitRatio
        : 1.0;
    return safeScale * safeFit;
  }

  @override
  void paint(Canvas canvas, Size size) {
    _paintCanvasSelection(
      canvas: canvas,
      currentSelection: currentSelection,
      isDoneSelecting: isDoneSelecting,
      primaryColor: primaryColor,
      page: page,
      invScale: CanvasPainter.invSelectionScale(effectiveScale),
    );
  }

  @override
  bool shouldRepaint(SelectionOverlayPainter oldDelegate) =>
      currentSelection != oldDelegate.currentSelection ||
      isDoneSelecting != oldDelegate.isDoneSelecting ||
      primaryColor != oldDelegate.primaryColor ||
      page != oldDelegate.page ||
      effectiveScale != oldDelegate.effectiveScale ||
      transformationListenable != oldDelegate.transformationListenable;
}

void _paintCanvasSelection({
  required Canvas canvas,
  required SelectResult? currentSelection,
  required bool isDoneSelecting,
  required Color primaryColor,
  required EditorPage page,
  required double invScale,
}) {
  if (currentSelection == null) return;
  if (isDoneSelecting && currentSelection.isEmpty) {
    page.selectionDeleteButtonRect = null;
    page.selectionRotationHandleCenter = null;
    page.selectionResizeHandles = null;
    page.selectionVertexHandles = null;
    return;
  }

  if (!isDoneSelecting) {
    page.selectionDeleteButtonRect = null;
    page.selectionRotationHandleCenter = null;
    page.selectionResizeHandles = null;
    page.selectionVertexHandles = null;

    canvas.drawPath(
      currentSelection.path,
      Paint()..color = primaryColor.withValues(alpha: 0.04),
    );

    canvas.drawPath(
      dashPath(
        currentSelection.path,
        dashArray: CircularIntervalList([6 * invScale, 4 * invScale]),
      ),
      Paint()
        ..color = primaryColor.withValues(alpha: 0.85)
        ..strokeWidth = 1.4 * invScale
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );
    return;
  }

  final bounds = currentSelection.path.getBounds();
  if (bounds.isEmpty) return;

  page.selectionDeleteButtonRect = null;

  final isTransformActive = Select.currentSelect.isResizeActive;
  if (!isTransformActive) {
    page.selectionRotationHandleCenter = null;
    page.selectionResizeHandles = null;

    canvas.drawPath(
      currentSelection.path,
      Paint()..color = primaryColor.withValues(alpha: 0.04),
    );

    canvas.drawPath(
      _getCachedDashPath(
        pathIdentity: identityHashCode(currentSelection.path),
        bounds: bounds,
        buildSourcePath: () => currentSelection.path,
        invScale: invScale,
        dashOn: 6,
        dashOff: 4,
      ),
      Paint()
        ..color = primaryColor.withValues(alpha: 0.85)
        ..strokeWidth = 1.4 * invScale
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );

    _paintSelectionVertexHandles(
      canvas: canvas,
      selection: currentSelection,
      page: page,
      primaryColor: primaryColor,
      invScale: invScale,
    );
    return;
  }

  final padded = bounds.inflate(6.0 * invScale);
  final center = padded.center;
  final rrect = RRect.fromRectAndRadius(
    padded,
    Radius.circular(8.0 * invScale),
  );

  canvas.drawRRect(
    rrect,
    Paint()..color = primaryColor.withValues(alpha: 0.035),
  );

  canvas.drawPath(
    _getCachedDashPath(
      pathIdentity: 0,
      bounds: padded,
      buildSourcePath: () => Path()..addRRect(rrect),
      invScale: invScale,
      dashOn: 6,
      dashOff: 4,
    ),
    Paint()
      ..color = primaryColor.withValues(alpha: 0.75)
      ..strokeWidth = 1.3 * invScale
      ..style = PaintingStyle.stroke,
  );

  canvas.drawPath(
    _getCachedDashPath(
      pathIdentity: identityHashCode(currentSelection.path),
      bounds: bounds,
      buildSourcePath: () => currentSelection.path,
      invScale: invScale,
      dashOn: 4,
      dashOff: 4,
    ),
    Paint()
      ..color = primaryColor.withValues(alpha: 0.25)
      ..strokeWidth = 1.0 * invScale
      ..style = PaintingStyle.stroke,
  );

  final rotationHandleCenter = Offset(
    center.dx,
    padded.top - CanvasPainter.rotationHandleOffset * invScale,
  );
  page.selectionRotationHandleCenter = rotationHandleCenter;

  canvas.drawLine(
    Offset(center.dx, padded.top),
    rotationHandleCenter,
    Paint()
      ..color = primaryColor.withValues(alpha: 0.45)
      ..strokeWidth = 1.0 * invScale,
  );

  final shadowOffset = Offset(0, 1.0 * invScale);
  final shadowPaint = Paint()..color = Colors.black.withValues(alpha: 0.16);
  final knobFillPaint = Paint()
    ..color = Colors.white
    ..style = PaintingStyle.fill;
  final knobBorderPaint = Paint()
    ..color = primaryColor
    ..strokeWidth = 1.4 * invScale
    ..style = PaintingStyle.stroke;

  final rotationRadius = CanvasPainter.rotationHandleRadius * invScale;
  canvas.drawCircle(
    rotationHandleCenter + shadowOffset,
    rotationRadius + 0.5 * invScale,
    shadowPaint,
  );
  canvas.drawCircle(rotationHandleCenter, rotationRadius, knobFillPaint);
  canvas.drawCircle(rotationHandleCenter, rotationRadius, knobBorderPaint);

  final arrowPaint = Paint()
    ..color = primaryColor
    ..strokeWidth = 1.2 * invScale
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;
  canvas.drawArc(
    Rect.fromCenter(
      center: rotationHandleCenter,
      width: 8.0 * invScale,
      height: 8.0 * invScale,
    ),
    -0.8,
    2.2,
    false,
    arrowPaint,
  );

  final cornerPositions = <Offset>[
    padded.topLeft,
    padded.topRight,
    padded.bottomRight,
    padded.bottomLeft,
  ];

  final resizeRadius = CanvasPainter.resizeHandleRadius * invScale;
  knobBorderPaint.strokeWidth = 1.5 * invScale;
  for (final pos in cornerPositions) {
    canvas.drawCircle(
      pos + shadowOffset,
      resizeRadius + 0.5 * invScale,
      shadowPaint,
    );
    canvas.drawCircle(pos, resizeRadius, knobFillPaint);
    canvas.drawCircle(pos, resizeRadius, knobBorderPaint);
  }

  page.selectionResizeHandles = [
    padded.topLeft, // 0: topLeft
    Offset(center.dx, padded.top), // 1: topCenter
    padded.topRight, // 2: topRight
    Offset(padded.right, center.dy), // 3: middleRight
    padded.bottomRight, // 4: bottomRight
    Offset(center.dx, padded.bottom), // 5: bottomCenter
    padded.bottomLeft, // 6: bottomLeft
    Offset(padded.left, center.dy), // 7: middleLeft
  ];

  _paintSelectionVertexHandles(
    canvas: canvas,
    selection: currentSelection,
    page: page,
    primaryColor: primaryColor,
    invScale: invScale,
  );
}

void _paintSelectionVertexHandles({
  required Canvas canvas,
  required SelectResult selection,
  required EditorPage page,
  required Color primaryColor,
  required double invScale,
}) {
  final singleStroke = selection.strokes.length == 1
      ? selection.strokes.first
      : null;
  final List<Offset>? vHandles;
  if (singleStroke is ArrowStroke) {
    vHandles = [singleStroke.start, singleStroke.end];
  } else if (singleStroke is DimensionStroke) {
    vHandles = [
      singleStroke.start,
      singleStroke.end,
      singleStroke.textPosition,
    ];
  } else {
    vHandles = null;
  }

  page.selectionVertexHandles = vHandles;
  if (vHandles == null) return;

  final handlePaint = Paint()
    ..color = Colors.white
    ..style = PaintingStyle.fill;
  final handleBorderPaint = Paint()
    ..color = primaryColor
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.0 * invScale;
  final radius = 6.0 * invScale;

  for (final pos in vHandles) {
    canvas.drawCircle(pos, radius, handlePaint);
    canvas.drawCircle(pos, radius, handleBorderPaint);
  }
}

extension _SelectionPainter on CanvasPainter {
  void _drawSelection(Canvas canvas) {
    _paintCanvasSelection(
      canvas: canvas,
      currentSelection: currentSelection,
      isDoneSelecting: isDoneSelecting,
      primaryColor: primaryColor,
      page: page,
      invScale: CanvasPainter.invSelectionScale(currentScale),
    );
  }
}
