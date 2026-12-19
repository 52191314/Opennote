/// 🤖 Generated wholely or partially with Gemini 4 Neon (High); Google Antigravity
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:saber/components/canvas/gesture_detector/canvas_viewport_projection.dart';
import 'package:saber/components/canvas/lasso_callout_menu.dart';
import 'package:saber/components/toolbar/editor_toolbar_actions.dart';
import 'package:saber/data/editor/page.dart';
import 'package:saber/data/tools/_tool.dart';
import 'package:saber/data/tools/select.dart';

/// Screen-space overlay that hosts [LassoCalloutMenu] above the interactive
/// canvas so it remains crisp and constant-sized at any zoom level while
/// tracking zoom, pan, and selection drags in real time.
class LassoCalloutOverlay extends StatelessWidget {
  /// Creates a [LassoCalloutOverlay].
  const LassoCalloutOverlay({
    super.key,
    required this.pages,
    required this.isInfiniteCanvas,
    required this.transformationListenable,
    required this.currentTool,
    required this.actions,
  });

  /// Pages currently loaded in the editor.
  final List<EditorPage> pages;

  /// Whether the active note uses an unbounded infinite canvas.
  final bool isInfiniteCanvas;

  /// Live canvas viewport transformation matrix.
  final ValueListenable<Matrix4> transformationListenable;

  /// Currently active editor tool singleton.
  final Tool currentTool;

  /// Shared editor selection action callbacks.
  final EditorToolbarActions actions;

  static const _horizontalMargin = 12.0;
  static const _verticalMargin = 8.0;

  @override
  Widget build(BuildContext context) {
    if (currentTool is! Select) return const SizedBox.shrink();
    final select = currentTool as Select;
    if (!select.doneSelecting || select.selectResult.isEmpty) {
      return const SizedBox.shrink();
    }

    final pageIndex = select.selectResult.pageIndex;
    if (pageIndex < 0 || pageIndex >= pages.length) {
      return const SizedBox.shrink();
    }
    final page = pages[pageIndex];

    return Positioned.fill(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final viewportSize = constraints.biggest;
          if (!viewportSize.isFinite || viewportSize.isEmpty) {
            return const SizedBox.shrink();
          }

          final maxPillWidth = math.max(
            0.0,
            viewportSize.width - _horizontalMargin * 2,
          );
          final menu = LassoCalloutMenu(
            onCut: actions.cutSelection ?? () {},
            onCopy: actions.copySelection,
            onDuplicate: actions.duplicateSelection,
            onDelete: actions.deleteSelection,
            onSetColor: actions.onSetColor ?? (_) {},
            isResizeActive: select.isResizeActive,
            onToggleResize: actions.toggleResize,
            onReduceTextSize: actions.reduceSelectionSize,
            onEnlargeTextSize: actions.enlargeSelectionSize,
            onTakeScreenshot: actions.takeScreenshot,
            onAddToElements: actions.addToElements,
            onBringToFront: actions.bringToFront,
            onSendToBack: actions.sendToBack,
            onSmoothen: actions.smoothen,
            cropPossible: actions.cropPossible,
            cropActive: actions.cropActive,
            onToggleCrop: actions.toggleCrop,
            currentScale: 1.0,
            maxWidth: maxPillWidth,
          );

          return ListenableBuilder(
            listenable: Listenable.merge([transformationListenable, page]),
            child: menu,
            builder: (context, child) {
              if (!select.doneSelecting || select.selectResult.isEmpty) {
                return const SizedBox.shrink();
              }
              final bounds = select.selectResult.path.getBounds();
              if (bounds.isEmpty) return const SizedBox.shrink();

              final screenBounds =
                  CanvasViewportProjection.projectPageRectToViewport(
                    pageLocalRect: bounds,
                    pageIndex: pageIndex,
                    pages: pages,
                    containerWidth: viewportSize.width,
                    isInfiniteCanvas: isInfiniteCanvas,
                    transform: transformationListenable.value,
                  );
              if (screenBounds == null ||
                  !screenBounds.overlaps(Offset.zero & viewportSize)) {
                return const SizedBox.shrink();
              }

              return CustomSingleChildLayout(
                delegate: _LassoCalloutLayoutDelegate(
                  selectionBounds: screenBounds,
                  isResizeActive: select.isResizeActive,
                  horizontalMargin: _horizontalMargin,
                  verticalMargin: _verticalMargin,
                ),
                child: child,
              );
            },
          );
        },
      ),
    );
  }
}

class _LassoCalloutLayoutDelegate extends SingleChildLayoutDelegate {
  const _LassoCalloutLayoutDelegate({
    required this.selectionBounds,
    required this.isResizeActive,
    required this.horizontalMargin,
    required this.verticalMargin,
  });

  final Rect selectionBounds;
  final bool isResizeActive;
  final double horizontalMargin;
  final double verticalMargin;

  double get _gapAbove => isResizeActive ? 42.0 : 12.0;
  double get _gapBelow => isResizeActive ? 18.0 : 12.0;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints.loose(
        Size(
          math.max(0.0, constraints.maxWidth - horizontalMargin * 2),
          math.max(0.0, constraints.maxHeight - verticalMargin * 2),
        ),
      );

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final maxLeft = math.max(
      horizontalMargin,
      size.width - horizontalMargin - childSize.width,
    );
    final dx = (selectionBounds.center.dx - childSize.width * 0.5)
        .clamp(horizontalMargin, maxLeft)
        .toDouble();

    final maxTop = math.max(
      verticalMargin,
      size.height - verticalMargin - childSize.height,
    );
    final aboveTop = selectionBounds.top - _gapAbove - childSize.height;
    final belowTop = selectionBounds.bottom + _gapBelow;

    final double dy;
    if (aboveTop >= verticalMargin) {
      dy = aboveTop.clamp(verticalMargin, maxTop).toDouble();
    } else if (belowTop + childSize.height <= size.height - verticalMargin) {
      dy = belowTop.clamp(verticalMargin, maxTop).toDouble();
    } else {
      dy = aboveTop.clamp(verticalMargin, maxTop).toDouble();
    }

    return Offset(dx, dy);
  }

  @override
  bool shouldRelayout(covariant _LassoCalloutLayoutDelegate oldDelegate) =>
      selectionBounds != oldDelegate.selectionBounds ||
      isResizeActive != oldDelegate.isResizeActive ||
      horizontalMargin != oldDelegate.horizontalMargin ||
      verticalMargin != oldDelegate.verticalMargin;
}
