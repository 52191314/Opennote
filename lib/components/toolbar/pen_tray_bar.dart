/// Modified with GPT-6 Codex.
/// 🤖 Generated wholely or partially with Grok 4.7
/// 🤖 Modified with Google Antigravity
/// 🤖 Modified with Google Antigravity (editor-apple-calm)
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:saber/components/toolbar/color_bar.dart';
import 'package:saber/components/toolbar/opennote/toolbar_primitives.dart';
import 'package:saber/data/extensions/color_extensions.dart';
import 'package:saber/data/prefs.dart';
import 'package:saber/data/tools/pen.dart';
import 'package:saber/data/tools/pen_tray.dart';
import 'package:saber/i18n/strings.g.dart';

/// The saved pens for the current writing pen.
class PenTrayBar extends StatelessWidget {
  const PenTrayBar({
    super.key,
    required this.pen,
    required this.onSelected,
    this.axis = Axis.horizontal,
  });

  /// The pen already in use. Tapping a slot changes this same pen.
  final Pen pen;

  /// Called after a slot is applied so the toolbar can redraw.
  final VoidCallback onSelected;

  /// Layout direction for the saved pen slots.
  final Axis axis;

  @override
  Widget build(BuildContext context) {
    final invert =
        stows.editorAutoInvert.value &&
        Theme.brightnessOf(context) == Brightness.dark;
    final presets = PenTray.presets;
    final selected = PenTray.selectedIndex;
    return Flex(
      direction: axis,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var index = 0; index < presets.length; index++)
          _PenNib(
            key: ValueKey('pen-tray-$index'),
            color: Color(presets[index].color).withInversion(invert),
            thickness: presets[index].size,
            selected: index == selected,
            tooltip: '${t.editor.pens.savedPen} ${index + 1}',
            onTap: () {
              HapticFeedback.selectionClick();
              PenTray.select(index, pen);
              onSelected();
            },
          ),
      ],
    );
  }
}

class _PenNib extends StatelessWidget {
  const _PenNib({
    super.key,
    required this.color,
    required this.thickness,
    required this.selected,
    required this.tooltip,
    required this.onTap,
  });

  final Color color;
  final double thickness;
  final bool selected;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final nib = (6 + thickness).clamp(8.0, 16.0);
    final scheme = ColorScheme.of(context);
    return Semantics(
      label:
          '${ColorBar.findColorName(color)}, ${thickness.toStringAsFixed(1)} pt',
      button: true,
      selected: selected,
      child: Tooltip(
        message: tooltip,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: opennoteMinTouchTarget,
            height: opennoteMinTouchTarget,
            child: Center(
              child: AnimatedContainer(
                duration: opennoteChromeAnimationDuration,
                curve: Curves.easeOutCubic,
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected
                      ? scheme.primary.withValues(alpha: 0.10)
                      : Colors.transparent,
                  border: Border.all(
                    color: selected ? scheme.primary : Colors.transparent,
                    width: 1.5,
                  ),
                ),
                child: Container(
                  width: nib * 0.42,
                  height: nib,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(2),
                    border: Border.all(
                      color: Colors.black.withValues(alpha: 0.15),
                      width: 0.5,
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
