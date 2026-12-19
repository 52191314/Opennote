/// 🤖 Generated wholely or partially with Claude Code; Google Antigravity
/// 🤖 Modified with Claude Code (Claude Opus 5.5)
/// 🤖 Modified with Google Antigravity
/// 🤖 Modified with Gemini 4 Neon (High); Google Antigravity
library;

import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:one_dollar_unistroke_recognizer/one_dollar_unistroke_recognizer.dart';
import 'package:path_drawing/path_drawing.dart';
import 'package:perfect_freehand/perfect_freehand.dart';
import 'package:saber/components/canvas/_arrow_stroke.dart';
import 'package:saber/components/canvas/_canvas_background_painter.dart';
import 'package:saber/components/canvas/_circle_stroke.dart';
import 'package:saber/components/canvas/_dimension_stroke.dart';
import 'package:saber/components/canvas/_polygon_stroke.dart';
import 'package:saber/components/canvas/_rectangle_stroke.dart';
import 'package:saber/components/canvas/_stroke.dart';
import 'package:saber/components/canvas/_tape_stroke.dart';
import 'package:saber/data/editor/page.dart';
import 'package:saber/data/extensions/color_extensions.dart';
import 'package:saber/data/extensions/matrix4_extensions.dart';
import 'package:saber/data/tools/highlighter.dart';
import 'package:saber/data/tools/laser_pointer.dart';
import 'package:saber/data/tools/select.dart';
import 'package:saber/data/tools/shape_pen.dart';

part 'painters/cursor_painter_part.dart';
part 'painters/selection_painter_part.dart';
part 'painters/specialized_stroke_painter_part.dart';
part 'painters/stroke_painter_part.dart';

class CanvasPainter extends CustomPainter {
  CanvasPainter({
    super.repaint,
    this.invert = false,
    this.strokes,
    required this.laserStrokes,
    required this.currentStroke,
    required this.currentSelection,
    this.isDoneSelecting = true,
    required this.primaryColor,
    required this.page,
    required this.showPageIndicator,
    required this.pageIndex,
    required this.totalPages,
    required this.currentScale,
    required this.defaultTextStyle,
    this.isInfiniteCanvas = false,
    this.viewportRect,
    this.paintSelection = true,
    int? strokesVersion,
  }) : strokesVersion = strokesVersion ?? page.strokesVersion;

  final bool invert;

  /// The strokes to paint, or null to paint whatever strokes are on [page]
  /// each time this paints.
  ///
  /// Leave this null for a canvas that is being edited: strokes are added,
  /// erased and swapped between builds, and a list captured at build time
  /// would go stale.
  final List<Stroke>? strokes;
  final List<LaserStroke> laserStrokes;
  final Stroke? currentStroke;
  final SelectResult? currentSelection;
  final bool isDoneSelecting;
  final Color primaryColor;
  final EditorPage page;
  final bool showPageIndicator;
  final int pageIndex;
  final int totalPages;
  final double currentScale;
  final TextStyle defaultTextStyle;
  final bool isInfiniteCanvas;
  final Rect? viewportRect;

  /// Whether this painter should draw the active selection overlay itself.
  ///
  /// When [SelectionOverlayPainter] paints the live selection in a separate
  /// foreground layer, set this to `false` so zooming an active selection does
  /// not repaint page strokes.
  final bool paintSelection;

  /// Snapshot of [EditorPage.strokesVersion] when this painter was constructed.
  final int strokesVersion;

  /// The radius of the rotation handle knob.
  static const double rotationHandleRadius = 8;

  /// The distance from the selection bounds top edge
  /// to the rotation handle center.
  static const double rotationHandleOffset = 20;

  /// The radius of each circular corner resize handle.
  static const double resizeHandleRadius = 6;

  /// The hit-test distance for resize handles.
  static const double resizeHandleHitRadius = 18;

  /// Returns the inverse scale factor used to keep selection contours and
  /// handles at a consistent screen-space size across zoom-out and zoom-in.
  static double invSelectionScale(double effectiveScale) {
    if (!effectiveScale.isFinite || effectiveScale <= 0) return 1.0;
    return 1.0 / effectiveScale.clamp(0.02, 20.0);
  }

  static const double _pageIndicatorFontSize = 20;
  static const double _pageIndicatorPadding = 5;
  static const _zoomThreshold = 0.5;

  /// Quantizes [rect] outward to a scale-proportional grid at high zoom
  /// (`scale > 1.5`) so small pan and zoom deltas reuse painted strokes while
  /// keeping the cull window tight at extreme magnification.
  static Rect? quantizedHighZoomViewport(Rect? rect, double scale) {
    if (scale <= 1.5 || rect == null || !_isValidCullRect(rect)) return null;
    final step = scale >= 5.0 ? 128.0 : 256.0;
    final inflated = rect.inflate(step);
    return Rect.fromLTRB(
      (inflated.left / step).floorToDouble() * step,
      (inflated.top / step).floorToDouble() * step,
      (inflated.right / step).ceilToDouble() * step,
      (inflated.bottom / step).ceilToDouble() * step,
    );
  }

  /// Resolves the stroke culling rect derived from [viewportRect] at [scale],
  /// or `null` when strokes should not be culled against [viewportRect].
  ///
  /// Paged canvases at `scale <= 1.5` intentionally reuse cached page subtrees
  /// during intra-page pans, so they return `null` (full page paint) unless
  /// [viewportRect] is empty (offscreen focused page, returning [Rect.zero]).
  /// Infinite canvases align with [CanvasBackgroundPainter.quantizedInfiniteRect]
  /// at `scale <= 1.5` and [quantizedHighZoomViewport] above `1.5x` so the
  /// painted cull window always contains the live viewport across pans.
  static Rect? resolveViewportCullRect({
    required Rect? viewportRect,
    required double scale,
    required bool isInfiniteCanvas,
  }) {
    if (viewportRect == null) return null;
    if (viewportRect.isEmpty) return Rect.zero;
    if (!_isValidCullRect(viewportRect)) return null;

    if (scale > 1.5) {
      return quantizedHighZoomViewport(viewportRect, scale);
    }
    if (isInfiniteCanvas) {
      return CanvasBackgroundPainter.quantizedInfiniteRect(viewportRect, scale);
    }
    return null;
  }

  bool get _shouldDrawPageIndicator =>
      !isInfiniteCanvas &&
      ((currentScale >= 0.2 && currentScale <= 1.5) || currentScale < 0.0005);

  @override
  void paint(Canvas canvas, Size size) {
    if (viewportRect != null && viewportRect!.isEmpty) {
      if (_shouldDrawPageIndicator) {
        _drawPageIndicator(canvas, size);
      }
      return;
    }

    final canvasRect = isInfiniteCanvas ? null : (Offset.zero & size);
    final canvasCull = _tryGetCullRect(canvas);
    final viewportCull = resolveViewportCullRect(
      viewportRect: viewportRect,
      scale: currentScale,
      isInfiniteCanvas: isInfiniteCanvas,
    );
    final Rect? cullRect;
    if (viewportCull == Rect.zero) {
      cullRect = Rect.zero;
    } else if (canvasCull != null && viewportCull != null) {
      final intersected = canvasCull.intersect(viewportCull);
      cullRect = intersected.isEmpty ? Rect.zero : intersected;
    } else {
      cullRect = viewportCull ?? canvasCull;
    }

    if (cullRect != Rect.zero) {
      final hasActiveOverlay =
          currentStroke != null ||
          laserStrokes.isNotEmpty ||
          page.eraserCursorPosition != null ||
          page.laserSpotlightPosition != null ||
          page.penPreviewPosition != null;
      final pictureCacheCull = cullRect ?? canvasRect;

      if (strokes == null &&
          pictureCacheCull != null &&
          hasActiveOverlay &&
          pictureCacheCull.longestSide <= 20000) {
        _paintWithPictureCache(canvas, size, canvasRect, pictureCacheCull);
      } else {
        final strokes = this.strokes ?? page.strokes;
        _drawHighlighterStrokes(canvas, canvasRect, cullRect, strokes);
        if (currentStroke?.toolId == .highlighter) {
          _drawCurrentStroke(canvas);
          _drawNonHighlighterStrokes(canvas, cullRect, strokes);
        } else {
          _drawNonHighlighterStrokes(canvas, cullRect, strokes);
          _drawCurrentStroke(canvas);
        }
      }
    }
    for (final stroke in laserStrokes) _drawLaserStroke(canvas, stroke);
    _drawDetectedShape(canvas);
    _drawPenPreview(canvas);
    if (paintSelection) _drawSelection(canvas);
    _drawEraserCursor(canvas);
    _drawLaserSpotlight(canvas);
    if (_shouldDrawPageIndicator) {
      _drawPageIndicator(canvas, size);
    }
  }

  /// Maps [scale] into coarse visual quality buckets so continuous pinch-zoom
  /// up to `10.0x` or across `0.5x -> 0.4x` does not trigger redundant repaints.
  static int visualScaleBucket(double scale) {
    if (!scale.isFinite || scale <= 0) return 0;
    if (scale < 0.08) return 1;
    if (scale < 0.2) return 2;
    if (scale <= 1.5) return 3;
    return 4;
  }

  @override
  bool shouldRepaint(CanvasPainter oldDelegate) {
    final offscreenVisibilityChanged =
        (viewportRect?.isEmpty ?? false) !=
        (oldDelegate.viewportRect?.isEmpty ?? false);
    final viewportCullChanged =
        resolveViewportCullRect(
          viewportRect: viewportRect,
          scale: currentScale,
          isInfiniteCanvas: isInfiniteCanvas,
        ) !=
        resolveViewportCullRect(
          viewportRect: oldDelegate.viewportRect,
          scale: oldDelegate.currentScale,
          isInfiniteCanvas: oldDelegate.isInfiniteCanvas,
        );
    return offscreenVisibilityChanged ||
        viewportCullChanged ||
        (currentStroke != null || oldDelegate.currentStroke != null) ||
        (laserStrokes.isNotEmpty || oldDelegate.laserStrokes.isNotEmpty) ||
        (page.laserSpotlightPosition !=
            oldDelegate.page.laserSpotlightPosition) ||
        invert != oldDelegate.invert ||
        (strokes == null
            ? strokesVersion != oldDelegate.strokesVersion
            : strokes!.length != oldDelegate.strokes?.length) ||
        currentSelection != oldDelegate.currentSelection ||
        isDoneSelecting != oldDelegate.isDoneSelecting ||
        paintSelection != oldDelegate.paintSelection ||
        (paintSelection &&
            currentSelection != null &&
            currentScale != oldDelegate.currentScale) ||
        primaryColor != oldDelegate.primaryColor ||
        page != oldDelegate.page ||
        showPageIndicator != oldDelegate.showPageIndicator ||
        pageIndex != oldDelegate.pageIndex ||
        totalPages != oldDelegate.totalPages ||
        visualScaleBucket(currentScale) !=
            visualScaleBucket(oldDelegate.currentScale) ||
        isInfiniteCanvas != oldDelegate.isInfiniteCanvas;
  }

  /// Safely queries [Canvas.getLocalClipBounds], returning null on mock test
  /// canvases (e.g. `TestRecordingCanvas`) or when bounds are unbounded.
  static Rect? _tryGetCullRect(Canvas canvas) {
    try {
      final rawClip = canvas.getLocalClipBounds();
      return _isValidCullRect(rawClip) ? rawClip : null;
    } catch (_) {
      return null;
    }
  }

  /// Whether a local clip rect is a finite, bounded viewport suitable for
  /// stroke culling and layer bounds (excluding empty or ±1e9 sentinels).
  static bool _isValidCullRect(Rect rect) {
    if (!rect.isFinite || rect.isEmpty) return false;
    if (rect.left <= -1e8 ||
        rect.top <= -1e8 ||
        rect.right >= 1e8 ||
        rect.bottom >= 1e8) {
      return false;
    }
    return true;
  }

  bool shouldUsePencilShader(double strokeSize) =>
      currentScale >= _zoomThreshold && (strokeSize * currentScale) >= 3;

  Path _selectPath(Stroke stroke) {
    if (stroke.hasCachedHighQualityPath) return stroke.highQualityPath;
    return switch (currentScale) {
      < _zoomThreshold => stroke.lowQualityPath,
      _ => stroke.highQualityPath,
    };
  }
}
