/// 🤖 Generated wholely or partially with Claude Opus 5.5; Google Antigravity
library;

import 'package:flutter/material.dart';

/// Shared calm motion constants for the onboarding journey.
abstract final class OnboardingMotion {
  /// Spring-like page transition duration.
  static const pageDuration = Duration(milliseconds: 460);

  /// Spring-like page transition curve with a soft settle.
  static const pageCurve = Curves.easeOutCubic;

  /// Duration for small state changes such as selection and plan toggles.
  static const quick = Duration(milliseconds: 240);

  /// Maximum readable content width, giving generous whitespace on iPad.
  static const contentMaxWidth = 520.0;

  /// Whether the user asked the system to reduce motion.
  static bool reduceMotion(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;
}

/// Gently fades and lifts [child] into place when it first appears.
///
/// Later [order] values start slightly after earlier ones for a soft stagger.
/// Renders instantly when the system Reduce Motion setting is on.
class OnboardingEntrance extends StatelessWidget {
  /// Creates an entrance animation wrapper.
  const OnboardingEntrance({super.key, required this.child, this.order = 0});

  /// Content to reveal.
  final Widget child;

  /// Position in the stagger sequence, starting at zero.
  final int order;

  static const _baseMs = 520;
  static const _staggerMs = 70;

  @override
  Widget build(BuildContext context) {
    if (OnboardingMotion.reduceMotion(context)) return child;

    final delayMs = order * _staggerMs;
    final totalMs = _baseMs + delayMs;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: totalMs),
      curve: Interval(delayMs / totalMs, 1, curve: Curves.easeOutCubic),
      child: child,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, (1 - value) * 14),
          child: child,
        ),
      ),
    );
  }
}

/// Scrollable, centered, width-constrained page body used by every step.
class OnboardingPageBody extends StatelessWidget {
  /// Creates a calm page body with generous padding.
  const OnboardingPageBody({super.key, required this.children});

  /// Vertically stacked page content.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final horizontal = constraints.maxWidth < 400 ? 24.0 : 32.0;
        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.fromLTRB(horizontal, 12, horizontal, 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: OnboardingMotion.contentMaxWidth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Large, calm step headline with Apple-style tight tracking.
class OnboardingHeadline extends StatelessWidget {
  /// Creates a headline with an optional supporting line.
  const OnboardingHeadline({super.key, required this.title, this.subtitle});

  /// Main headline text.
  final String title;

  /// Optional supporting sentence beneath the headline.
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isCompact = MediaQuery.sizeOf(context).width < 400;
    final titleStyle = isCompact
        ? theme.textTheme.headlineSmall
        : theme.textTheme.headlineMedium;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          textAlign: TextAlign.center,
          style: titleStyle?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.6,
            height: 1.15,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 10),
          Text(
            subtitle!,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.45,
            ),
          ),
        ],
      ],
    );
  }
}
