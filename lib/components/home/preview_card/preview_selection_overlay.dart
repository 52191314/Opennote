/// 🤖 Generated wholely or partially with Gemini 4 Neon (Medium); Google Antigravity
/// 🤖 Modified with Claude Opus 4.6; Google Antigravity
library;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:saber/components/theming/saber_theme.dart';

/// Translucent selection overlay with a crisp top-right check badge displayed
/// when a notebook preview card is selected.
class PreviewSelectionOverlay extends StatelessWidget {
  const PreviewSelectionOverlay({
    super.key,
    required this.selectedListenable,
    required this.onTap,
  });

  final ValueNotifier<bool> selectedListenable;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isCupertino = theme.platform.isCupertino;

    return Positioned.fill(
      left: -1,
      top: -1,
      right: -1,
      bottom: -1,
      child: ValueListenableBuilder<bool>(
        valueListenable: selectedListenable,
        builder: (context, isSelected, child) => AnimatedOpacity(
          opacity: isSelected ? 1 : 0,
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          child: IgnorePointer(
            ignoring: !isSelected,
            child: GestureDetector(
              onTap: onTap,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      colorScheme.primary.withValues(alpha: 0.14),
                      colorScheme.primary.withValues(alpha: 0.06),
                      colorScheme.surface.withValues(alpha: 0.42),
                    ],
                  ),
                ),
                child: Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: AnimatedScale(
                      scale: isSelected ? 1.0 : 0.72,
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeOutBack,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: colorScheme.primary,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.9),
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: colorScheme.primary.withValues(
                                alpha: 0.34,
                              ),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: SizedBox(
                          width: 26,
                          height: 26,
                          child: Icon(
                            isCupertino
                                ? CupertinoIcons.checkmark
                                : Icons.check_rounded,
                            size: 15,
                            color: colorScheme.onPrimary,
                          ),
                        ),
                      ),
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
