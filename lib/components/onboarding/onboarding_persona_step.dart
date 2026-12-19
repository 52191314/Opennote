/// 🤖 Generated wholely or partially with Gemini 4 Neon (Medium); Google Antigravity
/// 🤖 Modified with Claude Opus 5.5; Google Antigravity
/// 🤖 Modified with Gemini 4 Neon (High); Google Antigravity
library;

import 'package:flutter/material.dart';
import 'package:saber/components/onboarding/onboarding_models.dart';
import 'package:saber/components/onboarding/onboarding_motion.dart';
import 'package:saber/data/haptics/apple_haptics.dart';

/// Step 2: tactile persona cards that quietly tailor the starter studio.
class OnboardingPersonaStep extends StatelessWidget {
  /// Creates the persona selection step.
  const OnboardingPersonaStep({
    super.key,
    required this.selectedPersona,
    required this.onPersonaSelected,
  });

  /// Step headline shown above the persona cards.
  static const headline = 'Personalize your studio';

  /// Supporting line shown beneath [headline].
  static const subtitle =
      'Choose what feels closest. You can change it anytime.';

  /// Currently selected persona.
  final OnboardingPersona selectedPersona;

  /// Invoked when the user taps a persona card.
  final ValueChanged<OnboardingPersona> onPersonaSelected;

  @override
  Widget build(BuildContext context) {
    const personas = OnboardingPersona.featured;
    return OnboardingPageBody(
      children: [
        const SizedBox(height: 8),
        const OnboardingEntrance(
          child: OnboardingHeadline(title: headline, subtitle: subtitle),
        ),
        const SizedBox(height: 28),
        for (var i = 0; i < personas.length; i++) ...[
          if (i > 0) const SizedBox(height: 12),
          OnboardingEntrance(
            order: i + 1,
            child: OnboardingPersonaCard(
              persona: personas[i],
              isSelected: selectedPersona.family == personas[i],
              onTap: () => _select(personas[i]),
            ),
          ),
        ],
      ],
    );
  }

  void _select(OnboardingPersona persona) {
    AppleHaptics.selection();
    if (selectedPersona.family == persona) return;
    onPersonaSelected(persona);
  }
}

/// A tactile, selectable persona card with a warm selection state.
class OnboardingPersonaCard extends StatelessWidget {
  /// Creates a persona card.
  const OnboardingPersonaCard({
    super.key,
    required this.persona,
    required this.isSelected,
    required this.onTap,
  });

  /// Persona represented by this card.
  final OnboardingPersona persona;

  /// Whether this card is the current selection.
  final bool isSelected;

  /// Invoked when the card is tapped.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final borderColor = isSelected
        ? colorScheme.primary
        : colorScheme.outlineVariant.withValues(alpha: 0.6);

    return Semantics(
      button: true,
      selected: isSelected,
      label: '${persona.title}. ${persona.subtitle}',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedScale(
          scale: isSelected ? 1 : 0.985,
          duration: OnboardingMotion.quick,
          curve: Curves.easeOutBack,
          child: AnimatedContainer(
            duration: OnboardingMotion.quick,
            curve: Curves.easeOutCubic,
            constraints: const BoxConstraints(minHeight: 76),
            decoration: BoxDecoration(
              color: isSelected
                  ? Color.alphaBlend(
                      colorScheme.primary.withValues(alpha: 0.08),
                      colorScheme.surface,
                    )
                  : colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: borderColor,
                width: isSelected ? 1.5 : 0.5,
              ),
            ),
            padding: const EdgeInsets.all(16),
            child: _PersonaCardContent(
              persona: persona,
              isSelected: isSelected,
            ),
          ),
        ),
      ),
    );
  }
}

class _PersonaCardContent extends StatelessWidget {
  const _PersonaCardContent({required this.persona, required this.isSelected});

  final OnboardingPersona persona;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedContainer(
          duration: OnboardingMotion.quick,
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: isSelected
                ? colorScheme.primary
                : colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(
            persona.icon,
            size: 22,
            color: isSelected
                ? colorScheme.onPrimary
                : colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                persona.title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                persona.subtitle,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  height: 1.35,
                ),
              ),
              AnimatedSize(
                duration: OnboardingMotion.quick,
                curve: Curves.easeOutCubic,
                alignment: Alignment.topLeft,
                child: isSelected
                    ? _StudioWarmth(persona: persona)
                    : const SizedBox(width: double.infinity),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        _SelectionTick(isSelected: isSelected),
      ],
    );
  }
}

class _StudioWarmth extends StatelessWidget {
  const _StudioWarmth({required this.persona});

  final OnboardingPersona persona;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        children: [
          Icon(
            Icons.auto_awesome_rounded,
            size: 15,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              'Ready for you: ${persona.recommendedPaperTemplate}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SelectionTick extends StatelessWidget {
  const _SelectionTick({required this.isSelected});

  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: 24,
      height: 24,
      child: AnimatedSwitcher(
        duration: OnboardingMotion.quick,
        transitionBuilder: (child, animation) => ScaleTransition(
          scale: CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
          child: child,
        ),
        child: Icon(
          isSelected
              ? Icons.check_circle_rounded
              : Icons.radio_button_unchecked_rounded,
          key: ValueKey(isSelected),
          size: 24,
          color: isSelected ? colorScheme.primary : colorScheme.outlineVariant,
        ),
      ),
    );
  }
}
