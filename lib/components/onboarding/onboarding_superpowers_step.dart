/// 🤖 Generated wholely or partially with Gemini 4 Neon (Medium); Google Antigravity
/// 🤖 Modified with Claude Opus 5.5; Google Antigravity
/// 🤖 Modified with Gemini 4 Neon (High); Google Antigravity
library;

import 'package:flutter/material.dart';
import 'package:saber/components/onboarding/onboarding_models.dart';
import 'package:saber/components/onboarding/onboarding_motion.dart';

/// Step 3: an uncluttered, feeling-first tour of the studio superpowers.
class OnboardingSuperpowersStep extends StatelessWidget {
  /// Creates the superpowers step.
  const OnboardingSuperpowersStep({super.key, required this.persona});

  /// Step headline shown above the superpowers list.
  static const headline = 'Feel the superpowers';

  /// Selected persona; its most relevant superpower is listed first.
  final OnboardingPersona persona;

  @override
  Widget build(BuildContext context) {
    final superpowers = persona.superpowers;
    return OnboardingPageBody(
      children: [
        const SizedBox(height: 8),
        OnboardingEntrance(
          child: OnboardingHeadline(
            title: headline,
            subtitle: persona.family.accentPitch,
          ),
        ),
        const SizedBox(height: 28),
        OnboardingEntrance(
          order: 1,
          child: _SuperpowerGroup(superpowers: superpowers),
        ),
      ],
    );
  }
}

class _SuperpowerGroup extends StatelessWidget {
  const _SuperpowerGroup({required this.superpowers});

  final List<OnboardingSuperpower> superpowers;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final hairline = colorScheme.outlineVariant.withValues(alpha: 0.5);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: hairline, width: 0.5),
      ),
      child: Column(
        children: [
          for (var i = 0; i < superpowers.length; i++) ...[
            if (i > 0)
              Divider(height: 0.5, thickness: 0.5, indent: 72, color: hairline),
            _SuperpowerRow(superpower: superpowers[i]),
          ],
        ],
      ),
    );
  }
}

class _SuperpowerRow extends StatelessWidget {
  const _SuperpowerRow({required this.superpower});

  final OnboardingSuperpower superpower;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Semantics(
      container: true,
      label: '${superpower.title}. ${superpower.subtitle}',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: colorScheme.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: SizedBox(
                width: 40,
                height: 40,
                child: Icon(
                  superpower.icon,
                  size: 20,
                  color: colorScheme.primary,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    superpower.title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    superpower.subtitle,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    superpower.badge,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
