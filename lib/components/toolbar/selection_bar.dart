/// 🤖 Generated wholely or partially with Claude Code; Google Antigravity
/// 🤖 Modified with Claude Code (Claude Opus 5.5)
/// 🤖 Modified with Google Antigravity (editor-apple-calm)
library;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:saber/components/theming/adaptive_icon.dart';
import 'package:saber/components/toolbar/lasso_filter_popup.dart';
import 'package:saber/components/toolbar/opennote/toolbar_primitives.dart';
import 'package:saber/data/prefs.dart';
import 'package:saber/i18n/strings.g.dart';

/// Calm, Freeform-style action strip shown while a lasso selection is active.
class SelectionBar extends StatelessWidget {
  final VoidCallback? cutSelection;
  final VoidCallback? onCutSelection;
  final VoidCallback copySelection;
  final VoidCallback pasteSelection;
  final VoidCallback duplicateSelection;
  final VoidCallback deleteSelection;
  final ValueChanged<Color>? onSetColor;
  final bool cropPossible;
  final bool cropActive;
  final VoidCallback? toggleCrop;
  final VoidCallback? toggleResize;
  final bool isResizeActive;
  final VoidCallback? takeScreenshot;
  final VoidCallback? bringToFront;
  final VoidCallback? sendToBack;
  final VoidCallback? smoothen;
  final VoidCallback? addToElements;
  final VoidCallback? reduceTextSize;
  final VoidCallback? enlargeTextSize;

  static List<({String name, Color color})> get quickColorOptions => [
    (name: t.editor.colors.black, color: const Color(0xFF000000)),
    (name: t.editor.colors.blue, color: const Color(0xFF1976D2)),
    (name: t.editor.colors.red, color: const Color(0xFFD32F2F)),
    (name: t.editor.colors.green, color: const Color(0xFF388E3C)),
    (name: t.editor.colors.yellow, color: const Color(0xFFFBC02D)),
    (name: t.editor.colors.purple, color: const Color(0xFF7B1FA2)),
    (name: t.editor.colors.orange, color: const Color(0xFFF57C00)),
  ];

  const SelectionBar({
    super.key,
    this.cutSelection,
    this.onCutSelection,
    required this.copySelection,
    required this.pasteSelection,
    required this.duplicateSelection,
    required this.deleteSelection,
    this.onSetColor,
    this.cropPossible = false,
    this.cropActive = false,
    this.toggleCrop,
    this.toggleResize,
    this.isResizeActive = false,
    this.takeScreenshot,
    this.bringToFront,
    this.sendToBack,
    this.smoothen,
    this.addToElements,
    this.reduceTextSize,
    this.enlargeTextSize,
  });

  @override
  Widget build(BuildContext context) {
    final cut = cutSelection ?? onCutSelection;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          StatefulBuilder(
            builder: (context, setState) => _SelectionAction(
              selected: stows.selectionRectMode.value,
              onPressed: () {
                stows.selectionRectMode.value = !stows.selectionRectMode.value;
                setState(() {});
              },
              tooltip: stows.selectionRectMode.value
                  ? t.editor.lasso.rectSelect
                  : t.editor.lasso.lassoSelect,
              icon: Icon(
                stows.selectionRectMode.value
                    ? Icons.crop_square
                    : Icons.gesture,
              ),
            ),
          ),
          _SelectionAction(
            onPressed: () => showDialog(
              context: context,
              builder: (_) => const LassoFilterPopup(),
            ),
            tooltip: t.editor.lasso.filters,
            icon: const Icon(Icons.tune),
          ),
          if (cropPossible)
            _SelectionAction(
              selected: cropActive,
              onPressed: toggleCrop,
              tooltip: cropActive
                  ? t.editor.lasso.doneCropping
                  : t.editor.lasso.cropImage,
              icon: Icon(cropActive ? Icons.check : Icons.crop),
            ),
          if (cut != null)
            _SelectionAction(
              onPressed: cut,
              tooltip: t.editor.actions.cut,
              icon: const AdaptiveIcon(
                icon: Icons.content_cut,
                cupertinoIcon: CupertinoIcons.scissors,
              ),
            ),
          _SelectionAction(
            onPressed: copySelection,
            tooltip: t.editor.actions.copy,
            icon: const AdaptiveIcon(
              icon: Icons.file_copy,
              cupertinoIcon: CupertinoIcons.doc_on_clipboard,
            ),
          ),
          _SelectionAction(
            onPressed: pasteSelection,
            tooltip: t.editor.actions.paste,
            icon: const AdaptiveIcon(
              icon: Icons.content_paste,
              cupertinoIcon: CupertinoIcons.doc_on_clipboard,
            ),
          ),
          _SelectionAction(
            onPressed: duplicateSelection,
            tooltip: t.editor.selectionBar.duplicate,
            icon: const AdaptiveIcon(
              icon: Icons.copy_all,
              cupertinoIcon: CupertinoIcons.plus_rectangle_on_rectangle,
            ),
          ),
          if (onSetColor != null) _buildColorMenu(context),
          if (bringToFront != null)
            _SelectionAction(
              onPressed: bringToFront,
              tooltip: t.editor.lasso.bringToFront,
              icon: const Icon(Icons.flip_to_front_rounded),
            ),
          if (sendToBack != null)
            _SelectionAction(
              onPressed: sendToBack,
              tooltip: t.editor.lasso.sendToBack,
              icon: const Icon(Icons.flip_to_back_rounded),
            ),
          if (smoothen != null)
            _SelectionAction(
              onPressed: smoothen,
              tooltip: t.editor.lasso.smoothenHandwriting,
              icon: const Icon(Icons.auto_fix_high_rounded),
            ),
          if (toggleResize != null)
            _SelectionAction(
              selected: isResizeActive,
              onPressed: toggleResize,
              tooltip: isResizeActive
                  ? t.editor.lasso.doneResizing
                  : t.editor.lasso.resize,
              icon: const Icon(Icons.open_in_full_rounded),
            ),
          if (reduceTextSize != null)
            _SelectionAction(
              onPressed: reduceTextSize,
              tooltip: t.editor.lasso.reduceSize,
              icon: const Icon(Icons.text_decrease_rounded),
            ),
          if (enlargeTextSize != null)
            _SelectionAction(
              onPressed: enlargeTextSize,
              tooltip: t.editor.lasso.enlargeSize,
              icon: const Icon(Icons.text_increase_rounded),
            ),
          if (takeScreenshot != null)
            _SelectionAction(
              onPressed: takeScreenshot,
              tooltip: t.editor.lasso.screenshot,
              icon: const Icon(Icons.crop_free_rounded),
            ),
          if (addToElements != null)
            _SelectionAction(
              onPressed: addToElements,
              tooltip: t.editor.elements.add,
              icon: const Icon(Icons.bookmark_add_outlined),
            ),
          _SelectionAction(
            onPressed: deleteSelection,
            tooltip: t.editor.selectionBar.delete,
            destructive: true,
            icon: const AdaptiveIcon(
              icon: Icons.delete,
              cupertinoIcon: CupertinoIcons.delete,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildColorMenu(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    return PopupMenuButton<Color>(
      tooltip: t.editor.lasso.color,
      icon: const Icon(Icons.palette_outlined, size: 20),
      style: IconButton.styleFrom(
        foregroundColor: colorScheme.onSurface.withValues(alpha: 0.72),
        minimumSize: const Size(40, 40),
      ),
      onSelected: (color) {
        HapticFeedback.selectionClick();
        onSetColor?.call(color);
      },
      itemBuilder: (context) => [
        for (final item in quickColorOptions)
          PopupMenuItem<Color>(
            value: item.color,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    color: item.color,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.black.withValues(alpha: 0.12),
                      width: 0.5,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(item.name),
              ],
            ),
          ),
      ],
    );
  }
}

/// A 40pt selection action with a soft tinted active state and haptic tick.
class _SelectionAction extends StatelessWidget {
  const _SelectionAction({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
    this.selected = false,
    this.destructive = false,
  });

  final String tooltip;
  final Widget icon;
  final VoidCallback? onPressed;
  final bool selected;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final foreground = destructive
        ? colorScheme.error
        : selected
        ? colorScheme.primary
        : colorScheme.onSurface.withValues(alpha: 0.72);
    return IconButton(
      tooltip: tooltip,
      constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
      iconSize: 20,
      style: IconButton.styleFrom(
        foregroundColor: foreground,
        backgroundColor: selected
            ? colorScheme.primary.withValues(alpha: 0.13)
            : Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        animationDuration: opennoteChromeAnimationDuration,
      ),
      onPressed: onPressed == null
          ? null
          : () {
              destructive
                  ? HapticFeedback.mediumImpact()
                  : HapticFeedback.selectionClick();
              onPressed!();
            },
      icon: icon,
    );
  }
}
