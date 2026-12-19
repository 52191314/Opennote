/// 🤖 Generated wholely or partially with Gemini 4 Neon (Medium); Google Antigravity
/// 🤖 Modified with Claude Opus 4.6; Google Antigravity
library;

import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:saber/components/home/delete_note_button.dart';
import 'package:saber/components/home/home_studio_ergonomics.dart';
import 'package:saber/components/home/rename_note_button.dart';
import 'package:saber/components/theming/saber_theme.dart';
import 'package:saber/data/editor/editor_core_info.dart';
import 'package:saber/data/editor/editor_exporter.dart';
import 'package:saber/data/file_manager/file_manager.dart';
import 'package:saber/data/haptics/apple_haptics.dart';
import 'package:saber/i18n/strings.g.dart';

/// Metadata footer for a notebook preview card, displaying its title, optional
/// folder subtitle, subtle relative timestamp, and contextual action menu.
class PreviewCardFooter extends StatelessWidget {
  const PreviewCardFooter({
    super.key,
    required this.filePath,
    required this.displayName,
    required this.isSelected,
    required this.onToggleSelection,
    this.subtitle,
    this.timestamp,
  });

  final String filePath;
  final String displayName;
  final bool isSelected;
  final VoidCallback onToggleSelection;
  final String? subtitle;

  /// Optional relative last-modified timestamp (e.g. `Today`, `2h ago`).
  final String? timestamp;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final hasSubtitle = subtitle != null && subtitle!.isNotEmpty;
    final hasTimestamp = timestamp != null && timestamp!.isNotEmpty;
    final metaColor = colorScheme.onSurfaceVariant.withValues(alpha: 0.78);

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 9, 4, 9),
      decoration: BoxDecoration(
        border: Border(
          top: HomeStudioErgonomics.cardHairlineBorder(
            colorScheme,
            alpha: 0.34,
          ),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.start,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.2,
                    height: 1.25,
                    color: colorScheme.onSurface,
                  ),
                ),
                if (hasSubtitle || hasTimestamp) ...[
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      if (hasSubtitle)
                        Flexible(
                          child: Text(
                            subtitle!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              letterSpacing: -0.05,
                              color: metaColor,
                            ),
                          ),
                        ),
                      if (hasSubtitle && hasTimestamp)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Text(
                            '·',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: metaColor.withValues(alpha: 0.65),
                            ),
                          ),
                        ),
                      if (hasTimestamp)
                        Text(
                          timestamp!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w400,
                            fontFeatures: const [FontFeature.tabularFigures()],
                            color: metaColor,
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          PreviewCardActionMenu(
            filePath: filePath,
            isSelected: isSelected,
            onToggleSelection: onToggleSelection,
          ),
        ],
      ),
    );
  }
}

/// Overflow menu for a notebook preview card with Select, Rename, Export PDF,
/// and Delete actions.
class PreviewCardActionMenu extends StatelessWidget {
  const PreviewCardActionMenu({
    super.key,
    required this.filePath,
    required this.isSelected,
    required this.onToggleSelection,
  });

  final String filePath;
  final bool isSelected;
  final VoidCallback onToggleSelection;

  Future<void> _exportPdf(BuildContext context) async {
    final coreInfo = await EditorCoreInfo.loadFromFilePath(filePath);
    if (!context.mounted) return;
    final pdfDoc = await EditorExporter.generatePdf(coreInfo, context);
    final pdfBytes = await pdfDoc.save();
    if (!context.mounted) return;
    final fileName = filePath.substring(filePath.lastIndexOf('/') + 1);
    await FileManager.exportFile('$fileName.pdf', pdfBytes, context: context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isCupertino = theme.platform.isCupertino;

    return Material(
      color: Colors.transparent,
      child: PopupMenuButton<String>(
        iconSize: 18,
        padding: EdgeInsets.zero,
        tooltip: 'Notebook options',
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: HomeStudioErgonomics.cardHairlineBorder(colorScheme),
        ),
        constraints: const BoxConstraints(minWidth: 168),
        icon: Icon(
          isCupertino ? CupertinoIcons.ellipsis : Icons.more_vert_rounded,
          size: 18,
          color: colorScheme.onSurfaceVariant.withValues(alpha: 0.82),
        ),
        onOpened: () => unawaited(AppleHaptics.light()),
        onSelected: (value) async {
          unawaited(AppleHaptics.selection());
          switch (value) {
            case 'select':
              onToggleSelection();
            case 'rename':
              await RenameNoteButton.showRenameDialog(
                context,
                existingPath: filePath,
              );
            case 'export_pdf':
              await _exportPdf(context);
            case 'delete':
              await DeleteNoteButton.showDeleteDialog(
                context,
                filesToDelete: [filePath],
              );
          }
        },
        itemBuilder: (context) => [
          PopupMenuItem(
            value: 'select',
            child: Row(
              children: [
                Icon(
                  isCupertino
                      ? (isSelected
                            ? CupertinoIcons.checkmark_circle_fill
                            : CupertinoIcons.checkmark_circle)
                      : (isSelected
                            ? Icons.check_box_rounded
                            : Icons.check_box_outline_blank_rounded),
                  size: 18,
                ),
                const SizedBox(width: 10),
                Text(isSelected ? 'Deselect' : 'Select'),
              ],
            ),
          ),
          PopupMenuItem(
            value: 'rename',
            child: Row(
              children: [
                Icon(
                  isCupertino ? CupertinoIcons.pencil : Icons.edit_square,
                  size: 18,
                ),
                const SizedBox(width: 10),
                Text(t.home.renameNote.renameNote),
              ],
            ),
          ),
          PopupMenuItem(
            value: 'export_pdf',
            child: Row(
              children: [
                Icon(
                  isCupertino ? CupertinoIcons.share : Icons.ios_share_rounded,
                  size: 18,
                ),
                const SizedBox(width: 10),
                Text('${t.home.tooltips.exportNote} (PDF)'),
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
                  color: colorScheme.error,
                ),
                const SizedBox(width: 10),
                Text(
                  t.home.deleteNote,
                  style: TextStyle(color: colorScheme.error),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
