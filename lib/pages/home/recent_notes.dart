/// Modified with GPT-6 Codex.
/// 🤖 Generated wholely or partially with Gemini 4 Neon (Medium); Google Antigravity
/// 🤖 Modified with Claude Opus 4.6; Google Antigravity
library;

import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:logging/logging.dart';
import 'package:saber/components/home/floating_selection_dock.dart';
import 'package:saber/components/home/home_studio_ergonomics.dart';
import 'package:saber/components/home/masonry_files.dart';
import 'package:saber/components/home/new_note_button.dart';
import 'package:saber/components/home/notebook_shelf.dart';
import 'package:saber/components/home/quick_template_strip.dart';
import 'package:saber/components/home/search_dialog.dart';
import 'package:saber/components/home/studio_filter_bar.dart';
import 'package:saber/components/home/syncing_button.dart';
import 'package:saber/components/home/trash_drop_zone.dart';
import 'package:saber/components/home/welcome.dart';
import 'package:saber/components/theming/saber_theme.dart';
import 'package:saber/data/file_manager/file_manager.dart';
import 'package:saber/data/prefs.dart';
import 'package:saber/data/routes.dart';
import 'package:saber/i18n/strings.g.dart';

/// Home / Recent Notes studio surface featuring quick-start templates, inline
/// search & filter chips, optional Pro banner slot, and Shelf/Grid views.
class RecentPage extends StatefulWidget {
  const RecentPage({
    super.key,
    this.topBanner,
    this.proBannerBuilder,
    this.onCreateTemplate,
    this.onProTemplateTap,
  });

  /// Optional widget displayed at the top of the scroll view (e.g. promo banner).
  final Widget? topBanner;

  /// Optional builder for a contextual Pro upgrade banner.
  final WidgetBuilder? proBannerBuilder;

  /// Optional callback invoked when a free quick-start template is tapped.
  final ValueChanged<QuickTemplateKind>? onCreateTemplate;

  /// Optional callback invoked when a Pro-badged template is tapped.
  final ValueChanged<QuickTemplateKind>? onProTemplateTap;

  @override
  State<RecentPage> createState() => _RecentPageState();
}

class _RecentPageState extends State<RecentPage> {
  final List<String> filePaths = [];
  var failed = false;
  LibrarySortOrder _sortOrder = LibrarySortOrder.recent;

  final ValueNotifier<List<String>> selectedFiles = ValueNotifier([]);
  final log = Logger('RecentPage');

  /// Mitigates a bug where files got imported starting with `null/` instead of `/`.
  void moveIncorrectlyImportedFiles() async {
    for (final filePath in stows.recentFiles.value) {
      if (filePath.startsWith('/')) continue;

      final String newFilePath;
      if (filePath.startsWith('null/')) {
        newFilePath = await FileManager.suffixFilePathToMakeItUnique(
          filePath.substring('null'.length),
        );
      } else {
        newFilePath = await FileManager.suffixFilePathToMakeItUnique(
          '/$filePath',
        );
      }

      log.warning(
        'Found incorrectly imported file at `$filePath`; moving to `$newFilePath`',
      );
      await FileManager.moveFile(filePath, newFilePath);
    }
  }

  @override
  void initState() {
    findRecentlyAccessedNotes();
    fileWriteSubscription = FileManager.fileWriteStream.stream.listen(
      fileWriteListener,
    );
    selectedFiles.addListener(_setState);
    stows.useNotebookShelf.addListener(_setState);

    super.initState();
    moveIncorrectlyImportedFiles();
  }

  @override
  void dispose() {
    selectedFiles.dispose();
    stows.useNotebookShelf.removeListener(_setState);
    fileWriteSubscription?.cancel();
    super.dispose();
  }

  StreamSubscription? fileWriteSubscription;
  void fileWriteListener(FileOperation event) {
    findRecentlyAccessedNotes(fromFileListener: true);
  }

  void _setState() => setState(() {});

  Future findRecentlyAccessedNotes({bool fromFileListener = false}) async {
    if (!mounted) return;

    if (fromFileListener) {
      if (GoRouter.maybeOf(context) != null &&
          !GoRouterState.of(
            context,
          ).uri.toString().startsWith(RoutePaths.prefixOfHome))
        return;
    }

    final children = await FileManager.getRecentlyAccessed();
    filePaths.clear();
    if (children.isEmpty) {
      failed = true;
    } else {
      failed = false;
      filePaths.addAll(children);
    }

    if (mounted) setState(() {});
  }

  List<String> get _visibleFilePaths {
    final list = List<String>.of(filePaths);
    if (_sortOrder == LibrarySortOrder.name) {
      list.sort((a, b) {
        final nameA = a.substring(a.lastIndexOf('/') + 1).toLowerCase();
        final nameB = b.substring(b.lastIndexOf('/') + 1).toLowerCase();
        return nameA.compareTo(nameB);
      });
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final platform = theme.platform;
    final isCupertino = platform.isCupertino;
    final width = MediaQuery.sizeOf(context).width;
    final crossAxisCount = HomeStudioErgonomics.gridColumnsForWidth(width);
    final horizontalPadding = HomeStudioErgonomics.horizontalPaddingForWidth(
      width,
    );
    final isStudioMode = stows.useNotebookShelf.value;
    final visibleFiles = _visibleFilePaths;
    final resolvedBanner =
        widget.topBanner ?? widget.proBannerBuilder?.call(context);

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: RefreshIndicator.adaptive(
              onRefresh: () => Future.wait([
                findRecentlyAccessedNotes(),
                Future.delayed(const Duration(milliseconds: 500)),
              ]),
              child: CustomScrollView(
                physics: HomeStudioErgonomics.scrollPhysicsFor(platform),
                slivers: [
                  SliverAppBar(
                    collapsedHeight: 56,
                    expandedHeight: MediaQuery.sizeOf(context).height < 520
                        ? 56
                        : 82,
                    pinned: true,
                    stretch: isCupertino,
                    scrolledUnderElevation: 0,
                    backgroundColor: theme.scaffoldBackgroundColor.withValues(
                      alpha: 0.94,
                    ),
                    surfaceTintColor: Colors.transparent,
                    shape: Border(
                      bottom: HomeStudioErgonomics.cardHairlineBorder(
                        colorScheme,
                        alpha: 0.34,
                      ),
                    ),
                    flexibleSpace: FlexibleSpaceBar(
                      title: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          t.home.titles.home,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: colorScheme.onSurface,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.65,
                          ),
                        ),
                      ),
                      centerTitle: false,
                      titlePadding: EdgeInsetsDirectional.only(
                        start: horizontalPadding,
                        bottom: 13,
                        end:
                            (isCupertino ? 56 : 0) +
                            (stows.loggedIn ? 48.0 : 0),
                      ),
                    ),
                    actions: [
                      ListenableBuilder(
                        listenable: stows.username,
                        builder: (context, _) => stows.loggedIn
                            ? const SyncingButton()
                            : const SizedBox.shrink(),
                      ),
                      if (isCupertino) const NewNoteButton(cupertino: true),
                      const SizedBox(width: 8),
                    ],
                  ),
                  if (resolvedBanner != null)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          horizontalPadding,
                          14,
                          horizontalPadding,
                          4,
                        ),
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 720),
                            child: resolvedBanner,
                          ),
                        ),
                      ),
                    ),
                  SliverToBoxAdapter(
                    child: StudioFilterBar(
                      sortOrder: _sortOrder,
                      onSortChanged: (order) =>
                          setState(() => _sortOrder = order),
                      isStudioMode: isStudioMode,
                      onToggleViewMode: () {
                        selectedFiles.value = [];
                        stows.useNotebookShelf.value =
                            !stows.useNotebookShelf.value;
                      },
                      onSearchTap: () => SearchDialog.show(context),
                    ),
                  ),
                  if (!failed)
                    SliverToBoxAdapter(
                      child: QuickTemplateStrip(
                        compact: MediaQuery.sizeOf(context).shortestSide < 600,
                        onCreateTemplate: widget.onCreateTemplate,
                        onProTemplateTap: widget.onProTemplateTap,
                      ),
                    ),
                  if (failed) ...[
                    SliverSafeArea(
                      top: false,
                      sliver: SliverToBoxAdapter(
                        child: Welcome(
                          onCreateTemplate: widget.onCreateTemplate,
                          onProTemplateTap: widget.onProTemplateTap,
                        ),
                      ),
                    ),
                  ] else if (isStudioMode && visibleFiles.isNotEmpty) ...[
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          horizontalPadding + 2,
                          18,
                          horizontalPadding + 2,
                          4,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              isCupertino
                                  ? CupertinoIcons.book_fill
                                  : Icons.auto_stories_rounded,
                              size: 16,
                              color: colorScheme.primary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Notebooks',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -0.3,
                                  color: colorScheme.onSurface,
                                ),
                              ),
                            ),
                            Text(
                              '${visibleFiles.length}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                                color: colorScheme.onSurfaceVariant.withValues(
                                  alpha: 0.78,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SliverSafeArea(
                      top: false,
                      minimum: EdgeInsets.only(
                        bottom: MediaQuery.paddingOf(context).bottom + 72,
                      ),
                      sliver: SliverToBoxAdapter(
                        child: NotebookShelf(
                          checkExistingFiles: true,
                          notes: visibleFiles,
                          folders: const [],
                          onOpenNote: (note) =>
                              context.push(RoutePaths.editFilePath(note)),
                          onOpenFolder: (_) {},
                          onDeleteNote: (note) => findRecentlyAccessedNotes(),
                          onRenameNote: (oldPath, newName) =>
                              findRecentlyAccessedNotes(),
                          onCreateNote: (note) =>
                              context.push(RoutePaths.editFilePath(note)),
                        ),
                      ),
                    ),
                  ] else ...[
                    SliverSafeArea(
                      top: false,
                      minimum: EdgeInsets.only(
                        top: 6,
                        bottom: MediaQuery.paddingOf(context).bottom + 72,
                      ),
                      sliver: MasonryFiles(
                        crossAxisCount: crossAxisCount,
                        files: visibleFiles,
                        selectedFiles: selectedFiles,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 16,
            child: Center(
              child: TrashDropZone(
                onItemDeleted: (deletedPath) => findRecentlyAccessedNotes(),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: isCupertino
          ? null
          : const NewNoteButton(cupertino: false),
      bottomNavigationBar: selectedFiles.value.isEmpty
          ? null
          : FloatingSelectionDock(
              selectedFiles: selectedFiles.value,
              unselectNotes: () => selectedFiles.value = [],
            ),
    );
  }
}
