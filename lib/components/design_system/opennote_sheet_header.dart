/// 🤖 Generated wholely or partially with Gemini 4 Neon (Medium); Google Antigravity
library;

import 'package:flutter/material.dart';
import 'package:saber/components/design_system/opennote_apple_tokens.dart';
import 'package:saber/components/design_system/opennote_surfaces.dart';
import 'package:saber/components/design_system/opennote_tokens.dart';

/// A consistent studio header for bottom sheets and modal dialogs.
///
/// Renders an optional top drag handle, title, optional subtitle, optional
/// leading/trailing widgets, a crisp close action, and a hairline divider.
///
/// The drag handle is the iOS `36x5` grabber pill. On iOS/macOS the close
/// action becomes the filled circular `xmark` button and the divider a
/// `0.5px` separator.
class OpennoteSheetHeader extends StatelessWidget {
  /// Creates an [OpennoteSheetHeader].
  const OpennoteSheetHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onClose,
    this.showDragHandle = true,
    this.showCloseButton = true,
    this.showDivider = true,
    this.closeTooltip = 'Close',
    this.padding = const EdgeInsets.fromLTRB(
      OpennoteTokens.s5,
      OpennoteTokens.s3,
      OpennoteTokens.s4,
      OpennoteTokens.s3,
    ),
  });

  /// Primary title displayed in the sheet header.
  final String title;

  /// Optional supporting subtitle beneath [title].
  final String? subtitle;

  /// Optional leading icon or badge before [title].
  final Widget? leading;

  /// Optional custom trailing widget placed before the close button.
  final Widget? trailing;

  /// Callback invoked when the close button is tapped.
  ///
  /// When [showCloseButton] is `true` and [onClose] is null, tapping the close
  /// button calls `Navigator.maybePop(context)`.
  final VoidCallback? onClose;

  /// Whether to display the centered studio drag handle above the header row.
  final bool showDragHandle;

  /// Whether to show the circular hairline close button.
  final bool showCloseButton;

  /// Whether to draw a crisp `1px` bottom hairline divider.
  final bool showDivider;

  /// Tooltip and semantic label for the close button.
  final String closeTooltip;

  /// Padding around the title row.
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final textTheme = TextTheme.of(context);
    final isApple = OpennoteAppleTokens.isAppleStyle(context);
    final titleStyle = textTheme.titleMedium?.copyWith(
      fontWeight: FontWeight.w600,
      color: colorScheme.onSurface,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showDragHandle) const _SheetGrabber(),
        Padding(
          padding: padding,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (leading != null) ...[
                leading!,
                const SizedBox(width: OpennoteTokens.s3),
              ],
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: isApple
                          ? OpennoteAppleTokens.withOpticalTracking(titleStyle)
                          : titleStyle?.copyWith(letterSpacing: -0.2),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: OpennoteTokens.s0_5),
                      Text(
                        subtitle!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: OpennoteTokens.s2),
                trailing!,
              ],
              if (showCloseButton) ...[
                const SizedBox(width: OpennoteTokens.s2),
                _SheetCloseButton(
                  tooltip: closeTooltip,
                  onTap: onClose ?? () => Navigator.of(context).maybePop(),
                ),
              ],
            ],
          ),
        ),
        if (showDivider)
          Divider(
            height: 1,
            thickness: isApple
                ? OpennoteAppleTokens.hairlineWidth
                : OpennoteTokens.hairlineWidth,
            color: OpennoteSurfaces.hairline(context).color,
          ),
      ],
    );
  }
}

/// The iOS modal sheet grabber pill (`36x5`).
class _SheetGrabber extends StatelessWidget {
  const _SheetGrabber();

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final color = OpennoteAppleTokens.isAppleStyle(context)
        ? OpennoteAppleTokens.grabber(colorScheme.brightness)
        : colorScheme.onSurfaceVariant.withValues(alpha: 0.28);
    return Padding(
      padding: const EdgeInsets.only(top: OpennoteTokens.s1 + 2),
      child: Center(
        child: Container(
          width: OpennoteAppleTokens.grabberSize.width,
          height: OpennoteAppleTokens.grabberSize.height,
          decoration: BoxDecoration(
            color: color,
            borderRadius: OpennoteTokens.borderRadiusPill,
          ),
        ),
      ),
    );
  }
}

class _SheetCloseButton extends StatelessWidget {
  const _SheetCloseButton({required this.tooltip, required this.onTap});

  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final isApple = OpennoteAppleTokens.isAppleStyle(context);
    final brightness = colorScheme.brightness;
    final visualSize = isApple ? 30.0 : 32.0;
    final hitSize = isApple ? OpennoteAppleTokens.minTapTarget : 32.0;

    return Semantics(
      button: true,
      label: tooltip,
      child: Tooltip(
        message: tooltip,
        child: Material(
          type: MaterialType.transparency,
          child: InkResponse(
            onTap: onTap,
            customBorder: const CircleBorder(),
            splashFactory: OpennoteSurfaces.splashFactory(context),
            splashColor: isApple ? Colors.transparent : null,
            highlightColor: isApple
                ? colorScheme.onSurface.withValues(alpha: 0.06)
                : null,
            radius: visualSize / 2 + 4,
            child: SizedBox(
              width: hitSize,
              height: hitSize,
              child: Center(
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    color: isApple
                        ? OpennoteAppleTokens.fill(brightness)
                        : OpennoteTokens.subtleSurface(brightness),
                    shape: CircleBorder(
                      side: isApple
                          ? BorderSide.none
                          : OpennoteTokens.hairlineBorder(colorScheme),
                    ),
                  ),
                  child: SizedBox(
                    width: visualSize,
                    height: visualSize,
                    child: Icon(
                      Icons.close_rounded,
                      size: isApple ? 17 : 18,
                      weight: isApple ? 700 : null,
                      color: isApple
                          ? OpennoteAppleTokens.secondaryLabel(brightness)
                          : colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
