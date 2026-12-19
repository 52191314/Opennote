/// 🤖 Generated wholely or partially with Google Antigravity
library;

import 'package:flutter/material.dart';
import 'package:saber/components/theming/saber_theme.dart';

/// Platform-adaptive icon selecting [cupertinoIcon] on Apple platforms and
/// [icon] on Material platforms.
class AdaptiveIcon extends StatelessWidget {
  /// Creates an adaptive icon widget.
  const AdaptiveIcon({
    super.key,
    required this.icon,
    required this.cupertinoIcon,
    this.size,
    this.color,
    this.semanticLabel,
  });

  /// Material icon displayed on Android, Windows, and Linux.
  final IconData icon;

  /// Cupertino icon displayed on iOS and macOS (falls back to [icon] if null).
  final IconData? cupertinoIcon;

  /// Logical pixel size of the rendered icon.
  final double? size;

  /// Optional foreground color override.
  final Color? color;

  /// Optional accessibility label announced by VoiceOver / TalkBack.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final platform = Theme.of(context).platform;
    final resolvedIcon = platform.isCupertino ? (cupertinoIcon ?? icon) : icon;
    return Icon(
      resolvedIcon,
      size: size,
      color: color,
      semanticLabel: semanticLabel,
    );
  }
}
