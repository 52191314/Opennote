/// 🤖 Generated wholely or partially with Google Antigravity
library;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:saber/components/theming/saber_theme.dart';
import 'package:saber/data/haptics/apple_haptics.dart';

/// Platform-adaptive modal alert dialog rendering a refined
/// [CupertinoAlertDialog] on Apple platforms and [AlertDialog] elsewhere.
class AdaptiveAlertDialog extends StatelessWidget {
  /// Creates an adaptive alert dialog with [title], [content], and [actions].
  const AdaptiveAlertDialog({
    super.key,
    required this.title,
    required this.content,
    required this.actions,
  });

  /// Primary heading displayed at the top of the dialog.
  final Widget title;

  /// Body content displayed beneath [title].
  final Widget content;

  /// Action buttons rendered along the bottom or stacked action bar.
  final List<CupertinoDialogAction> actions;

  List<Widget> _buildMaterialActions(ColorScheme colorScheme) {
    return [
      for (final action in actions)
        TextButton(
          onPressed: action.onPressed,
          style: TextButton.styleFrom(
            foregroundColor: action.isDestructiveAction
                ? colorScheme.error
                : colorScheme.primary,
            textStyle:
                action.textStyle ??
                TextStyle(
                  fontWeight: action.isDefaultAction
                      ? FontWeight.w700
                      : FontWeight.w600,
                ),
          ),
          child: action.child,
        ),
    ];
  }

  List<Widget> _buildCupertinoActions(
    BuildContext context,
    ColorScheme colorScheme,
  ) {
    final destructiveColor = CupertinoColors.systemRed.resolveFrom(context);
    return [
      for (final action in actions)
        CupertinoDialogAction(
          onPressed: action.onPressed == null
              ? null
              : () {
                  if (action.isDestructiveAction) {
                    AppleHaptics.medium();
                  } else {
                    AppleHaptics.light();
                  }
                  action.onPressed!();
                },
          isDefaultAction: action.isDefaultAction,
          isDestructiveAction: action.isDestructiveAction,
          textStyle:
              action.textStyle ??
              TextStyle(
                fontSize: 17,
                letterSpacing: -0.41,
                fontWeight: action.isDefaultAction
                    ? FontWeight.w600
                    : FontWeight.w400,
                color: action.onPressed == null
                    ? colorScheme.onSurface.withValues(alpha: 0.35)
                    : (action.isDestructiveAction
                          ? destructiveColor
                          : colorScheme.primary),
              ),
          child: action.child,
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (theme.platform.isCupertino) {
      return CupertinoTheme(
        data: CupertinoThemeData(
          brightness: colorScheme.brightness,
          primaryColor: colorScheme.primary,
        ),
        child: CupertinoAlertDialog(
          title: DefaultTextStyle.merge(
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.41,
              height: 1.29,
              color: colorScheme.onSurface,
            ),
            textAlign: TextAlign.center,
            child: title,
          ),
          content: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Material(
              type: MaterialType.transparency,
              child: DefaultTextStyle.merge(
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                  letterSpacing: -0.08,
                  height: 1.38,
                  color: colorScheme.onSurface.withValues(alpha: 0.84),
                ),
                child: content,
              ),
            ),
          ),
          actions: _buildCupertinoActions(context, colorScheme),
        ),
      );
    }

    return AlertDialog(
      title: title,
      content: content,
      actions: actions.isNotEmpty ? _buildMaterialActions(colorScheme) : null,
    );
  }
}
