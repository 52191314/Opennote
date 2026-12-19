/// 🤖 Generated wholely or partially with Google Antigravity
library;

import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:saber/components/theming/saber_theme.dart';

/// Platform-adaptive circular activity spinner rendering a refined
/// [CupertinoActivityIndicator] on Apple platforms and
/// [CircularProgressIndicator] elsewhere.
class AdaptiveCircularProgressIndicator extends CircularProgressIndicator {
  /// Creates an adaptive circular progress indicator.
  const AdaptiveCircularProgressIndicator({
    super.key,
    super.value,
    super.backgroundColor,
    super.valueColor,
    super.strokeWidth,
    super.semanticsLabel,
    super.semanticsValue,
    super.strokeCap,
    super.strokeAlign,
    super.constraints,
    super.trackGap,
    super.padding,
    this.cupertinoRadius,
  }) : super.adaptive();

  /// Optional explicit radius used for [CupertinoActivityIndicator] on iOS/macOS.
  final double? cupertinoRadius;

  static const _defaultCupertinoRadius = 11.0;

  /// Creates a circular progress indicator sized and tinted to match
  /// surrounding text.
  static Widget textStyled({double? value, double alpha = 1.0}) => Builder(
    builder: (context) {
      final textStyle = DefaultTextStyle.of(context).style;
      final textSize = textStyle.fontSize ?? 14;
      final textColor = textStyle.color ?? ColorScheme.of(context).onSurface;
      final resolvedColor = textColor.withValues(alpha: alpha);
      return SizedBox.square(
        dimension: textSize,
        child: AdaptiveCircularProgressIndicator(
          value: value,
          strokeWidth: textSize / 4,
          cupertinoRadius: (textSize / 2).clamp(5.0, 14.0),
          valueColor: AlwaysStoppedAnimation(resolvedColor),
        ),
      );
    },
  );

  @override
  State<AdaptiveCircularProgressIndicator> createState() =>
      _CircularProgressIndicatorState();
}

class _CircularProgressIndicatorState
    extends State<AdaptiveCircularProgressIndicator> {
  double _resolveCupertinoRadius() {
    if (widget.cupertinoRadius != null) {
      return widget.cupertinoRadius!;
    }
    final constraints = widget.constraints;
    if (constraints != null) {
      final minDimension = math.min(
        constraints.minWidth,
        constraints.minHeight,
      );
      if (minDimension.isFinite && minDimension > 0) {
        return (minDimension / 2).clamp(5.0, 20.0);
      }
    }
    return AdaptiveCircularProgressIndicator._defaultCupertinoRadius;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (theme.platform.isCupertino) {
      final radius = _resolveCupertinoRadius();
      final resolvedColor = widget.valueColor?.value ?? widget.color;
      final progress = widget.value;
      Widget indicator = progress == null
          ? CupertinoActivityIndicator(radius: radius, color: resolvedColor)
          : CupertinoActivityIndicator.partiallyRevealed(
              radius: radius,
              progress: progress.clamp(0.0, 1.0),
              color: resolvedColor,
            );
      if (widget.padding != null) {
        indicator = Padding(padding: widget.padding!, child: indicator);
      }
      return Semantics(
        label: widget.semanticsLabel,
        value:
            widget.semanticsValue ??
            (progress != null ? '${(progress * 100).round()}%' : null),
        child: indicator,
      );
    }

    return CircularProgressIndicator(
      value: widget.value,
      backgroundColor: widget.backgroundColor,
      color: widget.color,
      valueColor: widget.valueColor,
      strokeWidth: widget.strokeWidth,
      semanticsLabel: widget.semanticsLabel,
      semanticsValue: widget.semanticsValue,
      strokeCap: widget.strokeCap,
      strokeAlign: widget.strokeAlign,
      constraints: widget.constraints,
      trackGap: widget.trackGap,
      // ignore: deprecated_member_use
      year2023: widget.year2023,
      padding: widget.padding,
    );
  }
}
