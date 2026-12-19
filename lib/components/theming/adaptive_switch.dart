/// 🤖 Generated wholely or partially with Google Antigravity
library;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:saber/components/theming/saber_theme.dart';
import 'package:saber/data/haptics/apple_haptics.dart';

/// Platform-adaptive toggle switch rendering a refined [CupertinoSwitch] with
/// studio accent tint and tactile selection haptics on iOS/macOS, and a
/// Material [Switch] on other platforms.
class AdaptiveSwitch extends Switch {
  /// Creates an adaptive toggle switch.
  const AdaptiveSwitch({
    super.key,
    required super.value,
    required super.onChanged,
    super.activeThumbColor,
    super.activeTrackColor,
    super.inactiveThumbColor,
    super.inactiveTrackColor,
    super.activeThumbImage,
    super.onActiveThumbImageError,
    super.inactiveThumbImage,
    super.onInactiveThumbImageError,
    super.thumbIcon,
    super.thumbColor,
    super.trackColor,
    super.trackOutlineColor,
    super.dragStartBehavior,
    super.focusNode,
    super.onFocusChange,
    super.autofocus = false,
    super.mouseCursor,
  }) : super.adaptive();

  static const _cupertinoInactiveLightTrack = Color.fromRGBO(
    0x78,
    0x78,
    0x80,
    0.16,
  );
  static const _cupertinoInactiveDarkTrack = Color.fromRGBO(
    0x78,
    0x78,
    0x80,
    0.32,
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (!theme.platform.isCupertino) {
      return super.build(context);
    }

    final colorScheme = theme.colorScheme;
    final isDark = colorScheme.brightness == Brightness.dark;
    final selectedStates = <WidgetState>{
      WidgetState.selected,
      if (onChanged == null) WidgetState.disabled,
    };
    final unselectedStates = <WidgetState>{
      if (onChanged == null) WidgetState.disabled,
    };

    final resolvedActiveTrack =
        activeTrackColor ??
        trackColor?.resolve(selectedStates) ??
        colorScheme.primary;
    final resolvedInactiveTrack =
        inactiveTrackColor ??
        trackColor?.resolve(unselectedStates) ??
        (isDark ? _cupertinoInactiveDarkTrack : _cupertinoInactiveLightTrack);
    final resolvedActiveThumb =
        thumbColor?.resolve(selectedStates) ??
        activeThumbColor ??
        CupertinoColors.white;
    final resolvedInactiveThumb =
        thumbColor?.resolve(unselectedStates) ??
        inactiveThumbColor ??
        CupertinoColors.white;

    return CupertinoSwitch(
      value: value,
      onChanged: onChanged == null
          ? null
          : (nextValue) {
              AppleHaptics.selection();
              onChanged!(nextValue);
            },
      activeTrackColor: resolvedActiveTrack,
      inactiveTrackColor: resolvedInactiveTrack,
      thumbColor: resolvedActiveThumb,
      inactiveThumbColor: resolvedInactiveThumb,
      activeThumbImage: activeThumbImage,
      onActiveThumbImageError: onActiveThumbImageError,
      inactiveThumbImage: inactiveThumbImage,
      onInactiveThumbImageError: onInactiveThumbImageError,
      trackOutlineColor: trackOutlineColor,
      thumbIcon: thumbIcon,
      mouseCursor: mouseCursor != null
          ? WidgetStatePropertyAll<MouseCursor>(mouseCursor!)
          : null,
      focusNode: focusNode,
      onFocusChange: onFocusChange,
      autofocus: autofocus,
      dragStartBehavior: dragStartBehavior,
    );
  }
}
