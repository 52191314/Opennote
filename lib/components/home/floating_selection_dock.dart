/// 🤖 Generated wholely or partially with Gemini 4 Neon (Medium); Google Antigravity
/// 🤖 Modified with Claude Opus 4.6; Google Antigravity
library;

import 'dart:async';

import 'package:collapsible/collapsible.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:saber/components/design_system/opennote_glass_pill.dart';
import 'package:saber/components/home/delete_note_button.dart';
import 'package:saber/components/home/export_note_button.dart';
import 'package:saber/components/home/move_note_button.dart';
import 'package:saber/components/home/rename_note_button.dart';
import 'package:saber/components/theming/saber_theme.dart';
import 'package:saber/data/haptics/apple_haptics.dart';

/// Floating multi-select frosted glass action pill displayed at the bottom of
/// Recent and Browse pages whenever one or more notebooks are selected.
class FloatingSelectionDock extends StatelessWidget {
  const FloatingSelectionDock({
    super.key,
    required this.selectedFiles,
    required this.unselectNotes,
  });

  final List<String> selectedFiles;
  final VoidCallback unselectNotes;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isCupertino = theme.platform.isCupertino;

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 16),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: OpennoteGlassPill(
            blurSigma: 20,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${selectedFiles.length} selected',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    letterSpacing: -0.15,
                    fontFeatures: const [FontFeature.tabularFigures()],
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(width: 4),
                IconButton(
                  icon: Icon(
                    isCupertino ? CupertinoIcons.xmark : Icons.close_rounded,
                    size: 18,
                  ),
                  tooltip: 'Clear selection',
                  onPressed: () {
                    unawaited(AppleHaptics.light());
                    unselectNotes();
                  },
                ),
                const SizedBox(width: 2),
                Collapsible(
                  axis: CollapsibleAxis.horizontal,
                  collapsed: selectedFiles.length != 1,
                  child: RenameNoteButton(
                    existingPath: selectedFiles.isEmpty
                        ? ''
                        : selectedFiles.first,
                    unselectNotes: unselectNotes,
                  ),
                ),
                MoveNoteButton(
                  filesToMove: selectedFiles,
                  unselectNotes: unselectNotes,
                ),
                DeleteNoteButton(
                  filesToDelete: selectedFiles,
                  unselectNotes: unselectNotes,
                ),
                ExportNoteButton(selectedFiles: selectedFiles),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
