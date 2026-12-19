/// 🤖 Generated wholely or partially with Claude Code; Google Antigravity
/// 🤖 Modified with Claude Code (Claude Opus 5.5)
/// 🤖 Modified with Grok 4.7
/// 🤖 Modified with Gemini 4 Neon (Medium); Google Antigravity
/// 🤖 Modified with Gemini 4 Neon (High); Google Antigravity
library;

import 'dart:math';

import 'package:defer_pointer/defer_pointer.dart';
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:one_dollar_unistroke_recognizer/one_dollar_unistroke_recognizer.dart';
import 'package:saber/components/canvas/_canvas_background_painter.dart';
import 'package:saber/components/canvas/_canvas_painter.dart';
import 'package:saber/components/canvas/_stroke.dart';
import 'package:saber/components/canvas/canvas_image.dart';
import 'package:saber/components/canvas/image/editor_image.dart';
import 'package:saber/components/canvas/lasso_callout_menu.dart';
import 'package:saber/data/editor/editor_core_info.dart';
import 'package:saber/data/editor/page.dart';
import 'package:saber/data/prefs.dart';
import 'package:saber/data/tools/pen.dart';
import 'package:saber/data/tools/select.dart';
import 'package:saber/i18n/strings.g.dart';
import 'package:sbn/canvas_background_pattern.dart';
import 'package:sbn/quill_styles.dart';

class InnerCanvas extends StatefulWidget {
  const InnerCanvas({
    super.key,
    required this.pageIndex,
    this.redrawPageListenable,
    required this.width,
    required this.height,
    this.showPageIndicator = true,
    this.textEditing = false,
    required this.coreInfo,
    required this.currentStroke,
    required this.currentStrokeDetectedShape,
    required this.currentSelection,
    this.isDoneSelecting = false,
    this.onCutSelection,
    this.onCopySelection,
    this.onDuplicateSelection,
    this.onDeleteSelection,
    this.onSetColor,
    this.isResizeActive = false,
    this.onToggleResize,
    this.onReduceTextSize,
    this.onEnlargeTextSize,
    this.onTakeScreenshot,
    this.onAddToElements,
    this.onBringToFront,
    this.onSendToBack,
    this.onSmoothen,
    this.cropPossible = false,
    this.cropActive = false,
    this.onToggleCrop,
    this.setAsBackground,
    this.onRenderObjectChange,
    this.isPreview = false,
    required this.currentToolIsSelect,
    required this.currentScale,
    this.viewportRect,
    this.showLassoCallout = true,
    this.transformationListenable,
    this.pageFitRatio = 1.0,
  });

  final int pageIndex;
  final Listenable? redrawPageListenable;
  final double width;
  final double height;
  final bool showPageIndicator;
  final bool textEditing;
  final EditorCoreInfo coreInfo;
  final Stroke? currentStroke;
  final RecognizedUnistroke? currentStrokeDetectedShape;
  final SelectResult? currentSelection;
  final bool isDoneSelecting;
  final VoidCallback? onCutSelection;
  final VoidCallback? onCopySelection;
  final VoidCallback? onDuplicateSelection;
  final VoidCallback? onDeleteSelection;
  final void Function(Color color)? onSetColor;
  final bool isResizeActive;
  final VoidCallback? onToggleResize;
  final VoidCallback? onReduceTextSize;
  final VoidCallback? onEnlargeTextSize;
  final VoidCallback? onTakeScreenshot;
  final VoidCallback? onAddToElements;
  final VoidCallback? onBringToFront;
  final VoidCallback? onSendToBack;
  final VoidCallback? onSmoothen;
  final bool cropPossible;
  final bool cropActive;
  final VoidCallback? onToggleCrop;
  final void Function(EditorImage image)? setAsBackground;
  final ValueChanged<RenderObject>? onRenderObjectChange;

  /// Whether this canvas is rendered as a non-interactive preview.
  ///
  /// Preview canvases use an isolated non-focusable [FocusNode] for
  /// [QuillEditor] so thumbnails and screenshots never steal or detach the
  /// main editor's [FocusNode].
  final bool isPreview;

  final bool currentToolIsSelect;

  final double currentScale;
  final Rect? viewportRect;

  /// Whether to render [LassoCalloutMenu] inside this canvas subtree.
  ///
  /// The editor sets this to `false` when rendering the screen-space
  /// `LassoCalloutOverlay` above the interactive canvas viewport.
  final bool showLassoCallout;

  /// Live viewport transformation matrix used by [SelectionOverlayPainter]
  /// to counter-scale lasso contours and transform handles on every zoom frame.
  final ValueListenable<Matrix4>? transformationListenable;

  /// Horizontal fitting ratio applied by [FittedBox] on paged canvases (`1.0`
  /// on infinite canvases).
  final double pageFitRatio;

  static const defaultBackgroundColor = Color(0xFFFCFCFC);

  @override
  State<InnerCanvas> createState() => _InnerCanvasState();
}

class _InnerCanvasState extends State<InnerCanvas> {
  final _quillScrollController = ScrollController();
  FocusNode? _previewFocusNode;

  /// What [_buildInputs] returned when this was last built.
  Object? _lastBuildInputs;

  (bool, Color, int, bool, bool, bool, double)? _cachedQuillConfigKey;
  QuillEditorConfig? _cachedQuillConfig;
  Listenable? _selectionRepaintListenable;

  @override
  void initState() {
    super.initState();
    _syncPageSnapMetadata();
    _syncSelectionRepaintListenable();
    widget.redrawPageListenable?.addListener(_onPageChanged);
  }

  @override
  void didUpdateWidget(InnerCanvas oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncPageSnapMetadata();
    if (oldWidget.redrawPageListenable != widget.redrawPageListenable ||
        oldWidget.transformationListenable != widget.transformationListenable) {
      _syncSelectionRepaintListenable();
    }
    if (oldWidget.redrawPageListenable == widget.redrawPageListenable) return;
    oldWidget.redrawPageListenable?.removeListener(_onPageChanged);
    widget.redrawPageListenable?.addListener(_onPageChanged);
  }

  void _syncSelectionRepaintListenable() {
    final listenables = <Listenable>[
      if (widget.redrawPageListenable != null) widget.redrawPageListenable!,
      if (widget.transformationListenable != null)
        widget.transformationListenable!,
    ];
    _selectionRepaintListenable = listenables.isEmpty
        ? null
        : Listenable.merge(listenables);
  }

  /// Keeps [EditorPageSnapExtension] synchronized with the page's effective
  /// background pattern and line height so grid/isometric snapping matches
  /// the visible canvas grid.
  void _syncPageSnapMetadata() {
    final pages = widget.coreInfo.pages;
    if (widget.pageIndex < 0 || widget.pageIndex >= pages.length) return;
    final page = pages[widget.pageIndex];
    page.backgroundPattern = page.backgroundImage != null
        ? CanvasBackgroundPattern.none
        : page.paperPatternOr(widget.coreInfo.backgroundPattern);
    page.lineHeight = page.paperLineHeightOr(widget.coreInfo.lineHeight);
  }

  @override
  void dispose() {
    widget.redrawPageListenable?.removeListener(_onPageChanged);
    _previewFocusNode?.dispose();
    _quillScrollController.dispose();
    super.dispose();
  }

  /// Rebuilds only if the page changed something that [build] reads.
  /// The page notifies on every pointer move while drawing, and repainting
  /// the strokes is the painter's job, not a reason to rebuild.
  void _onPageChanged() {
    if (!mounted) return;
    if (_buildInputs() == _lastBuildInputs) return;
    setState(() {});
  }

  /// Everything [build] reads that can change without the editor rebuilding
  /// this widget: where the text is, which images there are, and where the
  /// selection (and so its callout menu) is.
  ///
  /// Strokes are left out because [CanvasPainter] reads them as it paints.
  Object? _buildInputs() {
    final pages = widget.coreInfo.pages;
    if (widget.pageIndex >= pages.length) return null;
    final page = pages[widget.pageIndex];
    final selection = widget.currentSelection;
    return (
      page.textPlacement,
      page.backgroundImage,
      page.paperPattern,
      page.paperLineHeight,
      Object.hashAll(page.images),
      selection?.isNotEmpty,
      widget.showLassoCallout ? selection?.path.getBounds() : null,
      selection == null ? null : Object.hashAll(selection.images),
    );
  }

  FocusNode _quillFocusNode(EditorPage page) {
    if (!widget.isPreview) return page.quill.focusNode;
    return _previewFocusNode ??= FocusNode(
      canRequestFocus: false,
      skipTraversal: true,
      debugLabel: 'InnerCanvas Preview FocusNode',
    );
  }

  QuillEditorConfig _quillConfig({
    required bool invert,
    required Color secondaryColor,
    required int lineHeight,
    required bool isInfinite,
  }) {
    final minHeight = isInfinite ? widget.height : 0.0;
    final key = (
      invert,
      secondaryColor,
      lineHeight,
      widget.textEditing,
      widget.isPreview,
      isInfinite,
      minHeight,
    );
    if (_cachedQuillConfig != null && _cachedQuillConfigKey == key) {
      return _cachedQuillConfig!;
    }
    _cachedQuillConfigKey = key;
    return _cachedQuillConfig = QuillEditorConfig(
      customStyles: SaberQuillStyles.get(
        invert: invert,
        secondary: secondaryColor,
        lineHeight: lineHeight,
      ),
      scrollable: false,
      autoFocus: false,
      expands: !isInfinite,
      minHeight: isInfinite ? widget.height : null,
      placeholder: !widget.isPreview && widget.textEditing
          ? t.editor.quill.typeSomething
          : null,
      showCursor: !widget.isPreview,
      enableInteractiveSelection: !widget.isPreview,
      enableSelectionToolbar: !widget.isPreview,
      keyboardAppearance: invert ? .dark : .light,
      padding: .only(
        top: lineHeight * 1.2,
        left: lineHeight * 0.5,
        right: lineHeight * 0.5,
        bottom: lineHeight * 0.5,
      ),
    );
  }

  Widget _buildQuillLayer({
    required EditorPage page,
    required Widget quillEditor,
    required bool isInfinite,
  }) {
    return Positioned(
      top: 0,
      left: 0,
      width: widget.width,
      height: isInfinite ? null : widget.height,
      child: IgnorePointer(
        ignoring:
            widget.coreInfo.readOnly || widget.isPreview || !widget.textEditing,
        child: Transform(
          transform: Matrix4.identity()
            ..translateByDouble(
              page.textContentOffset.dx,
              page.textContentOffset.dy,
              0,
              1,
            )
            ..rotateZ(page.textContentRotation)
            ..scaleByDouble(page.textContentScale, page.textContentScale, 1, 1),
          alignment: Alignment.topLeft,
          child: quillEditor,
        ),
      ),
    );
  }

  bool get _shouldShowLassoCallout =>
      widget.showLassoCallout &&
      widget.currentToolIsSelect &&
      widget.isDoneSelecting &&
      widget.currentSelection != null &&
      widget.currentSelection!.isNotEmpty &&
      widget.onCopySelection != null &&
      widget.onDeleteSelection != null;

  Widget _buildLassoCalloutMenu() {
    final bounds = widget.currentSelection!.path.getBounds();
    final effectiveScale =
        ((widget.currentScale.isFinite && widget.currentScale > 0)
            ? widget.currentScale
            : 1.0) *
        ((widget.pageFitRatio.isFinite && widget.pageFitRatio > 0)
            ? widget.pageFitRatio
            : 1.0);
    final invScale = LassoCalloutMenu.counterScaleFor(effectiveScale);
    final double left;
    if (widget.coreInfo.isInfiniteCanvas) {
      left = bounds.center.dx - 190.0 * invScale;
    } else {
      left = (bounds.center.dx - 190.0 * invScale)
          .clamp(12.0, max(12.0, widget.width - 390.0 * invScale))
          .toDouble();
    }
    final aboveGap = 58.0 * invScale;
    final belowGap = 14.0 * invScale;
    final top = bounds.top - aboveGap > 10.0
        ? bounds.top - aboveGap
        : bounds.bottom + belowGap;

    return Positioned(
      left: left,
      top: top,
      child: DeferPointer(
        child: LassoCalloutMenu(
          onCut: widget.onCutSelection!,
          onCopy: widget.onCopySelection!,
          onDuplicate: widget.onDuplicateSelection ?? () {},
          onDelete: widget.onDeleteSelection!,
          onSetColor: widget.onSetColor ?? (_) {},
          isResizeActive: widget.isResizeActive,
          onToggleResize: widget.onToggleResize,
          onReduceTextSize: widget.onReduceTextSize,
          onEnlargeTextSize: widget.onEnlargeTextSize,
          onTakeScreenshot: widget.onTakeScreenshot,
          onAddToElements: widget.onAddToElements,
          onBringToFront: widget.onBringToFront,
          onSendToBack: widget.onSendToBack,
          onSmoothen: widget.onSmoothen,
          cropPossible: widget.cropPossible,
          cropActive: widget.cropActive,
          onToggleCrop: widget.onToggleCrop,
          currentScale: effectiveScale,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    _lastBuildInputs = _buildInputs();
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final brightness = theme.brightness;
    final invert = stows.editorAutoInvert.value && brightness == .dark;
    final Color backgroundColor =
        widget.coreInfo.backgroundColor ?? InnerCanvas.defaultBackgroundColor;

    if (widget.coreInfo.pages.isEmpty) {
      return SizedBox(width: widget.width, height: widget.height);
    }

    final page = widget.coreInfo.pages[widget.pageIndex];
    final lineHeight = page.paperLineHeightOr(widget.coreInfo.lineHeight);
    final lineThickness = page.paperLineThicknessOr(
      widget.coreInfo.lineThickness,
    );
    final pageBackground = page.backgroundImage != null
        ? Colors.white
        : (page.paperColorOr(backgroundColor) ?? backgroundColor);
    final pagePattern = page.backgroundImage != null
        ? CanvasBackgroundPattern.none
        : page.paperPatternOr(widget.coreInfo.backgroundPattern);
    page.backgroundPattern = pagePattern;
    page.lineHeight = lineHeight;

    final isInfinite = widget.coreInfo.isInfiniteCanvas;
    final contentClipBehavior = isInfinite ? Clip.none : Clip.hardEdge;

    final quillEditor = QuillEditor(
      controller: page.quill.controller,
      config: _quillConfig(
        invert: invert,
        secondaryColor: colorScheme.secondary,
        lineHeight: lineHeight,
        isInfinite: isInfinite,
      ),
      scrollController: _quillScrollController,
      focusNode: _quillFocusNode(page),
    );

    final useLiveSelectionOverlay =
        widget.currentSelection != null &&
        widget.transformationListenable != null;

    final pageBoundary = RepaintBoundary(
      child: CustomPaint(
        foregroundPainter: CanvasPainter(
          repaint: widget.redrawPageListenable,
          invert: invert,
          laserStrokes: page.laserStrokes,
          currentStroke: widget.currentStroke,
          currentSelection: widget.currentSelection,
          isDoneSelecting: widget.isDoneSelecting,
          primaryColor: colorScheme.primary,
          page: page,
          showPageIndicator: widget.showPageIndicator,
          pageIndex: widget.pageIndex,
          totalPages: widget.coreInfo.pages.length,
          currentScale: widget.currentScale,
          defaultTextStyle: theme.textTheme.bodyMedium!,
          isInfiniteCanvas: isInfinite,
          viewportRect: widget.viewportRect,
          paintSelection: !useLiveSelectionOverlay,
        ),
        isComplex: true,
        willChange:
            widget.currentStroke != null ||
            (!useLiveSelectionOverlay && widget.currentSelection != null),
        child: SizedBox(
          width: widget.width,
          height: widget.height,
          child: Stack(
            clipBehavior: contentClipBehavior,
            children: [
              Positioned.fill(
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: CanvasBackgroundPainter(
                      invert: invert,
                      backgroundColor: pageBackground,
                      backgroundPattern: pagePattern,
                      lineHeight: lineHeight,
                      lineThickness: lineThickness,
                      primaryColor: colorScheme.primary,
                      secondaryColor: colorScheme.secondary,
                      isInfiniteCanvas: isInfinite,
                      viewportRect: widget.viewportRect,
                      currentScale: widget.currentScale,
                    ),
                    isComplex: true,
                  ),
                ),
              ),
              if (page.backgroundImage != null)
                CanvasImage(
                  filePath: widget.coreInfo.filePath,
                  image: page.backgroundImage!,
                  pageSize: Size(widget.width, widget.height),
                  setAsBackground: null,
                  isBackground: true,
                  isInfiniteCanvas: isInfinite,
                  readOnly: true,
                ),
              _buildQuillLayer(
                page: page,
                quillEditor: quillEditor,
                isInfinite: isInfinite,
              ),
              Positioned.fill(
                child: DeferredPointerHandler(
                  child: Stack(
                    clipBehavior: contentClipBehavior,
                    children: [
                      for (int i = 0; i < page.images.length; i++)
                        CanvasImage(
                          filePath: widget.coreInfo.filePath,
                          image: page.images[i],
                          pageSize: Size(widget.width, widget.height),
                          setAsBackground: widget.setAsBackground,
                          isInfiniteCanvas: isInfinite,
                          readOnly:
                              widget.coreInfo.readOnly ||
                              !widget.currentToolIsSelect,
                          selected:
                              widget.currentSelection?.images.contains(
                                page.images[i],
                              ) ??
                              false,
                        ),
                      if (_shouldShowLassoCallout) _buildLassoCalloutMenu(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (!useLiveSelectionOverlay) return pageBoundary;

    return CustomPaint(
      foregroundPainter: SelectionOverlayPainter(
        repaint: _selectionRepaintListenable,
        currentSelection: widget.currentSelection,
        isDoneSelecting: widget.isDoneSelecting,
        primaryColor: colorScheme.primary,
        page: page,
        currentScale: widget.currentScale,
        transformationListenable: widget.transformationListenable,
        pageFitRatio: widget.pageFitRatio,
      ),
      willChange: true,
      child: pageBoundary,
    );
  }
}
