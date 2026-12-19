/// 🤖 Generated wholely or partially with DeepSeek v4 Flash; Claude Code; Google Antigravity
/// 🤖 Modified with Claude Code (Claude Opus 5.5); Gemini 4 Neon (High)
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

/// A Procreate/Freeform-inspired frosted Studio dialog for managing canvas
/// layers (add, remove, reorder, merge down, toggle visibility and lock).
class LayerManager extends StatefulWidget {
  final EditorPage page;
  final VoidCallback onChanged;
  final bool isPro;
  final void Function(String featureId)? onProFeatureRequested;

  const LayerManager({
    super.key,
    required this.page,
    required this.onChanged,
    this.isPro = true,
    this.onProFeatureRequested,
  });

  @override
  State<LayerManager> createState() => _LayerManagerState();
}

class _LayerManagerState extends State<LayerManager> {
  late List<Layer> _layers;
  late int _activeIndex;

  bool get _isAddLayerGated =>
      !widget.isPro &&
      _layers.isNotEmpty &&
      widget.onProFeatureRequested != null;

  @override
  void initState() {
    super.initState();
    _layers = widget.page.layers;
    _activeIndex = widget.page.activeLayerIndex;
  }

  void _commitChanges() {
    widget.page.activeLayerIndex = _activeIndex;
    setState(() {});
    widget.onChanged();
  }

  String _nextUniqueLayerName() {
    final existingNames = _layers.map((layer) => layer.name).toSet();
    var candidate = _layers.length + 1;
    while (existingNames.contains('Layer $candidate')) {
      candidate++;
    }
    return 'Layer $candidate';
  }

  void _addLayer() {
    if (_isAddLayerGated) {
      AppleHaptics.selection();
      widget.onProFeatureRequested!('precision_drafting_layers');
      return;
    }
    AppleHaptics.selection();
    setState(() {
      _layers.add(Layer(name: _nextUniqueLayerName()));
      _activeIndex = _layers.length - 1;
    });
    _commitChanges();
  }

  void _removeLayer(int index) {
    if (_layers.length <= 1) return;
    AppleHaptics.selection();
    setState(() {
      _layers.removeAt(index);
      if (_activeIndex >= _layers.length) {
        _activeIndex = _layers.length - 1;
      }
    });
    _commitChanges();
  }

  void _mergeDown(int index) {
    if (index <= 0) return;
    AppleHaptics.light();
    final upper = _layers[index];
    final lower = _layers[index - 1];
    lower.strokes.addAll(upper.strokes);
    _removeLayer(index);
  }

  void _reorderLayers(int oldIndex, int newIndex) {
    AppleHaptics.selection();
    setState(() {
      final layer = _layers.removeAt(oldIndex);
      _layers.insert(newIndex, layer);
      if (_activeIndex == oldIndex) {
        _activeIndex = newIndex;
      } else if (_activeIndex > oldIndex && _activeIndex <= newIndex) {
        _activeIndex--;
      } else if (_activeIndex < oldIndex && _activeIndex >= newIndex) {
        _activeIndex++;
      }
    });
    _commitChanges();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = colorScheme.brightness == Brightness.dark;
    final isApple =
        theme.platform == TargetPlatform.iOS ||
        theme.platform == TargetPlatform.macOS;
    final viewport = MediaQuery.sizeOf(context);
    final dialogWidth = math.min(420.0, math.max(280.0, viewport.width - 32.0));
    final dialogMaxHeight = math.min(
      560.0,
      math.max(300.0, viewport.height * 0.78),
    );

    return SafeArea(
      child: Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: dialogWidth,
            maxHeight: dialogMaxHeight,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: OpennoteTokens.borderRadiusXl,
              boxShadow: OpennoteTokens.floatingShadow(colorScheme.brightness),
            ),
            child: ClipRRect(
              borderRadius: OpennoteTokens.borderRadiusXl,
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: OpennoteTokens.elevatedSurface(
                      colorScheme.brightness,
                    ).withValues(alpha: isDark ? 0.90 : 0.96),
                    borderRadius: OpennoteTokens.borderRadiusXl,
                    border: Border.fromBorderSide(
                      OpennoteTokens.hairlineBorder(colorScheme, alpha: 0.92),
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 10, bottom: 2),
                        child: Center(
                          child: Container(
                            width: 36,
                            height: 4,
                            decoration: BoxDecoration(
                              color: colorScheme.onSurfaceVariant.withValues(
                                alpha: 0.26,
                              ),
                              borderRadius: OpennoteTokens.borderRadiusPill,
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 6, 12, 12),
                        child: Row(
                          children: [
                            Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: colorScheme.primary.withValues(
                                  alpha: isDark ? 0.20 : 0.10,
                                ),
                                borderRadius: OpennoteTokens.borderRadiusSm,
                              ),
                              child: Icon(
                                Icons.layers_rounded,
                                size: 19,
                                color: colorScheme.primary,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    t.editor.layers.title,
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(
                                          fontWeight: FontWeight.w600,
                                          letterSpacing: -0.2,
                                        ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    t.editor.layers.titleWithCount(
                                      n: _layers.length,
                                    ),
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            if (_isAddLayerGated)
                              const Padding(
                                padding: EdgeInsets.only(right: 4),
                                child: ProBadge(
                                  size: ProBadgeSize.compact,
                                  showIcon: true,
                                ),
                              ),
                            IconButton(
                              icon: const Icon(Icons.add),
                              tooltip: t.editor.layers.add,
                              style: IconButton.styleFrom(
                                backgroundColor: colorScheme.primary.withValues(
                                  alpha: isDark ? 0.20 : 0.10,
                                ),
                                foregroundColor: colorScheme.primary,
                                splashFactory: isApple
                                    ? NoSplash.splashFactory
                                    : null,
                                minimumSize: const Size(40, 40),
                              ),
                              onPressed: _addLayer,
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
                        child: _layers.isEmpty
                            ? Padding(
                                padding: const EdgeInsets.all(28),
                                child: Center(
                                  child: Text(
                                    t.editor.layers.none,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              )
                            : ReorderableListView.builder(
                                shrinkWrap: true,
                                buildDefaultDragHandles: false,
                                padding: const EdgeInsets.fromLTRB(
                                  12,
                                  10,
                                  12,
                                  10,
                                ),
                                itemCount: _layers.length,
                                onReorderItem: _reorderLayers,
                                proxyDecorator: (child, index, animation) {
                                  return Material(
                                    color: Colors.transparent,
                                    elevation: 8,
                                    shadowColor: Colors.black.withValues(
                                      alpha: 0.24,
                                    ),
                                    borderRadius: OpennoteTokens.borderRadiusMd,
                                    child: child,
                                  );
                                },
                                itemBuilder: (context, index) {
                                  final layer = _layers[index];
                                  final isActive = index == _activeIndex;
                                  return Padding(
                                    key: ObjectKey(layer),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 3,
                                    ),
                                    child: _LayerStudioTile(
                                      index: index,
                                      layer: layer,
                                      isActive: isActive,
                                      canReorder: _layers.length > 1,
                                      canMergeDown: index > 0,
                                      canDelete: _layers.length > 1,
                                      isApple: isApple,
                                      onSelect: () {
                                        AppleHaptics.selection();
                                        _activeIndex = index;
                                        _commitChanges();
                                      },
                                      onToggleVisibility: () {
                                        AppleHaptics.selection();
                                        layer.visible = !layer.visible;
                                        _commitChanges();
                                      },
                                      onToggleLock: () {
                                        AppleHaptics.selection();
                                        layer.locked = !layer.locked;
                                        _commitChanges();
                                      },
                                      onMergeDown: () => _mergeDown(index),
                                      onDelete: () => _removeLayer(index),
                                    ),
                                  );
                                },
                              ),
                      ),
                      if (_isAddLayerGated)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
                          child: _ProLayersGuidanceBanner(
                            isApple: isApple,
                            onTap: () {
                              AppleHaptics.selection();
                              widget.onProFeatureRequested!(
                                'precision_drafting_layers',
                              );
                            },
                          ),
                        ),
                      Divider(
                        height: 1,
                        thickness: OpennoteTokens.hairlineWidth,
                        color: OpennoteTokens.hairlineColor(colorScheme),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            FilledButton.tonal(
                              style: FilledButton.styleFrom(
                                splashFactory: isApple
                                    ? NoSplash.splashFactory
                                    : null,
                                shape: const RoundedRectangleBorder(
                                  borderRadius: OpennoteTokens.borderRadiusPill,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 10,
                                ),
                              ),
                              onPressed: () {
                                AppleHaptics.selection();
                                Navigator.pop(context);
                              },
                              child: Text(
                                MaterialLocalizations.of(context).okButtonLabel,
                              ),
                            ),
                          ],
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

class _LayerStudioTile extends StatelessWidget {
  const _LayerStudioTile({
    required this.index,
    required this.layer,
    required this.isActive,
    required this.canReorder,
    required this.canMergeDown,
    required this.canDelete,
    required this.isApple,
    required this.onSelect,
    required this.onToggleVisibility,
    required this.onToggleLock,
    required this.onMergeDown,
    required this.onDelete,
  });

  final int index;
  final Layer layer;
  final bool isActive;
  final bool canReorder;
  final bool canMergeDown;
  final bool canDelete;
  final bool isApple;
  final VoidCallback onSelect;
  final VoidCallback onToggleVisibility;
  final VoidCallback onToggleLock;
  final VoidCallback onMergeDown;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = colorScheme.brightness == Brightness.dark;
    final contentOpacity = layer.visible ? 1.0 : 0.50;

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
              ).withValues(alpha: isDark ? 0.65 : 0.80),
        borderRadius: OpennoteTokens.borderRadiusMd,
        border: Border.all(
          color: isActive
              ? colorScheme.primary.withValues(alpha: isDark ? 0.85 : 0.75)
              : OpennoteTokens.hairlineColor(
                  colorScheme,
                ).withValues(alpha: 0.7),
          width: isActive ? 1.5 : OpennoteTokens.hairlineWidth,
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: OpennoteTokens.borderRadiusMd,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          borderRadius: OpennoteTokens.borderRadiusMd,
          splashFactory: isApple ? NoSplash.splashFactory : null,
          splashColor: isApple ? Colors.transparent : null,
          highlightColor: colorScheme.primary.withValues(alpha: 0.08),
          onTap: onSelect,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(
              children: [
                if (canReorder) ...[
                  ReorderableDragStartListener(
                    index: index,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: Icon(
                        Icons.drag_indicator_rounded,
                        size: 18,
                        color: colorScheme.onSurfaceVariant.withValues(
                          alpha: 0.55,
                        ),
                      ),
                    ),
                  ),
                ],
                AnimatedContainer(
                  duration: OpennoteTokens.durationFast,
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isActive
                        ? colorScheme.primary
                        : colorScheme.onSurfaceVariant.withValues(alpha: 0.25),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Opacity(
                    opacity: contentOpacity,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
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
                            ),
                            if (isActive) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 1,
                                ),
                                decoration: BoxDecoration(
                                  color: colorScheme.primary.withValues(
                                    alpha: isDark ? 0.25 : 0.14,
                                  ),
                                  borderRadius: OpennoteTokens.borderRadiusPill,
                                ),
                                child: Text(
                                  'Active',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: colorScheme.primary,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 1),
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
                    size: 19,
                    color: layer.visible
                        ? colorScheme.onSurfaceVariant
                        : colorScheme.outline,
                  ),
                  tooltip: layer.visible
                      ? t.editor.layers.hide
                      : t.editor.layers.show,
                  style: IconButton.styleFrom(
                    splashFactory: isApple ? NoSplash.splashFactory : null,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 36,
                    minHeight: 36,
                  ),
                  onPressed: onToggleVisibility,
                ),
                IconButton(
                  icon: Icon(
                    layer.locked ? Icons.lock : Icons.lock_open,
                    size: 19,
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
                if (canMergeDown)
                  IconButton(
                    icon: Icon(
                      Icons.merge_type,
                      size: 18,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    tooltip: t.editor.layers.mergeDown,
                    style: IconButton.styleFrom(
                      splashFactory: isApple ? NoSplash.splashFactory : null,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 34,
                      minHeight: 36,
                    ),
                    onPressed: onMergeDown,
                  ),
                IconButton(
                  icon: Icon(
                    Icons.delete_outline,
                    size: 18,
                    color: canDelete
                        ? colorScheme.error.withValues(alpha: 0.85)
                        : colorScheme.outline.withValues(alpha: 0.30),
                  ),
                  tooltip: t.editor.layers.delete,
                  style: IconButton.styleFrom(
                    splashFactory: isApple ? NoSplash.splashFactory : null,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 34,
                    minHeight: 36,
                  ),
                  onPressed: canDelete ? onDelete : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProLayersGuidanceBanner extends StatelessWidget {
  const _ProLayersGuidanceBanner({required this.isApple, required this.onTap});

  final bool isApple;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final proAccent = OpennoteTokens.proAccentFor(colorScheme.brightness);
    final proContainer = OpennoteTokens.proContainerFor(colorScheme.brightness);

    return Material(
      color: proContainer.withValues(alpha: 0.68),
      borderRadius: OpennoteTokens.borderRadiusMd,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        borderRadius: OpennoteTokens.borderRadiusMd,
        splashFactory: isApple ? NoSplash.splashFactory : null,
        splashColor: isApple ? Colors.transparent : null,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: OpennoteTokens.borderRadiusMd,
            border: Border.all(
              color: proAccent.withValues(alpha: 0.32),
              width: OpennoteTokens.hairlineWidth,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: proAccent.withValues(alpha: 0.16),
                  borderRadius: OpennoteTokens.borderRadiusXs,
                ),
                child: Icon(
                  Icons.auto_awesome_rounded,
                  size: 16,
                  color: proAccent,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Unlimited Drafting Layers',
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      'Separate ink, diagrams, and tracing guides with Pro Studio.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 11.5,
                        color: colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Icon(Icons.chevron_right_rounded, size: 18, color: proAccent),
            ],
          ),
        ),
      ),
    );
  }
}
