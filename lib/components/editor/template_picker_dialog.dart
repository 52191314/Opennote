/// 🤖 Generated with DeepSeek v4 Flash
/// 🤖 Generated wholely or partially with Claude Code; Google Antigravity
/// 🤖 Modified with Gemini 4 Neon (High); Google Antigravity
/// 🤖 Modified with Claude Opus / Google Antigravity
library;

import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:saber/components/canvas/canvas_background_preview.dart';
import 'package:saber/components/canvas/inner_canvas.dart';
import 'package:saber/components/design_system/opennote_segmented_bar.dart';
import 'package:saber/components/design_system/opennote_tokens.dart';
import 'package:saber/components/monetization/pro_badge.dart';
import 'package:saber/components/toolbar/bottom_sheet/paper_template_section.dart';
import 'package:saber/data/editor/editor_core_info.dart';
import 'package:saber/data/editor/page.dart';
import 'package:saber/data/extensions/list_extensions.dart';
import 'package:saber/data/haptics/apple_haptics.dart';
import 'package:saber/data/tools/page_templates.dart';
import 'package:saber/i18n/strings.g.dart';
import 'package:sbn/canvas_background_pattern.dart';

enum _TemplateCategory {
  all(displayName: 'All', icon: Icons.apps_rounded),
  study(displayName: 'Study', icon: Icons.menu_book_rounded),
  planning(displayName: 'Planning', icon: Icons.event_note_rounded),
  engineering(displayName: 'Grid & Eng', icon: Icons.grid_4x4_rounded),
  blank(displayName: 'Blank', icon: Icons.crop_portrait_rounded);

  const _TemplateCategory({required this.displayName, required this.icon});

  final String displayName;
  final IconData icon;
}

enum _PaperToneOption {
  original(displayName: 'Original', color: null),
  brightWhite(displayName: 'White', color: PageTemplate.paperColorCleanWhite),
  warmCream(displayName: 'Cream', color: PageTemplate.paperColorWarmCream),
  darkSlate(displayName: 'Slate', color: PageTemplate.paperColorDarkSlate);

  const _PaperToneOption({required this.displayName, required this.color});

  final String displayName;
  final Color? color;
}

/// An Apple-grade Studio Paper & Template Picker dialog with tactile paper
/// previews, segmented category tabs, live paper-tone swatches, active-page
/// checkmark badges, and inspiring Pro Paper Studio previews.
class TemplatePickerDialog extends StatefulWidget {
  const TemplatePickerDialog({
    super.key,
    required this.coreInfo,
    required this.currentPageIndex,
    required this.invert,
    required this.onTemplateSelected,
    this.isPro = true,
    this.onProFeatureRequested,
  });

  /// Core editor info used to render previews.
  final EditorCoreInfo coreInfo;

  /// The current page index, used to render accurate previews.
  final int? currentPageIndex;

  /// Whether to render the preview inverted.
  final bool invert;

  /// Called when the user selects a template.
  final ValueChanged<PageTemplate> onTemplateSelected;

  /// Whether the user has unlocked Opennote Pro templates.
  final bool isPro;

  /// Callback invoked when a free user taps a Pro-gated template.
  final void Function(String featureId)? onProFeatureRequested;

  @override
  State<TemplatePickerDialog> createState() => _TemplatePickerDialogState();
}

class _TemplatePickerDialogState extends State<TemplatePickerDialog> {
  var _selectedCategory = _TemplateCategory.all;
  var _selectedTone = _PaperToneOption.original;

  static _TemplateCategory _categoryFor(PageTemplate template) {
    if (template.initialContent != null &&
        template.initialContent!.isNotEmpty) {
      return _TemplateCategory.planning;
    }
    return switch (template.backgroundPattern) {
      CanvasBackgroundPattern.none => _TemplateCategory.blank,
      CanvasBackgroundPattern.lined ||
      CanvasBackgroundPattern.collegeLtr ||
      CanvasBackgroundPattern.cornell => _TemplateCategory.study,
      CanvasBackgroundPattern.grid ||
      CanvasBackgroundPattern.dots ||
      CanvasBackgroundPattern.engineeringGrid ||
      CanvasBackgroundPattern.isometric => _TemplateCategory.engineering,
      _ => _TemplateCategory.study,
    };
  }

  List<PageTemplate> get _filteredTemplates {
    if (_selectedCategory == _TemplateCategory.all) {
      return PageTemplate.all;
    }
    return [
      for (final template in PageTemplate.all)
        if (_categoryFor(template) == _selectedCategory) template,
    ];
  }

  Color _previewBackgroundColor(PageTemplate template) {
    if (_selectedTone.color != null) {
      return _selectedTone.color!;
    }
    return template.backgroundColor ??
        widget.coreInfo.backgroundColor ??
        InnerCanvas.defaultBackgroundColor;
  }

  bool _previewInvertFor(PageTemplate template) {
    if (_selectedTone != _PaperToneOption.original) {
      return false;
    }
    if (template.backgroundColor == PageTemplate.paperColorDarkSlate) {
      return false;
    }
    return widget.invert;
  }

  bool _isCurrentlySelectedTemplate(PageTemplate template, EditorPage? page) {
    final activePattern =
        page?.paperPattern ?? widget.coreInfo.backgroundPattern;
    if (activePattern != template.backgroundPattern) return false;
    final activeColor = page?.paperColor ?? widget.coreInfo.backgroundColor;
    final templateColor = _selectedTone.color ?? template.backgroundColor;
    if (templateColor == null && activeColor == null) return true;
    return templateColor == activeColor;
  }

  PageTemplate _resolveSelectedTemplate(PageTemplate template) {
    if (_selectedTone.color == null) return template;
    return PageTemplate(
      name: template.name,
      backgroundPattern: template.backgroundPattern,
      lineHeight: template.lineHeight,
      lineThickness: template.lineThickness,
      backgroundColor: _selectedTone.color,
      initialContent: template.initialContent,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = colorScheme.brightness == Brightness.dark;
    final isApple =
        theme.platform == TargetPlatform.iOS ||
        theme.platform == TargetPlatform.macOS;
    final page = widget.coreInfo.pages.getOrNull(widget.currentPageIndex ?? -1);
    final pageSize = page?.size ?? EditorPage.defaultSize;
    final viewport = MediaQuery.sizeOf(context);
    final dialogWidth = math.min(620.0, math.max(300.0, viewport.width - 28.0));
    final dialogMaxHeight = math.min(
      700.0,
      math.max(360.0, viewport.height * 0.90),
    );
    final templates = _filteredTemplates;
    final showProStudioBanner =
        !widget.isPro && widget.onProFeatureRequested != null;

    return SafeArea(
      child: Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: dialogWidth,
            maxHeight: dialogMaxHeight,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: OpennoteTokens.borderRadiusXl,
              boxShadow: OpennoteTokens.floatingShadow(colorScheme.brightness),
            ),
            child: ClipRRect(
              borderRadius: OpennoteTokens.borderRadiusXl,
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: OpennoteTokens.elevatedSurface(
                      colorScheme.brightness,
                    ).withValues(alpha: isDark ? 0.92 : 0.97),
                    borderRadius: OpennoteTokens.borderRadiusXl,
                    border: Border.fromBorderSide(
                      OpennoteTokens.hairlineBorder(colorScheme, alpha: 0.92),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 8, bottom: 2),
                        child: Center(
                          child: Container(
                            width: 36,
                            height: 4,
                            decoration: BoxDecoration(
                              color: colorScheme.onSurfaceVariant.withValues(
                                alpha: 0.26,
                              ),
                              borderRadius: OpennoteTokens.borderRadiusPill,
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 10, 8),
                        child: Row(
                          children: [
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: colorScheme.primary.withValues(
                                  alpha: isDark ? 0.20 : 0.10,
                                ),
                                borderRadius: OpennoteTokens.borderRadiusSm,
                              ),
                              child: Icon(
                                Icons.auto_stories_outlined,
                                size: 18,
                                color: colorScheme.primary,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    t.editor.menu.templates,
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(
                                          fontWeight: FontWeight.w600,
                                          letterSpacing: -0.2,
                                        ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    'Paper Studio · Tap any sheet to apply',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      fontSize: 11.5,
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close_rounded, size: 19),
                              tooltip: t.common.cancel,
                              style: IconButton.styleFrom(
                                backgroundColor: OpennoteTokens.subtleSurface(
                                  colorScheme.brightness,
                                ),
                                splashFactory: isApple
                                    ? NoSplash.splashFactory
                                    : null,
                                minimumSize: const Size(34, 34),
                                padding: EdgeInsets.zero,
                              ),
                              onPressed: () {
                                AppleHaptics.selection();
                                Navigator.pop(context);
                              },
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: OpennoteSegmentedBar<_TemplateCategory>(
                            compact: true,
                            selectedValue: _selectedCategory,
                            onChanged: (next) {
                              AppleHaptics.selection();
                              setState(() => _selectedCategory = next);
                            },
                            segments: [
                              for (final category in _TemplateCategory.values)
                                OpennoteSegmentItem(
                                  value: category,
                                  label: category.displayName,
                                  icon: category.icon,
                                ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              Text(
                                'Paper tone',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(width: 8),
                              for (final tone in _PaperToneOption.values) ...[
                                _PaperToneChip(
                                  option: tone,
                                  selected: _selectedTone == tone,
                                  isApple: isApple,
                                  onTap: () {
                                    AppleHaptics.selection();
                                    setState(() => _selectedTone = tone);
                                  },
                                ),
                                const SizedBox(width: 6),
                              ],
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Divider(
                        height: 1,
                        thickness: OpennoteTokens.hairlineWidth,
                        color: OpennoteTokens.hairlineColor(colorScheme),
                      ),
                      Expanded(
                        child: CustomScrollView(
                          slivers: [
                            SliverPadding(
                              padding: const EdgeInsets.fromLTRB(
                                14,
                                10,
                                14,
                                10,
                              ),
                              sliver: SliverGrid(
                                gridDelegate:
                                    const SliverGridDelegateWithMaxCrossAxisExtent(
                                      maxCrossAxisExtent: 142,
                                      mainAxisSpacing: 10,
                                      crossAxisSpacing: 10,
                                      childAspectRatio: 0.88,
                                    ),
                                delegate: SliverChildListDelegate([
                                  for (final template in templates)
                                    Builder(
                                      builder: (context) {
                                        final isGated =
                                            !widget.isPro &&
                                            widget.onProFeatureRequested !=
                                                null &&
                                            PaperTemplateSection.proPatterns
                                                .contains(
                                                  template.backgroundPattern,
                                                );
                                        final previewBg =
                                            _previewBackgroundColor(template);
                                        final isSelected =
                                            _isCurrentlySelectedTemplate(
                                              template,
                                              page,
                                            );

                                        return _TemplateCard(
                                          template: template,
                                          pageSize: pageSize,
                                          invert: _previewInvertFor(template),
                                          selected: isSelected,
                                          showProBadge: isGated,
                                          backgroundColor: previewBg,
                                          isApple: isApple,
                                          onTap: () {
                                            AppleHaptics.selection();
                                            if (isGated) {
                                              widget.onProFeatureRequested!(
                                                'paper_pattern_${template.backgroundPattern.name}',
                                              );
                                              return;
                                            }
                                            widget.onTemplateSelected(
                                              _resolveSelectedTemplate(
                                                template,
                                              ),
                                            );
                                            Navigator.pop(context);
                                          },
                                        );
                                      },
                                    ),
                                ]),
                              ),
                            ),
                            if (showProStudioBanner)
                              SliverPadding(
                                padding: const EdgeInsets.fromLTRB(
                                  14,
                                  2,
                                  14,
                                  12,
                                ),
                                sliver: SliverToBoxAdapter(
                                  child: _PaperStudioProBanner(
                                    isApple: isApple,
                                    onTap: () {
                                      AppleHaptics.selection();
                                      widget.onProFeatureRequested!(
                                        'paper_templates_studio',
                                      );
                                    },
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      Divider(
                        height: 1,
                        thickness: OpennoteTokens.hairlineWidth,
                        color: OpennoteTokens.hairlineColor(colorScheme),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(14, 4, 14, 6),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              style: TextButton.styleFrom(
                                visualDensity: VisualDensity.compact,
                                splashFactory: isApple
                                    ? NoSplash.splashFactory
                                    : null,
                                shape: const RoundedRectangleBorder(
                                  borderRadius: OpennoteTokens.borderRadiusPill,
                                ),
                              ),
                              onPressed: () {
                                AppleHaptics.selection();
                                Navigator.pop(context);
                              },
                              child: Text(t.common.cancel),
                            ),
                          ],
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
    );
  }
}

class _PaperToneChip extends StatelessWidget {
  const _PaperToneChip({
    required this.option,
    required this.selected,
    required this.isApple,
    required this.onTap,
  });

  final _PaperToneOption option;
  final bool selected;
  final bool isApple;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = colorScheme.brightness == Brightness.dark;

    return Material(
      color: selected
          ? colorScheme.primaryContainer.withValues(alpha: isDark ? 0.65 : 0.85)
          : OpennoteTokens.subtleSurface(colorScheme.brightness),
      borderRadius: OpennoteTokens.borderRadiusPill,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        borderRadius: OpennoteTokens.borderRadiusPill,
        splashFactory: isApple ? NoSplash.splashFactory : null,
        splashColor: isApple ? Colors.transparent : null,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            borderRadius: OpennoteTokens.borderRadiusPill,
            border: Border.all(
              color: selected
                  ? colorScheme.primary.withValues(alpha: 0.65)
                  : OpennoteTokens.hairlineColor(colorScheme),
              width: OpennoteTokens.hairlineWidth,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (option.color != null) ...[
                Container(
                  width: 11,
                  height: 11,
                  decoration: BoxDecoration(
                    color: option.color,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: colorScheme.outline.withValues(alpha: 0.45),
                      width: 0.9,
                    ),
                  ),
                ),
                const SizedBox(width: 5),
              ],
              Text(
                option.displayName,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: selected
                      ? colorScheme.onPrimaryContainer
                      : colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TemplateCard extends StatelessWidget {
  const _TemplateCard({
    required this.template,
    required this.pageSize,
    required this.invert,
    required this.selected,
    required this.showProBadge,
    required this.backgroundColor,
    required this.isApple,
    required this.onTap,
  });

  final PageTemplate template;
  final Size pageSize;
  final bool invert;
  final bool selected;
  final bool showProBadge;
  final Color backgroundColor;
  final bool isApple;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = colorScheme.brightness == Brightness.dark;
    final proAccent = OpennoteTokens.proAccentFor(colorScheme.brightness);

    final borderColor = selected
        ? colorScheme.primary
        : showProBadge
        ? proAccent.withValues(alpha: isDark ? 0.42 : 0.32)
        : OpennoteTokens.hairlineColor(colorScheme);

    return Material(
      color: Colors.transparent,
      borderRadius: OpennoteTokens.borderRadiusMd,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        borderRadius: OpennoteTokens.borderRadiusMd,
        splashFactory: isApple ? NoSplash.splashFactory : null,
        splashColor: isApple ? Colors.transparent : null,
        highlightColor: colorScheme.primary.withValues(alpha: 0.08),
        onTap: onTap,
        child: AnimatedContainer(
          duration: OpennoteTokens.durationFast,
          curve: OpennoteTokens.curveStandard,
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: selected
                ? colorScheme.primaryContainer.withValues(
                    alpha: isDark ? 0.35 : 0.48,
                  )
                : OpennoteTokens.subtleSurface(
                    colorScheme.brightness,
                  ).withValues(alpha: isDark ? 0.52 : 0.62),
            borderRadius: OpennoteTokens.borderRadiusMd,
            border: Border.all(
              color: borderColor,
              width: selected ? 1.75 : OpennoteTokens.hairlineWidth,
            ),
          ),
          child: Column(
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: OpennoteTokens.borderRadiusSm,
                        boxShadow: OpennoteTokens.cardShadow(
                          colorScheme.brightness,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: OpennoteTokens.borderRadiusSm,
                        child: FittedBox(
                          fit: BoxFit.contain,
                          child: CanvasBackgroundPreview(
                            selected: selected,
                            invert: invert,
                            backgroundColor: backgroundColor,
                            backgroundPattern: template.backgroundPattern,
                            backgroundImage: null,
                            pageSize: pageSize,
                            lineHeight: template.lineHeight,
                            lineThickness: template.lineThickness,
                          ),
                        ),
                      ),
                    ),
                    if (selected)
                      Positioned(
                        top: 6,
                        left: 6,
                        child: Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            color: colorScheme.primary,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.18),
                                blurRadius: 4,
                                offset: const Offset(0, 1),
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.check_rounded,
                            size: 14,
                            color: colorScheme.onPrimary,
                          ),
                        ),
                      ),
                    if (showProBadge)
                      const Positioned(
                        top: 6,
                        right: 6,
                        child: ProBadge(
                          size: ProBadgeSize.compact,
                          showIcon: true,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 7),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: backgroundColor,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: colorScheme.outline.withValues(alpha: 0.45),
                        width: 0.8,
                      ),
                    ),
                  ),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(
                      template.name,
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: selected
                            ? colorScheme.primary
                            : colorScheme.onSurface,
                        letterSpacing: -0.1,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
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

class _PaperStudioProBanner extends StatelessWidget {
  const _PaperStudioProBanner({required this.isApple, required this.onTap});

  final bool isApple;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final proAccent = OpennoteTokens.proAccentFor(colorScheme.brightness);
    final proContainer = OpennoteTokens.proContainerFor(colorScheme.brightness);

    return Material(
      color: proContainer.withValues(alpha: 0.68),
      borderRadius: OpennoteTokens.borderRadiusMd,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        borderRadius: OpennoteTokens.borderRadiusMd,
        splashFactory: isApple ? NoSplash.splashFactory : null,
        splashColor: isApple ? Colors.transparent : null,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: OpennoteTokens.borderRadiusMd,
            border: Border.all(
              color: proAccent.withValues(alpha: 0.34),
              width: OpennoteTokens.hairlineWidth,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: proAccent.withValues(alpha: 0.16),
                  borderRadius: OpennoteTokens.borderRadiusXs,
                ),
                child: Icon(
                  Icons.auto_awesome_rounded,
                  size: 16,
                  color: proAccent,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Unlock the Full Paper Studio',
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      'Cornell Notes, Engineering Grids, Isometric & custom paper tones.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 11.5,
                        color: colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Icon(Icons.chevron_right_rounded, size: 18, color: proAccent),
            ],
          ),
        ),
      ),
    );
  }
}
