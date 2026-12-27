/// Modified with GPT-6 Codex.
/// 🤖 Generated wholely or partially with Google Antigravity
/// 🤖 Generated wholely or partially with Grok 4.7
/// 🤖 Generated wholely or partially with Gemini 4 Neon (Medium); Google Antigravity
/// 🤖 Modified with Claude Opus 4.6; Google Antigravity
library;

import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:saber/components/design_system/opennote_tokens.dart';
import 'package:saber/components/files/move_item.dart';
import 'package:saber/components/home/delete_folder_button.dart';
import 'package:saber/components/home/delete_note_button.dart';
import 'package:saber/components/home/home_studio_ergonomics.dart';
import 'package:saber/components/home/rename_folder_button.dart';
import 'package:saber/components/home/rename_note_button.dart';
import 'package:saber/components/theming/adaptive_alert_dialog.dart';
import 'package:saber/components/theming/saber_theme.dart';
import 'package:saber/data/file_manager/file_manager.dart';
import 'package:saber/data/file_manager/item_drag_state.dart';
import 'package:saber/data/file_manager/note_paths.dart';
import 'package:saber/data/haptics/apple_haptics.dart';
import 'package:saber/i18n/strings.g.dart';

/// Notebooks as covers on a shelf.
///
/// Tapping a cover calls [onOpenNote]. Tapping a folder calls [onOpenFolder].
/// Creating a notebook calls [onCreateNote] with its path so the shelf can
/// show it.
class NotebookShelf extends StatelessWidget {
  const NotebookShelf({
    super.key,
    required this.notes,
    required this.folders,
    required this.onOpenNote,
    required this.onOpenFolder,
    required this.onCreateNote,
    this.checkExistingFiles = false,
    this.directory,
    this.onMoveItem,
    this.onDeleteNote,
    this.onRenameNote,
    this.onDeleteFolder,
    this.onRenameFolder,
    this.doesFolderExist,
    this.isFolderEmpty,
  });

  /// Note paths to show as covers.
  final List<String> notes;

  /// Checks storage for names outside the displayed subset of notebooks.
  final bool checkExistingFiles;

  /// Folder names in the current directory.
  final List<String> folders;

  /// Directory the new notebook is created in. Null means the library root.
  final String? directory;

  final ValueChanged<String> onOpenNote;
  final ValueChanged<String> onOpenFolder;

  /// Called with the path of a notebook the user just created.
  final ValueChanged<String> onCreateNote;

  /// Called when an item is dropped and moved into a folder on the shelf.
  final void Function(String itemPath, String targetFolderPath)? onMoveItem;

  /// Called when a notebook is deleted from the shelf.
  final void Function(String notePath)? onDeleteNote;

  /// Called when a notebook is renamed.
  final void Function(String oldPath, String newName)? onRenameNote;

  /// Called when a folder is deleted from the shelf.
  final void Function(String folderName)? onDeleteFolder;

  /// Called when a folder is renamed.
  final void Function(String oldName, String newName)? onRenameFolder;

  /// Check whether a folder name already exists.
  final bool Function(String folderName)? doesFolderExist;

  /// Check whether a folder is empty before deletion.
  final Future<bool> Function(String folderName)? isFolderEmpty;

  static const _coverColors = <Color>[
    Color(0xFF2B4C7E), // Royal Moleskine Navy
    Color(0xFF2E6F56), // Forest Sage
    Color(0xFF8C3A3A), // Wine Burgundy
    Color(0xFF7A4F82), // Plum Moleskine
    Color(0xFF8D5B2C), // Saddle Leather
    Color(0xFF37474F), // Slate Charcoal
    Color(0xFF1B6B76), // Deep Teal
  ];

  String pathFor(String name) {
    final dir = directory;
    if (dir == null || dir.isEmpty || dir == '/') return '/$name';
    return '$dir/$name';
  }

  Future<void> _create(BuildContext context) async {
    unawaited(AppleHaptics.light());
    final chosen = await showDialog<String>(
      context: context,
      builder: (context) => _NewNotebookDialog(
        validate: (name) {
          final error = FileManager.validateFilename(name);
          if (error != null) return error;
          final path = pathFor(name);
          if (NotePaths.isReserved(path))
            return t.home.renameNote.noteNameReserved;
          if (notes.contains(path) ||
              (checkExistingFiles &&
                  (FileManager.doesFileExist(path + NotePaths.extension) ||
                      FileManager.doesFileExist(
                        path + NotePaths.extensionOldJson,
                      )))) {
            return t.home.renameNote.noteNameExists;
          }
          return null;
        },
      ),
    );
    if (!context.mounted || chosen == null || chosen.isEmpty) return;
    unawaited(AppleHaptics.medium());
    onCreateNote(pathFor(chosen));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isCupertino = theme.platform.isCupertino;
    final isDark = scheme.brightness == Brightness.dark;
    final horizontalPadding = HomeStudioErgonomics.horizontalPaddingForWidth(
      MediaQuery.sizeOf(context).width,
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(
        horizontalPadding,
        10,
        horizontalPadding,
        24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (folders.isNotEmpty) ...[
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final folder in folders)
                  DragTarget<String>(
                    onWillAcceptWithDetails: (details) {
                      final sourcePath = details.data;
                      final targetFolderPath = pathFor(folder);
                      if (sourcePath == targetFolderPath) return false;
                      if (targetFolderPath.startsWith('$sourcePath/')) {
                        return false;
                      }
                      final sourceParent = sourcePath.substring(
                        0,
                        sourcePath.lastIndexOf('/'),
                      );
                      final normalizedParent = sourceParent.isEmpty
                          ? '/'
                          : sourceParent;
                      if (targetFolderPath == normalizedParent) {
                        return false;
                      }
                      return true;
                    },
                    onAcceptWithDetails: (details) => moveDroppedItem(
                      context,
                      details.data,
                      pathFor(folder),
                      onMoved: onMoveItem,
                    ),
                    builder: (context, candidateData, rejectedData) {
                      final isHovered = candidateData.isNotEmpty;
                      return ActionChip(
                        key: ValueKey('shelf-folder-$folder'),
                        avatar: Icon(
                          isCupertino
                              ? CupertinoIcons.folder_fill
                              : Icons.folder_rounded,
                          size: 17,
                          color: scheme.primary,
                        ),
                        label: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              folder,
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                letterSpacing: -0.1,
                                color: scheme.onSurface,
                              ),
                            ),
                            const SizedBox(width: 4),
                            PopupMenuButton<String>(
                              iconSize: 15,
                              padding: EdgeInsets.zero,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                                side: HomeStudioErgonomics.cardHairlineBorder(
                                  scheme,
                                ),
                              ),
                              icon: Icon(
                                isCupertino
                                    ? CupertinoIcons.ellipsis
                                    : Icons.more_vert_rounded,
                                size: 15,
                                color: scheme.onSurfaceVariant,
                              ),
                              onOpened: () => unawaited(AppleHaptics.light()),
                              onSelected: (value) async {
                                unawaited(AppleHaptics.selection());
                                if (value == 'open') {
                                  onOpenFolder(folder);
                                } else if (value == 'rename') {
                                  await RenameFolderButton.showRenameDialog(
                                    context,
                                    folderName: folder,
                                    doesFolderExist:
                                        doesFolderExist ?? (_) => false,
                                    renameFolder: (newName) async {
                                      onRenameFolder?.call(folder, newName);
                                    },
                                  );
                                } else if (value == 'delete') {
                                  await DeleteFolderButton.showDeleteDialog(
                                    context,
                                    folderName: folder,
                                    deleteFolder: (name) async {
                                      onDeleteFolder?.call(name);
                                    },
                                    isFolderEmpty:
                                        isFolderEmpty ?? (_) async => true,
                                  );
                                }
                              },
                              itemBuilder: (context) => [
                                PopupMenuItem(
                                  value: 'open',
                                  child: Row(
                                    children: [
                                      Icon(
                                        isCupertino
                                            ? CupertinoIcons.folder_open
                                            : Icons.folder_open_rounded,
                                        size: 18,
                                      ),
                                      const SizedBox(width: 10),
                                      const Text('Open Folder'),
                                    ],
                                  ),
                                ),
                                PopupMenuItem(
                                  value: 'rename',
                                  child: Row(
                                    children: [
                                      Icon(
                                        isCupertino
                                            ? CupertinoIcons.pencil
                                            : Icons.edit_square,
                                        size: 18,
                                      ),
                                      const SizedBox(width: 10),
                                      Text(t.home.renameFolder.renameFolder),
                                    ],
                                  ),
                                ),
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Row(
                                    children: [
                                      Icon(
                                        isCupertino
                                            ? CupertinoIcons.trash
                                            : Icons.delete_forever_rounded,
                                        size: 18,
                                        color: scheme.error,
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        t.home.deleteFolder.deleteFolder,
                                        style: TextStyle(color: scheme.error),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        backgroundColor: isHovered
                            ? scheme.primary.withValues(alpha: 0.16)
                            : OpennoteTokens.cardSurface(scheme.brightness),
                        side: isHovered
                            ? BorderSide(color: scheme.primary, width: 1.5)
                            : HomeStudioErgonomics.cardHairlineBorder(scheme),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        onPressed: () {
                          unawaited(AppleHaptics.selection());
                          onOpenFolder(folder);
                        },
                      );
                    },
                  ),
              ],
            ),
            const SizedBox(height: 16),
          ],
          Wrap(
            spacing: 18,
            runSpacing: 22,
            crossAxisAlignment: WrapCrossAlignment.end,
            children: [
              for (final note in notes)
                _NotebookCover(
                  key: ValueKey('shelf-cover-$note'),
                  filePath: note,
                  title: _title(note),
                  color:
                      _coverColors[note.hashCode.abs() % _coverColors.length],
                  onTap: () {
                    unawaited(AppleHaptics.light());
                    onOpenNote(note);
                  },
                  onDelete: () => onDeleteNote?.call(note),
                  onRename: (name) => onRenameNote?.call(note, name),
                ),
              _NewNotebook(onTap: () => _create(context)),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            height: 10,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: isDark
                    ? [const Color(0xFF282B33), const Color(0xFF1A1D24)]
                    : [const Color(0xFFF3EFE6), const Color(0xFFE5DFD2)],
              ),
              borderRadius: BorderRadius.circular(5),
              border: Border.fromBorderSide(
                HomeStudioErgonomics.cardHairlineBorder(scheme),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.34 : 0.06),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _title(String path) {
    final slash = path.lastIndexOf('/');
    if (slash == -1 || slash == path.length - 1) return path;
    return path.substring(slash + 1);
  }
}

class _NotebookCover extends StatelessWidget {
  const _NotebookCover({
    super.key,
    required this.filePath,
    required this.title,
    required this.color,
    required this.onTap,
    this.onDelete,
    this.onRename,
  });

  final String filePath;
  final String title;
  final Color color;
  final VoidCallback onTap;
  final VoidCallback? onDelete;
  final ValueChanged<String>? onRename;

  static const _bookRadius = BorderRadius.only(
    topLeft: Radius.circular(4),
    bottomLeft: Radius.circular(4),
    topRight: Radius.circular(10),
    bottomRight: Radius.circular(10),
  );

  Widget _buildCoverContent(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final errorColor = scheme.error;
    final isCupertino = theme.platform.isCupertino;

    return SizedBox(
      width: 106,
      height: 142,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.lerp(color, Colors.white, 0.08)!,
              color,
              Color.lerp(color, Colors.black, 0.14)!,
            ],
          ),
          borderRadius: _bookRadius,
          border: Border.all(
            color: Colors.black.withValues(alpha: 0.14),
            width: 0.5,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x2E000000),
              blurRadius: 12,
              offset: Offset(0, 6),
            ),
            BoxShadow(
              color: Color(0x14000000),
              blurRadius: 3,
              offset: Offset(1, 2),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Left spine crease gradient
            const Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              width: 12,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(4),
                    bottomLeft: Radius.circular(4),
                  ),
                  gradient: LinearGradient(
                    colors: [
                      Color(0x40000000),
                      Color(0x18000000),
                      Color(0x24FFFFFF),
                    ],
                  ),
                ),
              ),
            ),
            // Warm cream paper-edge stack on right
            const Positioned(
              right: 0,
              top: 4,
              bottom: 4,
              width: 4,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFFE6DEC9), Color(0xFFFAF6EE)],
                  ),
                  borderRadius: BorderRadius.only(
                    topRight: Radius.circular(8),
                    bottomRight: Radius.circular(8),
                  ),
                ),
              ),
            ),
            // Subtle top specular highlight
            const Positioned(
              left: 12,
              right: 6,
              top: 0.5,
              height: 0.5,
              child: ColoredBox(color: Color(0x36FFFFFF)),
            ),
            // Refined paper title label card
            Center(
              child: Container(
                margin: const EdgeInsets.fromLTRB(18, 18, 12, 16),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
                decoration: BoxDecoration(
                  color: const Color(0xFFFDFBF7),
                  borderRadius: BorderRadius.circular(5),
                  border: Border.all(
                    color: const Color(0xFFDCD6CA),
                    width: 0.5,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x1F000000),
                      blurRadius: 4,
                      offset: Offset(0, 1.5),
                    ),
                  ],
                ),
                child: Text(
                  title,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF28241E),
                    letterSpacing: -0.1,
                    height: 1.22,
                  ),
                ),
              ),
            ),
            // Top-right 3-dots action menu button
            Positioned(
              top: 5,
              right: 6,
              child: Material(
                color: Colors.transparent,
                child: PopupMenuButton<String>(
                  iconSize: 15,
                  padding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: HomeStudioErgonomics.cardHairlineBorder(scheme),
                  ),
                  constraints: const BoxConstraints(minWidth: 156),
                  icon: Container(
                    padding: const EdgeInsets.all(3.5),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.26),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isCupertino
                          ? CupertinoIcons.ellipsis
                          : Icons.more_vert_rounded,
                      size: 13,
                      color: Colors.white,
                    ),
                  ),
                  onOpened: () => unawaited(AppleHaptics.light()),
                  onSelected: (value) async {
                    unawaited(AppleHaptics.selection());
                    if (value == 'open') {
                      onTap();
                    } else if (value == 'rename') {
                      await RenameNoteButton.showRenameDialog(
                        context,
                        existingPath: filePath,
                        onNameChanged: onRename,
                      );
                    } else if (value == 'delete') {
                      await DeleteNoteButton.showDeleteDialog(
                        context,
                        filesToDelete: [filePath],
                        onDeleted: onDelete,
                      );
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'open',
                      child: Row(
                        children: [
                          Icon(
                            isCupertino
                                ? CupertinoIcons.book
                                : Icons.launch_rounded,
                            size: 18,
                          ),
                          const SizedBox(width: 10),
                          const Text('Open Notebook'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'rename',
                      child: Row(
                        children: [
                          Icon(
                            isCupertino
                                ? CupertinoIcons.pencil
                                : Icons.edit_square,
                            size: 18,
                          ),
                          const SizedBox(width: 10),
                          Text(t.home.renameNote.renameNote),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(
                            isCupertino
                                ? CupertinoIcons.trash
                                : Icons.delete_forever_rounded,
                            size: 18,
                            color: errorColor,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            t.home.deleteNote,
                            style: TextStyle(color: errorColor),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final platform = Theme.of(context).platform;
    final bookWidget = TactilePressScale(
      pressedScale: 0.96,
      child: InkWell(
        onTap: onTap,
        splashFactory: HomeStudioErgonomics.splashFactoryFor(platform),
        borderRadius: _bookRadius,
        child: _buildCoverContent(context),
      ),
    );

    final feedbackWidget = Material(
      color: Colors.transparent,
      elevation: 8,
      borderRadius: _bookRadius,
      child: Transform.scale(scale: 0.92, child: _buildCoverContent(context)),
    );

    return RepaintBoundary(
      child: LongPressDraggable<String>(
        data: filePath,
        delay: const Duration(milliseconds: 220),
        onDragStarted: () {
          unawaited(AppleHaptics.medium());
          ItemDragState.startDrag(filePath);
        },
        onDragEnd: (_) => ItemDragState.endDrag(),
        onDraggableCanceled: (_, _) => ItemDragState.endDrag(),
        onDragCompleted: () => ItemDragState.endDrag(),
        feedback: feedbackWidget,
        childWhenDragging: Opacity(opacity: 0.4, child: bookWidget),
        child: bookWidget,
      ),
    );
  }
}

class _NewNotebookDialog extends StatefulWidget {
  const _NewNotebookDialog({required this.validate});
  final String? Function(String) validate;

  @override
  State<_NewNotebookDialog> createState() => _NewNotebookDialogState();
}

class _NewNotebookDialogState extends State<_NewNotebookDialog> {
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  String? _error;

  void _submit() {
    final name = _name.text.trim();
    final error = widget.validate(name);
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    Navigator.pop(context, name);
  }

  @override
  Widget build(BuildContext context) {
    final isCupertino = Theme.of(context).platform.isCupertino;
    return AdaptiveAlertDialog(
      title: Text(t.home.shelf.newNotebook),
      content: Padding(
        padding: EdgeInsets.only(top: isCupertino ? 10 : 0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isCupertino)
              CupertinoTextField(
                key: const ValueKey('shelf-notebook-name'),
                controller: _name,
                autofocus: true,
                placeholder: t.home.shelf.notebookName,
                clearButtonMode: OverlayVisibilityMode.editing,
                onChanged: (_) {
                  if (_error != null) setState(() => _error = null);
                },
                onSubmitted: (_) => _submit(),
              )
            else
              TextField(
                key: const ValueKey('shelf-notebook-name'),
                controller: _name,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: t.home.shelf.notebookName,
                ),
                onChanged: (_) {
                  if (_error != null) setState(() => _error = null);
                },
                onSubmitted: (_) => _submit(),
              ),
            if (_error != null)
              Semantics(
                liveRegion: true,
                child: Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
          ],
        ),
      ),
      actions: [
        CupertinoDialogAction(
          onPressed: () => Navigator.pop(context),
          child: Text(t.common.cancel),
        ),
        CupertinoDialogAction(
          isDefaultAction: true,
          onPressed: _submit,
          child: Text(
            t.home.newFolder.create,
            key: const ValueKey('shelf-create-confirm'),
          ),
        ),
      ],
    );
  }
}

class _NewNotebook extends StatelessWidget {
  const _NewNotebook({required this.onTap});

  final VoidCallback onTap;

  static const _bookRadius = BorderRadius.only(
    topLeft: Radius.circular(4),
    bottomLeft: Radius.circular(4),
    topRight: Radius.circular(10),
    bottomRight: Radius.circular(10),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final platform = theme.platform;
    final isCupertino = platform.isCupertino;

    return TactilePressScale(
      pressedScale: 0.96,
      child: InkWell(
        key: const ValueKey('shelf-new-notebook'),
        onTap: onTap,
        splashFactory: HomeStudioErgonomics.splashFactoryFor(platform),
        borderRadius: _bookRadius,
        child: SizedBox(
          width: 106,
          height: 142,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: OpennoteTokens.cardSurface(
                scheme.brightness,
              ).withValues(alpha: 0.85),
              borderRadius: _bookRadius,
              border: Border.fromBorderSide(
                HomeStudioErgonomics.cardHairlineBorder(scheme, alpha: 0.85),
              ),
              boxShadow: HomeStudioErgonomics.paperCardShadow(
                scheme.brightness,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: scheme.primary.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isCupertino ? CupertinoIcons.add : Icons.add_rounded,
                    color: scheme.primary,
                    size: 20,
                  ),
                ),
                const SizedBox(height: 10),
                Flexible(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      t.home.shelf.newNotebook,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.1,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
