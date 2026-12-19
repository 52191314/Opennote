/// 🤖 Generated wholely or partially with Gemini 4 Neon (Medium); Google Antigravity
/// 🤖 Modified with Claude Opus 4.6; Google Antigravity
library;

import 'dart:async';
import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:saber/components/design_system/opennote_tokens.dart';
import 'package:saber/components/home/home_studio_ergonomics.dart';
import 'package:saber/components/theming/saber_theme.dart';
import 'package:saber/data/haptics/apple_haptics.dart';
import 'package:saber/i18n/strings.g.dart';

/// Filter category for the Home / Library studio bar.
enum LibraryFilter { all, recent, folders }

/// Sort order for notebooks displayed in the studio grid or shelf.
enum LibrarySortOrder { recent, name }

/// Compact studio control bar featuring a subtle frosted-glass search pill,
/// filter chips (All, Recent, Folders), and crisp sort + view-mode toggles.
class StudioFilterBar extends StatelessWidget {
  const StudioFilterBar({
    super.key,
    required this.activeFilter,
    required this.onFilterChanged,
    required this.sortOrder,
    required this.onSortChanged,
    required this.isStudioMode,
    required this.onToggleViewMode,
    required this.onSearchTap,
  });

  final LibraryFilter activeFilter;
  final ValueChanged<LibraryFilter> onFilterChanged;
  final LibrarySortOrder sortOrder;
  final ValueChanged<LibrarySortOrder> onSortChanged;
  final bool isStudioMode;
  final VoidCallback onToggleViewMode;
  final VoidCallback onSearchTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final platform = theme.platform;
    final isCupertino = platform.isCupertino;
    final isDark = colorScheme.brightness == Brightness.dark;
    final horizontalPadding = HomeStudioErgonomics.horizontalPaddingForWidth(
      MediaQuery.sizeOf(context).width,
    );

    final searchFill = isDark
        ? const Color(0xFF1C1C1E).withValues(alpha: 0.86)
        : const Color(0xFF767680).withValues(alpha: 0.085);

    return Padding(
      padding: EdgeInsets.fromLTRB(horizontalPadding, 10, horizontalPadding, 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TactilePressScale(
            pressedScale: 0.988,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(
                isCupertino ? 12 : OpennoteTokens.radiusPill,
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                child: Material(
                  color: searchFill,
                  child: InkWell(
                    key: const ValueKey('StudioSearchPill'),
                    splashFactory: HomeStudioErgonomics.splashFactoryFor(
                      platform,
                    ),
                    onTap: () {
                      unawaited(AppleHaptics.light());
                      onSearchTap();
                    },
                    borderRadius: BorderRadius.circular(
                      isCupertino ? 12 : OpennoteTokens.radiusPill,
                    ),
                    child: Container(
                      height: 44,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(
                          isCupertino ? 12 : OpennoteTokens.radiusPill,
                        ),
                        border: Border.fromBorderSide(
                          HomeStudioErgonomics.cardHairlineBorder(
                            colorScheme,
                            alpha: isDark ? 0.50 : 0.42,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isCupertino
                                ? CupertinoIcons.search
                                : Icons.search_rounded,
                            size: 18,
                            color: colorScheme.onSurfaceVariant.withValues(
                              alpha: 0.85,
                            ),
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Text(
                              t.home.search.hint,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 14,
                                letterSpacing: -0.15,
                                color: colorScheme.onSurfaceVariant.withValues(
                                  alpha: 0.85,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: HomeStudioErgonomics.horizontalPhysicsFor(platform),
                  child: Row(
                    children: [
                      _FilterPill(
                        label: 'All',
                        selected: activeFilter == LibraryFilter.all,
                        onTap: () {
                          unawaited(AppleHaptics.selection());
                          onFilterChanged(LibraryFilter.all);
                        },
                      ),
                      const SizedBox(width: 6),
                      _FilterPill(
                        label: 'Recent',
                        selected: activeFilter == LibraryFilter.recent,
                        onTap: () {
                          unawaited(AppleHaptics.selection());
                          onFilterChanged(LibraryFilter.recent);
                        },
                      ),
                      const SizedBox(width: 6),
                      _FilterPill(
                        label: 'Folders',
                        selected: activeFilter == LibraryFilter.folders,
                        onTap: () {
                          unawaited(AppleHaptics.selection());
                          onFilterChanged(LibraryFilter.folders);
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _CompactActionButton(
                key: const ValueKey('StudioSortToggle'),
                icon: sortOrder == LibrarySortOrder.recent
                    ? (isCupertino
                          ? CupertinoIcons.clock
                          : Icons.schedule_rounded)
                    : (isCupertino
                          ? CupertinoIcons.textformat_abc
                          : Icons.sort_by_alpha_rounded),
                tooltip: sortOrder == LibrarySortOrder.recent
                    ? 'Sorted by recent'
                    : 'Sorted by name',
                onTap: () {
                  unawaited(AppleHaptics.selection());
                  onSortChanged(
                    sortOrder == LibrarySortOrder.recent
                        ? LibrarySortOrder.name
                        : LibrarySortOrder.recent,
                  );
                },
              ),
              const SizedBox(width: 6),
              _CompactActionButton(
                key: const ValueKey('StudioViewToggle'),
                icon: isStudioMode
                    ? (isCupertino
                          ? CupertinoIcons.book
                          : Icons.auto_stories_rounded)
                    : (isCupertino
                          ? CupertinoIcons.square_grid_2x2
                          : Icons.grid_view_rounded),
                tooltip: isStudioMode ? 'Notebook Shelf View' : 'Grid View',
                onTap: () {
                  unawaited(AppleHaptics.selection());
                  onToggleViewMode();
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final platform = theme.platform;
    final isDark = colorScheme.brightness == Brightness.dark;

    return TactilePressScale(
      pressedScale: 0.96,
      child: AnimatedContainer(
        duration: OpennoteTokens.durationFast,
        curve: OpennoteTokens.curveStandard,
        decoration: BoxDecoration(
          color: selected
              ? colorScheme.primary
              : (isDark
                    ? const Color(0xFF1C1C1E)
                    : OpennoteTokens.cardLightSurface),
          borderRadius: BorderRadius.circular(OpennoteTokens.radiusPill),
          border: selected
              ? null
              : Border.fromBorderSide(
                  HomeStudioErgonomics.cardHairlineBorder(colorScheme),
                ),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(OpennoteTokens.radiusPill),
          child: InkWell(
            onTap: onTap,
            splashFactory: HomeStudioErgonomics.splashFactoryFor(platform),
            borderRadius: BorderRadius.circular(OpennoteTokens.radiusPill),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 36, minWidth: 44),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                child: Center(
                  widthFactor: 1,
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 12.5,
                      letterSpacing: -0.1,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                      color: selected
                          ? colorScheme.onPrimary
                          : colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CompactActionButton extends StatelessWidget {
  const _CompactActionButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final platform = theme.platform;
    final isDark = colorScheme.brightness == Brightness.dark;

    return Tooltip(
      message: tooltip,
      child: TactilePressScale(
        pressedScale: 0.94,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: isDark
                ? const Color(0xFF1C1C1E)
                : OpennoteTokens.cardLightSurface,
            borderRadius: BorderRadius.circular(OpennoteTokens.radiusSm),
            border: Border.fromBorderSide(
              HomeStudioErgonomics.cardHairlineBorder(colorScheme),
            ),
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(OpennoteTokens.radiusSm),
            child: InkWell(
              onTap: onTap,
              splashFactory: HomeStudioErgonomics.splashFactoryFor(platform),
              borderRadius: BorderRadius.circular(OpennoteTokens.radiusSm),
              child: SizedBox(
                width: 44,
                height: platform.isCupertino ? 44 : 38,
                child: Icon(
                  icon,
                  size: 18,
                  color: colorScheme.onSurface.withValues(alpha: 0.88),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
