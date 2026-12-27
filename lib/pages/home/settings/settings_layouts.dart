/// Modified with GPT-6 Codex.
/// 🤖 Generated wholely or partially with Google Antigravity
/// 🤖 Generated wholely or partially with Gemini 4 Neon (Medium); Google Antigravity
library;

import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:saber/components/design_system/opennote_tokens.dart';
import 'package:saber/components/settings/app_info.dart';
import 'package:saber/components/settings/update_manager.dart';
import 'package:saber/components/theming/saber_theme.dart';
import 'package:saber/data/haptics/apple_haptics.dart';
import 'package:saber/i18n/strings.g.dart';
import 'package:saber/pages/home/settings/settings_category.dart';

const _iosGroupedLightBackground = Color(0xFFF2F2F7);
const _iosGroupedDarkBackground = Color(0xFF000000);

Color _groupedBackground(ColorScheme colorScheme) =>
    colorScheme.brightness == Brightness.dark
    ? _iosGroupedDarkBackground
    : _iosGroupedLightBackground;

/// Shared search field used by both wide and compact settings layouts.
class SettingsSearchField extends StatelessWidget {
  const SettingsSearchField({
    super.key,
    required this.controller,
    required this.searchQuery,
    required this.onChanged,
    required this.onClear,
    this.compact = false,
  });

  final TextEditingController controller;
  final String searchQuery;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final isDark = colorScheme.brightness == Brightness.dark;
    final cupertino = Theme.of(context).platform.isCupertino;
    final borderRadius = BorderRadius.circular(10);
    final fillColor = cupertino
        ? const Color(0xFF767680).withValues(alpha: isDark ? 0.24 : 0.12)
        : (compact
              ? colorScheme.surfaceContainerLow
              : colorScheme.surfaceContainer);
    final borderSide = cupertino
        ? BorderSide.none
        : BorderSide(
            color: colorScheme.outlineVariant.withValues(
              alpha: compact ? 0.45 : 0.4,
            ),
          );

    return TextField(
      key: const ValueKey('settings-search-field'),
      controller: controller,
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: MaterialLocalizations.of(context).searchFieldLabel,
        prefixIcon: Icon(
          cupertino ? CupertinoIcons.search : Icons.search_rounded,
          size: compact ? 19 : 17,
        ),
        suffixIcon: searchQuery.isNotEmpty
            ? IconButton(
                tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
                icon: Icon(
                  cupertino
                      ? CupertinoIcons.clear_circled_solid
                      : Icons.clear_rounded,
                  size: compact ? 18 : 16,
                ),
                onPressed: onClear,
              )
            : null,
        isDense: true,
        filled: true,
        fillColor: fillColor,
        contentPadding: EdgeInsets.symmetric(
          horizontal: compact ? 12 : 10,
          vertical: compact ? 10 : 8,
        ),
        border: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: borderSide,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: borderSide,
        ),
      ),
    );
  }
}

/// Two-pane wide settings layout with a left category rail and responsive
/// Bento detail grid (2 columns on wide tablets/desktops, 1 column otherwise).
class SettingsWideLayout extends StatelessWidget {
  const SettingsWideLayout({
    super.key,
    required this.selectedCategory,
    required this.searchController,
    required this.searchQuery,
    required this.onSearchChanged,
    required this.onSearchCleared,
    required this.onCategorySelected,
    required this.cards,
    this.headerCard,
  });

  final SettingsCategory selectedCategory;
  final TextEditingController searchController;
  final String searchQuery;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onSearchCleared;
  final ValueChanged<SettingsCategory> onCategorySelected;
  final List<Widget> cards;
  final Widget? headerCard;

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final isDark = colorScheme.brightness == Brightness.dark;
    final cupertino = Theme.of(context).platform.isCupertino;
    final groupedBg = _groupedBackground(colorScheme);
    final dividerColor = isDark
        ? const Color(0xFF38383A)
        : const Color(0xFFC6C6C8).withValues(alpha: 0.55);

    return Scaffold(
      backgroundColor: groupedBg,
      body: Row(
        children: [
          SizedBox(
            width: 244,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF121214)
                    : const Color(0xFFEBEBF0),
                border: BorderDirectional(
                  end: BorderSide(color: dividerColor, width: 0.5),
                ),
              ),
              child: SafeArea(
                right: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                      child: Text(
                        t.home.titles.settings,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.45,
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      child: SettingsSearchField(
                        controller: searchController,
                        searchQuery: searchQuery,
                        onChanged: onSearchChanged,
                        onClear: onSearchCleared,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Expanded(
                      child: ListView(
                        physics: cupertino
                            ? const BouncingScrollPhysics(
                                parent: AlwaysScrollableScrollPhysics(),
                              )
                            : null,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        children: [
                          for (final category in SettingsCategory.values)
                            _WideCategoryRailItem(
                              category: category,
                              selected: selectedCategory == category,
                              onTap: () {
                                AppleHaptics.selection();
                                onCategorySelected(category);
                              },
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: CustomScrollView(
              physics: cupertino
                  ? const BouncingScrollPhysics(
                      parent: AlwaysScrollableScrollPhysics(),
                    )
                  : null,
              slivers: [
                SliverAppBar(
                  backgroundColor: groupedBg,
                  title: Text(
                    selectedCategory.label,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  pinned: true,
                  scrolledUnderElevation: 0,
                  surfaceTintColor: Colors.transparent,
                  shape: Border(
                    bottom: BorderSide(color: dividerColor, width: 0.5),
                  ),
                  actions: const [_UpdateStatusAction()],
                ),
                if (headerCard != null) SliverToBoxAdapter(child: headerCard!),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  sliver: SliverToBoxAdapter(
                    child: _ResponsiveBentoGrid(cards: cards),
                  ),
                ),
                const SliverSafeArea(
                  top: false,
                  sliver: SliverToBoxAdapter(child: AppInfoPrivacyFooter()),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ResponsiveBentoGrid extends StatelessWidget {
  const _ResponsiveBentoGrid({required this.cards});

  final List<Widget> cards;

  @override
  Widget build(BuildContext context) {
    if (cards.isEmpty) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) {
        final useTwoColumns = constraints.maxWidth >= 720 && cards.length > 1;
        if (!useTwoColumns) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (int i = 0; i < cards.length; i++) ...[
                if (i > 0) const SizedBox(height: 14),
                cards[i],
              ],
            ],
          );
        }

        final leftColumn = <Widget>[];
        final rightColumn = <Widget>[];
        for (int i = 0; i < cards.length; i++) {
          if (i.isEven) {
            leftColumn.add(cards[i]);
          } else {
            rightColumn.add(cards[i]);
          }
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (int i = 0; i < leftColumn.length; i++) ...[
                    if (i > 0) const SizedBox(height: 16),
                    leftColumn[i],
                  ],
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (int i = 0; i < rightColumn.length; i++) ...[
                    if (i > 0) const SizedBox(height: 16),
                    rightColumn[i],
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Single-column compact settings layout with search field and category chips.
class SettingsCompactLayout extends StatelessWidget {
  const SettingsCompactLayout({
    super.key,
    required this.selectedCategory,
    required this.searchController,
    required this.searchQuery,
    required this.onSearchChanged,
    required this.onSearchCleared,
    required this.onCategorySelected,
    required this.cards,
    this.headerCard,
  });

  final SettingsCategory selectedCategory;
  final TextEditingController searchController;
  final String searchQuery;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onSearchCleared;
  final ValueChanged<SettingsCategory> onCategorySelected;
  final List<Widget> cards;
  final Widget? headerCard;

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final isDark = colorScheme.brightness == Brightness.dark;
    final cupertino = Theme.of(context).platform.isCupertino;
    final groupedBg = _groupedBackground(colorScheme);
    final dividerColor = isDark
        ? const Color(0xFF38383A)
        : const Color(0xFFC6C6C8).withValues(alpha: 0.55);

    return Scaffold(
      backgroundColor: groupedBg,
      body: CustomScrollView(
        physics: cupertino
            ? const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              )
            : null,
        slivers: [
          SliverAppBar(
            backgroundColor: groupedBg,
            collapsedHeight: 56,
            expandedHeight: 82,
            pinned: true,
            scrolledUnderElevation: 0,
            surfaceTintColor: Colors.transparent,
            shape: Border(bottom: BorderSide(color: dividerColor, width: 0.5)),
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                t.home.titles.settings,
                style: TextStyle(
                  color: colorScheme.onSurface,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.45,
                ),
              ),
              centerTitle: false,
              titlePadding: const EdgeInsetsDirectional.only(
                start: 20,
                bottom: 10,
              ),
            ),
            actions: const [_UpdateStatusAction()],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SettingsSearchField(
                    controller: searchController,
                    searchQuery: searchQuery,
                    onChanged: onSearchChanged,
                    onClear: onSearchCleared,
                    compact: true,
                  ),
                  const SizedBox(height: 6),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: cupertino ? const BouncingScrollPhysics() : null,
                    child: Row(
                      children: [
                        for (final category in SettingsCategory.values)
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              key: ValueKey(
                                'settings-category-${category.name}',
                              ),
                              showCheckmark: false,
                              avatar: Icon(category.icon, size: 15),
                              label: Text(category.label),
                              selected: selectedCategory == category,
                              onSelected: (_) {
                                AppleHaptics.selection();
                                onCategorySelected(category);
                              },
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (headerCard != null) SliverToBoxAdapter(child: headerCard!),
          SliverList.list(children: cards),
          const SliverSafeArea(
            top: false,
            sliver: SliverToBoxAdapter(child: AppInfoPrivacyFooter()),
          ),
        ],
      ),
    );
  }
}

class _WideCategoryRailItem extends StatelessWidget {
  const _WideCategoryRailItem({
    required this.category,
    required this.selected,
    required this.onTap,
  });

  final SettingsCategory category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final cupertino = Theme.of(context).platform.isCupertino;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Material(
        color: selected
            ? colorScheme.primary.withValues(alpha: 0.14)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(OpennoteTokens.radiusSm),
        child: InkWell(
          key: ValueKey('settings-category-${category.name}'),
          splashFactory: cupertino ? NoSplash.splashFactory : null,
          splashColor: cupertino ? Colors.transparent : null,
          borderRadius: BorderRadius.circular(OpennoteTokens.radiusSm),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  Icon(
                    category.icon,
                    size: 18,
                    color: selected
                        ? colorScheme.primary
                        : colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      category.label,
                      style: TextStyle(
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        fontSize: 13,
                        color: selected
                            ? colorScheme.primary
                            : colorScheme.onSurface,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _UpdateStatusAction extends StatelessWidget {
  const _UpdateStatusAction();

  @override
  Widget build(BuildContext context) {
    final cupertino = Theme.of(context).platform.isCupertino;
    // App Store Guideline 2.5.2 forbids external app update checks on iOS.
    if ((!kIsWeb && Platform.isIOS) || cupertino) {
      return const SizedBox.shrink();
    }
    if (UpdateManager.status.value == .upToDate) {
      return const SizedBox.shrink();
    }
    return IconButton(
      tooltip: t.home.tooltips.showUpdateDialog,
      icon: const Icon(Icons.system_update),
      onPressed: () {
        UpdateManager.showUpdateDialog(context, userTriggered: true);
      },
    );
  }
}
