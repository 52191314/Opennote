/// Modified with GPT-6 Codex.
/// 🤖 Generated wholely or partially with Claude Code; Google Antigravity
library;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:saber/components/theming/adaptive_alert_dialog.dart';
import 'package:saber/components/theming/adaptive_text_field.dart';
import 'package:saber/data/file_manager/file_manager.dart';
import 'package:saber/i18n/strings.g.dart';
import 'package:saber/pages/editor/editor.dart';

class RenameNoteButton extends StatelessWidget {
  const RenameNoteButton({
    super.key,
    required this.existingPath,
    required this.unselectNotes,
  });

  final String existingPath;
  final void Function() unselectNotes;

  /// Shows the standard rename dialog for a note file.
  static Future<void> showRenameDialog(
    BuildContext context, {
    required String existingPath,
    VoidCallback? onRenamed,
    ValueChanged<String>? onNameChanged,
  }) async {
    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return _RenameNoteDialog(
          existingPath: existingPath,
          unselectNotes: onRenamed ?? () {},
          onNameChanged: onNameChanged,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      padding: .zero,
      tooltip: t.home.renameNote.renameNote,
      onPressed: () => showRenameDialog(
        context,
        existingPath: existingPath,
        onRenamed: unselectNotes,
      ),
      icon: const Icon(Icons.edit_square),
    );
  }
}

class _RenameNoteDialog extends StatefulWidget {
  final ValueChanged<String>? onNameChanged;
  const _RenameNoteDialog({
    this.onNameChanged,
    // ignore: unused_element_parameter
    super.key,
    required this.existingPath,
    required this.unselectNotes,
  });

  final String existingPath;
  final void Function() unselectNotes;

  @override
  State<_RenameNoteDialog> createState() => _RenameNoteDialogState();
}

class _RenameNoteDialogState extends State<_RenameNoteDialog> {
  final _formKey = GlobalKey<FormState>();
  final _controller = TextEditingController();

  /// The parent folder of the note being renamed,
  /// including the trailing slash.
  late final parentFolder = widget.existingPath.substring(
    0,
    widget.existingPath.lastIndexOf('/') + 1,
  );
  late final oldName = widget.existingPath.substring(
    widget.existingPath.lastIndexOf('/') + 1,
  );

  String? validateNoteName(String? noteName) {
    if (noteName == null) return t.home.renameNote.noteNameEmpty;
    noteName = noteName.trim();
    final error = FileManager.validateFilename(noteName);
    if (error != null) return error;
    if (Editor.isReservedPath(parentFolder + noteName))
      return t.home.renameNote.noteNameReserved;
    if (noteName != oldName && doesFileExist(noteName)) {
      return t.home.renameNote.noteNameExists;
    }
    return _saveError;
  }

  bool doesFileExist(String noteName) {
    final path = parentFolder + noteName;
    return FileManager.doesFileExist(path + Editor.extension) ||
        FileManager.doesFileExist(path + Editor.extensionOldJson);
  }

  var _busy = false;
  String? _saveError;

  Future<void> _rename() async {
    if (_busy) return;
    _saveError = null;
    if (!_formKey.currentState!.validate()) return;
    final name = _controller.text.trim();
    if (name != oldName) {
      setState(() => _busy = true);
      String? result;
      try {
        if (doesFileExist(oldName)) {
          result = await FileManager.moveFile(
            widget.existingPath,
            parentFolder + name,
          );
        }
      } on Exception catch (error, stackTrace) {
        FileManager.log.warning('Unable to rename note', error, stackTrace);
      }
      if (!mounted) return;
      if (result == null || !FileManager.doesFileExist(result)) {
        setState(() {
          _busy = false;
          _saveError = t.home.renameNote.failed;
        });
        _formKey.currentState!.validate();
        return;
      }
      widget.onNameChanged?.call(p.posix.basenameWithoutExtension(result));
    }
    if (!mounted) return;
    Navigator.of(context).pop();
    widget.unselectNotes();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _controller.text = oldName;
  }

  @override
  Widget build(BuildContext context) {
    return AdaptiveAlertDialog(
      title: Text(t.home.renameNote.renameNote),
      content: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: AdaptiveTextField(
          controller: _controller,
          keyboardType: TextInputType.text,
          textInputAction: TextInputAction.done,
          focusOrder: const NumericFocusOrder(1),
          placeholder: t.home.renameNote.noteName,
          prefixIcon: const Icon(Icons.edit_square),
          validator: validateNoteName,
          onChanged: (_) => _saveError = null,
          onSubmitted: (_) => _rename(),
        ),
      ),
      actions: [
        CupertinoDialogAction(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: Text(t.common.cancel),
        ),
        CupertinoDialogAction(
          onPressed: _busy ? null : _rename,
          child: Text(t.home.renameNote.rename),
        ),
      ],
    );
  }
}
