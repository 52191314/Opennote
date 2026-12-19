/// 🤖 Generated wholely or partially with Google Antigravity
/// 🤖 Modified with Gemini 4 Neon (Medium); Google Antigravity
/// 🤖 Modified with Google Antigravity
/// 🤖 Modified with Google Antigravity (editor-apple-calm)
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:saber/components/toolbar/editor_toolbar_actions.dart';
import 'package:saber/components/toolbar/opennote/sub_bars/drafting_sub_bar.dart';
import 'package:saber/components/toolbar/opennote/sub_bars/eraser_sub_bar.dart';
import 'package:saber/components/toolbar/opennote/sub_bars/lasso_sub_bar.dart';
import 'package:saber/components/toolbar/opennote/sub_bars/pen_sub_bar.dart';
import 'package:saber/components/toolbar/opennote/sub_bars/study_tape_sub_bar.dart';
import 'package:saber/components/toolbar/opennote/toolbar_primitives.dart';
import 'package:saber/components/toolbar/pen_tray_bar.dart';
import 'package:saber/components/toolbar/quick_palette_bar.dart';
import 'package:saber/components/toolbar/selection_bar.dart';
import 'package:saber/data/extensions/color_extensions.dart';
import 'package:saber/data/prefs.dart';
import 'package:saber/data/tools/arrow.dart';
import 'package:saber/data/tools/dimension.dart';
import 'package:saber/data/tools/eraser.dart';
import 'package:saber/data/tools/pen.dart';
import 'package:saber/data/tools/ruler.dart';
import 'package:saber/data/tools/select.dart';
import 'package:saber/data/tools/study_tape.dart';
import 'package:saber/i18n/strings.g.dart';

/// Tier 2 of the Opennote toolbar: the contextual floating palette capsule.
class OpennoteContextualSubBar extends StatelessWidget {
  const OpennoteContextualSubBar({
    super.key,
    required this.actions,
    this.isVertical = false,
    required this.currentColor,
    required this.invert,
    required this.onClearPage,
    required this.onShowLassoOptions,
    required this.onShowTapeOptions,
    required this.onToggleColorOptions,
    required this.onStateChanged,
  });

  final EditorToolbarActions actions;
  final bool isVertical;
  final Color? currentColor;
  final bool invert;
  final VoidCallback? onClearPage;
  final VoidCallback onShowLassoOptions;
  final VoidCallback onShowTapeOptions;
  final VoidCallback onToggleColorOptions;
  final VoidCallback onStateChanged;

  Widget _verticalDivider(ColorScheme colorScheme) => Container(
    margin: const EdgeInsets.symmetric(vertical: 6),
    width: 22,
    height: 0.5,
    decoration: BoxDecoration(
      color: colorScheme.outlineVariant.withValues(alpha: 0.7),
      borderRadius: BorderRadius.circular(1),
    ),
  );

  Widget _verticalActionButton({
    Key? key,
    required String tooltip,
    required Widget icon,
    required VoidCallback? onPressed,
    required ColorScheme colorScheme,
    bool selected = false,
  }) => Tooltip(
    message: tooltip,
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        key: key,
        borderRadius: BorderRadius.circular(12),
        onTap: onPressed == null
            ? null
            : () {
                HapticFeedback.selectionClick();
                onPressed();
              },
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: opennoteMinTouchTarget,
            minHeight: opennoteMinTouchTarget,
          ),
          child: Center(
            child: AnimatedContainer(
              duration: opennoteChromeAnimationDuration,
              curve: Curves.easeOutCubic,
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected
                    ? colorScheme.primary.withValues(alpha: 0.13)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
              ),
              child: IconTheme(
                data: IconThemeData(
                  size: 18,
                  color: selected
                      ? colorScheme.primary
                      : colorScheme.onSurface.withValues(alpha: 0.72),
                ),
                child: icon,
              ),
            ),
          ),
        ),
      ),
    ),
  );

  void _confirmClearPage(BuildContext context, ColorScheme colorScheme) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t.editor.eraser.clearPageTitle),
        content: Text(t.editor.eraser.clearPageDescription),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(t.common.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: colorScheme.error),
            onPressed: () {
              Navigator.of(ctx).pop();
              onClearPage?.call();
            },
            child: Text(t.editor.actions.clear),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildVerticalPenChildren(ColorScheme colorScheme) => [
    if (Pen.isWritingPen(actions.currentTool)) ...[
      PenTrayBar(
        pen: actions.currentTool as Pen,
        onSelected: onStateChanged,
        axis: Axis.vertical,
      ),
      _verticalDivider(colorScheme),
    ],
    QuickPaletteBar(
      axis: Axis.vertical,
      currentTool: actions.currentTool,
      setColor: actions.setColor,
      onUpdate: onStateChanged,
      invert: invert,
    ),
    _verticalDivider(colorScheme),
    Tooltip(
      message: t.editor.toolbar.toggleColors,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            HapticFeedback.selectionClick();
            onToggleColorOptions();
          },
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
            child: Center(
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest.withValues(
                    alpha: 0.45,
                  ),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: colorScheme.outlineVariant.withValues(alpha: 0.45),
                    width: 0.75,
                  ),
                ),
                child: currentColor == null
                    ? const Icon(Icons.palette_outlined, size: 18)
                    : Container(
                        width: 18,
                        height: 18,
                        decoration: BoxDecoration(
                          color: currentColor!
                              .withInversion(invert)
                              .withValues(alpha: 1),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: colorScheme.primary,
                            width: 2,
                          ),
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    ),
  ];

  List<Widget> _buildVerticalEraserChildren(
    BuildContext context,
    ColorScheme colorScheme,
  ) {
    Widget sizeButton(String tooltip, double size, double dotSize) {
      final selected = (stows.eraserSize.value - size).abs() < 5;
      return _verticalActionButton(
        tooltip: tooltip,
        selected: selected,
        colorScheme: colorScheme,
        onPressed: () {
          HapticFeedback.selectionClick();
          stows.eraserSize.value = size;
          onStateChanged();
        },
        icon: Container(
          width: dotSize,
          height: dotSize,
          decoration: BoxDecoration(
            color: selected
                ? colorScheme.primary
                : colorScheme.onSurface.withValues(alpha: 0.65),
            shape: BoxShape.circle,
          ),
        ),
      );
    }

    return [
      sizeButton(t.editor.tools.fine, 15.0, 6.0),
      sizeButton(t.editor.tools.medium, 30.0, 10.0),
      sizeButton(t.editor.tools.broad, 60.0, 15.0),
      _verticalDivider(colorScheme),
      _verticalActionButton(
        tooltip: t.editor.eraser.highlighterOnlyShort,
        selected: stows.eraserEraseHighlighterOnly.value,
        colorScheme: colorScheme,
        onPressed: () {
          HapticFeedback.selectionClick();
          stows.eraserEraseHighlighterOnly.value =
              !stows.eraserEraseHighlighterOnly.value;
          onStateChanged();
        },
        icon: const Icon(Icons.highlight_rounded),
      ),
      _verticalActionButton(
        tooltip: t.editor.eraser.entireStroke,
        selected: stows.eraserMode.value == 'object',
        colorScheme: colorScheme,
        onPressed: () {
          HapticFeedback.selectionClick();
          stows.eraserMode.value = stows.eraserMode.value == 'object'
              ? 'precision'
              : 'object';
          onStateChanged();
        },
        icon: const Icon(Icons.auto_fix_high_rounded),
      ),
      if (onClearPage != null) ...[
        _verticalDivider(colorScheme),
        _verticalActionButton(
          tooltip: t.editor.eraser.clearPage,
          colorScheme: colorScheme,
          onPressed: () => _confirmClearPage(context, colorScheme),
          icon: const Icon(Icons.delete_sweep_rounded),
        ),
      ],
    ];
  }

  List<Widget> _buildVerticalLassoChildren(ColorScheme colorScheme) => [
    _verticalActionButton(
      tooltip: t.editor.lasso.handwriting,
      selected: stows.lassoSelectHandwriting.value,
      colorScheme: colorScheme,
      onPressed: () {
        HapticFeedback.selectionClick();
        stows.lassoSelectHandwriting.value =
            !stows.lassoSelectHandwriting.value;
        onStateChanged();
      },
      icon: const Icon(Icons.draw_rounded),
    ),
    _verticalActionButton(
      tooltip: t.editor.lasso.images,
      selected: stows.lassoSelectImages.value,
      colorScheme: colorScheme,
      onPressed: () {
        HapticFeedback.selectionClick();
        stows.lassoSelectImages.value = !stows.lassoSelectImages.value;
        onStateChanged();
      },
      icon: const Icon(Icons.image_outlined),
    ),
    _verticalActionButton(
      tooltip: t.editor.lasso.textBoxes,
      selected: stows.lassoSelectText.value,
      colorScheme: colorScheme,
      onPressed: () {
        HapticFeedback.selectionClick();
        stows.lassoSelectText.value = !stows.lassoSelectText.value;
        onStateChanged();
      },
      icon: const Icon(Icons.text_fields_rounded),
    ),
    _verticalActionButton(
      tooltip: t.editor.tape.short,
      selected: stows.lassoSelectTape.value,
      colorScheme: colorScheme,
      onPressed: () {
        HapticFeedback.selectionClick();
        stows.lassoSelectTape.value = !stows.lassoSelectTape.value;
        onStateChanged();
      },
      icon: const Icon(Icons.view_headline_rounded),
    ),
    _verticalDivider(colorScheme),
    _verticalActionButton(
      tooltip: t.editor.lasso.settings,
      colorScheme: colorScheme,
      onPressed: onShowLassoOptions,
      icon: const Icon(Icons.tune_rounded),
    ),
    if (Select.currentSelect.doneSelecting &&
        Select.currentSelect.selectResult.isNotEmpty) ...[
      _verticalDivider(colorScheme),
      if (actions.cutSelection != null)
        _verticalActionButton(
          tooltip: t.editor.actions.cut,
          colorScheme: colorScheme,
          onPressed: actions.cutSelection,
          icon: const Icon(Icons.content_cut_rounded),
        ),
      _verticalActionButton(
        tooltip: t.editor.actions.copy,
        colorScheme: colorScheme,
        onPressed: actions.copySelection,
        icon: const Icon(Icons.copy_rounded),
      ),
      _verticalActionButton(
        tooltip: t.editor.selectionBar.duplicate,
        colorScheme: colorScheme,
        onPressed: actions.duplicateSelection,
        icon: const Icon(Icons.copy_all_rounded),
      ),
      PopupMenuButton<Color>(
        tooltip: t.editor.lasso.color,
        icon: const Icon(Icons.palette_outlined, size: 17),
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
        onSelected: (color) {
          HapticFeedback.selectionClick();
          (actions.onSetColor ?? actions.setColor)(color);
        },
        itemBuilder: (context) => [
          for (final item in SelectionBar.quickColorOptions)
            PopupMenuItem<Color>(
              value: item.color,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      color: item.color,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.grey.withValues(alpha: 0.5),
                        width: 1,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(item.name),
                ],
              ),
            ),
        ],
      ),
      _verticalActionButton(
        tooltip: t.editor.actions.delete,
        colorScheme: colorScheme,
        onPressed: actions.deleteSelection,
        icon: const Icon(Icons.delete_outline_rounded),
      ),
    ],
  ];

  List<Widget> _buildVerticalDraftingChildren(ColorScheme colorScheme) => [
    _verticalActionButton(
      tooltip: t.editor.drafting.shapeLibrary,
      colorScheme: colorScheme,
      onPressed: () {
        HapticFeedback.selectionClick();
        actions.pickShape();
      },
      icon: const Icon(Icons.category_rounded),
    ),
    _verticalDivider(colorScheme),
    _verticalActionButton(
      tooltip: t.editor.pens.ruler,
      selected: actions.currentTool is Ruler,
      colorScheme: colorScheme,
      onPressed: () {
        HapticFeedback.selectionClick();
        actions.setTool(Ruler());
      },
      icon: const Icon(Icons.straighten_rounded),
    ),
    _verticalActionButton(
      tooltip: t.editor.drafting.arrow,
      selected: actions.currentTool is ArrowTool,
      colorScheme: colorScheme,
      onPressed: () {
        HapticFeedback.selectionClick();
        actions.setTool(ArrowTool());
      },
      icon: const Icon(Icons.arrow_right_alt_rounded),
    ),
    _verticalActionButton(
      tooltip: t.editor.drafting.dimension,
      selected: actions.currentTool is DimensionTool,
      colorScheme: colorScheme,
      onPressed: () {
        HapticFeedback.selectionClick();
        actions.setTool(DimensionTool());
      },
      icon: const Icon(Icons.architecture_rounded),
    ),
  ];

  List<Widget> _buildVerticalTapeChildren(ColorScheme colorScheme) => [
    _verticalActionButton(
      tooltip: t.editor.tape.concealAll,
      colorScheme: colorScheme,
      onPressed: actions.onConcealAllTape,
      icon: const Icon(Icons.visibility_off_rounded),
    ),
    _verticalActionButton(
      tooltip: t.editor.tape.revealAll,
      colorScheme: colorScheme,
      onPressed: actions.onRevealAllTape,
      icon: const Icon(Icons.visibility_rounded),
    ),
    _verticalDivider(colorScheme),
    _verticalActionButton(
      tooltip: t.editor.tape.patterns,
      colorScheme: colorScheme,
      onPressed: () {
        HapticFeedback.selectionClick();
        onShowTapeOptions();
      },
      icon: const Icon(Icons.palette_outlined),
    ),
  ];

  Widget _buildVertical(
    BuildContext context,
    ColorScheme colorScheme,
    ScrollPhysics scrollPhysics,
  ) {
    final isEraser = actions.currentTool is Eraser;
    final isLasso = actions.currentTool is Select;
    final isTape = actions.currentTool is StudyTapeTool;
    final isDrafting =
        actions.currentTool is Ruler ||
        actions.currentTool is ArrowTool ||
        actions.currentTool is DimensionTool;

    final List<Widget> children;
    if (isTape) {
      children = _buildVerticalTapeChildren(colorScheme);
    } else if (isDrafting) {
      children = _buildVerticalDraftingChildren(colorScheme);
    } else if (isEraser) {
      children = _buildVerticalEraserChildren(context, colorScheme);
    } else if (isLasso) {
      children = _buildVerticalLassoChildren(colorScheme);
    } else if (actions.currentTool is Pen) {
      children = _buildVerticalPenChildren(colorScheme);
    } else if (actions.textEditing) {
      children = [
        ValueListenableBuilder(
          valueListenable: actions.quillFocus,
          builder: (context, quill, _) {
            if (quill == null) {
              return Tooltip(
                message: t.editor.tools.tapToAddText,
                child: SizedBox(
                  width: 40,
                  height: 40,
                  child: Icon(
                    Icons.text_fields_rounded,
                    size: 18,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              );
            }
            return QuillSimpleToolbar(
              controller: quill.controller,
              config: const QuillSimpleToolbarConfig(
                axis: Axis.vertical,
                showUndo: false,
                showRedo: false,
                showFontSize: false,
                showFontFamily: false,
                showClearFormat: false,
              ),
            );
          },
        ),
      ];
    } else {
      children = [
        Tooltip(
          message: t.editor.tools.toolbarLabel,
          child: SizedBox(
            width: 40,
            height: 40,
            child: Icon(
              Icons.tune_rounded,
              size: 17,
              color: colorScheme.onSurfaceVariant.withValues(alpha: 0.85),
            ),
          ),
        ),
      ];
    }

    return OpennoteGlassCapsule(
      width: 56,
      margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
      borderRadius: 28,
      child: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        physics: scrollPhysics,
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        child: AnimatedSwitcher(
          duration: opennoteChromeAnimationDuration,
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          child: Column(
            key: ValueKey(_modeKey),
            mainAxisSize: MainAxisSize.min,
            children: children,
          ),
        ),
      ),
    );
  }

  /// Identifies the current contextual mode so mode switches cross-fade.
  String get _modeKey {
    final tool = actions.currentTool;
    if (tool is StudyTapeTool) return 'tape';
    if (tool is Ruler || tool is ArrowTool || tool is DimensionTool) {
      return 'drafting';
    }
    if (tool is Eraser) return 'eraser';
    if (tool is Select) return 'lasso';
    if (tool is Pen) return 'pen';
    if (actions.textEditing) return 'text';
    return 'idle';
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final viewportWidth = MediaQuery.sizeOf(context).width;
    final isCompact = viewportWidth < 430;

    final isEraser = actions.currentTool is Eraser;
    final isLasso = actions.currentTool is Select;
    final isTape = actions.currentTool is StudyTapeTool;
    final isDrafting =
        actions.currentTool is Ruler ||
        actions.currentTool is ArrowTool ||
        actions.currentTool is DimensionTool;

    final platform = Theme.of(context).platform;
    final scrollPhysics = platform == TargetPlatform.iOS
        ? const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics())
        : const ClampingScrollPhysics();

    if (isVertical) {
      return _buildVertical(context, colorScheme, scrollPhysics);
    }

    return Center(
      child: AnimatedSize(
        duration: opennoteChromeAnimationDuration,
        curve: Curves.easeOutCubic,
        clipBehavior: Clip.none,
        child: OpennoteGlassCapsule(
          height: isCompact ? 44 : 48,
          margin: EdgeInsets.symmetric(
            horizontal: isCompact ? 6 : 12,
            vertical: 3,
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: scrollPhysics,
            padding: EdgeInsets.symmetric(horizontal: isCompact ? 8 : 12),
            child: AnimatedSwitcher(
              duration: opennoteChromeAnimationDuration,
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              child: Row(
                key: ValueKey(_modeKey),
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isTape)
                    OpennoteStudyTapeSubBar(
                      actions: actions,
                      onShowTapeOptions: onShowTapeOptions,
                    )
                  else if (isDrafting)
                    OpennoteDraftingSubBar(actions: actions)
                  else if (isEraser)
                    OpennoteEraserSubBar(
                      onClearPage: onClearPage,
                      onStateChanged: onStateChanged,
                    )
                  else if (isLasso)
                    OpennoteLassoSubBar(
                      actions: actions,
                      onShowLassoOptions: onShowLassoOptions,
                      onStateChanged: onStateChanged,
                    )
                  else if (actions.currentTool is Pen)
                    OpennotePenSubBar(
                      actions: actions,
                      currentColor: currentColor,
                      invert: invert,
                      onToggleColorOptions: onToggleColorOptions,
                      onStateChanged: onStateChanged,
                    )
                  else if (actions.textEditing)
                    ValueListenableBuilder(
                      valueListenable: actions.quillFocus,
                      builder: (context, quill, _) {
                        if (quill == null) {
                          return Text(
                            t.editor.tools.tapToAddText,
                            style: const TextStyle(
                              fontSize: 12,
                              fontStyle: FontStyle.italic,
                            ),
                          );
                        }
                        return QuillSimpleToolbar(
                          controller: quill.controller,
                          config: const QuillSimpleToolbarConfig(
                            axis: Axis.horizontal,
                            showUndo: false,
                            showRedo: false,
                            showFontSize: false,
                            showFontFamily: false,
                            showClearFormat: false,
                          ),
                        );
                      },
                    )
                  else
                    Text(
                      t.editor.tools.toolbarLabel,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: colorScheme.onSurfaceVariant.withValues(
                          alpha: 0.85,
                        ),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
