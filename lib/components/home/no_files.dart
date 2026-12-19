/// 🤖 Generated wholely or partially with Gemini 4 Neon (Medium); Google Antigravity
/// 🤖 Modified with Claude Opus 4.6; Google Antigravity
library;

import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:saber/components/design_system/opennote_cta_button.dart';
import 'package:saber/components/design_system/opennote_tokens.dart';
import 'package:saber/components/home/home_studio_ergonomics.dart';
import 'package:saber/components/theming/saber_theme.dart';
import 'package:saber/data/file_manager/file_manager.dart';
import 'package:saber/data/file_manager/starter_notebook_seeder.dart';
import 'package:saber/data/haptics/apple_haptics.dart';
import 'package:saber/data/routes.dart';
import 'package:saber/i18n/strings.g.dart';

/// Empty-folder studio card shown in Browse when a directory has no notebooks,
/// offering a calm invitation, a primary CTA to create a notebook here, and a
/// secondary CTA to open the interactive starter guide.
class NoFiles extends StatelessWidget {
  const NoFiles({
    super.key,
    this.currentPath,
    this.onCreateNote,
    this.onOpenStarterGuide,
  });

  /// Optional directory path in which the CTA should create a new notebook.
  final String? currentPath;

  /// Optional custom handler for creating a new notebook.
  final VoidCallback? onCreateNote;

  /// Optional override invoked when tapping "Try Interactive Starter Guide".
  final VoidCallback? onOpenStarterGuide;

  Future<void> _handleCreateNote(BuildContext context) async {
    unawaited(AppleHaptics.medium());
    if (onCreateNote != null) {
      onCreateNote!();
      return;
    }
    final router = GoRouter.maybeOf(context);
    if (router == null) return;
    if (currentPath == null || currentPath!.isEmpty) {
      router.push(RoutePaths.edit);
      return;
    }
    final newFilePath = await FileManager.newFilePath('$currentPath/');
    if (!context.mounted) return;
    router.push(RoutePaths.editFilePath(newFilePath));
  }

  Future<void> _handleOpenStarterGuide(BuildContext context) async {
    unawaited(AppleHaptics.light());
    if (onOpenStarterGuide != null) {
      onOpenStarterGuide!();
      return;
    }
    final notePath = await StarterNotebookSeeder.createStarterNotebookNow(
      directory: currentPath,
    );
    if (!context.mounted) return;
    GoRouter.maybeOf(context)?.push(RoutePaths.editFilePath(notePath));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final isCupertino = theme.platform.isCupertino;
    final isDark = colorScheme.brightness == Brightness.dark;
    final horizontalPadding = HomeStudioErgonomics.horizontalPaddingForWidth(
      MediaQuery.sizeOf(context).width,
    );

    return Center(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          horizontalPadding,
          16,
          horizontalPadding,
          104,
        ),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 440),
          padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 30),
          decoration: BoxDecoration(
            color: isDark
                ? OpennoteTokens.cardDarkSurface
                : OpennoteTokens.cardLightSurface,
            borderRadius: BorderRadius.circular(OpennoteTokens.radiusLg),
            border: Border.fromBorderSide(
              HomeStudioErgonomics.cardHairlineBorder(colorScheme),
            ),
            boxShadow: HomeStudioErgonomics.paperCardShadow(
              colorScheme.brightness,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: colorScheme.primary.withValues(
                    alpha: isDark ? 0.16 : 0.10,
                  ),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: colorScheme.primary.withValues(
                      alpha: isDark ? 0.28 : 0.18,
                    ),
                    width: HomeStudioErgonomics.cupertinoHairlineWidth,
                  ),
                ),
                child: Icon(
                  isCupertino
                      ? CupertinoIcons.doc_text
                      : Icons.auto_stories_outlined,
                  size: 30,
                  color: colorScheme.primary,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                t.home.noFiles,
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.4,
                  color: colorScheme.onSurface,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                t.home.createNewNote,
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                alignment: WrapAlignment.center,
                children: [
                  OpennoteCtaButton(
                    label: t.home.create.newNote,
                    icon: isCupertino ? CupertinoIcons.add : Icons.add_rounded,
                    size: OpennoteCtaSize.medium,
                    onPressed: () => unawaited(_handleCreateNote(context)),
                  ),
                  OpennoteCtaButton(
                    key: const ValueKey('no-files-starter-guide-cta'),
                    label: 'Try Interactive Starter Guide',
                    icon: isCupertino
                        ? CupertinoIcons.sparkles
                        : Icons.auto_awesome_rounded,
                    variant: OpennoteCtaVariant.secondary,
                    size: OpennoteCtaSize.medium,
                    onPressed: () =>
                        unawaited(_handleOpenStarterGuide(context)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
