/// Modified with GPT-6 Codex.
/// 🤖 Generated wholely or partially with Claude Code; Google Antigravity
/// 🤖 Modified with Claude Code (Claude Opus 5.5)
/// 🤖 Modified with Grok 4.7
/// 🤖 Modified with Google Antigravity (editor-apple-calm)
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:saber/components/toolbar/color_bar.dart';
import 'package:saber/data/extensions/color_extensions.dart';
import 'package:saber/data/prefs.dart';
import 'package:saber/data/tools/_tool.dart';
import 'package:saber/data/tools/highlighter.dart';
import 'package:saber/data/tools/pen.dart';
import 'package:saber/data/tools/pen_tray.dart';
import 'package:saber/i18n/strings.g.dart';

/// Pinned 3-color and 3-thickness quick access palette bar (Opennote Studio ergonomics).
/// Allows 1-tap switching between lecture colors and stroke widths.
class QuickPaletteBar extends StatefulWidget {
  const QuickPaletteBar({
    super.key,
    required this.axis,
    required this.currentTool,
    required this.setColor,
    required this.onUpdate,
    this.invert = false,
  });

  final Axis axis;
  final Tool currentTool;
  final ValueChanged<Color> setColor;
  final VoidCallback onUpdate;
  final bool invert;

  @override
  State<QuickPaletteBar> createState() => _QuickPaletteBarState();
}

class _QuickPaletteBarState extends State<QuickPaletteBar> {
  bool get _isHighlighter => widget.currentTool is Highlighter;

  List<int> get _colorSlots => _isHighlighter
      ? stows.quickColorsHighlighter.value
      : stows.quickColorsPen.value;

  List<double> get _sizeSlots => _isHighlighter
      ? stows.quickSizesHighlighter.value
      : stows.quickSizesPen.value;

  int get _preferredColor => _isHighlighter
      ? stows.activeQuickColorIndexHighlighter.value
      : stows.activeQuickColorIndexPen.value;

  int get _preferredSize => _isHighlighter
      ? stows.activeQuickSizeIndexHighlighter.value
      : stows.activeQuickSizeIndexPen.value;

  int _matchingSlot<T>(List<T> slots, int preferred, bool Function(T) matches) {
    if (preferred >= 0 &&
        preferred < slots.length &&
        matches(slots[preferred])) {
      return preferred;
    }
    return slots.indexWhere(matches);
  }

  void _setActiveColor(int index) {
    if (index < 0 || index >= _colorSlots.length) return;
    final colorVal = _colorSlots[index];
    final color = Color(colorVal);
    HapticFeedback.selectionClick();
    setState(() {
      if (_isHighlighter) {
        stows.activeQuickColorIndexHighlighter.value = index;
      } else {
        stows.activeQuickColorIndexPen.value = index;
      }
    });

    widget.setColor(color);
  }

  void _setActiveSize(int index) {
    if (index < 0 || index >= _sizeSlots.length) return;
    final size = _sizeSlots[index];
    HapticFeedback.selectionClick();
    setState(() {
      if (_isHighlighter) {
        stows.activeQuickSizeIndexHighlighter.value = index;
      } else {
        stows.activeQuickSizeIndexPen.value = index;
      }
    });

    if (widget.currentTool is Pen) {
      final pen = widget.currentTool as Pen;
      pen.options.size = size;
      if (Pen.isWritingPen(pen)) PenTray.remember(pen);
      widget.onUpdate();
    }
  }

  Future<void> _editColorSlot(int index) async {
    final currentColor = Color(_colorSlots[index]);
    final result = await showDialog<Color>(
      context: context,
      builder: (ctx) => _ColorSlotPickerDialog(
        initialColor: currentColor,
        invert: widget.invert,
        isHighlighter: _isHighlighter,
      ),
    );

    if (result != null && mounted) {
      final updated = List<int>.from(_colorSlots);
      updated[index] = result.toARGB32();
      setState(() {
        if (_isHighlighter) {
          stows.quickColorsHighlighter.value = updated;
        } else {
          stows.quickColorsPen.value = updated;
        }
      });
      _setActiveColor(index);
    }
  }

  Future<void> _editSizeSlot(int index) async {
    final currentSize = _sizeSlots[index];
    final minSize = _isHighlighter ? 5.0 : 1.0;
    final maxSize = _isHighlighter ? 60.0 : 30.0;

    final result = await showDialog<double>(
      context: context,
      builder: (ctx) => _SizeSlotSliderDialog(
        initialSize: currentSize,
        minSize: minSize,
        maxSize: maxSize,
      ),
    );

    if (result != null && mounted) {
      final updated = List<double>.from(_sizeSlots);
      updated[index] = result;
      setState(() {
        if (_isHighlighter) {
          stows.quickSizesHighlighter.value = updated;
        } else {
          stows.quickSizesPen.value = updated;
        }
      });
      _setActiveSize(index);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final isVertical = widget.axis == Axis.vertical;

    final colors = _colorSlots;
    final sizes = _sizeSlots;
    final tool = widget.currentTool;
    final activeColor = tool is Pen
        ? _matchingSlot(
            colors,
            _preferredColor,
            (value) =>
                (value & 0x00ffffff) == (tool.color.toARGB32() & 0x00ffffff),
          )
        : _preferredColor;
    final activeSize = tool is Pen
        ? _matchingSlot(
            sizes,
            _preferredSize,
            (size) => size == tool.options.size,
          )
        : _preferredSize;

    final colorButtons = List.generate(colors.length, (idx) {
      final color = Color(colors[idx]);
      final isSelected = idx == activeColor;
      final displayColor = color
          .withInversion(widget.invert)
          .withValues(alpha: 1);

      return Semantics(
        label: ColorBar.findColorName(displayColor),
        button: true,
        selected: isSelected,
        child: GestureDetector(
          key: ValueKey('quick_color_$idx'),
          behavior: HitTestBehavior.opaque,
          onTap: () => _setActiveColor(idx),
          onLongPress: () => _editColorSlot(idx),
          onDoubleTap: () => _editColorSlot(idx),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            margin: const EdgeInsets.all(11),
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: displayColor,
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected
                    ? colorScheme.primary
                    : Colors.black.withValues(alpha: 0.14),
                width: isSelected ? 2.0 : 0.5,
              ),
            ),
            child: isSelected
                ? Center(
                    child: Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: displayColor.computeLuminance() > 0.5
                            ? Colors.black87
                            : Colors.white,
                        shape: BoxShape.circle,
                      ),
                    ),
                  )
                : null,
          ),
        ),
      );
    });

    final sizeButtons = List.generate(sizes.length, (idx) {
      final size = sizes[idx];
      final isSelected = idx == activeSize;
      // Visual dot radius mapped to slot index
      final dotRadius = 3.0 + idx * 2.5;

      return Semantics(
        button: true,
        selected: isSelected,
        child: Tooltip(
          message: '${size.toStringAsFixed(1)} pt',
          child: GestureDetector(
            key: ValueKey('quick_size_$idx'),
            behavior: HitTestBehavior.opaque,
            onTap: () => _setActiveSize(idx),
            onLongPress: () => _editSizeSlot(idx),
            onDoubleTap: () => _editSizeSlot(idx),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              margin: const EdgeInsets.all(10),
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: isSelected
                    ? colorScheme.primary.withValues(alpha: 0.15)
                    : Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? colorScheme.primary : Colors.transparent,
                  width: 1.5,
                ),
              ),
              child: Center(
                child: Container(
                  width: dotRadius * 2,
                  height: dotRadius * 2,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? colorScheme.primary
                        : colorScheme.onSurface.withValues(alpha: 0.6),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    });

    return Container(
      padding: EdgeInsets.symmetric(horizontal: isVertical ? 0 : 2),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          strokeAlign: BorderSide.strokeAlignOutside,
          color: colorScheme.outlineVariant.withValues(alpha: 0.35),
          width: 0.75,
        ),
      ),
      child: Flex(
        direction: widget.axis,
        mainAxisSize: MainAxisSize.min,
        children: [
          Flex(
            direction: widget.axis,
            mainAxisSize: MainAxisSize.min,
            children: colorButtons,
          ),
          Container(
            margin: EdgeInsets.symmetric(
              horizontal: isVertical ? 0 : 5,
              vertical: isVertical ? 5 : 0,
            ),
            width: isVertical ? 16 : 1,
            height: isVertical ? 1 : 16,
            color: colorScheme.outlineVariant.withValues(alpha: 0.45),
          ),
          Flex(
            direction: widget.axis,
            mainAxisSize: MainAxisSize.min,
            children: sizeButtons,
          ),
        ],
      ),
    );
  }
}

class _ColorSlotPickerDialog extends StatelessWidget {
  const _ColorSlotPickerDialog({
    required this.initialColor,
    required this.invert,
    required this.isHighlighter,
  });

  final Color initialColor;
  final bool invert;
  final bool isHighlighter;

  @override
  Widget build(BuildContext context) {
    final colors = isHighlighter
        ? [
            Colors.yellow,
            Colors.lightGreen,
            Colors.pinkAccent,
            Colors.lightBlueAccent,
            Colors.orangeAccent,
            Colors.purpleAccent,
            const Color(0xFFFFFF00),
            const Color(0xFF66BB6A),
            const Color(0xFFFF80AB),
            const Color(0xFF80D8FF),
          ]
        : [
            Colors.black,
            const Color(0xFF1976D2), // Blue
            const Color(0xFFE53935), // Red
            const Color(0xFF388E3C), // Green
            const Color(0xFF8E24AA), // Purple
            const Color(0xFFF57C00), // Orange
            const Color(0xFF00897B), // Teal
            const Color(0xFF5D4037), // Brown
            const Color(0xFF546E7A), // Blue Grey
            Colors.white,
          ];

    return AlertDialog(
      scrollable: true,
      title: Text(
        isHighlighter
            ? t.editor.palette.highlighterSlot
            : t.editor.palette.penSlot,
      ),
      content: Wrap(
        spacing: 12,
        runSpacing: 12,
        alignment: WrapAlignment.center,
        children: colors.map((c) {
          final isSelected = c.toARGB32() == initialColor.toARGB32();
          final displayColor = c.withInversion(invert);
          return Semantics(
            label: ColorBar.findColorName(displayColor),
            selected: isSelected,
            button: true,
            child: InkWell(
              onTap: () => Navigator.of(context).pop(c),
              customBorder: const CircleBorder(),
              child: Container(
                margin: const EdgeInsets.all(4),
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: displayColor,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected
                        ? Theme.of(context).colorScheme.primary
                        : Colors.black26,
                    width: isSelected ? 3 : 1,
                  ),
                ),
                child: isSelected
                    ? Icon(
                        Icons.check,
                        size: 20,
                        color: displayColor.computeLuminance() > 0.5
                            ? Colors.black
                            : Colors.white,
                      )
                    : null,
              ),
            ),
          );
        }).toList(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(t.common.cancel),
        ),
      ],
    );
  }
}

class _SizeSlotSliderDialog extends StatefulWidget {
  const _SizeSlotSliderDialog({
    required this.initialSize,
    required this.minSize,
    required this.maxSize,
  });

  final double initialSize;
  final double minSize;
  final double maxSize;

  @override
  State<_SizeSlotSliderDialog> createState() => _SizeSlotSliderDialogState();
}

class _SizeSlotSliderDialogState extends State<_SizeSlotSliderDialog> {
  late double _currentSize;

  @override
  void initState() {
    super.initState();
    _currentSize = widget.initialSize.clamp(widget.minSize, widget.maxSize);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: Text(t.editor.palette.adjustWidth),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${_currentSize.toStringAsFixed(1)} pt',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 8),
          Slider(
            value: _currentSize,
            min: widget.minSize,
            max: widget.maxSize,
            divisions: ((widget.maxSize - widget.minSize) * 2).toInt(),
            onChanged: (v) => setState(() => _currentSize = v),
          ),
          const SizedBox(height: 8),
          Center(
            child: Container(
              width: _currentSize.clamp(2.0, 50.0),
              height: _currentSize.clamp(2.0, 50.0),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(t.common.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_currentSize),
          child: Text(t.editor.palette.setWidth),
        ),
      ],
    );
  }
}
