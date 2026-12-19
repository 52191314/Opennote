/// 🤖 Generated wholely or partially with Gemini 4 Neon (Medium); Google Antigravity
/// 🤖 Modified with Gemini 4 Neon (High); Google Antigravity
library;

import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:saber/components/canvas/_canvas_background_painter.dart';
import 'package:saber/components/canvas/_canvas_painter.dart';
import 'package:saber/components/canvas/interactive/canvas_matrix_math.dart';
import 'package:saber/data/editor/page.dart';
import 'package:saber/data/extensions/matrix4_extensions.dart';
import 'package:saber/pages/editor/editor.dart';
import 'package:vector_math/vector_math_64.dart';

/// Pure viewport projection, page offset mapping, and rebuild-decision helpers.
abstract final class CanvasViewportProjection {
  /// Returns the vertical offset of the top of [pageIndex] in the paged column.
  static double getTopOfPage({
    required int pageIndex,
    required List<EditorPage> pages,
    required double screenWidth,
  }) {
    if (pageIndex <= 0) return 0;

    double top = 0;
    for (int i = 0; i < pageIndex && i < pages.length; i++) {
      final pageSize = pages[i].size;
      final pageWidthFitted = min(pageSize.width, screenWidth);

      top += 16;
      top += pageSize.height * (pageWidthFitted / pageSize.width);
    }
    return top;
  }

  /// Updates [transformationController] to scroll directly to [pageIndex].
  static void scrollToPage({
    required int pageIndex,
    required List<EditorPage> pages,
    required double screenWidth,
    required TransformationController transformationController,
  }) {
    final topOfPage = -getTopOfPage(
      pageIndex: pageIndex,
      pages: pages,
      screenWidth: screenWidth,
    );
    transformationController.value = Matrix4.translationValues(
      0,
      topOfPage + 50,
      0,
    );
  }

  /// Returns the page index corresponding to [scrollY] in the paged column.
  static int getPageIndex({
    required double scrollY,
    required List<EditorPage> pages,
    required double screenWidth,
  }) {
    if (scrollY <= 0) return 0;

    double top = 0;
    for (int i = 0; i < pages.length; i++) {
      final pageSize = pages[i].size;
      final pageWidthFitted = min(pageSize.width, screenWidth);

      top += 16;
      top += pageSize.height * (pageWidthFitted / pageSize.width);

      if (top > scrollY) return i;
    }
    return pages.length - 1;
  }

  /// Returns the axis-aligned bounding box for [quad].
  static Rect axisAlignedBoundingBox(Quad quad) {
    final points = [quad.point0, quad.point1, quad.point2, quad.point3];

    final left = points.map((point) => point.x).reduce(min);
    final right = points.map((point) => point.x).reduce(max);
    final top = points.map((point) => point.y).reduce(min);
    final bottom = points.map((point) => point.y).reduce(max);

    return Rect.fromLTRB(left, top, right, bottom);
  }

  /// Returns the ratio by which a page of [pageSize] is fitted horizontally
  /// into a canvas container of width [containerWidth].
  ///
  /// Infinite canvases are never fitted and always return `1.0`.
  static double pageFitRatio({
    required Size pageSize,
    required double containerWidth,
    required bool isInfiniteCanvas,
  }) {
    if (isInfiniteCanvas ||
        !pageSize.width.isFinite ||
        pageSize.width <= 0 ||
        !containerWidth.isFinite ||
        containerWidth <= 0) {
      return 1.0;
    }
    return min(pageSize.width, containerWidth) / pageSize.width;
  }

  /// Projects a [pageLocalRect] on [pageIndex] into the viewport coordinate
  /// space of `InteractiveCanvasViewer` using [transform].
  ///
  /// Returns `null` when [pageIndex] is out of range or the projected rect is
  /// non-finite.
  static Rect? projectPageRectToViewport({
    required Rect pageLocalRect,
    required int pageIndex,
    required List<EditorPage> pages,
    required double containerWidth,
    required bool isInfiniteCanvas,
    required Matrix4 transform,
  }) {
    if (pageIndex < 0 ||
        pageIndex >= pages.length ||
        !pageLocalRect.isFinite ||
        pageLocalRect.isEmpty ||
        !containerWidth.isFinite ||
        containerWidth <= 0) {
      return null;
    }

    final Rect sceneRect;
    if (isInfiniteCanvas) {
      sceneRect = pageLocalRect;
    } else {
      double topOfPage = Editor.gapBetweenPages * 2;
      for (int i = 0; i < pageIndex; i++) {
        final pageSize = pages[i].size;
        final fitRatio = pageFitRatio(
          pageSize: pageSize,
          containerWidth: containerWidth,
          isInfiniteCanvas: false,
        );
        topOfPage += pageSize.height * fitRatio + Editor.gapBetweenPages;
      }

      final pageSize = pages[pageIndex].size;
      final fitRatio = pageFitRatio(
        pageSize: pageSize,
        containerWidth: containerWidth,
        isInfiniteCanvas: false,
      );
      final fittedWidth = pageSize.width * fitRatio;
      final pageLeftInColumn = (containerWidth - fittedWidth) * 0.5;
      sceneRect = Rect.fromLTRB(
        pageLeftInColumn + pageLocalRect.left * fitRatio,
        topOfPage + pageLocalRect.top * fitRatio,
        pageLeftInColumn + pageLocalRect.right * fitRatio,
        topOfPage + pageLocalRect.bottom * fitRatio,
      );
    }

    final projected = MatrixUtils.transformRect(transform, sceneRect);
    return projected.isFinite ? projected : null;
  }

  /// Projects a column-space [boundingBox] into local coordinates for a page.
  static Rect? computePageLocalViewport({
    required Size pageSize,
    required double pageWidth,
    required double topOfPage,
    required double containerWidth,
    required Rect boundingBox,
  }) {
    final fitRatio = pageWidth > 0 && pageSize.width > 0
        ? pageWidth / pageSize.width
        : 1.0;
    if (fitRatio <= 0 || !boundingBox.isFinite || boundingBox.isEmpty) {
      return null;
    }
    final pageLeftInColumn = (containerWidth - pageWidth) * 0.5;
    return Rect.fromLTRB(
      ((boundingBox.left - pageLeftInColumn) / fitRatio).clamp(
        0.0,
        pageSize.width,
      ),
      ((boundingBox.top - topOfPage) / fitRatio).clamp(0.0, pageSize.height),
      ((boundingBox.right - pageLeftInColumn) / fitRatio).clamp(
        0.0,
        pageSize.width,
      ),
      ((boundingBox.bottom - topOfPage) / fitRatio).clamp(0.0, pageSize.height),
    );
  }

  /// Determines whether the page builder needs to rebuild for a transform change
  /// and whether a deferred high-zoom refresh should be scheduled after gesture end.
  static ({bool shouldRebuild, bool markHighZoomRefresh}) evaluatePageRebuild({
    required Matrix4 oldMatrix,
    required Matrix4 newMatrix,
    required Size viewportSize,
    required BoxConstraints containerBounds,
    required List<EditorPage> pages,
    required bool isInfiniteCanvas,
    required bool isGestureActive,
  }) {
    final oldScale = oldMatrix.maxScale2D;
    final newScale = newMatrix.maxScale2D;
    if (!oldScale.isFinite ||
        oldScale <= 0 ||
        !newScale.isFinite ||
        newScale <= 0) {
      return (shouldRebuild: false, markHighZoomRefresh: false);
    }

    if (CanvasPainter.visualScaleBucket(oldScale) !=
        CanvasPainter.visualScaleBucket(newScale)) {
      return (shouldRebuild: true, markHighZoomRefresh: false);
    }
    if (CanvasBackgroundPainter.quantizedScaleForInfinite(oldScale) !=
        CanvasBackgroundPainter.quantizedScaleForInfinite(newScale)) {
      return (shouldRebuild: true, markHighZoomRefresh: false);
    }

    final viewport = Offset.zero & viewportSize;
    final oldBounds = axisAlignedBoundingBox(
      canvasTransformViewport(oldMatrix, viewport),
    );
    final newBounds = axisAlignedBoundingBox(
      canvasTransformViewport(newMatrix, viewport),
    );

    if (isInfiniteCanvas) {
      return _evaluateInfiniteCanvasRebuild(
        oldBounds: oldBounds,
        newBounds: newBounds,
        oldScale: oldScale,
        newScale: newScale,
        isGestureActive: isGestureActive,
      );
    }

    return _evaluatePagedCanvasRebuild(
      oldBounds: oldBounds,
      newBounds: newBounds,
      oldScale: oldScale,
      newScale: newScale,
      viewportSize: viewportSize,
      containerBounds: containerBounds,
      pages: pages,
      isGestureActive: isGestureActive,
    );
  }

  static bool _rectContains(Rect outer, Rect inner) =>
      inner.left >= outer.left &&
      inner.top >= outer.top &&
      inner.right <= outer.right &&
      inner.bottom <= outer.bottom;

  static ({bool shouldRebuild, bool markHighZoomRefresh})
  _evaluateInfiniteCanvasRebuild({
    required Rect oldBounds,
    required Rect newBounds,
    required double oldScale,
    required double newScale,
    required bool isGestureActive,
  }) {
    if (CanvasBackgroundPainter.quantizedInfiniteRect(oldBounds, oldScale) !=
        CanvasBackgroundPainter.quantizedInfiniteRect(newBounds, newScale)) {
      return (shouldRebuild: true, markHighZoomRefresh: false);
    }
    if (oldScale > 1.5 || newScale > 1.5) {
      final oldCull = CanvasPainter.resolveViewportCullRect(
        viewportRect: oldBounds,
        scale: oldScale,
        isInfiniteCanvas: true,
      );
      if (isGestureActive) {
        if (oldCull != null && !_rectContains(oldCull, newBounds)) {
          return (shouldRebuild: true, markHighZoomRefresh: false);
        }
        return (shouldRebuild: false, markHighZoomRefresh: true);
      }
      final newCull = CanvasPainter.resolveViewportCullRect(
        viewportRect: newBounds,
        scale: newScale,
        isInfiniteCanvas: true,
      );
      if (oldCull != newCull) {
        return (shouldRebuild: true, markHighZoomRefresh: false);
      }
    }
    return (shouldRebuild: false, markHighZoomRefresh: false);
  }

  static ({bool shouldRebuild, bool markHighZoomRefresh})
  _evaluatePagedCanvasRebuild({
    required Rect oldBounds,
    required Rect newBounds,
    required double oldScale,
    required double newScale,
    required Size viewportSize,
    required BoxConstraints containerBounds,
    required List<EditorPage> pages,
    required bool isGestureActive,
  }) {
    if ((oldScale > 2.0) != (newScale > 2.0)) {
      return (shouldRebuild: true, markHighZoomRefresh: false);
    }

    final containerWidth =
        containerBounds.hasBoundedWidth && containerBounds.maxWidth > 0
        ? containerBounds.maxWidth
        : viewportSize.width;
    final isHighZoom = oldScale > 1.5 || newScale > 1.5;
    double topOfPage = Editor.gapBetweenPages * 2;

    for (final page in pages) {
      final pageWidth = min(page.size.width, containerWidth);
      final pageHeight = pageWidth / page.size.width * page.size.height;
      final bottomOfPage = topOfPage + pageHeight;

      final wasInViewport =
          oldBounds.bottom >= topOfPage && oldBounds.top <= bottomOfPage;
      final isInViewport =
          newBounds.bottom >= topOfPage && newBounds.top <= bottomOfPage;
      if (wasInViewport != isInViewport) {
        return (shouldRebuild: true, markHighZoomRefresh: false);
      }

      if (isInViewport) {
        final oldPageLocal = computePageLocalViewport(
          pageSize: page.size,
          pageWidth: pageWidth,
          topOfPage: topOfPage,
          containerWidth: containerWidth,
          boundingBox: oldBounds,
        );
        final newPageLocal = computePageLocalViewport(
          pageSize: page.size,
          pageWidth: pageWidth,
          topOfPage: topOfPage,
          containerWidth: containerWidth,
          boundingBox: newBounds,
        );
        if ((oldPageLocal?.isEmpty ?? false) !=
            (newPageLocal?.isEmpty ?? false)) {
          return (shouldRebuild: true, markHighZoomRefresh: false);
        }

        if (isHighZoom) {
          final oldCull = CanvasPainter.resolveViewportCullRect(
            viewportRect: oldPageLocal,
            scale: oldScale,
            isInfiniteCanvas: false,
          );
          if (isGestureActive) {
            if (oldCull != null &&
                newPageLocal != null &&
                !newPageLocal.isEmpty &&
                !_rectContains(oldCull, newPageLocal)) {
              return (shouldRebuild: true, markHighZoomRefresh: false);
            }
          } else {
            final newCull = CanvasPainter.resolveViewportCullRect(
              viewportRect: newPageLocal,
              scale: newScale,
              isInfiniteCanvas: false,
            );
            if (oldCull != newCull) {
              return (shouldRebuild: true, markHighZoomRefresh: false);
            }
          }
        }
      }

      topOfPage = bottomOfPage + Editor.gapBetweenPages;
    }

    return (
      shouldRebuild: false,
      markHighZoomRefresh: isGestureActive && isHighZoom,
    );
  }
}
