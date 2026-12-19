/// 🤖 Generated wholely or partially with Gemini 4 Neon (Medium); Google Antigravity
/// 🤖 Modified with Gemini 4 Neon (High); Google Antigravity
/// 🤖 Modified with Claude Opus 4.6; Google Antigravity
library;

import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:saber/components/design_system/opennote_tokens.dart';
import 'package:saber/components/home/home_studio_ergonomics.dart';
import 'package:saber/components/theming/saber_theme.dart';
import 'package:saber/data/file_manager/file_manager.dart';
import 'package:saber/data/haptics/apple_haptics.dart';
import 'package:saber/data/monetization/monetization_coordinator.dart';
import 'package:saber/data/prefs.dart';
import 'package:saber/data/routes.dart';
import 'package:saber/i18n/strings.g.dart';
import 'package:saber/pages/editor/editor.dart';
import 'package:sbn/canvas_background_pattern.dart';

/// Supported one-tap quick-start notebook templates in [QuickTemplateStrip].
enum QuickTemplateKind {
  blankPage,
  ruledPaper,
  engineeringGrid,
  dotMatrix,
  cornellStudy,
  infiniteCanvas,
  importPdf,
}

/// Metadata describing a single quick-start template card.
class QuickTemplateItem {
  const QuickTemplateItem({
    required this.kind,
    required this.title,
    required this.subtitle,
    required this.accentColor,
    required this.icon,
    this.isPro = false,
  });

  final QuickTemplateKind kind;
  final String title;
  final String subtitle;
  final Color accentColor;
  final IconData icon;
  final bool isPro;

  /// Canonical gallery of quick-start notebook templates.
  static const defaults = [
    QuickTemplateItem(
      kind: QuickTemplateKind.blankPage,
      title: 'Blank Page',
      subtitle: 'Clean studio sheet',
      accentColor: OpennoteTokens.brandSeed,
      icon: Icons.note_add_outlined,
    ),
    QuickTemplateItem(
      kind: QuickTemplateKind.ruledPaper,
      title: 'Ruled Paper',
      subtitle: 'Classic lined notes',
      accentColor: Color(0xFF4A6FA5),
      icon: Icons.subject_rounded,
    ),
    QuickTemplateItem(
      kind: QuickTemplateKind.engineeringGrid,
      title: 'Engineering Grid',
      subtitle: '5mm precision grid',
      accentColor: Color(0xFF1B6B76),
      icon: Icons.grid_4x4_rounded,
    ),
    QuickTemplateItem(
      kind: QuickTemplateKind.dotMatrix,
      title: 'Dot Matrix',
      subtitle: 'Bullet & sketch dots',
      accentColor: Color(0xFF2E6F56),
      icon: Icons.grain_rounded,
    ),
    QuickTemplateItem(
      kind: QuickTemplateKind.cornellStudy,
      title: 'Cornell Study',
      subtitle: 'Cues, notes & summary',
      accentColor: Color(0xFF8D5B2C),
      icon: Icons.view_sidebar_outlined,
    ),
    QuickTemplateItem(
      kind: QuickTemplateKind.infiniteCanvas,
      title: 'Infinite Canvas',
      subtitle: 'Boundless diagram board',
      accentColor: Color(0xFF6B4E84),
      icon: Icons.all_inclusive_rounded,
      isPro: true,
    ),
    QuickTemplateItem(
      kind: QuickTemplateKind.importPdf,
      title: 'Import PDF',
      subtitle: 'Annotate documents',
      accentColor: Color(0xFFB54738),
      icon: Icons.picture_as_pdf_outlined,
    ),
  ];
}

/// Horizontal quick-start gallery strip that lets users create a templated
/// notebook or import a PDF in one tap.
class QuickTemplateStrip extends StatelessWidget {
  const QuickTemplateStrip({
    super.key,
    this.createPath,
    this.onCreateTemplate,
    this.onProTemplateTap,
    this.onImportPdf,
    this.compact = false,
    this.showHeader = true,
  });

  /// Optional directory path in which new notebooks should be created.
  final String? createPath;

  /// Called when the user selects a free template (excluding Pro templates).
  final ValueChanged<QuickTemplateKind>? onCreateTemplate;

  /// Called when the user taps a Pro-badged template (e.g. Infinite Canvas)
  /// so integrators can route to the Opennote Pro paywall.
  final ValueChanged<QuickTemplateKind>? onProTemplateTap;

  /// Optional custom handler for the "Import PDF" card.
  final VoidCallback? onImportPdf;

  /// Uses a tighter height suitable for compact headers or empty-state cards.
  final bool compact;

  /// Whether to render the "Quick Start" section header above the strip.
  final bool showHeader;

  Future<void> _handleTap(
    BuildContext context,
    QuickTemplateItem item, {
    required bool hasProAccess,
  }) async {
    if (item.isPro) {
      if (!hasProAccess && onProTemplateTap != null) {
        unawaited(AppleHaptics.selection());
        onProTemplateTap!(item.kind);
        return;
      }
      if (item.kind == QuickTemplateKind.infiniteCanvas) {
        unawaited(AppleHaptics.medium());
        context.go(HomeRoutes.getRoute(2));
        return;
      }
    }

    if (item.kind == QuickTemplateKind.importPdf) {
      unawaited(AppleHaptics.light());
      if (onImportPdf != null) {
        onImportPdf!();
        return;
      }
      if (onCreateTemplate != null) {
        onCreateTemplate!(item.kind);
        return;
      }
      await _defaultImportPdf(context);
      return;
    }

    unawaited(AppleHaptics.medium());
    if (onCreateTemplate != null) {
      onCreateTemplate!(item.kind);
      return;
    }

    await _defaultCreateNote(context, item.kind);
  }

  static CanvasBackgroundPattern? _patternForKind(QuickTemplateKind kind) {
    return switch (kind) {
      QuickTemplateKind.blankPage => CanvasBackgroundPattern.none,
      QuickTemplateKind.ruledPaper => CanvasBackgroundPattern.collegeLtr,
      QuickTemplateKind.engineeringGrid =>
        CanvasBackgroundPattern.engineeringGrid,
      QuickTemplateKind.dotMatrix => CanvasBackgroundPattern.dots,
      QuickTemplateKind.cornellStudy => CanvasBackgroundPattern.cornell,
      QuickTemplateKind.infiniteCanvas || QuickTemplateKind.importPdf => null,
    };
  }

  Future<void> _defaultCreateNote(
    BuildContext context,
    QuickTemplateKind kind,
  ) async {
    final pattern = _patternForKind(kind);
    if (pattern != null) {
      stows.lastBackgroundPattern.value = pattern;
    }
    if (createPath == null || createPath!.isEmpty) {
      context.push(RoutePaths.edit);
      return;
    }
    final newFilePath = await FileManager.newFilePath('$createPath/');
    if (!context.mounted) return;
    context.push(RoutePaths.editFilePath(newFilePath));
  }

  Future<void> _defaultImportPdf(BuildContext context) async {
    if (!Editor.canRasterPdf) return;
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf'],
      allowMultiple: false,
      withData: false,
    );
    if (result == null) return;
    final filePath = result.files.single.path;
    final fileName = result.files.single.name;
    if (filePath == null) return;

    final baseName = fileName.toLowerCase().endsWith('.pdf')
        ? fileName.substring(0, fileName.length - 4)
        : fileName;
    final sbnFilePath = await FileManager.suffixFilePathToMakeItUnique(
      '${createPath ?? ''}/$baseName',
    );
    if (!context.mounted) return;
    context.push(RoutePaths.editImportPdf(sbnFilePath, filePath));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final platform = theme.platform;
    final width = MediaQuery.sizeOf(context).width;
    final horizontalPadding = compact
        ? 4.0
        : HomeStudioErgonomics.horizontalPaddingForWidth(width);
    final cardHeight = compact ? 108.0 : 128.0;
    final cardWidth = compact ? 110.0 : 118.0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showHeader)
          Padding(
            padding: EdgeInsets.fromLTRB(
              horizontalPadding + 2,
              14,
              horizontalPadding + 2,
              10,
            ),
            child: Row(
              children: [
                Text(
                  'Quick Start',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.1,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const Spacer(),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      platform.isCupertino
                          ? CupertinoIcons.sparkles
                          : Icons.auto_awesome_rounded,
                      size: 13,
                      color: colorScheme.primary.withValues(alpha: 0.85),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      t.home.create.newNote,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.1,
                        color: colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ListenableBuilder(
          listenable: MonetizationCoordinator.instance.entitlementService,
          builder: (context, _) {
            final hasProAccess = MonetizationCoordinator.instance.isPro;
            return SizedBox(
              height: cardHeight,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: HomeStudioErgonomics.horizontalPhysicsFor(platform),
                padding: EdgeInsets.symmetric(
                  horizontal: horizontalPadding,
                  vertical: 2,
                ),
                itemCount: QuickTemplateItem.defaults.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final item = QuickTemplateItem.defaults[index];
                  return SizedBox(
                    width: cardWidth,
                    child: _QuickTemplateCard(
                      item: item,
                      compact: compact,
                      showProBadge: item.isPro && !hasProAccess,
                      onTap: () =>
                          _handleTap(context, item, hasProAccess: hasProAccess),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ],
    );
  }
}

class _QuickTemplateCard extends StatelessWidget {
  const _QuickTemplateCard({
    required this.item,
    required this.compact,
    required this.showProBadge,
    required this.onTap,
  });

  final QuickTemplateItem item;
  final bool compact;
  final bool showProBadge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final platform = theme.platform;
    final isDark = colorScheme.brightness == Brightness.dark;
    final surface = isDark
        ? OpennoteTokens.cardDarkSurface
        : OpennoteTokens.cardLightSurface;
    final proAccent = OpennoteTokens.proAccentFor(colorScheme.brightness);

    return TactilePressScale(
      pressedScale: 0.962,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(OpennoteTokens.radiusMd),
          boxShadow: HomeStudioErgonomics.paperCardShadow(
            colorScheme.brightness,
          ),
        ),
        child: Material(
          color: surface,
          borderRadius: BorderRadius.circular(OpennoteTokens.radiusMd),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: ValueKey('QuickTemplate_${item.kind.name}'),
            onTap: onTap,
            splashFactory: HomeStudioErgonomics.splashFactoryFor(platform),
            borderRadius: BorderRadius.circular(OpennoteTokens.radiusMd),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(OpennoteTokens.radiusMd),
                border: Border.fromBorderSide(
                  showProBadge
                      ? BorderSide(
                          color: proAccent.withValues(
                            alpha: isDark ? 0.55 : 0.42,
                          ),
                          width: HomeStudioErgonomics.cupertinoHairlineWidth,
                        )
                      : HomeStudioErgonomics.cardHairlineBorder(colorScheme),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CustomPaint(
                          painter: _TemplateMiniaturePainter(
                            kind: item.kind,
                            accentColor: item.accentColor,
                            isDark: isDark,
                          ),
                        ),
                        if (showProBadge)
                          Positioned(
                            top: 6,
                            right: 6,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: proAccent,
                                borderRadius: BorderRadius.circular(
                                  OpennoteTokens.radiusPill,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: proAccent.withValues(alpha: 0.28),
                                    blurRadius: 4,
                                    offset: const Offset(0, 1),
                                  ),
                                ],
                              ),
                              child: Text(
                                'PRO',
                                style: TextStyle(
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.5,
                                  color: OpennoteTokens.onProAccentFor(
                                    colorScheme.brightness,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: compact ? 6 : 8,
                    ),
                    decoration: BoxDecoration(
                      border: Border(
                        top: HomeStudioErgonomics.cardHairlineBorder(
                          colorScheme,
                          alpha: 0.34,
                        ),
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.2,
                            color: colorScheme.onSurface,
                          ),
                        ),
                        if (!compact) ...[
                          const SizedBox(height: 1),
                          Text(
                            item.subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10,
                              letterSpacing: -0.05,
                              color: colorScheme.onSurfaceVariant.withValues(
                                alpha: 0.82,
                              ),
                            ),
                          ),
                        ],
                      ],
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

class _TemplateMiniaturePainter extends CustomPainter {
  const _TemplateMiniaturePainter({
    required this.kind,
    required this.accentColor,
    required this.isDark,
  });

  final QuickTemplateKind kind;
  final Color accentColor;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    // Soft studio mat backdrop behind the miniature stationery sheet.
    final trayPaint = Paint()
      ..color = isDark ? const Color(0xFF14161B) : const Color(0xFFF3F1EB);
    canvas.drawRect(Offset.zero & size, trayPaint);

    // Infinite Canvas fills the full preview window as a boundless studio field.
    if (kind == QuickTemplateKind.infiniteCanvas) {
      _paintInfiniteCanvas(canvas, size);
      return;
    }

    // Miniature warm-alabaster paper sheet resting on the studio tray.
    final sheetRect = Rect.fromLTRB(
      size.width * 0.14,
      8,
      size.width * 0.86,
      size.height + 6,
    );
    final sheetRRect = RRect.fromRectAndCorners(
      sheetRect,
      topLeft: const Radius.circular(6),
      topRight: const Radius.circular(6),
    );

    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: isDark ? 0.36 : 0.08)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawRRect(sheetRRect.shift(const Offset(0, 1.5)), shadowPaint);

    final paperColor = isDark
        ? const Color(0xFF23262E)
        : const Color(0xFFFFFEFA);
    canvas.drawRRect(sheetRRect, Paint()..color = paperColor);

    final borderPaint = Paint()
      ..color = (isDark ? Colors.white : Colors.black).withValues(
        alpha: isDark ? 0.10 : 0.08,
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.6;
    canvas.drawRRect(sheetRRect, borderPaint);

    canvas.save();
    canvas.clipRRect(sheetRRect);

    switch (kind) {
      case QuickTemplateKind.blankPage:
        _paintBlankSheet(canvas, sheetRect);
      case QuickTemplateKind.ruledPaper:
        _paintRuledSheet(canvas, sheetRect);
      case QuickTemplateKind.engineeringGrid:
        _paintEngineeringGrid(canvas, sheetRect);
      case QuickTemplateKind.dotMatrix:
        _paintDotMatrix(canvas, sheetRect);
      case QuickTemplateKind.cornellStudy:
        _paintCornellSheet(canvas, sheetRect);
      case QuickTemplateKind.importPdf:
        _paintPdfSheet(canvas, sheetRect);
      case QuickTemplateKind.infiniteCanvas:
        break;
    }

    canvas.restore();
  }

  void _paintBlankSheet(Canvas canvas, Rect rect) {
    // Subtle calligraphic ink flourish to evoke a fresh inviting sheet.
    final strokePaint = Paint()
      ..color = accentColor.withValues(alpha: isDark ? 0.55 : 0.38)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;

    final cy = rect.top + rect.height * 0.44;
    final path = Path()
      ..moveTo(rect.left + 12, cy + 4)
      ..cubicTo(
        rect.left + rect.width * 0.35,
        cy - 10,
        rect.left + rect.width * 0.62,
        cy + 10,
        rect.right - 14,
        cy - 4,
      );
    canvas.drawPath(path, strokePaint);
  }

  void _paintRuledSheet(Canvas canvas, Rect rect) {
    final marginX = rect.left + rect.width * 0.22;
    final marginPaint = Paint()
      ..color = const Color(0xFFD97770).withValues(alpha: isDark ? 0.42 : 0.48)
      ..strokeWidth = 0.8;
    canvas.drawLine(
      Offset(marginX, rect.top),
      Offset(marginX, rect.bottom),
      marginPaint,
    );

    final rulePaint = Paint()
      ..color = accentColor.withValues(alpha: isDark ? 0.28 : 0.22)
      ..strokeWidth = 0.7;
    for (double y = rect.top + 12; y < rect.bottom; y += 8.5) {
      canvas.drawLine(
        Offset(rect.left + 4, y),
        Offset(rect.right - 4, y),
        rulePaint,
      );
    }
  }

  void _paintEngineeringGrid(Canvas canvas, Rect rect) {
    const minorStep = 7.5;
    final minorPaint = Paint()
      ..color = accentColor.withValues(alpha: isDark ? 0.20 : 0.16)
      ..strokeWidth = 0.55;
    final majorPaint = Paint()
      ..color = accentColor.withValues(alpha: isDark ? 0.38 : 0.30)
      ..strokeWidth = 0.85;

    var col = 0;
    for (double x = rect.left + minorStep; x < rect.right; x += minorStep) {
      col++;
      canvas.drawLine(
        Offset(x, rect.top),
        Offset(x, rect.bottom),
        col % 3 == 0 ? majorPaint : minorPaint,
      );
    }
    var row = 0;
    for (double y = rect.top + minorStep; y < rect.bottom; y += minorStep) {
      row++;
      canvas.drawLine(
        Offset(rect.left, y),
        Offset(rect.right, y),
        row % 3 == 0 ? majorPaint : minorPaint,
      );
    }
  }

  void _paintDotMatrix(Canvas canvas, Rect rect) {
    const step = 9.0;
    final dotPaint = Paint()
      ..color = accentColor.withValues(alpha: isDark ? 0.48 : 0.42);
    for (double x = rect.left + 8; x < rect.right - 4; x += step) {
      for (double y = rect.top + 8; y < rect.bottom; y += step) {
        canvas.drawCircle(Offset(x, y), 1.05, dotPaint);
      }
    }
  }

  void _paintCornellSheet(Canvas canvas, Rect rect) {
    final headerY = rect.top + 12;
    final cueX = rect.left + rect.width * 0.31;
    final summaryY = rect.top + rect.height * 0.68;

    final dividerPaint = Paint()
      ..color = accentColor.withValues(alpha: isDark ? 0.48 : 0.44)
      ..strokeWidth = 0.9;
    final rulePaint = Paint()
      ..color = accentColor.withValues(alpha: isDark ? 0.22 : 0.18)
      ..strokeWidth = 0.65;

    canvas.drawLine(
      Offset(rect.left, headerY),
      Offset(rect.right, headerY),
      dividerPaint,
    );
    canvas.drawLine(
      Offset(cueX, headerY),
      Offset(cueX, summaryY),
      dividerPaint,
    );
    canvas.drawLine(
      Offset(rect.left, summaryY),
      Offset(rect.right, summaryY),
      dividerPaint,
    );

    for (double y = headerY + 8; y < summaryY - 3; y += 7.5) {
      canvas.drawLine(
        Offset(cueX + 5, y),
        Offset(rect.right - 6, y),
        rulePaint,
      );
    }
  }

  void _paintInfiniteCanvas(Canvas canvas, Size size) {
    const step = 12.0;
    final dotPaint = Paint()
      ..color = accentColor.withValues(alpha: isDark ? 0.30 : 0.22);
    for (double x = 8; x < size.width; x += step) {
      for (double y = 8; y < size.height; y += step) {
        canvas.drawCircle(Offset(x, y), 0.9, dotPaint);
      }
    }

    // Minimalist mind-map nodes conveying boundless spatial thinking.
    final center = Offset(size.width * 0.48, size.height * 0.52);
    final nodeA = Offset(size.width * 0.24, size.height * 0.34);
    final nodeB = Offset(size.width * 0.74, size.height * 0.68);
    final linkPaint = Paint()
      ..color = accentColor.withValues(alpha: isDark ? 0.50 : 0.42)
      ..strokeWidth = 1.2;
    canvas.drawLine(nodeA, center, linkPaint);
    canvas.drawLine(center, nodeB, linkPaint);

    final nodeFill = Paint()
      ..color = isDark ? const Color(0xFF2B2538) : const Color(0xFFFFFEFA);
    final nodeBorder = Paint()
      ..color = accentColor.withValues(alpha: isDark ? 0.75 : 0.65)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;

    for (final (pos, w, h) in [
      (center, 28.0, 14.0),
      (nodeA, 20.0, 10.0),
      (nodeB, 22.0, 10.0),
    ]) {
      final r = RRect.fromRectAndRadius(
        Rect.fromCenter(center: pos, width: w, height: h),
        const Radius.circular(4),
      );
      canvas.drawRRect(r, nodeFill);
      canvas.drawRRect(r, nodeBorder);
    }
  }

  void _paintPdfSheet(Canvas canvas, Rect rect) {
    final headerRect = Rect.fromLTWH(
      rect.left + 8,
      rect.top + 9,
      rect.width - 16,
      7,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(headerRect, const Radius.circular(2)),
      Paint()..color = accentColor.withValues(alpha: isDark ? 0.45 : 0.24),
    );

    final textLinePaint = Paint()
      ..color = (isDark ? Colors.white : Colors.black).withValues(
        alpha: isDark ? 0.18 : 0.14,
      )
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < 4; i++) {
      final y = rect.top + 23 + i * 7.5;
      final rightInset = i == 3 ? 24.0 : 10.0;
      canvas.drawLine(
        Offset(rect.left + 8, y),
        Offset(rect.right - rightInset, y),
        textLinePaint,
      );
    }

    // Subtle warm highlighter mark across one text line.
    final highlightRect = Rect.fromLTWH(
      rect.left + 10,
      rect.top + 28,
      rect.width * 0.48,
      5,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(highlightRect, const Radius.circular(1.5)),
      Paint()..color = const Color(0xFFF59E0B).withValues(alpha: 0.35),
    );
  }

  @override
  bool shouldRepaint(covariant _TemplateMiniaturePainter oldDelegate) =>
      oldDelegate.kind != kind ||
      oldDelegate.accentColor != accentColor ||
      oldDelegate.isDark != isDark;
}
