import 'dart:math' as math;

import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:flutter/material.dart';

/// Thin wavy furrow section divider rendered with a [CustomPainter].
class FurrowDivider extends StatelessWidget {
  const FurrowDivider({
    this.height = 12,
    this.color,
    this.verticalPadding = 0,
    super.key,
  });

  final double height;
  final Color? color;
  final double verticalPadding;

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? context.colors.borderSubtle;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: verticalPadding),
      child: RepaintBoundary(
        child: SizedBox(
          height: height,
          width: double.infinity,
          child: CustomPaint(
            painter: _FurrowDividerPainter(color: effectiveColor),
          ),
        ),
      ),
    );
  }
}

class _FurrowDividerPainter extends CustomPainter {
  const _FurrowDividerPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;

    final path = Path();
    final midY = size.height / 2;
    const waveLength = 28.0;
    final amplitude = math.min(2.6, size.height * 0.25);

    path.moveTo(0, midY);
    for (double x = 0; x <= size.width; x += waveLength / 2) {
      final nextX = math.min(x + waveLength / 2, size.width);
      final controlX = (x + nextX) / 2;
      final dir = ((x / (waveLength / 2)).round().isEven) ? -1.0 : 1.0;
      path.quadraticBezierTo(controlX, midY + amplitude * dir, nextX, midY);
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _FurrowDividerPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
