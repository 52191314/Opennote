/// 🤖 Generated wholely or partially with Claude Code; Google Antigravity
/// 🤖 Modified with Gemini 4 Neon (Medium); Google Antigravity
library;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:saber/components/design_system/opennote_tokens.dart';
import 'package:saber/components/theming/saber_theme.dart';
import 'package:saber/data/haptics/apple_haptics.dart';
import 'package:saber/data/prefs.dart';
import 'package:saber/data/tools/palm_rejection.dart';
import 'package:saber/i18n/strings.g.dart';

/// Writing posture and palm rejection selector widget.
class WritingPostureSelector extends StatefulWidget {
  const WritingPostureSelector({super.key, this.compact = false});

  /// Whether to render in a compact layout suitable for popups and dialogs.
  final bool compact;

  @override
  State<WritingPostureSelector> createState() => _WritingPostureSelectorState();
}

class _WritingPostureSelectorState extends State<WritingPostureSelector> {
  @override
  void initState() {
    super.initState();
    stows.writingPosture.addListener(_onPrefsChanged);
    stows.palmRejectionSensitivity.addListener(_onPrefsChanged);
  }

  @override
  void dispose() {
    stows.writingPosture.removeListener(_onPrefsChanged);
    stows.palmRejectionSensitivity.removeListener(_onPrefsChanged);
    super.dispose();
  }

  void _onPrefsChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final cupertino = theme.platform.isCupertino;
    final posture = stows.writingPosture.value;
    final sensitivity = stows.palmRejectionSensitivity.value;
    final isRightHanded = posture.isRightHanded;

    void setHandedness(bool rightHanded) {
      AppleHaptics.selection();
      final newPosture = switch (posture) {
        WritingPosture.rightBelow || WritingPosture.leftBelow =>
          rightHanded ? WritingPosture.rightBelow : WritingPosture.leftBelow,
        WritingPosture.rightLevel || WritingPosture.leftLevel =>
          rightHanded ? WritingPosture.rightLevel : WritingPosture.leftLevel,
        WritingPosture.rightAbove || WritingPosture.leftAbove =>
          rightHanded ? WritingPosture.rightAbove : WritingPosture.leftAbove,
      };
      stows.writingPosture.value = newPosture;
    }

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: widget.compact ? 0 : 16,
        vertical: widget.compact ? 4 : 12,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(
                CupertinoIcons.hand_draw_fill,
                size: 22,
                color: colorScheme.primary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t.settings.prefLabels.writingPosture,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      t.settings.prefDescriptions.writingPosture,
                      style: TextStyle(
                        fontSize: 13,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Handedness Selector
          if (cupertino)
            SizedBox(
              width: double.infinity,
              child: CupertinoSlidingSegmentedControl<bool>(
                groupValue: isRightHanded,
                onValueChanged: (value) {
                  if (value != null) setHandedness(value);
                },
                children: {
                  true: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.pan_tool_rounded, size: 16),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            t.settings.writingPosture.handRight,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  false: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Transform.flip(
                          flipX: true,
                          child: const Icon(Icons.pan_tool_rounded, size: 16),
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            t.settings.writingPosture.handLeft,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                },
              ),
            )
          else
            Center(
              child: SegmentedButton<bool>(
                segments: [
                  ButtonSegment<bool>(
                    value: true,
                    label: Text(t.settings.writingPosture.handRight),
                    icon: const Icon(Icons.pan_tool_rounded, size: 18),
                  ),
                  ButtonSegment<bool>(
                    value: false,
                    label: Text(t.settings.writingPosture.handLeft),
                    icon: Transform.flip(
                      flipX: true,
                      child: const Icon(Icons.pan_tool_rounded, size: 18),
                    ),
                  ),
                ],
                selected: {isRightHanded},
                onSelectionChanged: (newSelection) =>
                    setHandedness(newSelection.first),
              ),
            ),
          const SizedBox(height: 12),

          // 3 Visual Posture Cards
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > 420;
              final cards = [
                _buildPostureCard(
                  context: context,
                  cupertino: cupertino,
                  targetPosture: isRightHanded
                      ? WritingPosture.rightBelow
                      : WritingPosture.leftBelow,
                  currentPosture: posture,
                  icon: Icons.edit_rounded,
                  title: t.settings.writingPosture.postureBelow,
                  subtitle: t.settings.writingPosture.postureBelowDesc,
                ),
                _buildPostureCard(
                  context: context,
                  cupertino: cupertino,
                  targetPosture: isRightHanded
                      ? WritingPosture.rightLevel
                      : WritingPosture.leftLevel,
                  currentPosture: posture,
                  icon: Icons.border_horizontal_rounded,
                  title: t.settings.writingPosture.postureLevel,
                  subtitle: t.settings.writingPosture.postureLevelDesc,
                ),
                _buildPostureCard(
                  context: context,
                  cupertino: cupertino,
                  targetPosture: isRightHanded
                      ? WritingPosture.rightAbove
                      : WritingPosture.leftAbove,
                  currentPosture: posture,
                  icon: Icons.turn_slight_left_rounded,
                  title: t.settings.writingPosture.postureAbove,
                  subtitle: t.settings.writingPosture.postureAboveDesc,
                ),
              ];

              if (isWide) {
                return Row(
                  children: [
                    for (int i = 0; i < cards.length; i++) ...[
                      if (i > 0) const SizedBox(width: 8),
                      Expanded(child: cards[i]),
                    ],
                  ],
                );
              } else {
                return Column(
                  children: [
                    for (int i = 0; i < cards.length; i++) ...[
                      if (i > 0) const SizedBox(height: 8),
                      cards[i],
                    ],
                  ],
                );
              }
            },
          ),
          const SizedBox(height: 16),

          // Sensitivity Section
          Text(
            t.settings.prefLabels.palmRejectionSensitivity,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            t.settings.prefDescriptions.palmRejectionSensitivity,
            style: TextStyle(fontSize: 13, color: colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 10),
          if (cupertino)
            SizedBox(
              width: double.infinity,
              child: CupertinoSlidingSegmentedControl<PalmRejectionSensitivity>(
                groupValue: sensitivity,
                onValueChanged: (value) {
                  if (value != null) {
                    AppleHaptics.selection();
                    stows.palmRejectionSensitivity.value = value;
                  }
                },
                children: {
                  PalmRejectionSensitivity.disabled: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      t.settings.palmRejectionSensitivity.disabled,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  PalmRejectionSensitivity.low: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      t.settings.palmRejectionSensitivity.low,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  PalmRejectionSensitivity.medium: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      t.settings.palmRejectionSensitivity.medium,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  PalmRejectionSensitivity.high: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      t.settings.palmRejectionSensitivity.high,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                },
              ),
            )
          else
            Center(
              child: SegmentedButton<PalmRejectionSensitivity>(
                segments: [
                  ButtonSegment(
                    value: PalmRejectionSensitivity.disabled,
                    label: Text(t.settings.palmRejectionSensitivity.disabled),
                  ),
                  ButtonSegment(
                    value: PalmRejectionSensitivity.low,
                    label: Text(t.settings.palmRejectionSensitivity.low),
                  ),
                  ButtonSegment(
                    value: PalmRejectionSensitivity.medium,
                    label: Text(t.settings.palmRejectionSensitivity.medium),
                  ),
                  ButtonSegment(
                    value: PalmRejectionSensitivity.high,
                    label: Text(t.settings.palmRejectionSensitivity.high),
                  ),
                ],
                selected: {sensitivity},
                onSelectionChanged: (newSelection) {
                  AppleHaptics.selection();
                  stows.palmRejectionSensitivity.value = newSelection.first;
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPostureCard({
    required BuildContext context,
    required bool cupertino,
    required WritingPosture targetPosture,
    required WritingPosture currentPosture,
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = colorScheme.brightness == Brightness.dark;
    final isSelected = targetPosture == currentPosture;

    return AnimatedContainer(
      duration: OpennoteTokens.durationFast,
      curve: OpennoteTokens.curveStandard,
      decoration: BoxDecoration(
        color: isSelected
            ? colorScheme.primary.withValues(alpha: isDark ? 0.24 : 0.1)
            : OpennoteTokens.subtleSurface(colorScheme.brightness),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected
              ? colorScheme.primary
              : colorScheme.outlineVariant.withValues(alpha: 0.45),
          width: isSelected ? 1.5 : 0.5,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          splashFactory: cupertino ? NoSplash.splashFactory : null,
          splashColor: cupertino ? Colors.transparent : null,
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            AppleHaptics.selection();
            stows.writingPosture.value = targetPosture;
          },
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        icon,
                        size: 19,
                        color: isSelected
                            ? colorScheme.primary
                            : colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          title,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.w500,
                            color: isSelected
                                ? colorScheme.primary
                                : colorScheme.onSurface,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isSelected) ...[
                        const SizedBox(width: 4),
                        Icon(
                          cupertino
                              ? CupertinoIcons.checkmark_circle_fill
                              : Icons.check_circle_rounded,
                          size: 16,
                          color: colorScheme.primary,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 11,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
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
