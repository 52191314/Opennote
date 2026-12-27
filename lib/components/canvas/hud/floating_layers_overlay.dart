/// Modified with GPT-6 Codex.
/// 🤖 Generated wholely or partially with Claude Code; Google Antigravity
/// 🤖 Modified with Claude Code (Claude Opus 5.5)
/// 🤖 Modified with Claude Opus / Google Antigravity
library;

import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:saber/components/design_system/opennote_tokens.dart';
import 'package:saber/components/monetization/pro_badge.dart';
import 'package:saber/data/editor/page.dart';
import 'package:saber/data/haptics/apple_haptics.dart';
import 'package:saber/i18n/strings.g.dart';

/// A Procreate/Freeform-inspired floating frosted-glass HUD widget providing
/// calm, non-intrusive access to canvas layers.
///
/// Features:
/// - Whisper-quiet frosted pill badge indicating active layer, count, and lock.
/// - Calm frosted popover with drag-to-reorder handles, crisp active-layer
///   highlight, visibility/lock toggles, confirmed deletion for non-empty
///   layers, unique "+ Add Layer" creation, and optional Pro Studio guidance.
/// - Full [readOnly] mode that disables/hides mutating layer controls.
class FloatingLayersOverlay extends StatefulWidget {
  final EditorPage? page;
  final VoidCallback onChanged;
  final bool readOnly;

  /// Whether the user has unlocked unlimited drafting layers with Opennote Pro.
  final bool isPro;

  /// Optional callback invoked when a free user taps a Pro-gated layer action.
  final void Function(String featureId)? onProFeatureRequested;

  const FloatingLayersOverlay({
    super.key,
    required this.page,
    required this.onChanged,
    this.readOnly = false,
    this.isPro = true,
    this.onProFeatureRequested,
  });

  @override
  State<FloatingLayersOverlay> createState() => _FloatingLayersOverlayState();
}

class _FloatingLayersOverlayState extends State<FloatingLayersOverlay> {
  var _expanded = false;

  bool get _isAddLayerGated {
    final page = widget.page;
    return !widget.isPro &&
        page != null &&
        page.layers.isNotEmpty &&
        widget.onProFeatureRequested != null;
  }

  String _nextUniqueLayerName(List<Layer> layers) {
    final existingNames = layers.map((layer) => layer.name).toSet();
    var candidate = layers.length + 1;
    while (existingNames.contains('Layer $candidate')) {
      candidate++;
    }
    return 'Layer $candidate';
  }

  void _addLayer() {
    final page = widget.page;
    if (widget.readOnly || page == null) return;
    if (_isAddLayerGated) {
      AppleHaptics.selection();
      widget.onProFeatureRequested!('precision_drafting_layers');
      return;
    }
    AppleHaptics.selection();
    setState(() {
      page.layers.add(Layer(name: _nextUniqueLayerName(page.layers)));
      page.activeLayerIndex = page.layers.length - 1;
    });
    widget.onChanged();
  }

  void _reorderLayers(int oldIndex, int newIndex) {
    final page = widget.page;
    if (widget.readOnly || page == null) return;
    AppleHaptics.selection();
    setState(() {
      final layer = page.layers.removeAt(oldIndex);
      page.layers.insert(newIndex, layer);
      if (page.activeLayerIndex == oldIndex) {
        page.activeLayerIndex = newIndex;
      } else if (page.activeLayerIndex > oldIndex &&
          page.activeLayerIndex <= newIndex) {
        page.activeLayerIndex -= 1;
      } else if (page.activeLayerIndex < oldIndex &&
          page.activeLayerIndex >= newIndex) {
        page.activeLayerIndex += 1;
      }
    });
    widget.onChanged();
  }

  Future<void> _confirmAndRemoveLayer(int index) async {
    final page = widget.page;
    if (widget.readOnly || page == null || page.layers.length <= 1) return;
    if (index < 0 || index >= page.layers.length) return;

    final layer = page.layers[index];
    if (layer.strokes.isNotEmpty) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) {
          final dialogScheme = Theme.of(dialogContext).colorScheme;
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: OpennoteTokens.borderRadiusLg,
              side: OpennoteTokens.hairlineBorder(dialogScheme),
            ),
            title: Text(t.editor.layers.delete),
            content: Text(
              'Delete "${layer.name}" (${t.editor.layers.strokeCount(n: layer.strokes.length)})?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: Text(t.common.cancel),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: dialogScheme.error,
                  foregroundColor: dialogScheme.onError,
                ),
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: Text(t.editor.actions.delete),
              ),
            ],
          );
        },
      );
      if (confirmed != true || !mounted) return;
    }

    _removeLayer(index);
  }

  void _removeLayer(int index) {
    final page = widget.page;
    if (widget.readOnly || page == null || page.layers.length <= 1) return;
    if (index < 0 || index >= page.layers.length) return;
    AppleHaptics.selection();
    setState(() {
      page.layers.removeAt(index);
      if (page.activeLayerIndex >= page.layers.length) {
        page.activeLayerIndex = page.layers.length - 1;
      }
    });
    widget.onChanged();
  }

  void _toggleVisibility(int index) {
    final page = widget.page;
    if (widget.readOnly || page == null) return;
    AppleHaptics.selection();
    setState(() {
      page.layers[index].visible = !page.layers[index].visible;
    });
    widget.onChanged();
  }

  void _toggleLock(int index) {
    final page = widget.page;
    if (widget.readOnly || page == null) return;
    AppleHaptics.selection();
    setState(() {
      page.layers[index].locked = !page.layers[index].locked;
    });
    widget.onChanged();
  }

  void _selectActiveLayer(int index) {
    final page = widget.page;
    if (widget.readOnly || page == null) return;
    AppleHaptics.selection();
    setState(() {
      page.activeLayerIndex = index;
    });
    widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final page = widget.page;
    if (page == null) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = colorScheme.brightness == Brightness.dark;
    final isApple =
        theme.platform == TargetPlatform.iOS ||
        theme.platform == TargetPlatform.macOS;
    final activeLayer = page.activeLayer;

    if (!_expanded) {
      return _buildCollapsedPill(
        theme: theme,
        colorScheme: colorScheme,
        isDark: isDark,
        isApple: isApple,
        page: page,
        activeLayer: activeLayer,
      );
    }

    return _buildExpandedPopover(
      context: context,
      theme: theme,
      colorScheme: colorScheme,
      isDark: isDark,
      isApple: isApple,
      page: page,
    );
  }

  Widget _buildCollapsedPill({
    required ThemeData theme,
    required ColorScheme colorScheme,
    required bool isDark,
    required bool isApple,
    required EditorPage page,
    required Layer activeLayer,
  }) {
    return Listener(
      behavior: HitTestBehavior.opaque,
      child: Semantics(
        button: true,
        label: '${t.editor.layers.title}: ${activeLayer.name}',
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: OpennoteTokens.borderRadiusPill,
            boxShadow: OpennoteTokens.floatingShadow(colorScheme.brightness),
          ),
          child: ClipRRect(
            borderRadius: OpennoteTokens.borderRadiusPill,
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
              child: Material(
                color: Colors.transparent,
                borderRadius: OpennoteTokens.borderRadiusPill,
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  borderRadius: OpennoteTokens.borderRadiusPill,
                  splashFactory: isApple ? NoSplash.splashFactory : null,
                  splashColor: isApple ? Colors.transparent : null,
                  highlightColor: colorScheme.primary.withValues(alpha: 0.10),
                  onTap: () {
                    AppleHaptics.selection();
                    setState(() => _expanded = true);
                  },
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 44),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: OpennoteTokens.elevatedSurface(
                        colorScheme.brightness,
                      ).withValues(alpha: isDark ? 0.80 : 0.88),
                      borderRadius: OpennoteTokens.borderRadiusPill,
                      border: Border.all(
                        color: activeLayer.locked
                            ? colorScheme.error.withValues(alpha: 0.55)
                            : OpennoteTokens.hairlineColor(
                                colorScheme,
                              ).withValues(alpha: 0.88),
                        width: OpennoteTokens.hairlineWidth,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.layers_outlined,
                          size: 16,
                          color: colorScheme.primary,
                        ),
                        const SizedBox(width: 7),
                        Text(
                          activeLayer.name,
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.1,
                            color: colorScheme.onSurface,
                          ),
                        ),
                        if (page.layers.length > 1) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: colorScheme.primary.withValues(
                                alpha: isDark ? 0.22 : 0.10,
                              ),
                              borderRadius: OpennoteTokens.borderRadiusPill,
                            ),
                            child: Text(
                              '${page.layers.length}',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: colorScheme.primary,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                        ],
                        if (activeLayer.locked) ...[
                          const SizedBox(width: 5),
                          Icon(Icons.lock, size: 13, color: colorScheme.error),
                        ],
                        const SizedBox(width: 4),
                        Icon(
                          Icons.unfold_more_rounded,
                          size: 15,
                          color: colorScheme.onSurfaceVariant.withValues(
                            alpha: 0.72,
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
    );
  }

  Widget _buildExpandedPopover({
    required BuildContext context,
    required ThemeData theme,
    required ColorScheme colorScheme,
    required bool isDark,
    required bool isApple,
    required EditorPage page,
  }) {
    final viewportSize = MediaQuery.sizeOf(context);
    final panelWidth = math.min(
      316.0,
      math.max(236.0, viewportSize.width - 32),
    );
    final panelMaxHeight = math.min(
      380.0,
      math.max(180.0, viewportSize.height * 0.54),
    );
    final canReorder = !widget.readOnly && page.layers.length > 1;

    return Listener(
      behavior: HitTestBehavior.opaque,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {},
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: OpennoteTokens.borderRadiusLg,
            boxShadow: OpennoteTokens.floatingShadow(colorScheme.brightness),
          ),
          child: ClipRRect(
            borderRadius: OpennoteTokens.borderRadiusLg,
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
              child: Material(
                color: Colors.transparent,
                child: Container(
                  width: panelWidth,
                  constraints: BoxConstraints(maxHeight: panelMaxHeight),
                  decoration: BoxDecoration(
                    color: OpennoteTokens.elevatedSurface(
                      colorScheme.brightness,
                    ).withValues(alpha: isDark ? 0.88 : 0.94),
                    borderRadius: OpennoteTokens.borderRadiusLg,
                    border: Border.fromBorderSide(
                      OpennoteTokens.hairlineBorder(colorScheme, alpha: 0.90),
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 8, bottom: 2),
                        child: Center(
                          child: Container(
                            width: 34,
                            height: 4,
                            decoration: BoxDecoration(
                              color: colorScheme.onSurfaceVariant.withValues(
                                alpha: 0.24,
                              ),
                              borderRadius: OpennoteTokens.borderRadiusPill,
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(
                          left: 14,
                          right: 6,
                          top: 2,
                          bottom: 6,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 26,
                              height: 26,
                              decoration: BoxDecoration(
                                color: colorScheme.primary.withValues(
                                  alpha: isDark ? 0.20 : 0.10,
                                ),
                                borderRadius: OpennoteTokens.borderRadiusXs,
                              ),
                              child: Icon(
                                Icons.layers_rounded,
                                size: 15,
                                color: colorScheme.primary,
                              ),
                            ),
                            const SizedBox(width: 9),
                            Expanded(
                              child: Text(
                                t.editor.layers.titleWithCount(
                                  n: page.layers.length,
                                ),
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: -0.2,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (!widget.readOnly) ...[
                              if (_isAddLayerGated)
                                const Padding(
                                  padding: EdgeInsets.only(right: 2),
                                  child: ProBadge(size: ProBadgeSize.compact),
                                ),
                              IconButton(
                                icon: const Icon(Icons.add_rounded, size: 20),
                                tooltip: t.editor.layers.add,
                                style: IconButton.styleFrom(
                                  splashFactory: isApple
                                      ? NoSplash.splashFactory
                                      : null,
                                ),
                                constraints: const BoxConstraints(
                                  minWidth: 40,
                                  minHeight: 40,
                                ),
                                onPressed: _addLayer,
                              ),
                            ],
                            IconButton(
                              icon: const Icon(Icons.close_rounded, size: 19),
                              tooltip: t.editor.actions.close,
                              style: IconButton.styleFrom(
                                splashFactory: isApple
                                    ? NoSplash.splashFactory
                                    : null,
                              ),
                              constraints: const BoxConstraints(
                                minWidth: 40,
                                minHeight: 40,
                              ),
                              onPressed: () {
                                AppleHaptics.selection();
                                setState(() => _expanded = false);
                              },
                            ),
                          ],
                        ),
                      ),
                      Divider(
                        height: 1,
                        thickness: OpennoteTokens.hairlineWidth,
                        color: OpennoteTokens.hairlineColor(colorScheme),
                      ),
                      Flexible(
                        child: ReorderableListView.builder(
                          shrinkWrap: true,
                          buildDefaultDragHandles: false,
                          padding: const EdgeInsets.symmetric(
                            vertical: 6,
                            horizontal: 8,
                          ),
                          itemCount: page.layers.length,
                          onReorderItem: _reorderLayers,
                          proxyDecorator: (child, index, animation) {
                            return Material(
                              color: Colors.transparent,
                              elevation: 6,
                              shadowColor: Colors.black.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(12),
                              child: child,
                            );
                          },
                          itemBuilder: (context, index) {
                            final layer = page.layers[index];
                            final isActive = index == page.activeLayerIndex;
                            final canDelete =
                                !widget.readOnly && page.layers.length > 1;

                            return Padding(
                              key: ObjectKey(layer),
                              padding: const EdgeInsets.symmetric(vertical: 2),
                              child: _FloatingLayerRow(
                                index: index,
                                layer: layer,
                                isActive: isActive,
                                readOnly: widget.readOnly,
                                canDelete: canDelete,
                                canReorder: canReorder,
                                isApple: isApple,
                                onSelect: () => _selectActiveLayer(index),
                                onToggleVisibility: () =>
                                    _toggleVisibility(index),
                                onToggleLock: () => _toggleLock(index),
                                onDelete: () => _confirmAndRemoveLayer(index),
                              ),
                            );
                          },
                        ),
                      ),
                      if (_isAddLayerGated)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(10, 2, 10, 10),
                          child: _StudioLayersProHint(
                            isApple: isApple,
                            onTap: () {
                              AppleHaptics.selection();
                              widget.onProFeatureRequested!(
                                'precision_drafting_layers',
                              );
                            },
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
    );
  }
}

class _FloatingLayerRow extends StatelessWidget {
  const _FloatingLayerRow({
    required this.index,
    required this.layer,
    required this.isActive,
    required this.readOnly,
    required this.canDelete,
    required this.canReorder,
    required this.isApple,
    required this.onSelect,
    required this.onToggleVisibility,
    required this.onToggleLock,
    required this.onDelete,
  });

  final int index;
  final Layer layer;
  final bool isActive;
  final bool readOnly;
  final bool canDelete;
  final bool canReorder;
  final bool isApple;
  final VoidCallback onSelect;
  final VoidCallback onToggleVisibility;
  final VoidCallback onToggleLock;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = colorScheme.brightness == Brightness.dark;
    final contentOpacity = layer.visible ? 1.0 : 0.52;

    return AnimatedContainer(
      duration: OpennoteTokens.durationFast,
      curve: OpennoteTokens.curveStandard,
      decoration: BoxDecoration(
        color: isActive
            ? colorScheme.primaryContainer.withValues(
                alpha: isDark ? 0.56 : 0.72,
              )
            : OpennoteTokens.subtleSurface(
                colorScheme.brightness,
              ).withValues(alpha: isDark ? 0.55 : 0.70),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isActive
              ? colorScheme.primary.withValues(alpha: isDark ? 0.85 : 0.75)
              : OpennoteTokens.hairlineColor(
                  colorScheme,
                ).withValues(alpha: 0.6),
          width: isActive ? 1.5 : OpennoteTokens.hairlineWidth,
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          splashFactory: isApple ? NoSplash.splashFactory : null,
          splashColor: isApple ? Colors.transparent : null,
          highlightColor: colorScheme.primary.withValues(alpha: 0.08),
          onTap: readOnly ? null : onSelect,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            child: Row(
              children: [
                if (canReorder) ...[
                  ReorderableDragStartListener(
                    index: index,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 4),
                      child: Icon(
                        Icons.drag_indicator_rounded,
                        size: 16,
                        color: colorScheme.onSurfaceVariant.withValues(
                          alpha: 0.55,
                        ),
                      ),
                    ),
                  ),
                ],
                AnimatedContainer(
                  duration: OpennoteTokens.durationFast,
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isActive
                        ? colorScheme.primary
                        : colorScheme.onSurfaceVariant.withValues(alpha: 0.25),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Opacity(
                    opacity: contentOpacity,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          layer.name,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: isActive
                                ? FontWeight.w600
                                : FontWeight.w500,
                            letterSpacing: -0.1,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          t.editor.layers.strokeCount(n: layer.strokes.length),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(
                    layer.visible ? Icons.visibility : Icons.visibility_off,
                    size: 18,
                    color: layer.visible
                        ? colorScheme.onSurfaceVariant
                        : colorScheme.outline,
                  ),
                  tooltip: readOnly
                      ? null
                      : (layer.visible
                            ? t.editor.layers.hide
                            : t.editor.layers.show),
                  style: IconButton.styleFrom(
                    splashFactory: isApple ? NoSplash.splashFactory : null,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 36,
                    minHeight: 36,
                  ),
                  onPressed: readOnly ? null : onToggleVisibility,
                ),
                if (!readOnly) ...[
                  IconButton(
                    icon: Icon(
                      layer.locked ? Icons.lock : Icons.lock_open,
                      size: 18,
                      color: layer.locked
                          ? colorScheme.error
                          : colorScheme.onSurfaceVariant,
                    ),
                    tooltip: layer.locked
                        ? t.editor.layers.unlock
                        : t.editor.layers.lock,
                    style: IconButton.styleFrom(
                      splashFactory: isApple ? NoSplash.splashFactory : null,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 36,
                      minHeight: 36,
                    ),
                    onPressed: onToggleLock,
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.delete_outline,
                      size: 18,
                      color: canDelete
                          ? colorScheme.error.withValues(alpha: 0.85)
                          : colorScheme.outline.withValues(alpha: 0.30),
                    ),
                    tooltip: canDelete ? t.editor.layers.delete : null,
                    style: IconButton.styleFrom(
                      splashFactory: isApple ? NoSplash.splashFactory : null,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 36,
                      minHeight: 36,
                    ),
                    onPressed: canDelete ? onDelete : null,
                  ),
                ] else if (layer.locked)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Icon(Icons.lock, size: 16, color: colorScheme.error),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StudioLayersProHint extends StatelessWidget {
  const _StudioLayersProHint({required this.isApple, required this.onTap});

  final bool isApple;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final proAccent = OpennoteTokens.proAccentFor(colorScheme.brightness);
    final proBg = OpennoteTokens.proContainerFor(colorScheme.brightness);

    return Material(
      color: proBg.withValues(alpha: 0.72),
      borderRadius: OpennoteTokens.borderRadiusSm,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        splashFactory: isApple ? NoSplash.splashFactory : null,
        splashColor: isApple ? Colors.transparent : null,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: OpennoteTokens.borderRadiusSm,
            border: Border.all(
              color: proAccent.withValues(alpha: 0.28),
              width: OpennoteTokens.hairlineWidth,
            ),
          ),
          child: Row(
            children: [
              Icon(Icons.auto_awesome_rounded, size: 14, color: proAccent),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  'Unlock multi-layer studio with Pro',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onSurface,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(Icons.chevron_right_rounded, size: 16, color: proAccent),
            ],
          ),
        ),
      ),
    );
  }
}
