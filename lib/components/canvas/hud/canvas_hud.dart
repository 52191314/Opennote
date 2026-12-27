/// Modified with GPT-6 Codex.
/// 🤖 Generated wholely or partially with Claude Code; Google Antigravity
/// 🤖 Modified with Claude Code (Claude Opus 5.5)
/// 🤖 Modified with Claude Opus / Google Antigravity
library;

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:saber/components/canvas/hud/canvas_gesture_lock_btn.dart';
import 'package:saber/components/canvas/hud/canvas_zoom_indicator.dart';
import 'package:saber/components/design_system/opennote_tokens.dart';
import 'package:saber/components/theming/dynamic_material_app.dart';
import 'package:saber/data/extensions/matrix4_extensions.dart';
import 'package:saber/data/haptics/apple_haptics.dart';
import 'package:saber/data/prefs.dart';
import 'package:saber/i18n/strings.g.dart';
import 'package:sbn/tool_id.dart';

/// Floating canvas HUD overlay providing left-edge canvas gesture locks,
/// drafting/snapping controls, top-right zoom/bookmark actions, and bottom-right
/// study tape shortcuts.
class CanvasHud extends HookWidget {
  const CanvasHud({
    super.key,
    required this.transformationController,
    required this.zoomLock,
    required this.setZoomLock,
    required this.resetZoom,
    required this.singleFingerPanLock,
    required this.setSingleFingerPanLock,
    required this.axisAlignedPanLock,
    required this.setAxisAlignedPanLock,
    this.showProtractor = false,
    this.setShowProtractor,
    this.bookmarked = false,
    this.onToggleBookmarked,
    this.isDrafting = false,
    this.hasTape = false,
    this.onRevealAllTape,
    this.onConcealAllTape,
    this.isInfiniteCanvas = false,
    this.onFitContent,
    this.isHandScrollMode = false,
    this.readOnly = false,
  });

  final TransformationController transformationController;
  final bool zoomLock;
  final ValueChanged<bool> setZoomLock;
  final VoidCallback? resetZoom;
  final bool singleFingerPanLock;
  final ValueChanged<bool> setSingleFingerPanLock;
  final bool axisAlignedPanLock;
  final ValueChanged<bool> setAxisAlignedPanLock;
  final bool showProtractor;
  final ValueChanged<bool>? setShowProtractor;
  final bool bookmarked;
  final VoidCallback? onToggleBookmarked;
  final bool isDrafting;
  final bool hasTape;
  final VoidCallback? onRevealAllTape;
  final VoidCallback? onConcealAllTape;
  final bool isInfiniteCanvas;
  final VoidCallback? onFitContent;
  final bool isHandScrollMode;
  final bool readOnly;

  static const _autoHideDuration = Duration(seconds: 5);
  static const _toastDuration = Duration(milliseconds: 1600);
  static const _hudFadeDuration = Duration(milliseconds: 200);

  @override
  Widget build(BuildContext context) {
    final isAwake = useState(false);
    final railRequested = useState(false);
    final manuallyCollapsed = useState(false);
    final toastMessage = useState<String?>(null);
    final isFullscreen = useState(DynamicMaterialApp.isFullscreen);

    final hideTimer = useRef<Timer?>(null);
    final toastTimer = useRef<Timer?>(null);
    final lastTransformResetMs = useRef<int>(0);

    useEffect(() {
      void onFullscreenChanged() {
        isFullscreen.value = DynamicMaterialApp.isFullscreen;
      }

      DynamicMaterialApp.addFullscreenListener(onFullscreenChanged);
      return () {
        DynamicMaterialApp.removeFullscreenListener(onFullscreenChanged);
        hideTimer.value?.cancel();
        toastTimer.value?.cancel();
      };
    }, const []);

    void scheduleHideTimer() {
      hideTimer.value?.cancel();
      hideTimer.value = Timer(_autoHideDuration, () {
        hideTimer.value = null;
        isAwake.value = false;
        railRequested.value = false;
      });
    }

    void onTransform() {
      if (!isAwake.value) {
        isAwake.value = true;
      }
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      if (hideTimer.value == null ||
          nowMs - lastTransformResetMs.value >= 250) {
        lastTransformResetMs.value = nowMs;
        scheduleHideTimer();
      }
    }

    void onHudInteraction() {
      if (!isAwake.value) {
        isAwake.value = true;
      }
      lastTransformResetMs.value = DateTime.now().millisecondsSinceEpoch;
      scheduleHideTimer();
    }

    void onRailInteraction() {
      manuallyCollapsed.value = false;
      railRequested.value = true;
      onHudInteraction();
    }

    void showStatusToast(String message) {
      toastMessage.value = message;
      toastTimer.value?.cancel();
      toastTimer.value = Timer(_toastDuration, () {
        toastTimer.value = null;
        toastMessage.value = null;
      });
    }

    useOnListenableChange(transformationController, onTransform);

    final activeTool = useValueListenable(stows.lastTool);
    final snapGrid = useValueListenable(stows.snapToGrid);
    final snapAngle = useValueListenable(stows.snapToAngle);
    final angleStep = useValueListenable(stows.snapAngleStep);
    final isOpennoteUi = useValueListenable(stows.opennoteUiMode);
    final toolbarAlignment = useValueListenable(stows.editorToolbarAlignment);
    final showFloatingLayers = useValueListenable(stows.showFloatingLayersHud);

    final isDraftingTool =
        activeTool == ToolId.ruler ||
        activeTool == ToolId.arrow ||
        activeTool == ToolId.dimension ||
        activeTool == ToolId.shapePen;
    final hasActiveState =
        zoomLock ||
        singleFingerPanLock ||
        axisAlignedPanLock ||
        showProtractor ||
        snapGrid ||
        snapAngle ||
        isDraftingTool ||
        isDrafting;

    final compactPhone =
        Theme.of(context).platform == TargetPlatform.iOS &&
        MediaQuery.sizeOf(context).shortestSide < 600;
    final isRailExpanded =
        !manuallyCollapsed.value &&
        (hasActiveState ||
            (compactPhone ? railRequested.value : isAwake.value));
    final effectiveOpacity = isAwake.value
        ? 1.0
        : (hasActiveState ? 0.82 : 0.0);
    final railRestOpacity = isAwake.value ? 1.0 : 0.84;
    final ignoreTopRightHud = effectiveOpacity < 0.5;

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = colorScheme.brightness == Brightness.dark;
    final isApple =
        theme.platform == TargetPlatform.iOS ||
        theme.platform == TargetPlatform.macOS;
    final safePadding = MediaQuery.paddingOf(context);
    final systemGestureInsets = MediaQuery.systemGestureInsetsOf(context);
    final leftOffset = math.max(
      safePadding.left + 8.0,
      systemGestureInsets.left > 0
          ? math.min(systemGestureInsets.left, 24.0)
          : 8.0,
    );
    final rightOffset = math.max(
      safePadding.right + 8.0,
      systemGestureInsets.right > 0
          ? math.min(systemGestureInsets.right, 24.0)
          : 8.0,
    );
    final bottomSafeInset = math.max(
      safePadding.bottom,
      systemGestureInsets.bottom,
    );
    final bottomInset =
        bottomSafeInset + MediaQuery.viewInsetsOf(context).bottom;
    final hasFloatingHeader =
        isOpennoteUi &&
        theme.platform != TargetPlatform.iOS &&
        !isFullscreen.value &&
        toolbarAlignment != AxisDirection.up;
    final baseTop = hasFloatingHeader
        ? (safePadding.top + 54.0 + 8.0)
        : (safePadding.top + 8.0);
    final bottomClearance = bottomInset + (showFloatingLayers ? 72.0 : 16.0);

    String formatAngleStepLabel(int step) =>
        step == Stows.snapAngleStepIso30 ? t.editor.canvasHud.iso : '$step°';

    String formatAngleStepLong(int step) =>
        step == Stows.snapAngleStepIso30 ? t.editor.canvasHud.iso30 : '$step°';

    int nextAngleStep(int cur) {
      if (cur == 15) return 30;
      if (cur == 30) return 45;
      if (cur == 45) return Stows.snapAngleStepIso30;
      return 15;
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxRailHeight = math.max(
          48.0,
          constraints.maxHeight - baseTop - bottomClearance,
        );
        final maxToastWidth = math.min(
          240.0,
          math.max(120.0, constraints.maxWidth - leftOffset - 58 - rightOffset),
        );

        return Stack(
          children: [
            Positioned(
              top: baseTop,
              left: leftOffset,
              child: isRailExpanded
                  ? AnimatedOpacity(
                      opacity: railRestOpacity,
                      duration: _hudFadeDuration,
                      child: _OpaquePointerAbsorber(
                        key: const ValueKey('canvas_hud_rail_container'),
                        onPointerDown: onRailInteraction,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(maxHeight: maxRailHeight),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: OpennoteTokens.floatingShadow(
                                colorScheme.brightness,
                              ),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(18),
                              child: BackdropFilter(
                                filter: ImageFilter.blur(
                                  sigmaX: 16,
                                  sigmaY: 16,
                                ),
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: OpennoteTokens.elevatedSurface(
                                      colorScheme.brightness,
                                    ).withValues(alpha: isDark ? 0.78 : 0.84),
                                    borderRadius: BorderRadius.circular(18),
                                    border: Border.fromBorderSide(
                                      OpennoteTokens.hairlineBorder(
                                        colorScheme,
                                        alpha: 0.85,
                                      ),
                                    ),
                                  ),
                                  child: SingleChildScrollView(
                                    padding: const EdgeInsets.all(4),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        CanvasGestureLockBtn(
                                          lock: zoomLock,
                                          setLock: (next) {
                                            onRailInteraction();
                                            setZoomLock(next);
                                            showStatusToast(
                                              next
                                                  ? 'Zoom locked'
                                                  : 'Zoom unlocked',
                                            );
                                          },
                                          icon: zoomLock
                                              ? Icons.lock
                                              : Icons.lock_open,
                                          tooltip: zoomLock
                                              ? t.editor.hud.unlockZoom
                                              : t.editor.hud.lockZoom,
                                        ),
                                        const SizedBox(height: 4),
                                        CanvasGestureLockBtn(
                                          lock: singleFingerPanLock,
                                          setLock: (next) {
                                            onRailInteraction();
                                            setSingleFingerPanLock(next);
                                            if (!next) {
                                              showStatusToast(
                                                '1-finger pan unlocked',
                                              );
                                            } else if (isHandScrollMode) {
                                              showStatusToast(
                                                '1-finger pan locked (hand scroll active)',
                                              );
                                            } else if (stows
                                                .editorFingerDrawing
                                                .value) {
                                              showStatusToast(
                                                '1-finger pan locked (stylus mode)',
                                              );
                                            } else {
                                              showStatusToast(
                                                '1-finger pan locked',
                                              );
                                            }
                                          },
                                          icon: singleFingerPanLock
                                              ? Icons.do_not_touch_outlined
                                              : Icons.pan_tool_alt_outlined,
                                          tooltip: singleFingerPanLock
                                              ? t
                                                    .editor
                                                    .hud
                                                    .unlockSingleFingerPan
                                              : t
                                                    .editor
                                                    .hud
                                                    .lockSingleFingerPan,
                                        ),
                                        const SizedBox(height: 4),
                                        CanvasGestureLockBtn(
                                          lock: axisAlignedPanLock,
                                          setLock: (next) {
                                            onRailInteraction();
                                            setAxisAlignedPanLock(next);
                                            showStatusToast(
                                              next
                                                  ? 'Axis pan locked'
                                                  : 'Free pan enabled',
                                            );
                                          },
                                          icon: axisAlignedPanLock
                                              ? Icons.border_inner_rounded
                                              : Icons.open_with_rounded,
                                          tooltip: axisAlignedPanLock
                                              ? t
                                                    .editor
                                                    .hud
                                                    .unlockAxisAlignedPan
                                              : t.editor.hud.lockAxisAlignedPan,
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 6,
                                            horizontal: 6,
                                          ),
                                          child: SizedBox(
                                            width: 28,
                                            height: 1,
                                            child: ColoredBox(
                                              color:
                                                  OpennoteTokens.hairlineColor(
                                                    colorScheme,
                                                  ).withValues(alpha: 0.85),
                                            ),
                                          ),
                                        ),
                                        if (setShowProtractor != null) ...[
                                          CanvasGestureLockBtn(
                                            lock: showProtractor,
                                            setLock: (next) {
                                              onRailInteraction();
                                              setShowProtractor!(next);
                                              showStatusToast(
                                                next
                                                    ? 'Protractor ON'
                                                    : 'Protractor OFF',
                                              );
                                            },
                                            tooltip: showProtractor
                                                ? t
                                                      .editor
                                                      .canvasHud
                                                      .hideProtractor
                                                : t
                                                      .editor
                                                      .canvasHud
                                                      .showProtractor,
                                            child: _ProtractorIcon(
                                              active: showProtractor,
                                              color: showProtractor
                                                  ? colorScheme
                                                        .onPrimaryContainer
                                                  : colorScheme.onSurface,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                        ],
                                        CanvasGestureLockBtn(
                                          lock: snapGrid,
                                          setLock: (next) {
                                            onRailInteraction();
                                            stows.snapToGrid.value = next;
                                            showStatusToast(
                                              next
                                                  ? 'Grid snap ON'
                                                  : 'Grid snap OFF',
                                            );
                                          },
                                          icon: snapGrid
                                              ? Icons.grid_on
                                              : Icons.grid_off,
                                          tooltip: snapGrid
                                              ? t
                                                    .editor
                                                    .canvasHud
                                                    .disableSnapToGrid
                                              : t
                                                    .editor
                                                    .canvasHud
                                                    .enableSnapToGrid,
                                        ),
                                        const SizedBox(height: 4),
                                        CanvasGestureLockBtn(
                                          lock: snapAngle,
                                          setLock: (next) {
                                            onRailInteraction();
                                            stows.snapToAngle.value = next;
                                            showStatusToast(
                                              next
                                                  ? 'Angle snap: ${formatAngleStepLong(angleStep)}'
                                                  : 'Angle snap OFF',
                                            );
                                          },
                                          icon: snapAngle
                                              ? Icons.square_foot
                                              : Icons.square_foot_outlined,
                                          tooltip: snapAngle
                                              ? t
                                                    .editor
                                                    .canvasHud
                                                    .disableSnapToAngle
                                              : t
                                                    .editor
                                                    .canvasHud
                                                    .enableSnapToAngle,
                                        ),
                                        const SizedBox(height: 4),
                                        CanvasGestureLockBtn(
                                          lock: snapAngle,
                                          setLock: (_) {
                                            onRailInteraction();
                                            final nextStep = nextAngleStep(
                                              angleStep,
                                            );
                                            stows.snapAngleStep.value =
                                                nextStep;
                                            if (!stows.snapToAngle.value) {
                                              stows.snapToAngle.value = true;
                                            }
                                            showStatusToast(
                                              'Angle snap: ${formatAngleStepLong(nextStep)}',
                                            );
                                          },
                                          tooltip: t.editor.canvasHud.angleStep(
                                            step: formatAngleStepLong(
                                              angleStep,
                                            ),
                                          ),
                                          child: Text(
                                            formatAngleStepLabel(angleStep),
                                            style: TextStyle(
                                              color: snapAngle
                                                  ? colorScheme
                                                        .onPrimaryContainer
                                                  : colorScheme.onSurface,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              fontFeatures: const [
                                                FontFeature.tabularFigures(),
                                              ],
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        _RailCollapseButton(
                                          onTap: () {
                                            AppleHaptics.selection();
                                            hideTimer.value?.cancel();
                                            manuallyCollapsed.value = true;
                                            isAwake.value = false;
                                            railRequested.value = false;
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    )
                  : _CollapsedEdgeHandle(
                      hasActiveState: hasActiveState,
                      hasPalmLock: singleFingerPanLock,
                      onTap: () {
                        AppleHaptics.selection();
                        onRailInteraction();
                      },
                    ),
            ),
            if (toastMessage.value != null)
              Positioned(
                top: baseTop + 4,
                left: leftOffset + 58,
                child: IgnorePointer(
                  child: AnimatedOpacity(
                    opacity: toastMessage.value != null ? 1.0 : 0.0,
                    duration: OpennoteTokens.durationFast,
                    child: ClipRRect(
                      borderRadius: OpennoteTokens.borderRadiusPill,
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                        child: Container(
                          key: const ValueKey('canvas_hud_status_toast'),
                          constraints: BoxConstraints(maxWidth: maxToastWidth),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: colorScheme.inverseSurface.withValues(
                              alpha: isDark ? 0.90 : 0.88,
                            ),
                            borderRadius: OpennoteTokens.borderRadiusPill,
                            border: Border.all(
                              color: colorScheme.onInverseSurface.withValues(
                                alpha: 0.10,
                              ),
                              width: OpennoteTokens.hairlineWidth,
                            ),
                            boxShadow: OpennoteTokens.floatingShadow(
                              colorScheme.brightness,
                            ),
                          ),
                          child: Text(
                            toastMessage.value!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: colorScheme.onInverseSurface,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              letterSpacing: -0.1,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            Positioned(
              top: baseTop + 4,
              right: rightOffset,
              child: IgnorePointer(
                ignoring: ignoreTopRightHud,
                child: AnimatedOpacity(
                  opacity: effectiveOpacity,
                  duration: _hudFadeDuration,
                  child: _OpaquePointerAbsorber(
                    onPointerDown: onHudInteraction,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (singleFingerPanLock) ...[
                          _PalmLockIndicatorPill(
                            onTap: () {
                              AppleHaptics.selection();
                              onHudInteraction();
                              setSingleFingerPanLock(false);
                              showStatusToast('1-finger pan unlocked');
                            },
                          ),
                          const SizedBox(width: 8),
                        ],
                        if (isInfiniteCanvas && onFitContent != null) ...[
                          CanvasGestureLockBtn(
                            lock: false,
                            frosted: true,
                            setLock: (_) {
                              onHudInteraction();
                              onFitContent!();
                            },
                            icon: Icons.fit_screen_rounded,
                            tooltip: t.editor.canvasHud.fitContent,
                          ),
                          const SizedBox(width: 8),
                        ],
                        if (onToggleBookmarked != null) ...[
                          CanvasGestureLockBtn(
                            lock: bookmarked,
                            frosted: true,
                            setLock: (_) {
                              onHudInteraction();
                              onToggleBookmarked!();
                            },
                            icon: bookmarked ? Icons.star : Icons.star_border,
                            tooltip: bookmarked
                                ? t.editor.bookmark.remove
                                : t.editor.bookmark.add,
                          ),
                          const SizedBox(width: 8),
                        ],
                        RepaintBoundary(
                          child: _FilteredZoomIndicator(
                            transformationController: transformationController,
                            resetZoom: resetZoom,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (hasTape && onRevealAllTape != null && onConcealAllTape != null)
              Positioned(
                bottom: bottomInset + 24,
                right: rightOffset + 8,
                child: IgnorePointer(
                  ignoring: ignoreTopRightHud,
                  child: AnimatedOpacity(
                    opacity: effectiveOpacity,
                    duration: _hudFadeDuration,
                    child: _OpaquePointerAbsorber(
                      onPointerDown: onHudInteraction,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: OpennoteTokens.borderRadiusPill,
                          boxShadow: OpennoteTokens.floatingShadow(
                            colorScheme.brightness,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: OpennoteTokens.borderRadiusPill,
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: OpennoteTokens.elevatedSurface(
                                  colorScheme.brightness,
                                ).withValues(alpha: isDark ? 0.80 : 0.88),
                                borderRadius: OpennoteTokens.borderRadiusPill,
                                border: Border.fromBorderSide(
                                  OpennoteTokens.hairlineBorder(
                                    colorScheme,
                                    alpha: 0.85,
                                  ),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    visualDensity: VisualDensity.compact,
                                    style: IconButton.styleFrom(
                                      splashFactory: isApple
                                          ? NoSplash.splashFactory
                                          : null,
                                    ),
                                    icon: const Icon(
                                      Icons.visibility,
                                      size: 20,
                                    ),
                                    tooltip: t.editor.tape.revealAllTooltip,
                                    onPressed: () {
                                      AppleHaptics.selection();
                                      onRevealAllTape!();
                                    },
                                  ),
                                  IconButton(
                                    visualDensity: VisualDensity.compact,
                                    style: IconButton.styleFrom(
                                      splashFactory: isApple
                                          ? NoSplash.splashFactory
                                          : null,
                                    ),
                                    icon: const Icon(
                                      Icons.visibility_off,
                                      size: 20,
                                    ),
                                    tooltip: t.editor.tape.concealAllTooltip,
                                    onPressed: () {
                                      AppleHaptics.selection();
                                      onConcealAllTape!();
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _OpaquePointerAbsorber extends StatelessWidget {
  const _OpaquePointerAbsorber({
    super.key,
    required this.child,
    this.onPointerDown,
  });

  final Widget child;
  final VoidCallback? onPointerDown;

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (_) => onPointerDown?.call(),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: () {},
        child: child,
      ),
    );
  }
}

class _PalmLockIndicatorPill extends StatelessWidget {
  const _PalmLockIndicatorPill({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = colorScheme.brightness == Brightness.dark;
    final isApple =
        theme.platform == TargetPlatform.iOS ||
        theme.platform == TargetPlatform.macOS;
    const borderRadius = OpennoteTokens.borderRadiusPill;

    final palmTooltip = t.editor.hud.unlockSingleFingerPan;
    return Semantics(
      button: true,
      label: palmTooltip,
      excludeSemantics: true,
      onTap: onTap,
      child: Tooltip(
        message: palmTooltip,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: borderRadius,
              boxShadow: OpennoteTokens.floatingShadow(colorScheme.brightness),
            ),
            child: ClipRRect(
              borderRadius: borderRadius,
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                child: Container(
                  key: const ValueKey('canvas_hud_palm_lock_pill'),
                  height: 44,
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer.withValues(
                      alpha: isDark ? 0.86 : 0.92,
                    ),
                    borderRadius: borderRadius,
                    border: Border.all(
                      color: colorScheme.primary.withValues(alpha: 0.55),
                      width: OpennoteTokens.hairlineWidth,
                    ),
                  ),
                  child: Material(
                    type: MaterialType.transparency,
                    borderRadius: borderRadius,
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      borderRadius: borderRadius,
                      splashFactory: isApple ? NoSplash.splashFactory : null,
                      splashColor: isApple ? Colors.transparent : null,
                      highlightColor: colorScheme.primary.withValues(
                        alpha: 0.12,
                      ),
                      onTap: onTap,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.back_hand_outlined,
                              size: 16,
                              color: colorScheme.onPrimaryContainer,
                            ),
                            const SizedBox(width: 4),
                            Container(
                              width: 5,
                              height: 5,
                              decoration: BoxDecoration(
                                color: colorScheme.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CollapsedEdgeHandle extends StatelessWidget {
  const _CollapsedEdgeHandle({
    required this.hasActiveState,
    required this.hasPalmLock,
    required this.onTap,
  });

  final bool hasActiveState;
  final bool hasPalmLock;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = colorScheme.brightness == Brightness.dark;
    final isApple =
        theme.platform == TargetPlatform.iOS ||
        theme.platform == TargetPlatform.macOS;
    const borderRadius = BorderRadius.all(Radius.circular(14));

    return _OpaquePointerAbsorber(
      child: AnimatedOpacity(
        opacity: hasActiveState ? 0.92 : 0.68,
        duration: OpennoteTokens.durationMedium,
        child: Semantics(
          button: true,
          label: hasPalmLock
              ? 'Show canvas tools (palm protection active)'
              : 'Show canvas tools',
          excludeSemantics: true,
          onTap: onTap,
          child: Tooltip(
            message: hasPalmLock
                ? 'Show canvas tools · Palm lock active'
                : 'Show canvas tools',
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: borderRadius,
                  boxShadow: OpennoteTokens.floatingShadow(
                    colorScheme.brightness,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: borderRadius,
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                    child: Container(
                      key: const ValueKey('canvas_hud_expand_handle'),
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: OpennoteTokens.elevatedSurface(
                          colorScheme.brightness,
                        ).withValues(alpha: isDark ? 0.76 : 0.84),
                        borderRadius: borderRadius,
                        border: Border.all(
                          color: hasActiveState
                              ? colorScheme.primary.withValues(alpha: 0.62)
                              : OpennoteTokens.hairlineColor(
                                  colorScheme,
                                ).withValues(alpha: 0.80),
                          width: OpennoteTokens.hairlineWidth,
                        ),
                      ),
                      child: Material(
                        type: MaterialType.transparency,
                        borderRadius: borderRadius,
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          borderRadius: borderRadius,
                          splashFactory: isApple
                              ? NoSplash.splashFactory
                              : null,
                          splashColor: isApple ? Colors.transparent : null,
                          highlightColor: colorScheme.primary.withValues(
                            alpha: 0.10,
                          ),
                          onTap: onTap,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Icon(
                                Icons.chevron_right_rounded,
                                size: 22,
                                color: hasActiveState
                                    ? colorScheme.primary
                                    : colorScheme.onSurfaceVariant,
                              ),
                              if (hasActiveState)
                                Positioned(
                                  top: 7,
                                  right: 7,
                                  child: Container(
                                    width: 7,
                                    height: 7,
                                    decoration: BoxDecoration(
                                      color: colorScheme.primary,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RailCollapseButton extends StatelessWidget {
  const _RailCollapseButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isApple =
        theme.platform == TargetPlatform.iOS ||
        theme.platform == TargetPlatform.macOS;
    const borderRadius = BorderRadius.all(Radius.circular(12));

    final collapseLabel = t.editor.actions.close;
    return Semantics(
      button: true,
      label: collapseLabel,
      excludeSemantics: true,
      onTap: onTap,
      child: Tooltip(
        message: collapseLabel,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: SizedBox(
            key: const ValueKey('canvas_hud_collapse_btn'),
            width: 44,
            height: 44,
            child: Material(
              type: MaterialType.transparency,
              borderRadius: borderRadius,
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                borderRadius: borderRadius,
                splashFactory: isApple ? NoSplash.splashFactory : null,
                splashColor: isApple ? Colors.transparent : null,
                highlightColor: colorScheme.primary.withValues(alpha: 0.10),
                onTap: onTap,
                child: Center(
                  child: Icon(
                    Icons.chevron_left_rounded,
                    size: 20,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProtractorIcon extends StatelessWidget {
  const _ProtractorIcon({required this.active, required this.color});

  final bool active;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      key: ValueKey('protractor_icon_$active'),
      size: const Size(20, 20),
      painter: _ProtractorIconPainter(active: active, color: color),
    );
  }
}

class _ProtractorIconPainter extends CustomPainter {
  const _ProtractorIconPainter({required this.active, required this.color});

  final bool active;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.78);
    final radius = size.width * 0.44;
    final rect = Rect.fromCircle(center: center, radius: radius);

    if (active) {
      final fillPaint = Paint()
        ..color = color.withValues(alpha: 0.22)
        ..style = PaintingStyle.fill;
      canvas.drawArc(rect, math.pi, math.pi, true, fillPaint);
    }

    final strokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = active ? 1.8 : 1.5
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, math.pi, math.pi, false, strokePaint);
    canvas.drawLine(
      Offset(center.dx - radius, center.dy),
      Offset(center.dx + radius, center.dy),
      strokePaint,
    );

    for (final deg in const [45, 90, 135]) {
      final rad = math.pi + deg * math.pi / 180;
      final outer =
          center + Offset(math.cos(rad) * radius, math.sin(rad) * radius);
      final inner =
          center +
          Offset(
            math.cos(rad) * (radius - 3.2),
            math.sin(rad) * (radius - 3.2),
          );
      canvas.drawLine(inner, outer, strokePaint);
    }

    if (active) {
      canvas.drawCircle(center, 1.8, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(covariant _ProtractorIconPainter oldDelegate) =>
      oldDelegate.active != active || oldDelegate.color != color;
}

class _FilteredZoomIndicator extends StatefulWidget {
  const _FilteredZoomIndicator({
    required this.transformationController,
    required this.resetZoom,
  });

  final TransformationController transformationController;
  final VoidCallback? resetZoom;

  @override
  State<_FilteredZoomIndicator> createState() => _FilteredZoomIndicatorState();
}

class _FilteredZoomIndicatorState extends State<_FilteredZoomIndicator> {
  late double _scale;
  late String _formattedText;

  @override
  void initState() {
    super.initState();
    _scale = widget.transformationController.value.maxScale2D;
    _formattedText = CanvasZoomIndicator.formatZoomText(_scale);
    widget.transformationController.addListener(_onTransformChanged);
  }

  @override
  void didUpdateWidget(_FilteredZoomIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.transformationController != widget.transformationController) {
      oldWidget.transformationController.removeListener(_onTransformChanged);
      _scale = widget.transformationController.value.maxScale2D;
      _formattedText = CanvasZoomIndicator.formatZoomText(_scale);
      widget.transformationController.addListener(_onTransformChanged);
    }
  }

  @override
  void dispose() {
    widget.transformationController.removeListener(_onTransformChanged);
    super.dispose();
  }

  void _onTransformChanged() {
    final nextScale = widget.transformationController.value.maxScale2D;
    final nextText = CanvasZoomIndicator.formatZoomText(nextScale);
    if (nextText == _formattedText) return;
    setState(() {
      _scale = nextScale;
      _formattedText = nextText;
    });
  }

  @override
  Widget build(BuildContext context) {
    return CanvasZoomIndicator(scale: _scale, resetZoom: widget.resetZoom);
  }
}
