/// 🤖 Generated wholely or partially with Google Antigravity
library;

import 'package:flutter/material.dart';
import 'package:saber/components/theming/saber_theme.dart';

/// Platform-adaptive linear progress bar rendering a pill-rounded Apple
/// capsule progress track on iOS/macOS and a Material [LinearProgressIndicator]
/// on Android, Windows, and Linux.
class AdaptiveLinearProgressIndicator extends LinearProgressIndicator {
  /// Creates an adaptive linear progress indicator.
  const AdaptiveLinearProgressIndicator({
    super.key,
    super.value,
    super.backgroundColor,
    super.color,
    super.valueColor,
    super.minHeight,
    super.semanticsLabel,
    super.semanticsValue,
    super.borderRadius,
    super.stopIndicatorColor,
    super.stopIndicatorRadius,
    super.trackGap,
  });

  static const _cupertinoLightTrack = Color.fromRGBO(0x76, 0x76, 0x80, 0.12);
  static const _cupertinoDarkTrack = Color.fromRGBO(0x78, 0x78, 0x80, 0.24);

  @override
  State<AdaptiveLinearProgressIndicator> createState() =>
      _AdaptiveLinearProgressIndicatorState();
}

class _AdaptiveLinearProgressIndicatorState
    extends State<AdaptiveLinearProgressIndicator> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (theme.platform.isCupertino) {
      final isDark = theme.colorScheme.brightness == Brightness.dark;
      final defaultTrack = isDark
          ? AdaptiveLinearProgressIndicator._cupertinoDarkTrack
          : AdaptiveLinearProgressIndicator._cupertinoLightTrack;
      return LinearProgressIndicator(
        value: widget.value,
        backgroundColor: widget.backgroundColor ?? defaultTrack,
        color: widget.color ?? theme.colorScheme.primary,
        valueColor: widget.valueColor,
        minHeight: widget.minHeight ?? 4.0,
        semanticsLabel: widget.semanticsLabel,
        semanticsValue: widget.semanticsValue,
        borderRadius:
            widget.borderRadius ?? const BorderRadius.all(Radius.circular(999)),
        stopIndicatorColor: widget.stopIndicatorColor ?? Colors.transparent,
        stopIndicatorRadius: widget.stopIndicatorRadius ?? 0,
        trackGap: widget.trackGap ?? 0,
      );
    }

    return LinearProgressIndicator(
      value: widget.value,
      backgroundColor: widget.backgroundColor,
      color: widget.color,
      valueColor: widget.valueColor,
      minHeight: widget.minHeight,
      semanticsLabel: widget.semanticsLabel,
      semanticsValue: widget.semanticsValue,
      borderRadius: widget.borderRadius,
      stopIndicatorColor: widget.stopIndicatorColor,
      stopIndicatorRadius: widget.stopIndicatorRadius,
      trackGap: widget.trackGap,
    );
  }
}
