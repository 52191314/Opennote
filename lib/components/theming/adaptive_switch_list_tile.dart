/// 🤖 Generated wholely or partially with Google Antigravity
library;

import 'package:flutter/material.dart';
import 'package:saber/components/theming/adaptive_switch.dart';
import 'package:saber/components/theming/saber_theme.dart';
import 'package:saber/data/haptics/apple_haptics.dart';

/// Platform-adaptive list row paired with an [AdaptiveSwitch].
///
/// On iOS and macOS, suppresses Material ink ripples, ensures a comfortable
/// `>= 44pt` Apple HIG touch target, renders a refined Cupertino toggle with
/// studio accent tint, and emits crisp tactile selection feedback on toggle.
class AdaptiveSwitchListTile extends SwitchListTile {
  /// Creates an adaptive switch list tile.
  const AdaptiveSwitchListTile({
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
    super.thumbColor,
    super.trackColor,
    super.trackOutlineColor,
    super.thumbIcon,
    super.materialTapTargetSize,
    super.dragStartBehavior,
    super.mouseCursor,
    super.overlayColor,
    super.splashRadius,
    super.focusNode,
    super.onFocusChange,
    super.autofocus,
    super.applyCupertinoTheme,
    super.tileColor,
    super.title,
    super.subtitle,
    super.isThreeLine,
    super.dense,
    super.contentPadding,
    super.secondary,
    super.selected,
    super.controlAffinity,
    super.shape,
    super.selectedTileColor,
    super.visualDensity,
    super.enableFeedback,
    super.hoverColor,
    super.internalAddSemanticForOnTap,
  }) : super.adaptive();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (!theme.platform.isCupertino) {
      return super.build(context);
    }

    final colorScheme = theme.colorScheme;
    final control = ExcludeFocus(
      child: AdaptiveSwitch(
        value: value,
        onChanged: onChanged,
        activeThumbColor: activeThumbColor,
        activeTrackColor: activeTrackColor,
        inactiveThumbColor: inactiveThumbColor,
        inactiveTrackColor: inactiveTrackColor,
        activeThumbImage: activeThumbImage,
        onActiveThumbImageError: onActiveThumbImageError,
        inactiveThumbImage: inactiveThumbImage,
        onInactiveThumbImageError: onInactiveThumbImageError,
        thumbColor: thumbColor,
        trackColor: trackColor,
        trackOutlineColor: trackOutlineColor,
        thumbIcon: thumbIcon,
        dragStartBehavior: dragStartBehavior,
        mouseCursor: mouseCursor,
        autofocus: autofocus,
        onFocusChange: onFocusChange,
      ),
    );

    final listTileTheme = ListTileTheme.of(context);
    final effectiveAffinity =
        controlAffinity ??
        listTileTheme.controlAffinity ??
        ListTileControlAffinity.platform;
    final (leading, trailing) = switch (effectiveAffinity) {
      ListTileControlAffinity.leading => (control, secondary),
      ListTileControlAffinity.trailing ||
      ListTileControlAffinity.platform => (secondary, control),
    };

    return Theme(
      data: theme.copyWith(
        splashFactory: NoSplash.splashFactory,
        splashColor: Colors.transparent,
        highlightColor: colorScheme.onSurface.withValues(alpha: 0.04),
      ),
      child: MergeSemantics(
        child: ListTile(
          selectedColor: activeTrackColor ?? colorScheme.primary,
          leading: leading,
          title: title,
          subtitle: subtitle,
          trailing: trailing,
          isThreeLine: isThreeLine,
          dense: dense,
          minTileHeight: (dense ?? false) ? 44 : 48,
          contentPadding: contentPadding,
          enabled: onChanged != null,
          onTap: onChanged == null
              ? null
              : () {
                  AppleHaptics.selection();
                  onChanged!(!value);
                },
          selected: selected,
          selectedTileColor: selectedTileColor,
          autofocus: autofocus,
          shape: shape,
          tileColor: tileColor,
          visualDensity: visualDensity,
          focusNode: focusNode,
          onFocusChange: onFocusChange,
          enableFeedback: enableFeedback ?? false,
          hoverColor: hoverColor,
          internalAddSemanticForOnTap: internalAddSemanticForOnTap,
        ),
      ),
    );
  }
}
