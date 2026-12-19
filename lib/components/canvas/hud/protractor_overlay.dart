/// 🤖 Generated wholely or partially with Claude Code; Google Antigravity
/// 🤖 Generated wholely or partially with Gemini 4 Neon (Medium); Google Antigravity
/// 🤖 Modified with Claude Opus / Google Antigravity
library;

import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:saber/components/design_system/opennote_tokens.dart';
import 'package:saber/data/haptics/apple_haptics.dart';
import 'package:saber/i18n/strings.g.dart';

/// A whisper-quiet semi-transparent 180° protractor overlay for Apple Pencil
/// angle measurement and precision tracing.
///
/// The semicircular arc, degree ticks, and straightedge baseline use
/// [IgnorePointer] so users can draw directly along and through the protractor
/// while repositioning, rotating, or dismissing it via its frosted center pill.
class ProtractorOverlay extends StatefulWidget {
  const ProtractorOverlay({super.key, this.onClose});

  /// Optional callback invoked when the user taps the close (`×`) button.
  final VoidCallback? onClose;

  @override
  State<ProtractorOverlay> createState() => _ProtractorOverlayState();
}

class _ProtractorOverlayState extends State<ProtractorOverlay> {
  static const double _radius = 120;
  static const double _overlayWidth = _radius * 2 + 40;
  static const double _overlayHeight = _radius + 60;
  static const double _pillHalfWidth = 98;
  static const double _pillHalfHeight = 22;
  static const _rotateCcwTooltip = 'Rotate counter-clockwise 15°';
  static const _rotateCwTooltip = 'Rotate clockwise 15°';

  var _position = const Offset(100, 100);
  var _rotationDeg = 0.0;

  Offset _clampPosition(Offset raw, Size viewport, EdgeInsets padding) {
    final minX = padding.left + 8 + _pillHalfWidth - _overlayWidth / 2;
    final maxX =
        viewport.width - padding.right - 8 - _pillHalfWidth - _overlayWidth / 2;
    final minY = padding.top + 8 + _pillHalfHeight - _overlayHeight / 2;
    final maxY =
        viewport.height -
        padding.bottom -
        8 -
        _pillHalfHeight -
        _overlayHeight / 2;

    final clampedX = minX <= maxX ? raw.dx.clamp(minX, maxX) : minX;
    final clampedY = minY <= maxY ? raw.dy.clamp(minY, maxY) : minY;
    return Offset(clampedX, clampedY);
  }

  void _rotateBy(double deltaDeg, {bool haptic = true}) {
    if (haptic) {
      AppleHaptics.selection();
    }
    setState(() {
      _rotationDeg = (_rotationDeg + deltaDeg) % 360;
      if (_rotationDeg < 0) _rotationDeg += 360;
    });
  }

  void _resetRotation() {
    AppleHaptics.light();
    setState(() {
      _rotationDeg = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = colorScheme.brightness == Brightness.dark;
    final isApple =
        theme.platform == TargetPlatform.iOS ||
        theme.platform == TargetPlatform.macOS;
    final viewport = MediaQuery.sizeOf(context);
    final padding = MediaQuery.paddingOf(context);
    final clampedPosition = _clampPosition(_position, viewport, padding);
    final displayDegrees = _rotationDeg.round() % 360;
    final isRotated = displayDegrees != 0;

    return Positioned(
      left: clampedPosition.dx,
      top: clampedPosition.dy,
      width: _overlayWidth,
      height: _overlayHeight,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          IgnorePointer(
            child: Transform.rotate(
              angle: _rotationDeg * pi / 180,
              child: CustomPaint(
                key: const ValueKey('protractor_arc_paint'),
                size: const Size(_overlayWidth, _overlayHeight),
                painter: _ProtractorPainter(
                  radius: _radius,
                  surfaceColor: OpennoteTokens.elevatedSurface(
                    colorScheme.brightness,
                  ),
                  inkColor: colorScheme.onSurface,
                  accentColor: colorScheme.primary,
                ),
              ),
            ),
          ),
          Listener(
            behavior: HitTestBehavior.opaque,
            child: GestureDetector(
              key: const ValueKey('protractor_drag_handle'),
              behavior: HitTestBehavior.opaque,
              onPanUpdate: (details) {
                setState(() {
                  _position = _clampPosition(
                    clampedPosition + details.delta,
                    viewport,
                    padding,
                  );
                });
              },
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: OpennoteTokens.borderRadiusPill,
                  boxShadow: OpennoteTokens.floatingShadow(
                    colorScheme.brightness,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: OpennoteTokens.borderRadiusPill,
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: OpennoteTokens.elevatedSurface(
                          colorScheme.brightness,
                        ).withValues(alpha: isDark ? 0.84 : 0.90),
                        borderRadius: OpennoteTokens.borderRadiusPill,
                        border: Border.fromBorderSide(
                          OpennoteTokens.hairlineBorder(
                            colorScheme,
                            alpha: 0.88,
                          ),
                        ),
                      ),
                      child: Material(
                        type: MaterialType.transparency,
                        child: SizedBox(
                          height: 44,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _ProtractorActionButton(
                                key: const ValueKey('protractor_rotate_ccw'),
                                icon: Icons.rotate_left_rounded,
                                tooltip: _rotateCcwTooltip,
                                isApple: isApple,
                                onTap: () => _rotateBy(-15),
                                onDragDelta: (dx) =>
                                    _rotateBy(dx * 0.5, haptic: false),
                              ),
                              Tooltip(
                                message:
                                    'Drag to move protractor · Tap angle to reset',
                                child: MouseRegion(
                                  cursor: SystemMouseCursors.grab,
                                  child: InkWell(
                                    splashFactory: isApple
                                        ? NoSplash.splashFactory
                                        : null,
                                    splashColor: isApple
                                        ? Colors.transparent
                                        : null,
                                    highlightColor: colorScheme.primary
                                        .withValues(alpha: 0.10),
                                    onTap: isRotated ? _resetRotation : null,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 10,
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.drag_indicator_rounded,
                                            size: 15,
                                            color: colorScheme.onSurfaceVariant,
                                          ),
                                          const SizedBox(width: 3),
                                          Text(
                                            '$displayDegrees°',
                                            key: const ValueKey(
                                              'protractor_angle_readout',
                                            ),
                                            style: TextStyle(
                                              color: isRotated
                                                  ? colorScheme.primary
                                                  : colorScheme.onSurface,
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w700,
                                              fontFeatures: const [
                                                FontFeature.tabularFigures(),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              _ProtractorActionButton(
                                key: const ValueKey('protractor_rotate_cw'),
                                icon: Icons.rotate_right_rounded,
                                tooltip: _rotateCwTooltip,
                                isApple: isApple,
                                onTap: () => _rotateBy(15),
                                onDragDelta: (dx) =>
                                    _rotateBy(dx * 0.5, haptic: false),
                              ),
                              if (widget.onClose != null) ...[
                                SizedBox(
                                  height: 20,
                                  width: 1,
                                  child: ColoredBox(
                                    color: OpennoteTokens.hairlineColor(
                                      colorScheme,
                                    ).withValues(alpha: 0.9),
                                  ),
                                ),
                                _ProtractorActionButton(
                                  key: const ValueKey('protractor_close_btn'),
                                  icon: Icons.close_rounded,
                                  tooltip: t.editor.actions.close,
                                  isApple: isApple,
                                  onTap: () {
                                    AppleHaptics.selection();
                                    widget.onClose!();
                                  },
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProtractorActionButton extends StatelessWidget {
  const _ProtractorActionButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.isApple,
    required this.onTap,
    this.onDragDelta,
  });

  final IconData icon;
  final String tooltip;
  final bool isApple;
  final VoidCallback onTap;
  final ValueChanged<double>? onDragDelta;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    Widget button = Semantics(
      button: true,
      label: tooltip,
      excludeSemantics: true,
      child: Tooltip(
        message: tooltip,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: InkWell(
            splashFactory: isApple ? NoSplash.splashFactory : null,
            splashColor: isApple ? Colors.transparent : null,
            highlightColor: colorScheme.primary.withValues(alpha: 0.10),
            onTap: onTap,
            child: SizedBox(
              width: 38,
              height: 44,
              child: Center(
                child: Icon(icon, size: 18, color: colorScheme.onSurface),
              ),
            ),
          ),
        ),
      ),
    );

    if (onDragDelta != null) {
      button = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onHorizontalDragUpdate: (details) => onDragDelta!(details.delta.dx),
        child: button,
      );
    }

    return button;
  }
}

class _ProtractorPainter extends CustomPainter {
  _ProtractorPainter({
    required this.radius,
    required this.surfaceColor,
    required this.inkColor,
    required this.accentColor,
  });

  final double radius;
  final Color surfaceColor;
  final Color inkColor;
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height - 30);
    final fillPaint = Paint()
      ..color = surfaceColor.withValues(alpha: 0.62)
      ..style = PaintingStyle.fill;
    final strokePaint = Paint()
      ..color = inkColor.withValues(alpha: 0.72)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      pi,
      pi,
      true,
      fillPaint,
    );

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      pi,
      pi,
      false,
      strokePaint,
    );

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius - 16),
      pi,
      pi,
      false,
      strokePaint
        ..strokeWidth = 0.9
        ..color = inkColor.withValues(alpha: 0.24),
    );

    for (int deg = 0; deg <= 180; deg += 5) {
      final radians = pi + deg * pi / 180;
      final isMajor = deg % 30 == 0;
      final isMid = deg % 10 == 0;
      final innerR = isMajor ? radius - 19 : (isMid ? radius - 13 : radius - 9);
      final outerR = radius - 1.5;

      canvas.drawLine(
        center + Offset(cos(radians) * innerR, sin(radians) * innerR),
        center + Offset(cos(radians) * outerR, sin(radians) * outerR),
        strokePaint
          ..strokeWidth = isMajor ? 1.4 : (isMid ? 1.0 : 0.75)
          ..color = (deg == 90 ? accentColor : inkColor).withValues(
            alpha: isMajor ? 0.85 : (isMid ? 0.55 : 0.35),
          ),
      );

      if (isMajor && deg > 0 && deg < 180) {
        final labelR = radius - 30;
        final tp =
            center + Offset(cos(radians) * labelR, sin(radians) * labelR);
        final textPainter = TextPainter(
          text: TextSpan(
            text: '$deg°',
            style: TextStyle(
              color: (deg == 90 ? accentColor : inkColor).withValues(
                alpha: 0.86,
              ),
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        textPainter.paint(
          canvas,
          tp - Offset(textPainter.width / 2, textPainter.height / 2),
        );
      }
    }

    canvas.drawLine(
      center + Offset(-radius + 2, 0),
      center + Offset(radius - 2, 0),
      strokePaint
        ..strokeWidth = 1.15
        ..color = inkColor.withValues(alpha: 0.50),
    );

    final pivotPaint = Paint()
      ..color = accentColor.withValues(alpha: 0.88)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    canvas.drawLine(
      center + const Offset(-6, 0),
      center + const Offset(6, 0),
      pivotPaint,
    );
    canvas.drawLine(
      center + const Offset(0, -6),
      center + const Offset(0, 6),
      pivotPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _ProtractorPainter oldDelegate) =>
      oldDelegate.radius != radius ||
      oldDelegate.surfaceColor != surfaceColor ||
      oldDelegate.inkColor != inkColor ||
      oldDelegate.accentColor != accentColor;
}
