/// Modified with GPT-6 Codex.
/// 🤖 Generated wholely or partially with Gemini 4 Neon (Medium); Google Antigravity
/// 🤖 Modified with Claude Opus 4.6; Google Antigravity
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as p;
import 'package:saber/components/home/floating_selection_dock.dart';
import 'package:saber/components/home/grid_folders.dart';
import 'package:saber/components/home/home_studio_ergonomics.dart';
import 'package:saber/components/home/masonry_files.dart';
import 'package:saber/components/home/new_note_button.dart';
import 'package:saber/components/home/no_files.dart';
import 'package:saber/components/home/notebook_shelf.dart';
import 'package:saber/components/home/path_components.dart';
import 'package:saber/components/home/quick_template_strip.dart';
import 'package:saber/components/home/search_dialog.dart';
import 'package:saber/components/home/studio_filter_bar.dart';
import 'package:saber/components/home/syncing_button.dart';
import 'package:saber/components/home/trash_drop_zone.dart';
import 'package:saber/components/theming/saber_theme.dart';
import 'package:saber/data/file_manager/file_manager.dart';
import 'package:saber/data/prefs.dart';
import 'package:saber/data/routes.dart';
import 'package:saber/i18n/strings.g.dart';

/// Library / Browse studio surface for navigating folders and notebooks.
class BrowsePage extends StatefulWidget {
  const BrowsePage({
    super.key,
    String? path,
    this.topBanner,
    this.proBannerBuilder,
    this.onCreateTemplate,
    this.onProTemplateTap,
  }) : initialPath = path;

  final String? initialPath;

  /// Optional widget displayed at the top of the Browse scroll view.
  final Widget? topBanner;

  /// Optional builder for a contextual Pro upgrade banner.
  final WidgetBuilder? proBannerBuilder;

  /// Optional callback invoked when a free quick-start template is tapped.
  final ValueChanged<QuickTemplateKind>? onCreateTemplate;

  /// Optional callback invoked when a Pro-badged template is tapped.
  final ValueChanged<QuickTemplateKind>? onProTemplateTap;

  @visibleForTesting
  static DirectoryChildren? overrideChildren;

  @override
  State<BrowsePage> createState() => _BrowsePageState();
}

class _BrowsePageState extends State<BrowsePage> {
  DirectoryChildren? children;
  String? path;
  LibraryFilter _activeFilter = LibraryFilter.all;
  LibrarySortOrder _sortOrder = LibrarySortOrder.name;

  final ValueNotifier<List<String>> selectedFiles = ValueNotifier([]);

  @override
  void didUpdateWidget(BrowsePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialPath != oldWidget.initialPath &&
        widget.initialPath != path) {
      path = widget.initialPath;
      _activeFilter = LibraryFilter.all;
      selectedFiles.value = [];
      findChildrenOfPath();
    }
  }

  @override
  void initState() {
    path = widget.initialPath;

    findChildrenOfPath();
    fileWriteSubscription = FileManager.fileWriteStream.stream.listen(
      fileWriteListener,
    );
    selectedFiles.addListener(_setState);
    stows.useNotebookShelf.addListener(_setState);

    super.initState();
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
    if (!event.filePath.startsWith(path ?? '/')) return;
    findChildrenOfPath(fromFileListener: true);
  }

  void _setState() => setState(() {});

  Future findChildrenOfPath({bool fromFileListener = false}) async {
    if (!mounted) return;

    if (fromFileListener) {
      if (GoRouter.maybeOf(context) != null &&
          !GoRouterState.of(
            context,
          ).uri.toString().startsWith(RoutePaths.prefixOfHome))
        return;
    }

    final requestedPath = path;
    final listing =
        BrowsePage.overrideChildren ??
        await FileManager.getChildrenOfDirectory(path ?? '/');

    if (mounted && path == requestedPath)
      setState(
        () => children = listing ?? DirectoryChildren(const [], const []),
      );
  }

  void onDirectoryTap(String folder) {
    selectedFiles.value = [];
    if (folder == '..') {
      path = p.posix.dirname(path ?? '/');
      if (path == '/') path = null;
    } else {
      path = p.posix.join(path ?? '/', folder);
    }
    _activeFilter = LibraryFilter.all;
    context.go(HomeRoutes.browseFilePath(path ?? '/'));
    findChildrenOfPath();
  }

  void onPathComponentTap(String? newPath) {
    selectedFiles.value = [];
    if (newPath == null || newPath.isEmpty || newPath == '/') {
      newPath = null;
    }
    path = newPath;
    _activeFilter = LibraryFilter.all;
    context.go(HomeRoutes.browseFilePath(path ?? '/'));
    findChildrenOfPath();
  }

  Future<void> createFolder(String folderName) async {
    final folderPath = '${path ?? ''}/$folderName';
    await FileManager.createFolder(folderPath);
    findChildrenOfPath();
  }

  void _onFilterChanged(LibraryFilter filter) {
    if (filter == LibraryFilter.recent) {
      final router = GoRouter.maybeOf(context);
      if (router != null) {
        router.go(HomeRoutes.getRoute(0));
        return;
      }
    }
    selectedFiles.value = [];
    setState(() => _activeFilter = filter);
  }

  List<String> _sortedFiles(Iterable<String> rawFiles) {
    final list = rawFiles.toList();
    if (_sortOrder == LibrarySortOrder.name) {
      list.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    } else {
      final recent = stows.recentFiles.value;
      final rank = <String, int>{
        for (var i = 0; i < recent.length; i++)
          p.posix.withoutExtension(recent[i]): i,
      };
      int order(String file) => rank['${path ?? ""}/$file'] ?? recent.length;
      list.sort((a, b) {
        final result = order(a).compareTo(order(b));
        return result != 0
            ? result
            : a.toLowerCase().compareTo(b.toLowerCase());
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
    final folderCrossAxisCount = HomeStudioErgonomics.folderColumnsForWidth(
      width,
    );
    final horizontalPadding = HomeStudioErgonomics.horizontalPaddingForWidth(
      width,
    );
    final isStudioMode = stows.useNotebookShelf.value;
    final resolvedBanner =
        widget.topBanner ?? widget.proBannerBuilder?.call(context);

    final folderNames = _sortedFiles(children?.directories ?? const []);
    final fileNames = _sortedFiles(children?.files ?? const []);
    final fullFilePaths = [
      for (final filePath in fileNames) "${path ?? ""}/$filePath",
    ];

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: RefreshIndicator.adaptive(
              onRefresh: () => Future.wait([
                findChildrenOfPath(),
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
                          t.home.titles.browse,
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
                      if (isCupertino)
                        NewNoteButton(cupertino: true, path: path),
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
                      activeFilter: _activeFilter,
                      onFilterChanged: _onFilterChanged,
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
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: QuickTemplateStrip(
                        createPath: path,
                        compact: true,
                        showHeader: false,
                        onCreateTemplate: widget.onCreateTemplate,
                        onProTemplateTap: widget.onProTemplateTap,
                      ),
                    ),
                  ),
                  const SliverPadding(padding: EdgeInsets.only(top: 6)),
                  SliverToBoxAdapter(
                    child: PathComponents(
                      path,
                      onPathComponentTap: onPathComponentTap,
                      onItemMoved: (item, target) => findChildrenOfPath(),
                    ),
                  ),
                  const SliverPadding(padding: EdgeInsets.only(bottom: 8)),
                  GridFolders(
                    isAtRoot: path?.isEmpty ?? true,
                    currentPath: path,
                    crossAxisCount: folderCrossAxisCount,
                    onTap: onDirectoryTap,
                    onItemMoved: (item, target) => findChildrenOfPath(),
                    createFolder: createFolder,
                    doesFolderExist: (String folderName) {
                      return children?.directories.contains(folderName) ??
                          false;
                    },
                    renameFolder: (String oldName, String newName) async {
                      final oldPath = '${path ?? ''}/$oldName';
                      await FileManager.renameDirectory(oldPath, newName);
                      findChildrenOfPath();
                    },
                    isFolderEmpty: (String folderName) async {
                      final folderPath = '${path ?? ''}/$folderName';
                      final dirChildren =
                          await FileManager.getChildrenOfDirectory(folderPath);
                      return dirChildren?.isEmpty ?? true;
                    },
                    deleteFolder: (String folderName) async {
                      final folderPath = '${path ?? ''}/$folderName';
                      await FileManager.deleteDirectory(folderPath);
                      findChildrenOfPath();
                    },
                    folders: folderNames,
                  ),
                  if (_activeFilter == LibraryFilter.folders) ...[
                    const SliverSafeArea(
                      top: false,
                      sliver: SliverPadding(
                        padding: EdgeInsets.only(bottom: 96),
                      ),
                    ),
                  ] else if (children == null) ...[
                    const SliverToBoxAdapter(
                      child: Center(
                        child: CircularProgressIndicator.adaptive(),
                      ),
                    ),
                  ] else if (isStudioMode) ...[
                    SliverSafeArea(
                      top: false,
                      minimum: EdgeInsets.only(
                        bottom: MediaQuery.paddingOf(context).bottom + 72,
                      ),
                      sliver: SliverToBoxAdapter(
                        child: NotebookShelf(
                          checkExistingFiles: true,
                          directory: path,
                          notes: fullFilePaths,
                          folders: const [],
                          onOpenNote: (note) =>
                              context.push(RoutePaths.editFilePath(note)),
                          onOpenFolder: onDirectoryTap,
                          onMoveItem: (item, target) => findChildrenOfPath(),
                          onDeleteNote: (note) => findChildrenOfPath(),
                          onRenameNote: (oldPath, newName) =>
                              findChildrenOfPath(),
                          onCreateNote: (note) {
                            context
                                .push(RoutePaths.editFilePath(note))
                                .then((_) => findChildrenOfPath());
                          },
                        ),
                      ),
                    ),
                  ] else if (children!.isEmpty) ...[
                    SliverSafeArea(
                      top: false,
                      sliver: SliverToBoxAdapter(
                        child: NoFiles(currentPath: path),
                      ),
                    ),
                  ] else ...[
                    SliverSafeArea(
                      top: false,
                      minimum: EdgeInsets.only(
                        top: 8,
                        bottom: MediaQuery.paddingOf(context).bottom + 72,
                      ),
                      sliver: MasonryFiles(
                        crossAxisCount: crossAxisCount,
                        files: fullFilePaths,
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
                onItemDeleted: (deletedPath) => findChildrenOfPath(),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: isCupertino
          ? null
          : NewNoteButton(cupertino: false, path: path),
      bottomNavigationBar: selectedFiles.value.isEmpty
          ? null
          : FloatingSelectionDock(
              selectedFiles: selectedFiles.value,
              unselectNotes: () => selectedFiles.value = [],
            ),
    );
  }
}
