/// 🤖 Generated wholely or partially with Gemini 4 Neon (Medium); Google Antigravity
/// 🤖 Modified with Claude Opus 5.5; Google Antigravity
/// 🤖 Modified with Gemini 4 Neon (High); Google Antigravity
library;

import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';
import 'package:saber/components/onboarding/onboarding_motion.dart';

/// Step 1: a calm welcome with a paper-and-ink preview and a privacy promise.
class OnboardingWelcomeStep extends StatelessWidget {
  /// Creates the Step 1 welcome widget.
  const OnboardingWelcomeStep({super.key});

  /// Hero headline shown on the welcome step.
  static const headline = 'A calm place for your best ideas.';

  /// Supporting subtitle shown below [headline].
  static const subtitle =
      'Write, sketch and think on paper that never runs out.';

  /// Reassuring privacy promise shown beneath the hero.
  static const privacyPromise = 'Private by design. Zero ads. Works offline.';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isCompact = MediaQuery.sizeOf(context).width < 400;

    return OnboardingPageBody(
      children: [
        SizedBox(height: isCompact ? 4 : 20),
        OnboardingEntrance(
          child: PaperInkPreview(height: isCompact ? 168 : 208),
        ),
        SizedBox(height: isCompact ? 28 : 40),
        OnboardingEntrance(
          order: 1,
          child: Text(
            'Welcome to Opennote',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleSmall?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 10),
        const OnboardingEntrance(
          order: 2,
          child: OnboardingHeadline(title: headline, subtitle: subtitle),
        ),
        SizedBox(height: isCompact ? 28 : 36),
        const OnboardingEntrance(order: 3, child: _PrivacyPromise()),
      ],
    );
  }
}

class _PrivacyPromise extends StatelessWidget {
  const _PrivacyPromise();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Semantics(
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: colorScheme.outlineVariant.withValues(alpha: 0.5),
            width: 0.5,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Icon(Icons.lock_rounded, size: 18, color: colorScheme.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  OnboardingWelcomeStep.privacyPromise,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A soothing sheet of ruled paper with ink gently writing itself across it.
class PaperInkPreview extends StatelessWidget {
  /// Creates the paper-and-ink hero preview.
  const PaperInkPreview({super.key, required this.height});

  /// Height of the preview card.
  final double height;

  static const _inkDuration = Duration(milliseconds: 1600);

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final paper = isDark
        ? colorScheme.surfaceContainerHigh
        : Color.alphaBlend(
            const Color(0xFFFFF4DC).withValues(alpha: 0.55),
            colorScheme.surfaceContainerLowest,
          );
    final reduceMotion = OnboardingMotion.reduceMotion(context);

    return ExcludeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: paper,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: colorScheme.outlineVariant.withValues(alpha: 0.45),
            width: 0.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.06),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: SizedBox(
          height: height,
          width: double.infinity,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: reduceMotion ? 1 : 0, end: 1),
            duration: reduceMotion ? Duration.zero : _inkDuration,
            curve: Curves.easeInOutCubic,
            builder: (context, progress, _) => CustomPaint(
              painter: _PaperInkPainter(
                progress: progress,
                lineColor: colorScheme.outlineVariant.withValues(
                  alpha: isDark ? 0.35 : 0.55,
                ),
                marginColor: colorScheme.tertiary.withValues(alpha: 0.35),
                inkColor: colorScheme.primary,
                accentInkColor: colorScheme.onSurface.withValues(alpha: 0.75),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PaperInkPainter extends CustomPainter {
  const _PaperInkPainter({
    required this.progress,
    required this.lineColor,
    required this.marginColor,
    required this.inkColor,
    required this.accentInkColor,
  });

  final double progress;
  final Color lineColor;
  final Color marginColor;
  final Color inkColor;
  final Color accentInkColor;

  static const _lineSpacing = 26.0;
  static const _marginX = 36.0;

  @override
  void paint(Canvas canvas, Size size) {
    _paintRules(canvas, size);
    _paintInk(canvas, _handwritingPath(size), progress, inkColor, 2.8);
    final underlineProgress = ((progress - 0.7) / 0.3).clamp(0.0, 1.0);
    _paintInk(
      canvas,
      _underlinePath(size),
      underlineProgress,
      accentInkColor,
      2,
    );
  }

  void _paintRules(Canvas canvas, Size size) {
    final rulePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 0.8;
    for (var y = _lineSpacing * 1.5; y < size.height; y += _lineSpacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), rulePaint);
    }
    final marginPaint = Paint()
      ..color = marginColor
      ..strokeWidth = 1;
    canvas.drawLine(
      const Offset(_marginX, 0),
      Offset(_marginX, size.height),
      marginPaint,
    );
  }

  Path _handwritingPath(Size size) {
    const left = _marginX + 18;
    final width = size.width - left - 28;
    final baseline = size.height * 0.5;
    final amplitude = size.height * 0.13;
    const loops = 6;
    final step = width / loops;

    final path = Path()..moveTo(left, baseline);
    for (var i = 0; i < loops; i++) {
      final x = left + step * i;
      final rise = i.isEven ? amplitude : amplitude * 0.6;
      path.cubicTo(
        x + step * 0.35,
        baseline - rise * 1.6,
        x + step * 0.05,
        baseline - rise * 1.9,
        x + step * 0.3,
        baseline - rise * 0.4,
      );
      path.cubicTo(
        x + step * 0.5,
        baseline + rise * 0.5,
        x + step * 0.8,
        baseline + rise * 0.2,
        x + step,
        baseline,
      );
    }
    return path;
  }

  Path _underlinePath(Size size) {
    const left = _marginX + 14;
    final y = size.height * 0.5 + _lineSpacing * 0.95;
    return Path()
      ..moveTo(left, y + 2)
      ..quadraticBezierTo(size.width * 0.5, y - 4, size.width * 0.72, y + 1);
  }

  void _paintInk(
    Canvas canvas,
    Path path,
    double amount,
    Color color,
    double width,
  ) {
    if (amount <= 0) return;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    for (final PathMetric metric in path.computeMetrics()) {
      final visible = metric.extractPath(0, metric.length * amount);
      canvas.drawPath(visible, paint);
      if (amount < 1) {
        final tip = metric.getTangentForOffset(metric.length * amount);
        if (tip != null) {
          canvas.drawCircle(tip.position, width * 1.3, Paint()..color = color);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PaperInkPainter oldDelegate) =>
      progress != oldDelegate.progress ||
      lineColor != oldDelegate.lineColor ||
      marginColor != oldDelegate.marginColor ||
      inkColor != oldDelegate.inkColor ||
      accentInkColor != oldDelegate.accentInkColor;
}
