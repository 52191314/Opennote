/// 🤖 Generated wholely or partially with Google Antigravity
/// 🤖 Modified with Claude Opus / Google Antigravity
part of 'editor.dart';

extension EditorGestureHandlers on EditorState {
  /// Whether single-finger hand scroll mode is currently active.
  bool get isHandScrollMode => _isHandScrollOnlyMode;

  /// Updates single-finger hand scroll mode and refreshes the editor UI.
  void setHandScrollMode(bool enabled) {
    if (_isHandScrollOnlyMode == enabled) return;
    _refreshUi(() => _isHandScrollOnlyMode = enabled);
  }

  /// Whether the currently open note is read-only.
  bool get isReadOnly => coreInfo.readOnly;

  int? onWhichPageIsFocalPoint(Offset focalPoint) {
    if (coreInfo.isInfiniteCanvas && coreInfo.pages.isNotEmpty) {
      return 0;
    }
    int? closestIndex;
    double minDistance = double.infinity;
    for (int i = 0; i < coreInfo.pages.length; ++i) {
      final box = coreInfo.pages[i].renderBox;
      if (box == null || !box.attached) continue;
      final local = box.globalToLocal(focalPoint);
      final pageBounds = Offset.zero & coreInfo.pages[i].size;
      if (pageBounds.contains(local)) return i;

      final dx = local.dx < 0
          ? -local.dx
          : (local.dx > pageBounds.width ? local.dx - pageBounds.width : 0.0);
      final dy = local.dy < 0
          ? -local.dy
          : (local.dy > pageBounds.height ? local.dy - pageBounds.height : 0.0);
      final dist = math.sqrt(dx * dx + dy * dy);
      if (dist < minDistance) {
        minDistance = dist;
        closestIndex = i;
      }
    }
    // Snap to closest page if within 120 screen px (gap between pages or margin)
    final safeScale = (currentScale.isFinite && currentScale > 0)
        ? currentScale.clamp(0.05, 1.0)
        : 1.0;
    if (closestIndex != null && minDistance <= 120.0 / safeScale) {
      return closestIndex;
    }
    return null;
  }

  bool isDrawGesture(ScaleStartDetails details) {
    if (coreInfo.readOnly || _isHandScrollOnlyMode) return false;

    CanvasImage.deactivateAll(); // un-select active image

    final isStylus =
        currentPointerKind == PointerDeviceKind.stylus ||
        currentPointerKind == PointerDeviceKind.invertedStylus ||
        currentPressure != null;

    _lastSeenPointerCountTimer?.cancel();

    if (!isStylus) {
      if (lastSeenPointerCount >= 2) {
        // Was a zoom gesture; consume this trailing touch and reset so future strokes succeed
        lastSeenPointerCount = 0;
        return false;
      } else if (details.pointerCount >= 2) {
        if (lastSeenPointerCount == 1 &&
            _recordedDrawInCurrentTouch &&
            stows.editorFingerDrawing.value &&
            (currentTool is Pen || currentTool is Eraser)) {
          final item = history.removeAccidentalStroke();
          if (item != null) undo(item);
        }
        _recordedDrawInCurrentTouch = false;
        lastSeenPointerCount = details.pointerCount;
        return false;
      } else {
        // is a stroke
        lastSeenPointerCount = details.pointerCount;
      }
    } else {
      // Stylus is a precision hardware tool; never blocked by prior multi-finger zoom residue
      lastSeenPointerCount = 1;
      if (details.pointerCount >= 2) return false;
    }

    dragPageIndex = onWhichPageIsFocalPoint(details.focalPoint);
    if (dragPageIndex == null) return false;

    if (currentTool == Tool.textEditing) {
      return false;
    } else if (isStylus) {
      _recordStylusDetected();
      return true;
    } else {
      final isFingerTouch = currentPointerKind == PointerDeviceKind.touch;
      final pencilOnlyActive =
          isFingerTouch &&
          ((_stylusDetectedInEditorSession &&
                  ApplePencilService.instance.isAutoPencilModeEnabled) ||
              ApplePencilService
                  .instance
                  .capabilities
                  .value
                  .prefersPencilOnlyDrawing);
      if (stows.editorFingerDrawing.value && !pencilOnlyActive) {
        return true;
      }
      log.fine('Non-stylus found, rejected stroke');
      return false;
    }
  }

  void onDrawStart(ScaleStartDetails details) {
    _recordedDrawInCurrentTouch = false;
    _pencilHoverNotifier.value = null;
    if (_squeezePaletteOpen) {
      _refreshUi(() => _squeezePaletteOpen = false);
    }
    if (dragPageIndex == null || dragPageIndex! >= coreInfo.pages.length)
      return;
    final page = coreInfo.pages[dragPageIndex!];
    final box = page.renderBox;
    if (box == null || !box.attached) return;
    final position = box.globalToLocal(details.focalPoint);
    _lastCanvasTapPosition = position;
    _lastCanvasTapPageIndex = dragPageIndex;
    _lastCanvasTapTime = DateTime.now();
    final wasRedoEnabled = history.canRedo;
    history.canRedo = false;
    _selectGesture.forgetTransform();
    if (_isLockedForDrawing(page)) return;

    final isTracked = _gesture?.start(_pointerAt(page, position)) ?? true;
    if (!isTracked) return;

    previousPosition = position;
    moveOffset = .zero;
    final hadSelection =
        currentTool is! Select &&
        (Select.currentSelect.doneSelecting ||
            Select.currentSelect.selectResult.isNotEmpty);
    if (currentTool is! Select) Select.currentSelect.unselect();

    final isDirectDrawTool =
        currentTool is Pen ||
        currentTool is Eraser ||
        currentTool is LaserPointer;
    if (isDirectDrawTool && !hadSelection && !wasRedoEnabled) {
      _activeStrokeNotifier.value = Pen.currentStroke;
      page.redrawStrokes();
      return;
    }
    _activeStrokeNotifier.value = Pen.currentStroke;
    _refreshUi();
  }

  void onDrawUpdate(ScaleUpdateDetails details) {
    if (dragPageIndex == null || dragPageIndex! >= coreInfo.pages.length)
      return;
    final page = coreInfo.pages[dragPageIndex!];
    if (_isLockedForDrawing(page)) return;

    final box = page.renderBox;
    if (box == null || !box.attached) return;
    final position = box.globalToLocal(details.focalPoint);
    final delta = position - previousPosition;
    _gesture?.update(_pointerAt(page, position, delta: delta));
    previousPosition = position;
    moveOffset += delta;
  }

  void onDrawEnd(ScaleEndDetails details) {
    if (dragPageIndex == null || dragPageIndex! >= coreInfo.pages.length)
      return;
    final page = coreInfo.pages[dragPageIndex!];
    if (_isLockedForDrawing(page)) return _abandonDraw(page);

    final prevUndo = history.canUndo ? history.peekUndo() : null;
    final previousStrokeCount = page.strokes.length;
    final willSnapShape = _willSnapCurrentStroke();
    var shouldSave = true;
    _refreshUi(() {
      shouldSave = _gesture?.end(_pointerAt(page, previousPosition)) ?? true;
      _activeStrokeNotifier.value = null;
    });
    _recordedDrawInCurrentTouch =
        history.canUndo &&
        !identical(history.peekUndo(), prevUndo) &&
        history.peekUndo().type == .draw;
    if (willSnapShape && page.strokes.length > previousStrokeCount) {
      HapticFeedback.mediumImpact();
    }
    _hideDrawCursors(page);
    _selectGesture.releaseHandle();
    if (shouldSave) autosaveAfterDelay();
  }

  /// Whether the in-flight pen stroke is about to snap into a recognized shape
  /// or auto-straightened line when the drag ends.
  bool _willSnapCurrentStroke() {
    final stroke = Pen.currentStroke;
    if (stroke == null || stroke.isEmpty) return false;
    if (currentTool is ShapePen) {
      return (ShapePen.detectedShape ?? stroke.detectShape())?.name != null;
    }
    if (currentTool is Pen &&
        (stows.autoStraightenLines.value || currentTool is Highlighter)) {
      return stroke.isStraightLine();
    }
    return false;
  }

  /// The gesture that draws with [currentTool], if it is a drawing tool.
  ToolGesture? get _gesture => switch (currentTool) {
    Pen() => _penGesture,
    Eraser() => _eraserGesture,
    Select() => _selectGesture,
    LaserPointer() => EditorState._laserGesture,
    _ => null,
  };

  /// Whether [page]'s active layer is locked against [currentTool].
  bool _isLockedForDrawing(EditorPage page) =>
      page.activeLayer.locked && (currentTool is Pen || currentTool is Eraser);

  GesturePointer _pointerAt(
    EditorPage page,
    Offset position, {
    Offset delta = .zero,
  }) => GesturePointer(
    page: page,
    pageIndex: dragPageIndex!,
    position: position,
    delta: delta,
    moved: moveOffset,
    pressure: currentPressure,
  );

  /// Ends a draw gesture that a locked layer refused, keeping nothing.
  void _abandonDraw(EditorPage page) {
    switch (currentTool) {
      case final Pen pen:
        pen.onDragEnd();
      case final Eraser eraser:
        eraser.onDragEnd();
      default:
    }
    _activeStrokeNotifier.value = null;
    _hideDrawCursors(page);
    _selectGesture.releaseHandle();
  }

  void _hideDrawCursors(EditorPage page) {
    page
      ..eraserCursorPosition = null
      ..eraserCursorRadius = null
      ..penPreviewPosition = null
      ..penPreviewRadius = null
      ..penPreviewColor = null;
  }

  void _restoreToolAfterErasingImpl() {
    if (!stylusButtonWasPressed && !stows.disableEraserAfterUse.value) return;
    stylusButtonWasPressed = false;
    currentTool = _lastNonEraserTool;
  }

  void onInteractionEnd(ScaleEndDetails details) {
    _lastSeenPointerCountTimer?.cancel();
    _lastSeenPointerCountTimer = Timer(const Duration(milliseconds: 40), () {
      lastSeenPointerCount = 0;
      _recordedDrawInCurrentTouch = false;
    });
  }

  void updatePointerData(PointerDeviceKind kind, double? pressure) {
    currentPointerKind = kind;
    currentPressure = pressure;
    if (kind == PointerDeviceKind.stylus ||
        kind == PointerDeviceKind.invertedStylus) {
      _recordStylusDetected();
    }
  }

  void onHovering() {
    isHovering = true;
  }

  void onHoveringEnd() {
    isHovering = false;
    _pencilHoverNotifier.value = null;
  }

  void _recordStylusDetected() {
    _stylusDetectedInEditorSession = true;
    ApplePencilService.instance.markStylusDetected();
  }

  void _onFingerDrawingPrefChanged() {
    if (stows.editorFingerDrawing.value) {
      _stylusDetectedInEditorSession = false;
    }
  }

  void _attachApplePencil() {
    stows.editorFingerDrawing.addListener(_onFingerDrawingPrefChanged);
    _applePencilSubscription = ApplePencilService.instance.events.listen(
      _handleApplePencilEvent,
    );
    unawaited(ApplePencilService.instance.refreshCapabilities());
  }

  void _detachApplePencil() {
    stows.editorFingerDrawing.removeListener(_onFingerDrawingPrefChanged);
  }

  void _handleApplePencilEvent(ApplePencilEvent event) {
    if (!mounted || coreInfo.readOnly) return;
    _recordStylusDetected();

    switch (event) {
      case ApplePencilDoubleTapEvent(:final preferredAction):
        _applyApplePencilAction(preferredAction, anchor: null);
      case ApplePencilSqueezeEvent(
        :final phase,
        :final preferredAction,
        :final hoverPosition,
      ):
        if (phase != ApplePencilSqueezePhase.ended) return;
        if (preferredAction == ApplePencilPreferredAction.ignore) return;
        unawaited(AppleHaptics.light());
        _toggleSqueezePalette(anchor: hoverPosition);
    }
  }

  void _applyApplePencilAction(
    ApplePencilPreferredAction action, {
    Offset? anchor,
  }) {
    switch (action) {
      case ApplePencilPreferredAction.ignore:
        return;
      case ApplePencilPreferredAction.switchEraser:
        unawaited(AppleHaptics.selection());
        _refreshUi(() {
          _squeezePaletteOpen = false;
          if (currentTool is Eraser) {
            currentTool = _lastNonEraserTool;
          } else {
            currentTool = Eraser(size: stows.eraserSize.value);
          }
        });
      case ApplePencilPreferredAction.switchPrevious:
        unawaited(AppleHaptics.selection());
        _refreshUi(() {
          _squeezePaletteOpen = false;
          final target = _previousTool;
          if (target != null && !identical(target, currentTool)) {
            currentTool = target;
          } else if (currentTool is Eraser) {
            currentTool = _lastNonEraserTool;
          } else {
            currentTool = Eraser(size: stows.eraserSize.value);
          }
        });
      case ApplePencilPreferredAction.showColorPalette:
      case ApplePencilPreferredAction.showInkAttributes:
        unawaited(AppleHaptics.light());
        _toggleSqueezePalette(anchor: anchor);
    }
  }

  void _toggleSqueezePalette({Offset? anchor}) {
    _refreshUi(() {
      if (_squeezePaletteOpen) {
        _squeezePaletteOpen = false;
      } else {
        _squeezePaletteOpen = true;
        _squeezePaletteAnchor = anchor ?? _pencilHoverNotifier.value?.position;
      }
    });
  }

  void _updateStylusHover(PointerHoverEvent event, BuildContext context) {
    if (event.kind != PointerDeviceKind.stylus &&
        event.kind != PointerDeviceKind.invertedStylus) {
      return;
    }
    _recordStylusDetected();
    if (coreInfo.readOnly || !ApplePencilService.instance.isHoverEnabled) {
      if (_pencilHoverNotifier.value != null) {
        _pencilHoverNotifier.value = null;
      }
      return;
    }

    final rawScale = currentScale;
    final scale = (rawScale.isFinite && rawScale > 0) ? rawScale : 1.0;
    final tool = currentTool;
    final colorScheme = Theme.of(context).colorScheme;

    late final double nibDiameter;
    late final Color color;
    var isEraser = false;
    var isHighlighter = false;

    if (tool is Eraser) {
      isEraser = true;
      nibDiameter = tool.size * 2.0 * scale;
      color = colorScheme.onSurface;
    } else if (tool is Pen) {
      isHighlighter = tool is Highlighter;
      nibDiameter = tool.options.size * scale;
      color = tool.color;
    } else {
      nibDiameter = 12.0;
      color = colorScheme.primary;
    }

    _pencilHoverNotifier.value = PencilHoverState(
      position: event.localPosition,
      nibDiameter: nibDiameter,
      color: color,
      isEraser: isEraser,
      isHighlighter: isHighlighter,
      tilt: event.tilt,
      orientation: event.orientation,
    );
  }

  Widget _wrapWithApplePencilLayer(BuildContext context, Widget child) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerHover: (event) => _updateStylusHover(event, context),
      onPointerDown: (_) {
        if (_pencilHoverNotifier.value != null) {
          _pencilHoverNotifier.value = null;
        }
      },
      onPointerCancel: (_) {
        if (_pencilHoverNotifier.value != null) {
          _pencilHoverNotifier.value = null;
        }
      },
      child: Stack(
        fit: StackFit.expand,
        children: [
          child,
          Positioned.fill(
            child: PencilHoverCursorOverlay(hoverState: _pencilHoverNotifier),
          ),
          if (_squeezePaletteOpen && !coreInfo.readOnly)
            _buildApplePencilSqueezeOverlay(context),
        ],
      ),
    );
  }

  Widget _buildApplePencilSqueezeOverlay(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = colorScheme.brightness == Brightness.dark;
    final isApple =
        theme.platform == TargetPlatform.iOS ||
        theme.platform == TargetPlatform.macOS;
    final viewport = MediaQuery.sizeOf(context);
    final safePadding = MediaQuery.paddingOf(context);
    const paletteWidth = 264.0;
    const paletteHeight = 112.0;

    final desired =
        _squeezePaletteAnchor ??
        Offset(viewport.width * 0.5, viewport.height * 0.42);
    final minLeft = safePadding.left + 12.0;
    final maxLeft = math.max(
      minLeft,
      viewport.width - safePadding.right - paletteWidth - 12.0,
    );
    final minTop = safePadding.top + 64.0;
    final maxTop = math.max(
      minTop,
      viewport.height - safePadding.bottom - paletteHeight - 24.0,
    );
    final left = (desired.dx - paletteWidth / 2).clamp(minLeft, maxLeft);
    final top = (desired.dy - paletteHeight - 16.0).clamp(minTop, maxTop);

    const swatchColors = <Color>[
      Color(0xFF1C1C1E),
      Color(0xFF3B5BDB),
      Color(0xFFE03131),
      Color(0xFF2F9E44),
      Color(0xFFD97706),
      Color(0xFF7048E8),
    ];

    final activeColor = currentTool is Pen
        ? (currentTool as Pen).color
        : Pen.currentPen.color;

    void selectToolAndClose(Tool tool) {
      unawaited(AppleHaptics.selection());
      _refreshUi(() {
        currentTool = tool;
        _squeezePaletteOpen = false;
      });
    }

    void selectColorAndClose(Color color) {
      unawaited(AppleHaptics.selection());
      if (currentTool is! Pen) {
        currentTool = Pen.currentPen;
      }
      _setToolColor(color);
      _refreshUi(() => _squeezePaletteOpen = false);
    }

    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () => _refreshUi(() => _squeezePaletteOpen = false),
          ),
        ),
        Positioned(
          left: left,
          top: top,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: OpennoteTokens.borderRadiusLg,
              boxShadow: OpennoteTokens.floatingShadow(colorScheme.brightness),
            ),
            child: ClipRRect(
              borderRadius: OpennoteTokens.borderRadiusLg,
              child: BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                child: Container(
                  key: const ValueKey('apple_pencil_squeeze_palette'),
                  width: paletteWidth,
                  padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
                  decoration: BoxDecoration(
                    color: OpennoteTokens.elevatedSurface(
                      colorScheme.brightness,
                    ).withValues(alpha: isDark ? 0.88 : 0.94),
                    borderRadius: OpennoteTokens.borderRadiusLg,
                    border: Border.fromBorderSide(
                      OpennoteTokens.hairlineBorder(colorScheme, alpha: 0.90),
                    ),
                  ),
                  child: Material(
                    type: MaterialType.transparency,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _SqueezeToolButton(
                              icon: Icons.edit_rounded,
                              tooltip: t.editor.pens.fountainPen,
                              selected: identical(currentTool, Pen.currentPen),
                              isApple: isApple,
                              onTap: () => selectToolAndClose(Pen.currentPen),
                            ),
                            _SqueezeToolButton(
                              icon: Icons.border_color_rounded,
                              tooltip: t.editor.pens.highlighter,
                              selected: identical(
                                currentTool,
                                Highlighter.currentHighlighter,
                              ),
                              isApple: isApple,
                              onTap: () => selectToolAndClose(
                                Highlighter.currentHighlighter,
                              ),
                            ),
                            _SqueezeToolButton(
                              icon: Icons.create_outlined,
                              tooltip: t.editor.pens.pencil,
                              selected: identical(
                                currentTool,
                                Pencil.currentPencil,
                              ),
                              isApple: isApple,
                              onTap: () =>
                                  selectToolAndClose(Pencil.currentPencil),
                            ),
                            _SqueezeToolButton(
                              icon: Icons.auto_fix_normal_rounded,
                              tooltip: t.editor.toolbar.toggleEraser,
                              selected: currentTool is Eraser,
                              isApple: isApple,
                              onTap: () => selectToolAndClose(
                                Eraser(size: stows.eraserSize.value),
                              ),
                            ),
                            _SqueezeToolButton(
                              icon: Icons.gesture_rounded,
                              tooltip: t.editor.toolbar.select,
                              selected: identical(
                                currentTool,
                                Select.currentSelect,
                              ),
                              isApple: isApple,
                              onTap: () =>
                                  selectToolAndClose(Select.currentSelect),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            for (final swatch in swatchColors)
                              _SqueezeColorDot(
                                color: swatch,
                                selected:
                                    activeColor.toARGB32() == swatch.toARGB32(),
                                isApple: isApple,
                                onTap: () => selectColorAndClose(swatch),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void onStylusButtonChanged(bool buttonIsPressed) {
    stylusButtonWasPressed |= buttonIsPressed;

    if (!isHovering) return;
    if (buttonIsPressed) {
      // button pressed while hovering, switch to Eraser
      if (currentTool is! Eraser) {
        currentTool = Eraser(size: stows.eraserSize.value);
      }
    } else {
      // button was released while hovering, switch back to non-Eraser
      if (currentTool is Eraser) {
        currentTool = _lastNonEraserTool;
      }
    }

    if (mounted) _refreshUi();
  }

  void onMoveImage(EditorImage image, Rect offset) {
    history.recordChange(
      EditorHistoryItem(
        type: .move,
        pageIndex: image.pageIndex,
        strokes: [],
        images: [image],
        offset: offset,
      ),
    );
    // setState to update undo button
    _refreshUi();
    autosaveAfterDelay();
  }

  void onDeleteImage(EditorImage image) {
    history.recordChange(
      EditorHistoryItem(
        type: .erase,
        pageIndex: image.pageIndex,
        strokes: [],
        images: [image],
      ),
    );
    _refreshUi(() {
      coreInfo.pages[image.pageIndex].images.remove(image);
    });
    autosaveAfterDelay();
  }
}

class _SqueezeToolButton extends StatelessWidget {
  const _SqueezeToolButton({
    required this.icon,
    required this.tooltip,
    required this.selected,
    required this.isApple,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final bool selected;
  final bool isApple;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = colorScheme.brightness == Brightness.dark;
    const radius = BorderRadius.all(Radius.circular(12));

    return Tooltip(
      message: tooltip,
      child: Material(
        color: selected
            ? colorScheme.primaryContainer.withValues(
                alpha: isDark ? 0.85 : 0.94,
              )
            : Colors.transparent,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          borderRadius: radius,
          splashFactory: isApple ? NoSplash.splashFactory : null,
          splashColor: isApple ? Colors.transparent : null,
          highlightColor: colorScheme.primary.withValues(alpha: 0.12),
          onTap: onTap,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Icon(
              icon,
              size: 20,
              color: selected
                  ? colorScheme.onPrimaryContainer
                  : colorScheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

class _SqueezeColorDot extends StatelessWidget {
  const _SqueezeColorDot({
    required this.color,
    required this.selected,
    required this.isApple,
    required this.onTap,
  });

  final Color color;
  final bool selected;
  final bool isApple;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Material(
      color: Colors.transparent,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        customBorder: const CircleBorder(),
        splashFactory: isApple ? NoSplash.splashFactory : null,
        splashColor: isApple ? Colors.transparent : null,
        onTap: onTap,
        child: SizedBox(
          width: 34,
          height: 34,
          child: Center(
            child: AnimatedContainer(
              duration: OpennoteTokens.durationFast,
              width: selected ? 24 : 20,
              height: selected ? 24 : 20,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected
                      ? colorScheme.primary
                      : colorScheme.outline.withValues(alpha: 0.40),
                  width: selected ? 2.5 : 1.0,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
