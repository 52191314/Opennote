/// 🤖 Generated wholely or partially with Gemini 4 Neon (Medium); Google Antigravity
library;

import 'package:flutter/material.dart';
import 'package:saber/components/design_system/opennote_apple_tokens.dart';
import 'package:saber/components/design_system/opennote_surfaces.dart';
import 'package:saber/components/design_system/opennote_tokens.dart';

/// Descriptor for a single segment item in an [OpennoteSegmentedBar].
class OpennoteSegmentItem<T> {
  /// Creates an [OpennoteSegmentItem].
  const OpennoteSegmentItem({
    required this.value,
    this.label,
    this.icon,
    this.tooltip,
  }) : assert(
         label != null || icon != null,
         'Either label or icon must be provided.',
       );

  /// The value represented by this segment.
  final T value;

  /// Optional text label displayed inside the segment.
  final String? label;

  /// Optional icon displayed inside the segment.
  final IconData? icon;

  /// Optional tooltip message for accessibility and hover.
  final String? tooltip;
}

/// A tactile animated segmented pill control for switching views, tabs, or filters.
///
/// On iOS/macOS it mirrors `UISegmentedControl`: a translucent fill track, a
/// lifted white (or `#636366` dark) continuous-corner thumb, and no ripple.
class OpennoteSegmentedBar<T> extends StatelessWidget {
  /// Creates an [OpennoteSegmentedBar].
  const OpennoteSegmentedBar({
    super.key,
    required this.segments,
    required this.selectedValue,
    required this.onChanged,
    this.compact = false,
    this.expand = false,
  });

  /// The list of segments to display.
  final List<OpennoteSegmentItem<T>> segments;

  /// The currently selected segment value.
  final T selectedValue;

  /// Callback invoked when the user selects a segment.
  final ValueChanged<T> onChanged;

  /// Whether to use compact padding and typography.
  final bool compact;

  /// Whether segments expand equally to fill available horizontal width.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final isApple = OpennoteAppleTokens.isAppleStyle(context);
    final trackShape = OpennoteSurfaces.shape(
      context,
      isApple ? 9 : OpennoteTokens.radiusSm,
      side: isApple
          ? BorderSide.none
          : OpennoteTokens.hairlineBorder(colorScheme, alpha: 0.85),
    );
    final thumbRadius = BorderRadius.circular(
      isApple ? 7 : OpennoteTokens.radiusXs + 2,
    );

    return DecoratedBox(
      decoration: ShapeDecoration(
        color: OpennoteSurfaces.fill(context),
        shape: trackShape,
      ),
      child: Padding(
        padding: EdgeInsets.all(isApple ? 2 : 3),
        child: Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          spacing: 2,
          children: [
            for (final segment in segments)
              if (expand)
                Expanded(
                  child: _SegmentButton<T>(
                    segment: segment,
                    isSelected: segment.value == selectedValue,
                    compact: compact,
                    centered: true,
                    thumbRadius: thumbRadius,
                    onTap: () => onChanged(segment.value),
                  ),
                )
              else
                _SegmentButton<T>(
                  segment: segment,
                  isSelected: segment.value == selectedValue,
                  compact: compact,
                  centered: false,
                  thumbRadius: thumbRadius,
                  onTap: () => onChanged(segment.value),
                ),
          ],
        ),
      ),
    );
  }
}

class _SegmentButton<T> extends StatelessWidget {
  const _SegmentButton({
    required this.segment,
    required this.isSelected,
    required this.compact,
    required this.centered,
    required this.thumbRadius,
    required this.onTap,
  });

  final OpennoteSegmentItem<T> segment;
  final bool isSelected;
  final bool compact;
  final bool centered;
  final BorderRadius thumbRadius;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final brightness = colorScheme.brightness;
    final isApple = OpennoteAppleTokens.isAppleStyle(context);
    final fgColor = isSelected
        ? colorScheme.onSurface
        : colorScheme.onSurfaceVariant;
    final iconColor = isSelected && !isApple ? colorScheme.primary : fgColor;
    final shape = _thumbShape(colorScheme, isApple);

    Widget button = Semantics(
      button: true,
      selected: isSelected,
      label: segment.tooltip ?? segment.label,
      child: AnimatedContainer(
        duration: isApple
            ? OpennoteAppleTokens.durationSettle
            : OpennoteTokens.durationFast,
        curve: isApple
            ? OpennoteAppleTokens.curveCalm
            : OpennoteTokens.curveStandard,
        decoration: ShapeDecoration(
          color: isSelected
              ? _thumbColor(brightness, isApple)
              : Colors.transparent,
          shape: shape,
          shadows: isSelected ? _thumbShadow(brightness, isApple) : null,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            customBorder: shape,
            splashFactory: OpennoteSurfaces.splashFactory(context),
            highlightColor: isApple ? Colors.transparent : null,
            hoverColor: colorScheme.onSurface.withValues(alpha: 0.04),
            splashColor: isApple
                ? Colors.transparent
                : colorScheme.primary.withValues(alpha: 0.08),
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? OpennoteTokens.s2 : OpennoteTokens.s3,
                vertical: compact ? 5 : 6,
              ),
              child: Row(
                mainAxisSize: centered ? MainAxisSize.max : MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 6,
                children: [
                  if (segment.icon != null)
                    Icon(
                      segment.icon,
                      size: compact ? 15 : 17,
                      color: iconColor,
                    ),
                  if (segment.label != null)
                    Flexible(
                      child: Text(
                        segment.label!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextTheme.of(context).labelMedium?.copyWith(
                          fontSize: compact ? 12 : 13,
                          letterSpacing: isApple
                              ? OpennoteAppleTokens.opticalTracking(
                                  compact ? 12 : 13,
                                )
                              : null,
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.w500,
                          color: fgColor,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    if (segment.tooltip != null) {
      button = Tooltip(message: segment.tooltip!, child: button);
    }

    return button;
  }

  OutlinedBorder _thumbShape(ColorScheme colorScheme, bool isApple) {
    if (isApple) {
      return RoundedSuperellipseBorder(
        borderRadius: thumbRadius,
        side: BorderSide(
          color: isSelected ? const Color(0x0A000000) : Colors.transparent,
          width: OpennoteAppleTokens.hairlineWidth,
        ),
      );
    }
    final isDark = colorScheme.brightness == Brightness.dark;
    return RoundedRectangleBorder(
      borderRadius: thumbRadius,
      side: isSelected
          ? OpennoteTokens.hairlineBorder(
              colorScheme,
              alpha: isDark ? 0.95 : 0.75,
            )
          : const BorderSide(color: Colors.transparent),
    );
  }

  Color _thumbColor(Brightness brightness, bool isApple) => isApple
      ? OpennoteAppleTokens.thumb(brightness)
      : OpennoteTokens.elevatedSurface(brightness);

  List<BoxShadow> _thumbShadow(Brightness brightness, bool isApple) {
    if (isApple) return OpennoteAppleTokens.thumbShadow(brightness);
    final isDark = brightness == Brightness.dark;
    return [
      BoxShadow(
        color: Colors.black.withValues(alpha: isDark ? 0.30 : 0.06),
        blurRadius: 4,
        offset: const Offset(0, 1),
      ),
    ];
  }
}
