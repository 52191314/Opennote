/// 🤖 Generated wholely or partially with Claude Code; Google Antigravity
/// 🤖 Modified with Claude Code (Claude Opus 5.5)
/// 🤖 Generated wholely or partially with Gemini 4 Neon (Medium); Google Antigravity
/// 🤖 Modified with Gemini 4 Neon (High); Google Antigravity
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:saber/i18n/strings.g.dart';

/// Floating callout action pill appearing directly above/below a lasso selection
/// providing quick in-context actions:
/// (Cut, Copy, Delete, Resize, Color, Screenshot, Element, Arrange, Smoothen, Crop).
class LassoCalloutMenu extends StatefulWidget {
  final VoidCallback onCut;
  final VoidCallback onCopy;
  final VoidCallback onDuplicate;
  final VoidCallback onDelete;
  final void Function(Color color) onSetColor;
  final Color? currentColor;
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
  final double currentScale;

  /// Optional maximum width constraint in logical screen pixels.
  ///
  /// When omitted, defaults to the window width minus horizontal margin.
  final double? maxWidth;

  /// Minimum and maximum bounds for counter-scaling when rendered inside a
  /// transformed canvas subtree.
  static const minCounterScale = 0.05;
  static const maxCounterScale = 50.0;

  /// Returns the counter-scale factor that neutralizes a parent canvas zoom of
  /// [currentScale] so the callout maintains its native logical screen size.
  static double counterScaleFor(double currentScale) {
    if (!currentScale.isFinite || currentScale <= 0) return 1.0;
    return (1.0 / currentScale).clamp(minCounterScale, maxCounterScale);
  }

  const LassoCalloutMenu({
    super.key,
    required this.onCut,
    required this.onCopy,
    required this.onDuplicate,
    required this.onDelete,
    required this.onSetColor,
    this.currentColor,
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
    this.currentScale = 1.0,
    this.maxWidth,
  });

  @override
  State<LassoCalloutMenu> createState() => _LassoCalloutMenuState();
}

class _LassoCalloutMenuState extends State<LassoCalloutMenu> {
  var _showColorPicker = false;
  var _showArrangeMenu = false;
  final _scrollController = ScrollController();
  var _canScrollLeft = false;
  var _canScrollRight = false;

  static const _quickColors = [
    Color(0xFF000000), // Black
    Color(0xFF1976D2), // Blue
    Color(0xFFD32F2F), // Red
    Color(0xFF388E3C), // Green
    Color(0xFFFBC02D), // Yellow
    Color(0xFF7B1FA2), // Purple
    Color(0xFFF57C00), // Orange
  ];

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_updateScrollButtons);
    WidgetsBinding.instance.addPostFrameCallback((_) => _updateScrollButtons());
  }

  @override
  void didUpdateWidget(covariant LassoCalloutMenu oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.cropPossible != widget.cropPossible ||
        oldWidget.isResizeActive != widget.isResizeActive ||
        oldWidget.onToggleResize != widget.onToggleResize ||
        oldWidget.onReduceTextSize != widget.onReduceTextSize ||
        oldWidget.onEnlargeTextSize != widget.onEnlargeTextSize ||
        oldWidget.maxWidth != widget.maxWidth) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _updateScrollButtons(),
      );
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_updateScrollButtons);
    _scrollController.dispose();
    super.dispose();
  }

  void _updateScrollButtons() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    final canLeft = position.pixels > 2.0;
    final canRight = position.pixels < position.maxScrollExtent - 2.0;
    if (canLeft != _canScrollLeft || canRight != _canScrollRight) {
      if (mounted) {
        setState(() {
          _canScrollLeft = canLeft;
          _canScrollRight = canRight;
        });
      }
    }
  }

  void _scroll(double delta) {
    if (!_scrollController.hasClients) return;
    final target = (_scrollController.offset + delta).clamp(
      0.0,
      _scrollController.position.maxScrollExtent,
    );
    _scrollController.animateTo(
      target,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final divider = Container(
      width: 1,
      height: 16,
      margin: const EdgeInsets.symmetric(horizontal: 1),
      color: colorScheme.outlineVariant.withValues(alpha: 0.35),
    );

    final scaleMultiplier = LassoCalloutMenu.counterScaleFor(
      widget.currentScale,
    );

    final screenWidth = MediaQuery.sizeOf(context).width;
    final availableWidth = widget.maxWidth ?? (screenWidth - 32.0);
    final maxPillWidth = math.max(0.0, availableWidth);

    final pill = Material(
      elevation: 6,
      shadowColor: Colors.black.withValues(alpha: 0.35),
      color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.96),
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: Container(
        constraints: BoxConstraints(maxWidth: maxPillWidth),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: colorScheme.outlineVariant.withValues(alpha: 0.5),
            width: 0.75,
          ),
        ),
        child: AnimatedSize(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeInOut,
          child: _buildBody(colorScheme, divider),
        ),
      ),
    );

    if ((scaleMultiplier - 1.0).abs() < 1e-6) return pill;

    return Transform.scale(
      scale: scaleMultiplier,
      alignment: Alignment.center,
      child: pill,
    );
  }

  Widget _buildBody(ColorScheme colorScheme, Widget divider) {
    if (_showColorPicker) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => setState(() => _showColorPicker = false),
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Icon(
                Icons.arrow_back_rounded,
                size: 16,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          divider,
          const SizedBox(width: 4),
          for (final color in _quickColors)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: InkResponse(
                radius: 14,
                onTap: () {
                  HapticFeedback.selectionClick();
                  widget.onSetColor(color);
                },
                child: Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.9),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.2),
                        blurRadius: 2,
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      );
    }

    if (_showArrangeMenu) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => setState(() => _showArrangeMenu = false),
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Icon(
                Icons.arrow_back_rounded,
                size: 16,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          divider,
          if (widget.onBringToFront != null) ...[
            _CalloutButton(
              icon: Icons.flip_to_front_rounded,
              label: t.editor.lasso.front,
              onTap: () {
                widget.onBringToFront?.call();
                setState(() => _showArrangeMenu = false);
              },
            ),
          ],
          if (widget.onSendToBack != null) ...[
            divider,
            _CalloutButton(
              icon: Icons.flip_to_back_rounded,
              label: t.editor.lasso.back,
              onTap: () {
                widget.onSendToBack?.call();
                setState(() => _showArrangeMenu = false);
              },
            ),
          ],
        ],
      );
    }

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        _updateScrollButtons();
        return false;
      },
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_canScrollLeft)
            InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => _scroll(-180),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
                child: Icon(
                  Icons.chevron_left_rounded,
                  size: 20,
                  color: colorScheme.primary,
                ),
              ),
            ),
          Flexible(
            child: SingleChildScrollView(
              controller: _scrollController,
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _CalloutButton(
                    icon: Icons.content_cut_rounded,
                    label: t.editor.actions.cut,
                    onTap: widget.onCut,
                  ),
                  divider,
                  _CalloutButton(
                    icon: Icons.copy_rounded,
                    label: t.editor.actions.copy,
                    onTap: widget.onCopy,
                  ),
                  divider,
                  _CalloutButton(
                    icon: Icons.delete_outline_rounded,
                    label: t.editor.actions.delete,
                    isDestructive: true,
                    onTap: widget.onDelete,
                  ),
                  if (widget.onToggleResize != null) ...[
                    divider,
                    _CalloutButton(
                      icon: Icons.open_in_full_rounded,
                      label: widget.isResizeActive
                          ? t.common.done
                          : t.editor.lasso.resize,
                      isActive: widget.isResizeActive,
                      onTap: widget.onToggleResize,
                    ),
                  ],
                  if (widget.onReduceTextSize != null) ...[
                    divider,
                    _CalloutButton(
                      icon: Icons.text_decrease_rounded,
                      label: t.editor.lasso.reduceSize,
                      onTap: widget.onReduceTextSize,
                    ),
                  ],
                  if (widget.onEnlargeTextSize != null) ...[
                    divider,
                    _CalloutButton(
                      icon: Icons.text_increase_rounded,
                      label: t.editor.lasso.enlargeSize,
                      onTap: widget.onEnlargeTextSize,
                    ),
                  ],
                  divider,
                  _CalloutButton(
                    icon: Icons.palette_outlined,
                    label: t.editor.lasso.color,
                    onTap: () => setState(() => _showColorPicker = true),
                  ),
                  if (widget.onTakeScreenshot != null) ...[
                    divider,
                    _CalloutButton(
                      icon: Icons.crop_free_rounded,
                      label: t.editor.lasso.screenshot,
                      onTap: widget.onTakeScreenshot,
                    ),
                  ],
                  if (widget.onAddToElements != null) ...[
                    divider,
                    _CalloutButton(
                      icon: Icons.bookmark_add_outlined,
                      label: t.editor.lasso.element,
                      onTap: widget.onAddToElements,
                    ),
                  ],
                  if (widget.onBringToFront != null ||
                      widget.onSendToBack != null) ...[
                    divider,
                    _CalloutButton(
                      icon: Icons.layers_outlined,
                      label: t.editor.lasso.arrange,
                      onTap: () => setState(() => _showArrangeMenu = true),
                    ),
                  ],
                  if (widget.onSmoothen != null) ...[
                    divider,
                    _CalloutButton(
                      icon: Icons.auto_fix_high_rounded,
                      label: t.editor.lasso.smoothen,
                      onTap: widget.onSmoothen,
                    ),
                  ],
                  if (widget.cropPossible) ...[
                    divider,
                    _CalloutButton(
                      icon: widget.cropActive
                          ? Icons.check_rounded
                          : Icons.crop_rounded,
                      label: widget.cropActive
                          ? t.common.done
                          : t.editor.lasso.crop,
                      isActive: widget.cropActive,
                      onTap: widget.onToggleCrop,
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (_canScrollRight)
            InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => _scroll(180),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
                child: Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: colorScheme.primary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CalloutButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool isDestructive;
  final bool isActive;

  const _CalloutButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isDestructive = false,
    this.isActive = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = isDestructive
        ? Colors.redAccent
        : isActive
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurface;

    return Material(
      color: isActive
          ? theme.colorScheme.primary.withValues(alpha: 0.14)
          : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          HapticFeedback.lightImpact();
          onTap?.call();
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
