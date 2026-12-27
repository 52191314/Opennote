/// Modified with GPT-6 Codex.
/// 🤖 Modified with Claude Opus 4.6; Google Antigravity
library;

import 'dart:async';
import 'dart:ui';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';
import 'package:go_router/go_router.dart';
import 'package:saber/components/design_system/opennote_tokens.dart';
import 'package:saber/components/home/home_studio_ergonomics.dart';
import 'package:saber/components/theming/saber_theme.dart';
import 'package:saber/data/file_manager/file_manager.dart';
import 'package:saber/data/haptics/apple_haptics.dart';
import 'package:saber/data/routes.dart';
import 'package:saber/i18n/strings.g.dart';
import 'package:saber/pages/editor/editor.dart';

/// Floating primary "+" studio action button for creating a new notebook or
/// importing an existing `.sbn2` / `.sbn` / `.sba` / `.pdf` file.
class NewNoteButton extends StatefulWidget {
  const NewNoteButton({super.key, required this.cupertino, this.path});

  final bool cupertino;
  final String? path;

  @override
  State<NewNoteButton> createState() => _NewNoteButtonState();
}

class _NewNoteButtonState extends State<NewNoteButton> {
  final ValueNotifier<bool> isDialOpen = ValueNotifier(false);

  @override
  void dispose() {
    isDialOpen.dispose();
    super.dispose();
  }

  Future<void> _createNote() async {
    unawaited(AppleHaptics.medium());
    if (widget.path == null) {
      context.push(RoutePaths.edit);
    } else {
      final newFilePath = await FileManager.newFilePath('${widget.path}/');
      if (!mounted) return;
      context.push(RoutePaths.editFilePath(newFilePath));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final platform = theme.platform;
    final isCupertino = widget.cupertino || platform.isCupertino;
    final isDark = colorScheme.brightness == Brightness.dark;
    const materialBorderRadius = BorderRadius.all(Radius.circular(18));

    final childLabelBg = isDark
        ? OpennoteTokens.elevatedDarkSurface
        : OpennoteTokens.cardLightSurface;

    if (isCupertino) {
      return PopupMenuButton<bool>(
        tooltip: t.home.tooltips.newNote,
        position: PopupMenuPosition.under,
        icon: Icon(
          CupertinoIcons.add_circled_solid,
          color: colorScheme.primary,
          size: 32,
        ),
        onSelected: (create) {
          if (create) {
            _createNote();
          } else {
            importNotebook(context, directory: widget.path);
          }
        },
        itemBuilder: (context) => [
          for (final create in [true, false])
            PopupMenuItem(
              value: create,
              child: Row(
                children: [
                  Icon(
                    create
                        ? CupertinoIcons.square_pencil
                        : CupertinoIcons.doc_on_doc,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      create ? t.home.create.newNote : t.home.create.importNote,
                    ),
                  ),
                ],
              ),
            ),
        ],
      );
    }

    return SpeedDial(
      spacing: 8,
      mini: true,
      openCloseDial: isDialOpen,
      overlayColor: Colors.black,
      overlayOpacity: isDark ? 0.42 : 0.20,
      childPadding: const EdgeInsets.all(6),
      spaceBetweenChildren: 8,
      switchLabelPosition: Directionality.of(context) == TextDirection.rtl,
      shape: const RoundedRectangleBorder(borderRadius: materialBorderRadius),
      dialRoot: (context, open, toggleChildren) {
        const radius = materialBorderRadius;
        return TactilePressScale(
          pressedScale: 0.93,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: radius,
              boxShadow: [
                BoxShadow(
                  color: colorScheme.primary.withValues(
                    alpha: isDark ? 0.36 : 0.28,
                  ),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.30 : 0.08),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: radius,
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color.lerp(
                          colorScheme.primary,
                          Colors.white,
                          isDark ? 0.08 : 0.14,
                        )!,
                        colorScheme.primary,
                      ],
                    ),
                    borderRadius: radius,
                    border: Border.all(
                      color: Colors.white.withValues(
                        alpha: isDark ? 0.22 : 0.34,
                      ),
                      width: HomeStudioErgonomics.cupertinoHairlineWidth,
                    ),
                  ),
                  child: SizedBox(
                    width: 56,
                    height: 56,
                    child: Material(
                      type: MaterialType.transparency,
                      child: InkWell(
                        onTap: () {
                          unawaited(AppleHaptics.light());
                          toggleChildren();
                        },
                        splashFactory: HomeStudioErgonomics.splashFactoryFor(
                          platform,
                        ),
                        borderRadius: radius,
                        child: Tooltip(
                          message: t.home.tooltips.newNote,
                          child: Center(
                            child: AnimatedRotation(
                              turns: open ? 0.125 : 0.0,
                              duration: OpennoteTokens.durationFast,
                              curve: OpennoteTokens.curveStandard,
                              child: Icon(
                                Icons.add_rounded,
                                size: 26,
                                color: colorScheme.onPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
      children: [
        SpeedDialChild(
          backgroundColor: childLabelBg,
          foregroundColor: colorScheme.primary,
          elevation: 2,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(14)),
          ),
          labelBackgroundColor: childLabelBg,
          labelStyle: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.15,
            color: colorScheme.onSurface,
          ),
          child: const Icon(Icons.create_rounded, size: 20),
          label: t.home.create.newNote,
          onTap: _createNote,
        ),
        SpeedDialChild(
          backgroundColor: childLabelBg,
          foregroundColor: colorScheme.primary,
          elevation: 2,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(14)),
          ),
          labelBackgroundColor: childLabelBg,
          labelStyle: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.15,
            color: colorScheme.onSurface,
          ),
          child: const Icon(Icons.note_add_rounded, size: 20),
          label: t.home.create.importNote,
          onTap: () => importNotebook(context, directory: widget.path),
        ),
      ],
    );
  }
}

/// Imports one document into the current folder. Picker cancellation is silent.
Future<void> importNotebook(
  BuildContext context, {
  String? directory,
  bool pdfOnly = false,
}) async {
  unawaited(AppleHaptics.light());
  void reportFailure() {
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(t.home.invalidFormat)));
  }

  try {
    final result = await FilePicker.pickFiles(
      type: pdfOnly ? FileType.custom : FileType.any,
      allowedExtensions: pdfOnly ? const ['pdf'] : null,
      withData: false,
    );
    if (result == null || !context.mounted) return;
    final file = result.files.single;
    final path = file.path;
    if (path == null) return reportFailure();
    final parent = directory == null || directory.isEmpty || directory == '/'
        ? '/'
        : '$directory/';
    final extension = file.extension?.toLowerCase();
    if (extension == 'pdf' && Editor.canRasterPdf) {
      final name = file.name.substring(0, file.name.length - 4).trim();
      final dest = name.isEmpty
          ? await FileManager.newFilePath(parent)
          : await FileManager.suffixFilePathToMakeItUnique('$parent$name');
      if (context.mounted) context.push(RoutePaths.editImportPdf(dest, path));
      return;
    }
    if (!pdfOnly && const {'sbn', 'sbn2', 'sba'}.contains(extension)) {
      final dest = await FileManager.importFile(
        path,
        parent,
        extension: '.$extension',
      );
      if (dest != null) {
        if (context.mounted) context.push(RoutePaths.editFilePath(dest));
        return;
      }
    }
  } on Exception {
    return reportFailure();
  }
  reportFailure();
}
