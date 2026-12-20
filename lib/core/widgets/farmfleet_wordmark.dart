import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/theme/app_typography.dart';
import 'package:flutter/material.dart';

/// FarmFleet brand wordmark in Manrope 800 with a subtle furrow curve underneath.
class FarmFleetWordmark extends StatelessWidget {
  const FarmFleetWordmark({
    this.fontSize = 24,
    this.color,
    this.curveColor,
    super.key,
  });

  final double fontSize;
  final Color? color;
  final Color? curveColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final effectiveColor = color ?? colors.textPrimary;
    final effectiveCurve = curveColor ?? colors.accent;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'FarmFleet',
          style: TextStyle(
            fontFamily: AppTypography.latinFontFamily,
            fontSize: fontSize,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.6,
            height: 1.05,
            color: effectiveColor,
          ),
        ),
        const SizedBox(height: 2),
        RepaintBoundary(
          child: CustomPaint(
            size: Size(fontSize * 3.1, 6),
            painter: _WordmarkFurrowPainter(color: effectiveCurve),
          ),
        ),
      ],
    );
  }
}

class _WordmarkFurrowPainter extends CustomPainter {
  const _WordmarkFurrowPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(0, size.height * 0.65)
      ..quadraticBezierTo(
        size.width * 0.35,
        0,
        size.width * 0.68,
        size.height * 0.55,
      )
      ..quadraticBezierTo(
        size.width * 0.85,
        size.height * 0.85,
        size.width,
        size.height * 0.35,
      );

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _WordmarkFurrowPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
