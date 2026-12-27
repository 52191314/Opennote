/// Modified with GPT-6 Codex.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:saber/data/file_manager/file_manager.dart';
import 'package:saber/data/haptics/apple_haptics.dart';
import 'package:saber/i18n/strings.g.dart';

/// Moves a dropped note or folder, then reports the actual outcome.
Future<void> moveDroppedItem(
  BuildContext context,
  String source,
  String target, {
  void Function(String source, String target)? onMoved,
}) async {
  String? result;
  try {
    result = await FileManager.moveItem(source, target);
  } on Exception catch (error, stackTrace) {
    FileManager.log.warning('Unable to move a library item', error, stackTrace);
  }
  if (!context.mounted) return;
  final name = p.posix.basename(source);
  final destination = target == '/'
      ? t.home.tabs.browse
      : p.posix.basename(target);
  final message = result == null
      ? t.home.moveNote.failed(name: name)
      : t.home.moveNote.moved(name: name, destination: destination);
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  if (result == null) {
    unawaited(AppleHaptics.softWarning());
    return;
  }
  unawaited(AppleHaptics.success());
  onMoved?.call(source, target);
}
