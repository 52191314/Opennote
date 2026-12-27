/// Modified with GPT-6 Codex.
/// 🤖 Generated wholely or partially with Claude Code; Google Antigravity
/// 🤖 Modified with Claude Code (Claude Opus 5.5)
/// 🤖 Modified with Google Antigravity (editor-apple-calm)
library;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:saber/components/canvas/save_indicator.dart';
import 'package:saber/components/toolbar/opennote/toolbar_primitives.dart';
import 'package:saber/i18n/strings.g.dart';

/// An Opennote Studio document header bar designed as Three Floating Glass
/// Islands separated by transparent canvas breathing room.
///
/// Features:
/// - **Left Floating Island**: Back navigation button, vertical hairline divider,
///   Document Hub / Thumbnails badge (`1 / 5` or `Infinite`), and Bookmark star.
/// - **Center Floating Document Capsule**: Elevated centered pill with book icon,
///   inline `TextFormField` document title, and save progress.
/// - **Right Floating Action Island**: Grouped action capsule for Undo & Redo,
///   Hand-Scroll / Read-Only toggle, Add Page / Fit Content, Export, and More Inspector menu.
///
/// Every island is a frosted [OpennoteGlassCapsule] that respects the top,
/// left and right safe areas (Dynamic Island, landscape notch, iPad corners).
class OpennoteHeaderBar extends StatelessWidget implements PreferredSizeWidget {
  const OpennoteHeaderBar({
    super.key,
    required this.filePath,
    this.customTitle,
    required this.filenameTextEditingController,
    required this.filenameFormKey,
    required this.renameFile,
    required this.validateFilename,
    required this.needsNaming,
    required this.savingState,
    required this.triggerSave,
    required this.onBack,
    required this.onOpenThumbnails,
    required this.currentPageIndex,
    required this.totalPages,
    required this.isInfiniteCanvas,
    required this.isBookmarked,
    required this.onToggleBookmark,
    required this.onInsertPage,
    this.onFitContent,
    required this.undo,
    required this.canUndo,
    required this.redo,
    required this.canRedo,
    required this.onExport,
    required this.isHandScrollMode,
    required this.onToggleHandScrollMode,
    required this.onOpenMenu,
    this.readOnly = false,
  });

  final String filePath;
  final String? customTitle;
  final TextEditingController filenameTextEditingController;
  final GlobalKey<FormState> filenameFormKey;
  final ValueChanged<String> renameFile;
  final String? Function(String?) validateFilename;
  final bool needsNaming;
  final ValueNotifier<SavingState> savingState;
  final VoidCallback triggerSave;

  final VoidCallback onBack;
  final VoidCallback onOpenThumbnails;
  final int currentPageIndex;
  final int totalPages;
  final bool isInfiniteCanvas;
  final bool isBookmarked;
  final VoidCallback onToggleBookmark;
  final VoidCallback onInsertPage;
  final VoidCallback? onFitContent;

  final VoidCallback undo;
  final bool canUndo;
  final VoidCallback redo;
  final bool canRedo;
  final VoidCallback onExport;
  final bool isHandScrollMode;
  final VoidCallback onToggleHandScrollMode;
  final VoidCallback onOpenMenu;
  final bool readOnly;

  /// Height of each floating glass island.
  static const islandHeight = 44.0;

  @override
  Size get preferredSize => const Size.fromHeight(54.0);

  @override
  Widget build(BuildContext context) {
    final screenWidth =
        MediaQuery.sizeOf(context).width -
        MediaQuery.paddingOf(context).horizontal;
    final isUltraCompact = screenWidth < 700;
    final safePadding = MediaQuery.paddingOf(context);
    final sideInset = isUltraCompact ? 6.0 : 10.0;
    final gap = isUltraCompact ? 6.0 : 10.0;

    return Container(
      height: preferredSize.height + safePadding.top,
      color: Colors.transparent,
      padding: EdgeInsets.fromLTRB(
        safePadding.left + sideInset,
        safePadding.top + 5.0,
        safePadding.right + sideInset,
        5.0,
      ),
      child: Row(
        children: [
          _LeftIsland(bar: this, screenWidth: screenWidth),
          SizedBox(width: gap),
          Expanded(
            child: _TitleCapsule(bar: this, screenWidth: screenWidth),
          ),
          SizedBox(width: gap),
          _RightIsland(bar: this, screenWidth: screenWidth),
        ],
      ),
    );
  }
}

/// A header control with a full-size hit area and selection feedback.
class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
    this.color,
    this.haptic = HapticFeedback.selectionClick,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback? onPressed;
  final Color? color;
  final Future<void> Function() haptic;

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    return IconButton(
      tooltip: tooltip,
      visualDensity: VisualDensity.standard,
      constraints: const BoxConstraints.tightFor(width: 44, height: 44),
      padding: EdgeInsets.zero,
      style: IconButton.styleFrom(
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        foregroundColor: colorScheme.onSurface.withValues(alpha: 0.78),
        disabledForegroundColor: colorScheme.onSurface.withValues(alpha: 0.26),
      ),
      icon: AnimatedSwitcher(
        duration: opennoteChromeAnimationDuration,
        child: Icon(icon, key: ValueKey(icon), size: 19, color: color),
      ),
      onPressed: onPressed == null
          ? null
          : () {
              haptic();
              onPressed!();
            },
    );
  }
}

class _HairlineDivider extends StatelessWidget {
  const _HairlineDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 0.5,
      height: 18,
      margin: const EdgeInsets.symmetric(horizontal: 2),
      color: ColorScheme.of(context).outlineVariant.withValues(alpha: 0.7),
    );
  }
}

/// Back, page hub badge and bookmark star.
class _LeftIsland extends StatelessWidget {
  const _LeftIsland({required this.bar, required this.screenWidth});

  final OpennoteHeaderBar bar;
  final double screenWidth;

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final compact = _usesNarrowButtons(screenWidth);
    return OpennoteGlassCapsule(
      height: OpennoteHeaderBar.islandHeight,
      padding: EdgeInsets.symmetric(horizontal: compact ? 2 : 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _HeaderIconButton(
            tooltip: t.editor.header.documents,
            icon: CupertinoIcons.chevron_back,
            onPressed: bar.onBack,
          ),
          const _HairlineDivider(),
          _PageHubBadge(
            bar: bar,
            showLabel:
                screenWidth >= 600 &&
                MediaQuery.textScalerOf(context).scale(13) < 20,
          ),
          if (screenWidth >= 480) ...[
            const _HairlineDivider(),
            _HeaderIconButton(
              tooltip: bar.isBookmarked
                  ? t.editor.bookmark.remove
                  : t.editor.bookmark.add,
              icon: bar.isBookmarked
                  ? Icons.star_rounded
                  : Icons.star_border_rounded,
              color: bar.isBookmarked
                  ? Colors.amber.shade600
                  : colorScheme.onSurface.withValues(alpha: 0.72),
              onPressed: bar.readOnly ? null : bar.onToggleBookmark,
              haptic: HapticFeedback.lightImpact,
            ),
          ],
        ],
      ),
    );
  }
}

class _PageHubBadge extends StatelessWidget {
  const _PageHubBadge({required this.bar, required this.showLabel});

  final OpennoteHeaderBar bar;
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final pages = bar.totalPages == 0 ? 1 : bar.totalPages;
    return Tooltip(
      message: t.editor.pages,
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: () {
          HapticFeedback.selectionClick();
          bar.onOpenThumbnails();
        },
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: showLabel ? 8 : 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  bar.isInfiniteCanvas
                      ? Icons.all_inclusive_rounded
                      : Icons.grid_view_rounded,
                  size: 16,
                  color: colorScheme.primary,
                ),
                if (showLabel) ...[
                  const SizedBox(width: 5),
                  Text(
                    bar.isInfiniteCanvas
                        ? t.editor.header.infinite
                        : '${bar.currentPageIndex + 1} / $pages',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      fontFeatures: const [FontFeature.tabularFigures()],
                      color: colorScheme.onSurface.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Centered document title capsule with save state and close affordance.
class _TitleCapsule extends StatelessWidget {
  const _TitleCapsule({required this.bar, required this.screenWidth});

  final OpennoteHeaderBar bar;
  final double screenWidth;

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final titleStyle = TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.2,
      color: colorScheme.onSurface,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final available = constraints.maxWidth;
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: OpennoteGlassCapsule(
              height: OpennoteHeaderBar.islandHeight,
              padding: EdgeInsets.only(
                left: available < 112 ? 6 : 14,
                right: screenWidth < 700 ? 4 : 6,
              ),
              child: Row(
                children: [
                  if (available >= 160) ...[
                    Icon(
                      CupertinoIcons.book_fill,
                      size: 14,
                      color: colorScheme.primary.withValues(alpha: 0.85),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: _DocumentTitle(bar: bar, style: titleStyle),
                  ),
                  if (available >= 104)
                    SaveIndicator(
                      savingState: bar.savingState,
                      triggerSave: bar.triggerSave,
                      inline: true,
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _DocumentTitle extends StatefulWidget {
  const _DocumentTitle({required this.bar, required this.style});

  final OpennoteHeaderBar bar;
  final TextStyle style;

  @override
  State<_DocumentTitle> createState() => _DocumentTitleState();
}

class _DocumentTitleState extends State<_DocumentTitle> {
  late bool _editing = widget.bar.needsNaming;

  Widget _label(String text) => Text(
    text,
    overflow: TextOverflow.ellipsis,
    maxLines: 1,
    style: widget.style,
  );

  @override
  Widget build(BuildContext context) {
    final bar = widget.bar;
    if (bar.customTitle case final title?) return _label(title);
    if (!_editing || bar.readOnly) {
      return ValueListenableBuilder(
        valueListenable: bar.filenameTextEditingController,
        builder: (context, value, _) {
          if (bar.readOnly) return _label(value.text);
          return Tooltip(
            message: t.home.renameNote.renameNote,
            child: TextButton(
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                alignment: AlignmentDirectional.centerStart,
                minimumSize: const Size(0, 44),
              ),
              onPressed: () => setState(() => _editing = true),
              child: _label(value.text),
            ),
          );
        },
      );
    }
    return Focus(
      canRequestFocus: false,
      onFocusChange: (focused) {
        if (!focused &&
            mounted &&
            (bar.filenameFormKey.currentState?.validate() ?? true)) {
          setState(() => _editing = false);
        }
      },
      child: Form(
        key: bar.filenameFormKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: TextFormField(
          decoration: const InputDecoration(
            filled: false,
            border: InputBorder.none,
            isDense: true,
            contentPadding: EdgeInsets.zero,
          ),
          style: widget.style,
          controller: bar.filenameTextEditingController,
          onChanged: bar.renameFile,
          autofocus: true,
          textInputAction: TextInputAction.done,
          validator: bar.validateFilename,
        ),
      ),
    );
  }
}

/// Undo/redo, hand mode, add page / fit, export and more menu.
class _RightIsland extends StatelessWidget {
  const _RightIsland({required this.bar, required this.screenWidth});

  final OpennoteHeaderBar bar;
  final double screenWidth;

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final compact = _usesNarrowButtons(screenWidth);
    return OpennoteGlassCapsule(
      height: OpennoteHeaderBar.islandHeight,
      padding: EdgeInsets.symmetric(horizontal: compact ? 2 : 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _HeaderIconButton(
            tooltip: t.editor.toolbar.undo,
            icon: Icons.undo,
            onPressed: (!bar.readOnly && bar.canUndo) ? bar.undo : null,
            haptic: HapticFeedback.lightImpact,
          ),
          _HeaderIconButton(
            tooltip: t.editor.toolbar.redo,
            icon: Icons.redo,
            onPressed: (!bar.readOnly && bar.canRedo) ? bar.redo : null,
            haptic: HapticFeedback.lightImpact,
          ),
          const _HairlineDivider(),
          if (screenWidth >= 420)
            _HeaderIconButton(
              tooltip: bar.isHandScrollMode
                  ? t.editor.header.readingMode
                  : t.editor.header.editingMode,
              icon: bar.isHandScrollMode
                  ? CupertinoIcons.hand_raised_fill
                  : CupertinoIcons.hand_raised,
              color: bar.isHandScrollMode ? colorScheme.primary : null,
              onPressed: bar.onToggleHandScrollMode,
            ),
          if (screenWidth >= 500)
            _HeaderIconButton(
              tooltip: bar.isInfiniteCanvas
                  ? t.editor.canvasHud.fitContent
                  : t.editor.menu.insertPage,
              icon: bar.isInfiniteCanvas
                  ? Icons.fit_screen_rounded
                  : CupertinoIcons.add,
              onPressed: bar.readOnly
                  ? null
                  : (bar.isInfiniteCanvas
                        ? bar.onFitContent
                        : bar.onInsertPage),
            ),
          if (screenWidth >= 540)
            _HeaderIconButton(
              tooltip: t.editor.toolbar.export,
              icon: CupertinoIcons.share,
              onPressed: bar.onExport,
            ),
          _HeaderIconButton(
            tooltip: t.editor.header.moreOptions,
            icon: CupertinoIcons.ellipsis,
            onPressed: bar.onOpenMenu,
          ),
        ],
      ),
    );
  }
}

/// Reduce the spacing between controls on a narrow device.
bool _usesNarrowButtons(double screenWidth) => screenWidth < 700;
