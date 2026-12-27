/// Modified with GPT-6 Codex.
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
import 'package:saber/components/home/quick_template_strip.dart';
import 'package:saber/components/theming/saber_theme.dart';
import 'package:saber/data/file_manager/starter_notebook_seeder.dart';
import 'package:saber/data/haptics/apple_haptics.dart';
import 'package:saber/data/routes.dart';
import 'package:saber/i18n/strings.g.dart';

/// Inspiring empty-state studio card shown on Home when no notebooks exist yet,
/// pairing a serene editorial shelf illustration, a clear primary CTA, a
/// one-tap interactive starter guide button, and quick-start paper templates.
class Welcome extends StatelessWidget {
  const Welcome({
    super.key,
    this.onCreateTemplate,
    this.onProTemplateTap,
    this.onImportPdf,
    this.onOpenStarterGuide,
  });

  final ValueChanged<QuickTemplateKind>? onCreateTemplate;
  final ValueChanged<QuickTemplateKind>? onProTemplateTap;
  final VoidCallback? onImportPdf;

  /// Optional override invoked when the user taps "Try Interactive Starter Guide".
  final VoidCallback? onOpenStarterGuide;

  void _startFirstNotebook(BuildContext context) {
    unawaited(AppleHaptics.medium());
    if (onCreateTemplate != null) {
      onCreateTemplate!(QuickTemplateKind.blankPage);
      return;
    }
    GoRouter.maybeOf(context)?.push(RoutePaths.edit);
  }

  Future<void> _openStarterGuide(BuildContext context) async {
    unawaited(AppleHaptics.light());
    if (onOpenStarterGuide != null) {
      onOpenStarterGuide!();
      return;
    }
    final notePath = await StarterNotebookSeeder.createStarterNotebookNow();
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
          constraints: const BoxConstraints(maxWidth: 540),
          padding: const EdgeInsets.fromLTRB(22, 30, 22, 24),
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
            children: [
              _EmptyShelfIllustration(
                accentColor: colorScheme.primary,
                isDark: isDark,
              ),
              const SizedBox(height: 22),
              Text(
                t.home.welcome,
                style: textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.1,
                  color: colorScheme.primary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                'Start Your First Notebook',
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.5,
                  color: colorScheme.onSurface,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 340),
                child: Text(
                  t.home.createNewNote,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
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
                    onPressed: () => _startFirstNotebook(context),
                  ),
                  OpennoteCtaButton(
                    key: const ValueKey('welcome-starter-guide-cta'),
                    label: 'Try Interactive Starter Guide',
                    icon: isCupertino
                        ? CupertinoIcons.sparkles
                        : Icons.auto_awesome_rounded,
                    variant: OpennoteCtaVariant.secondary,
                    size: OpennoteCtaSize.medium,
                    onPressed: () => unawaited(_openStarterGuide(context)),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: Divider(
                      height: 0.5,
                      thickness: 0.5,
                      color: OpennoteTokens.hairlineColor(colorScheme),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                      'Choose a paper style',
                      style: textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant.withValues(
                          alpha: 0.78,
                        ),
                        letterSpacing: -0.05,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Divider(
                      height: 0.5,
                      thickness: 0.5,
                      color: OpennoteTokens.hairlineColor(colorScheme),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              QuickTemplateStrip(
                compact: true,
                embedded: true,
                showHeader: false,
                onCreateTemplate: onCreateTemplate,
                onProTemplateTap: onProTemplateTap,
                onImportPdf: onImportPdf,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyShelfIllustration extends StatelessWidget {
  const _EmptyShelfIllustration({
    required this.accentColor,
    required this.isDark,
  });

  final Color accentColor;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        width: 148,
        height: 102,
        child: CustomPaint(
          painter: _WarmNotebookStackPainter(
            accentColor: accentColor,
            isDark: isDark,
          ),
        ),
      ),
    );
  }
}

class _WarmNotebookStackPainter extends CustomPainter {
  const _WarmNotebookStackPainter({
    required this.accentColor,
    required this.isDark,
  });

  final Color accentColor;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2 + 4);

    // Soft radial studio glow behind the notebook stack.
    final haloPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          accentColor.withValues(alpha: isDark ? 0.22 : 0.12),
          accentColor.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: 64));
    canvas.drawCircle(center, 64, haloPaint);

    // Back tilted linen notebook.
    canvas.save();
    canvas.translate(center.dx - 16, center.dy - 2);
    canvas.rotate(-0.12);
    final backRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-28, -36, 56, 72),
      const Radius.circular(8),
    );
    canvas.drawRRect(
      backRect,
      Paint()
        ..color = isDark ? const Color(0xFF28344B) : const Color(0xFFE6ECF7),
    );
    canvas.drawRRect(
      backRect,
      Paint()
        ..color = accentColor.withValues(alpha: isDark ? 0.35 : 0.22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8,
    );
    canvas.restore();

    // Front warm-alabaster paper notebook sheet.
    canvas.save();
    canvas.translate(center.dx + 8, center.dy);
    canvas.rotate(0.05);
    final frontRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-31, -38, 62, 76),
      const Radius.circular(9),
    );
    canvas.drawRRect(
      frontRect.shift(const Offset(0, 4)),
      Paint()
        ..color = Colors.black.withValues(alpha: isDark ? 0.36 : 0.08)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    canvas.drawRRect(
      frontRect,
      Paint()
        ..color = isDark ? const Color(0xFF23262E) : const Color(0xFFFFFEFA),
    );
    canvas.drawRRect(
      frontRect,
      Paint()
        ..color = (isDark ? Colors.white : Colors.black).withValues(
          alpha: isDark ? 0.14 : 0.10,
        )
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.7,
    );

    // Delicate notebook lines & warm ink flourish.
    final rulePaint = Paint()
      ..color = (isDark ? Colors.white : Colors.black).withValues(
        alpha: isDark ? 0.10 : 0.07,
      )
      ..strokeWidth = 0.7;
    for (double y = -20; y <= 24; y += 11) {
      canvas.drawLine(Offset(-22, y), Offset(22, y), rulePaint);
    }

    final inkPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;
    final flourish = Path()
      ..moveTo(-16, 4)
      ..cubicTo(-6, -12, 6, 12, 16, -6);
    canvas.drawPath(flourish, inkPaint);

    // Tiny warm gold bookmark ribbon at top-right.
    final ribbonRect = RRect.fromRectAndCorners(
      const Rect.fromLTWH(13, -38, 7, 14),
      bottomLeft: const Radius.circular(2),
      bottomRight: const Radius.circular(2),
    );
    canvas.drawRRect(
      ribbonRect,
      Paint()
        ..color = OpennoteTokens.proAccentFor(
          isDark ? Brightness.dark : Brightness.light,
        ),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _WarmNotebookStackPainter oldDelegate) =>
      oldDelegate.accentColor != accentColor || oldDelegate.isDark != isDark;
}
