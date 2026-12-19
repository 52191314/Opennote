/// 🤖 Generated wholely or partially with Google Antigravity
/// 🤖 Modified with Claude Opus 4.6; Google Antigravity
library;

import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:saber/components/design_system/opennote_tokens.dart';
import 'package:saber/components/home/home_studio_ergonomics.dart';
import 'package:saber/components/theming/saber_theme.dart';
import 'package:saber/data/file_manager/file_manager.dart';
import 'package:saber/data/haptics/apple_haptics.dart';

class PathComponents extends StatelessWidget {
  PathComponents(
    String? path, {
    super.key,
    required this.onPathComponentTap,
    this.onItemMoved,
  }) : currentPath = path,
       components = _splitPath(path);

  final String? currentPath;
  final List<String> components;
  final void Function(String? path) onPathComponentTap;
  final void Function(String itemPath, String targetFolderPath)? onItemMoved;

  @override
  Widget build(BuildContext context) {
    if (components.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final platform = theme.platform;
    final isCupertino = platform.isCupertino;
    final horizontalPadding = HomeStudioErgonomics.horizontalPaddingForWidth(
      MediaQuery.sizeOf(context).width,
    );

    Widget buildBreadcrumbTarget({
      required String targetPath,
      required String label,
      required VoidCallback onTap,
    }) {
      return DragTarget<String>(
        onWillAcceptWithDetails: (details) {
          final sourcePath = details.data;
          if (sourcePath == targetPath) return false;
          if (targetPath.startsWith('$sourcePath/')) return false;
          final sourceParent = sourcePath.substring(
            0,
            sourcePath.lastIndexOf('/'),
          );
          final normalizedParent = sourceParent.isEmpty ? '/' : sourceParent;
          if (targetPath == normalizedParent) return false;
          return true;
        },
        onAcceptWithDetails: (details) async {
          final sourcePath = details.data;
          final itemName = sourcePath.substring(
            sourcePath.lastIndexOf('/') + 1,
          );
          final targetName = targetPath == '/'
              ? 'root'
              : targetPath.substring(targetPath.lastIndexOf('/') + 1);

          await FileManager.moveItem(sourcePath, targetPath);
          onItemMoved?.call(sourcePath, targetPath);

          if (context.mounted) {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Moved $itemName to $targetName'),
                duration: const Duration(seconds: 2),
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        },
        builder: (context, candidateData, rejectedData) {
          final isHovered = candidateData.isNotEmpty;
          return ElevatedButton(
            style: isHovered
                ? ElevatedButton.styleFrom(
                    backgroundColor: colorScheme.primaryContainer,
                    foregroundColor: colorScheme.onPrimaryContainer,
                    side: BorderSide(color: colorScheme.primary, width: 1.5),
                  )
                : null,
            onPressed: onTap,
            child: Text(label),
          );
        },
      );
    }

    return ElevatedButtonTheme(
      data: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          splashFactory: HomeStudioErgonomics.splashFactoryFor(platform),
          backgroundColor: OpennoteTokens.cardSurface(colorScheme.brightness),
          foregroundColor: colorScheme.onSurface,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          minimumSize: const Size(28, 30),
          padding: const .symmetric(horizontal: 12, vertical: 6),
          shape: RoundedRectangleBorder(
            borderRadius: const .all(.circular(20)),
            side: HomeStudioErgonomics.cardHairlineBorder(colorScheme),
          ),
          textStyle: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.1,
          ),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          horizontalPadding,
          10,
          horizontalPadding,
          4,
        ),
        child: Wrap(
          spacing: 4,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (components.isNotEmpty)
              buildBreadcrumbTarget(
                targetPath: '/',
                label: '/',
                onTap: () {
                  unawaited(AppleHaptics.selection());
                  onPathComponentTap(null);
                },
              ),
            for (var i = 0; i < components.length; i++) ...[
              Icon(
                isCupertino
                    ? CupertinoIcons.chevron_right
                    : Icons.chevron_right_rounded,
                size: 14,
                color: colorScheme.onSurfaceVariant.withValues(alpha: 0.72),
              ),
              if (i < components.length - 1)
                buildBreadcrumbTarget(
                  targetPath: '/${components.sublist(0, i + 1).join('/')}',
                  label: components[i],
                  onTap: () {
                    unawaited(AppleHaptics.selection());
                    final path = '/${components.sublist(0, i + 1).join('/')}';
                    onPathComponentTap(path);
                  },
                )
              else
                ElevatedButton(
                  onPressed: () {
                    unawaited(AppleHaptics.selection());
                    final path = '/${components.sublist(0, i + 1).join('/')}';
                    onPathComponentTap(path);
                  },
                  child: Text(components[i]),
                ),
            ],
          ],
        ),
      ),
    );
  }

  static List<String> _splitPath(String? path) {
    return (path ?? '')
        .split(RegExp(r'[\\/]'))
        .where((s) => s.isNotEmpty)
        .toList(growable: false);
  }
}
