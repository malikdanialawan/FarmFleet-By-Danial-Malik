import 'dart:math' as math;

import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:flutter/material.dart';

enum FurrowTone {
  green,
  ochre,
}

/// Decorative flowing curved field-row lines drawn in code.
class FurrowPattern extends StatelessWidget {
  const FurrowPattern({
    this.tone = FurrowTone.green,
    this.lineCount = 7,
    this.opacity = 0.12,
    this.strokeWidth = 1.6,
    super.key,
  });

  final FurrowTone tone;
  final int lineCount;
  final double opacity;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final baseColor =
        tone == FurrowTone.ochre ? colors.furrowOchre : colors.furrowGreen;

    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _FurrowPainter(
            color: baseColor.withValues(alpha: opacity),
            lineCount: lineCount,
            strokeWidth: strokeWidth,
          ),
        ),
      ),
    );
  }
}

class _FurrowPainter extends CustomPainter {
  const _FurrowPainter({
    required this.color,
    required this.lineCount,
    required this.strokeWidth,
  });

  final Color color;
  final int lineCount;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || lineCount <= 0) return;

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final step = size.height / (lineCount + 1);
    for (int i = 0; i < lineCount; i++) {
      final yBase = step * (i + 1);
      final amp = 10.0 + (i % 3) * 5.0;
      final path = Path()..moveTo(-16, yBase + amp * 0.4);
      path.cubicTo(
        size.width * 0.28,
        yBase - amp,
        size.width * 0.68,
        yBase + amp * 1.1,
        size.width + 16,
        yBase - amp * 0.3,
      );
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _FurrowPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.lineCount != lineCount ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}

/// Code-drawn furrow lines + tractor wheel / sprout emblem for empty, error,
/// and splash states.
class FurrowWheelIllustration extends StatelessWidget {
  const FurrowWheelIllustration({
    this.size = 112,
    this.wheelColor,
    this.accentColor,
    this.furrowColor,
    this.isError = false,
    super.key,
  });

  final double size;
  final Color? wheelColor;
  final Color? accentColor;
  final Color? furrowColor;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _FurrowWheelPainter(
          wheelColor: wheelColor ?? (isError ? colors.error : colors.primary),
          accentColor: accentColor ?? colors.accent,
          furrowColor: furrowColor ??
              (isError ? colors.errorBorder : colors.border),
        ),
      ),
    );
  }
}

class _FurrowWheelPainter extends CustomPainter {
  const _FurrowWheelPainter({
    required this.wheelColor,
    required this.accentColor,
    required this.furrowColor,
  });

  final Color wheelColor;
  final Color accentColor;
  final Color furrowColor;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height * 0.44;
    final radius = size.width * 0.25;

    // Curved furrow rows underneath the wheel
    final furrowPaint = Paint()
      ..color = furrowColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < 3; i++) {
      final y = size.height * (0.74 + i * 0.09);
      final path = Path()..moveTo(size.width * 0.1, y);
      path.quadraticBezierTo(cx, y - 6, size.width * 0.9, y);
      canvas.drawPath(path, furrowPaint);
    }

    // Outer tire
    final tirePaint = Paint()
      ..color = wheelColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0;
    canvas.drawCircle(Offset(cx, cy), radius, tirePaint);

    // Tire lugs (8 radial ticks)
    final lugPaint = Paint()
      ..color = wheelColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 8; i++) {
      final angle = (math.pi * 2 / 8) * i;
      final p1 = Offset(
        cx + math.cos(angle) * (radius + 1.5),
        cy + math.sin(angle) * (radius + 1.5),
      );
      final p2 = Offset(
        cx + math.cos(angle) * (radius + 5.5),
        cy + math.sin(angle) * (radius + 5.5),
      );
      canvas.drawLine(p1, p2, lugPaint);
    }

    // Ochre hub & spokes
    final hubPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(cx, cy), radius * 0.34, hubPaint);

    final spokePaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    for (int i = 0; i < 4; i++) {
      final angle = (math.pi / 2) * i + math.pi / 4;
      canvas.drawLine(
        Offset(
          cx + math.cos(angle) * (radius * 0.34),
          cy + math.sin(angle) * (radius * 0.34),
        ),
        Offset(
          cx + math.cos(angle) * (radius - 2),
          cy + math.sin(angle) * (radius - 2),
        ),
        spokePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _FurrowWheelPainter oldDelegate) {
    return oldDelegate.wheelColor != wheelColor ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.furrowColor != furrowColor;
  }
}
