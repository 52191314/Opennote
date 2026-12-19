/// 🤖 Generated wholely or partially with Claude Opus / Google Antigravity
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Immutable snapshot of an active Apple Pencil / stylus hover preview above
/// the canvas in editor viewport coordinates.
@immutable
class PencilHoverState {
  /// Creates a [PencilHoverState].
  const PencilHoverState({
    required this.position,
    required this.nibDiameter,
    required this.color,
    this.isEraser = false,
    this.isHighlighter = false,
    this.tilt = 0.0,
    this.orientation = 0.0,
  });

  /// Cursor location in logical editor coordinates.
  final Offset position;

  /// Effective scaled tip diameter in logical viewport pixels.
  final double nibDiameter;

  /// Active ink or tool accent color.
  final Color color;

  /// Whether the active tool is the eraser.
  final bool isEraser;

  /// Whether the active tool is a highlighter.
  final bool isHighlighter;

  /// Optional stylus tilt in radians (`0` = perpendicular).
  final double tilt;

  /// Optional stylus azimuth orientation in radians.
  final double orientation;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PencilHoverState &&
          other.position == position &&
          other.nibDiameter == nibDiameter &&
          other.color == color &&
          other.isEraser == isEraser &&
          other.isHighlighter == isHighlighter &&
          other.tilt == tilt &&
          other.orientation == orientation;

  @override
  int get hashCode => Object.hash(
    position,
    nibDiameter,
    color,
    isEraser,
    isHighlighter,
    tilt,
    orientation,
  );
}

/// Non-interactive 120Hz-friendly overlay that listens to [hoverState] and
/// renders [PencilHoverCursorPainter] without triggering parent widget rebuilds.
class PencilHoverCursorOverlay extends StatelessWidget {
  /// Creates a [PencilHoverCursorOverlay].
  const PencilHoverCursorOverlay({super.key, required this.hoverState});

  /// Live stylus hover state; `null` hides the cursor cleanly.
  final ValueListenable<PencilHoverState?> hoverState;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return IgnorePointer(
      child: RepaintBoundary(
        child: ValueListenableBuilder<PencilHoverState?>(
          valueListenable: hoverState,
          builder: (context, state, _) {
            if (state == null) return const SizedBox.shrink();
            return CustomPaint(
              key: const ValueKey('apple_pencil_hover_cursor'),
              size: Size.infinite,
              painter: PencilHoverCursorPainter(
                state: state,
                brightness: brightness,
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Custom painter drawing a whisper-quiet Apple Pencil Hover translucent nib
/// ring and precision center pinpoint dot.
class PencilHoverCursorPainter extends CustomPainter {
  /// Creates a [PencilHoverCursorPainter].
  const PencilHoverCursorPainter({
    required this.state,
    required this.brightness,
  });

  /// Current hover state to paint.
  final PencilHoverState state;

  /// Active theme brightness used for outer contrast halo legibility.
  final Brightness brightness;

  static const _minRadius = 3.5;
  static const _maxRadius = 48.0;

  @override
  void paint(Canvas canvas, Size size) {
    final center = state.position;
    final radius = (state.nibDiameter / 2).clamp(_minRadius, _maxRadius);
    final isDark = brightness == Brightness.dark;
    final haloColor = isDark
        ? Colors.black.withValues(alpha: 0.45)
        : Colors.white.withValues(alpha: 0.72);

    if (state.isEraser) {
      _paintEraserRing(canvas, center, radius, haloColor, isDark);
      return;
    }

    final fillAlpha = state.isHighlighter ? 0.22 : 0.12;
    final fillPaint = Paint()
      ..color = state.color.withValues(alpha: fillAlpha)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, fillPaint);

    final haloPaint = Paint()
      ..color = haloColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2;
    canvas.drawCircle(center, radius, haloPaint);

    final ringPaint = Paint()
      ..color = state.color.withValues(alpha: state.isHighlighter ? 0.85 : 0.78)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.15;
    canvas.drawCircle(center, radius, ringPaint);

    if (state.tilt.abs() > 0.12 && radius >= 6.0) {
      final tiltOffset = Offset(
        math.cos(state.orientation) * (radius * 0.42),
        math.sin(state.orientation) * (radius * 0.42),
      );
      final tiltDot = Paint()
        ..color = state.color.withValues(alpha: 0.40)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(center + tiltOffset, 1.4, tiltDot);
    }

    final centerDotPaint = Paint()
      ..color = state.color.withValues(alpha: 0.90)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 1.4, centerDotPaint);
  }

  void _paintEraserRing(
    Canvas canvas,
    Offset center,
    double radius,
    Color haloColor,
    bool isDark,
  ) {
    final fillPaint = Paint()
      ..color = (isDark ? Colors.white : Colors.black).withValues(alpha: 0.06)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, fillPaint);

    final haloPaint = Paint()
      ..color = haloColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2;
    canvas.drawCircle(center, radius, haloPaint);

    final ringColor = isDark
        ? Colors.white.withValues(alpha: 0.75)
        : Colors.black.withValues(alpha: 0.58);
    final dashPaint = Paint()
      ..color = ringColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.15
      ..strokeCap = StrokeCap.round;

    const dashCount = 12;
    const step = (math.pi * 2) / dashCount;
    const sweep = step * 0.56;
    final rect = Rect.fromCircle(center: center, radius: radius);
    for (var i = 0; i < dashCount; i++) {
      canvas.drawArc(rect, i * step, sweep, false, dashPaint);
    }

    final centerDot = Paint()
      ..color = ringColor.withValues(alpha: 0.80)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 1.2, centerDot);
  }

  @override
  bool shouldRepaint(covariant PencilHoverCursorPainter oldDelegate) =>
      oldDelegate.state != state || oldDelegate.brightness != brightness;
}
