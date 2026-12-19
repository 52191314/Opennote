/// 🤖 Generated wholely or partially with Gemini 4 Neon (Medium); Google Antigravity
library;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:saber/components/theming/adaptive_circular_progress_indicator.dart';
import 'package:saber/components/theming/saber_theme.dart';
import 'package:saber/data/haptics/apple_haptics.dart';

/// Action row used inside settings cards for navigation and quick actions.
class SettingsButton extends StatelessWidget {
  const SettingsButton({
    super.key,
    required this.title,
    this.subtitle,
    required this.icon,
    required this.onPressed,
    this.trailing,
    this.isLoading = false,
    this.iconColor,
  });

  final String title;
  final String? subtitle;
  final IconData icon;
  final VoidCallback? onPressed;
  final Widget? trailing;
  final bool isLoading;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final cupertino = Theme.of(context).platform.isCupertino;
    final effectiveTrailing = isLoading
        ? const SizedBox(
            width: 20,
            height: 20,
            child: AdaptiveCircularProgressIndicator(strokeWidth: 2),
          )
        : (trailing ??
              Icon(
                cupertino
                    ? CupertinoIcons.chevron_forward
                    : Icons.chevron_right_rounded,
                size: cupertino ? 18 : 22,
                color: colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
              ));

    return InkWell(
      splashFactory: cupertino ? NoSplash.splashFactory : null,
      splashColor: cupertino ? Colors.transparent : null,
      highlightColor: cupertino
          ? colorScheme.onSurface.withValues(alpha: 0.05)
          : null,
      onTap: isLoading || onPressed == null
          ? null
          : () {
              AppleHaptics.light();
              onPressed!();
            },
      child: ListTile(
        minTileHeight: 48,
        contentPadding: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
        leading: AnimatedSwitcher(
          duration: const Duration(milliseconds: 120),
          child: Icon(
            icon,
            key: ValueKey(icon),
            size: 22,
            color: iconColor ?? colorScheme.primary,
          ),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: colorScheme.onSurface,
          ),
        ),
        subtitle: subtitle != null
            ? Text(
                subtitle!,
                style: TextStyle(
                  fontSize: 13,
                  color: colorScheme.onSurfaceVariant,
                ),
              )
            : null,
        trailing: effectiveTrailing,
      ),
    );
  }
}
