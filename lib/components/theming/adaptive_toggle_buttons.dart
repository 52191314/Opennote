/// 🤖 Generated wholely or partially with Google Antigravity
library;

import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:saber/components/theming/saber_theme.dart';
import 'package:saber/data/haptics/apple_haptics.dart';

/// Platform-adaptive segmented selector rendering a refined
/// [CupertinoSlidingSegmentedControl] with tactile selection haptics on Apple
/// platforms and Material [ToggleButtons] elsewhere.
class AdaptiveToggleButtons<T extends Object> extends StatelessWidget {
  /// Creates an adaptive segmented toggle control.
  const AdaptiveToggleButtons({
    super.key,
    required this.value,
    required this.options,
    required this.onChange,
    this.optionsWidth = 72,
    this.optionsHeight = 40,
  }) : assert(optionsWidth > 0),
       assert(optionsHeight > 0);

  /// Currently selected segment value.
  final T value;

  /// Ordered list of selectable segments.
  final List<ToggleButtonsOption<T>> options;

  /// Callback invoked when the user selects a segment.
  final ValueChanged<T?> onChange;

  /// Minimum width of each segment option.
  final double optionsWidth;

  /// Minimum height of each segment option.
  final double optionsHeight;

  static const _cupertinoLightTrack = Color.fromRGBO(0x76, 0x76, 0x80, 0.12);
  static const _cupertinoDarkTrack = Color.fromRGBO(0x76, 0x76, 0x80, 0.24);
  static const _cupertinoDarkThumb = Color(0xFF636366);

  @override
  Widget build(BuildContext context) {
    final platform = Theme.of(context).platform;
    if (platform.isCupertino && options.length >= 2) {
      return _buildCupertino(context);
    }
    return _buildMaterial(context);
  }

  Widget _buildMaterial(BuildContext context) {
    return ToggleButtons(
      borderRadius: const BorderRadius.all(Radius.circular(1000)),
      constraints: BoxConstraints(
        minWidth: optionsWidth,
        minHeight: optionsHeight,
      ),
      onPressed: (index) {
        onChange(options[index].value);
      },
      isSelected: [for (final option in options) value == option.value],
      children: [for (final option in options) option.widget],
    );
  }

  Widget _buildCupertino(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = colorScheme.brightness == Brightness.dark;
    final minSegmentWidth = math.max(44.0, optionsWidth * 0.75);
    final minSegmentHeight = math.max(30.0, optionsHeight - 8.0);

    final segmentChildren = <T, Widget>{
      for (final option in options)
        option.value: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: minSegmentWidth,
            minHeight: minSegmentHeight,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            child: Center(
              widthFactor: 1,
              child: IconTheme.merge(
                data: IconThemeData(
                  size: 17,
                  color: value == option.value
                      ? colorScheme.onSurface
                      : colorScheme.onSurface.withValues(alpha: 0.72),
                ),
                child: DefaultTextStyle.merge(
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: value == option.value
                        ? FontWeight.w600
                        : FontWeight.w500,
                    letterSpacing: -0.08,
                    color: value == option.value
                        ? colorScheme.onSurface
                        : colorScheme.onSurface.withValues(alpha: 0.78),
                  ),
                  child: option.widget,
                ),
              ),
            ),
          ),
        ),
    };

    return CupertinoSlidingSegmentedControl<T>(
      backgroundColor: isDark ? _cupertinoDarkTrack : _cupertinoLightTrack,
      thumbColor: isDark ? _cupertinoDarkThumb : CupertinoColors.white,
      padding: const EdgeInsets.all(3),
      groupValue: value,
      children: segmentChildren,
      onValueChanged: (nextValue) {
        if (nextValue != null && nextValue != value) {
          AppleHaptics.selection();
        }
        onChange(nextValue);
      },
    );
  }
}

/// Value-widget pair representing a single option inside [AdaptiveToggleButtons].
class ToggleButtonsOption<T> {
  /// Creates a segment option binding [value] to [widget].
  const ToggleButtonsOption(this.value, this.widget);

  /// Backing value emitted when this option is selected.
  final T value;

  /// Visual label or icon rendered inside the segment.
  final Widget widget;
}
