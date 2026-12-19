/// 🤖 Modified with Gemini 4 Neon (Medium); Google Antigravity
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:saber/components/settings/settings_dropdown.dart';
import 'package:saber/components/theming/adaptive_toggle_buttons.dart';
import 'package:saber/components/theming/saber_theme.dart';
import 'package:saber/components/theming/uni_icon.dart';
import 'package:saber/data/haptics/apple_haptics.dart';
import 'package:saber/pages/home/settings.dart';
import 'package:stow/stow.dart';

class SettingsSelection<T extends num> extends StatefulWidget {
  const SettingsSelection({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.iconBuilder,
    required this.pref,
    required this.options,
    this.afterChange,
    this.optionsWidth = 72,
    this.optionsHeight = 40,
  }) : assert(
         icon == null || iconBuilder == null,
         'Cannot set both icon and iconBuilder',
       );

  final String title;
  final String? subtitle;
  final Object? icon;
  final Object? Function(T)? iconBuilder;

  final Stow<dynamic, T, dynamic> pref;
  final List<ToggleButtonsOption<T>> options;
  final ValueChanged<T>? afterChange;

  final double optionsWidth, optionsHeight;

  @override
  State<SettingsSelection> createState() => _SettingsSelectionState<T>();
}

class _SettingsSelectionState<T extends num>
    extends State<SettingsSelection<T>> {
  late final dropdownFocusNode = FocusNode(
    debugLabel: 'dropdownFocusNode(${widget.pref.key})',
  );

  @override
  void initState() {
    widget.pref.addListener(onChanged);
    super.initState();
  }

  void onChanged() {
    widget.afterChange?.call(widget.pref.value);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.options.any(
      (ToggleButtonsOption option) => widget.pref.value == option.value,
    )) {
      if (kDebugMode)
        throw Exception(
          'SettingsSelection (${widget.pref.key}): Value ${widget.pref.value} is not in the list of values, set it to ${widget.options.first.value}?',
        );
      widget.pref.value = widget.options.first.value;
    }

    final expSelectionWidth = widget.options.length * widget.optionsWidth;
    final colorScheme = ColorScheme.of(context);
    final cupertino = Theme.of(context).platform.isCupertino;
    final Object icon =
        widget.icon ??
        widget.iconBuilder?.call(widget.pref.value) ??
        Icons.settings;
    final hasSubtitle = widget.subtitle != null && widget.subtitle!.isNotEmpty;

    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;
        final useDropdownInstead = availableWidth * 0.48 < expSelectionWidth;
        if (useDropdownInstead) {
          // Use dropdown if there isn't enough horizontal space
          return SettingsDropdown<T>(
            pref: widget.pref,
            options: widget.options,
            title: widget.title,
            subtitle: widget.subtitle,
            icon: widget.icon,
            iconBuilder: widget.iconBuilder,
            afterChange: widget.afterChange,
          );
        }

        return ListTile(
          minTileHeight: 48,
          splashColor: cupertino ? Colors.transparent : null,
          onTap: () {
            // cycle through options
            AppleHaptics.selection();
            final int i = widget.options.indexWhere(
              (ToggleButtonsOption option) => option.value == widget.pref.value,
            );
            widget.pref.value =
                widget.options[(i + 1) % widget.options.length].value;
          },
          onLongPress: () {
            SettingsPage.showResetDialog(
              context: context,
              pref: widget.pref,
              prefTitle: widget.title,
            );
          },
          contentPadding: const EdgeInsets.symmetric(
            vertical: 4,
            horizontal: 16,
          ),
          leading: AnimatedSwitcher(
            duration: const Duration(milliseconds: 120),
            child: UniIcon(icon, key: ValueKey(icon)),
          ),
          title: Text(
            widget.title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: colorScheme.onSurface,
              fontStyle: widget.pref.value != widget.pref.defaultValue
                  ? FontStyle.italic
                  : null,
            ),
          ),
          subtitle: hasSubtitle
              ? Text(
                  widget.subtitle!,
                  style: TextStyle(
                    fontSize: 13,
                    color: colorScheme.onSurfaceVariant,
                  ),
                )
              : null,
          trailing: AdaptiveToggleButtons(
            value: widget.pref.value,
            options: widget.options,
            onChange: (T? value) {
              // setState is automatically called when the pref changes
              if (value != null) {
                AppleHaptics.selection();
                widget.pref.value = value;
              }
            },
            optionsWidth: widget.optionsWidth,
            optionsHeight: widget.optionsHeight,
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    widget.pref.removeListener(onChanged);
    super.dispose();
  }
}
