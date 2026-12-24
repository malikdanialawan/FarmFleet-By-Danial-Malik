import 'dart:math' as math;

import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:flutter/material.dart';

enum TrustBadgeKind {
  verified,
  topLender,
  plus,
  pro,
}

/// Consistent custom-painted trust & tier badge pill.
class TrustBadge extends StatelessWidget {
  const TrustBadge({
    required this.kind,
    required this.label,
    super.key,
  });

  final TrustBadgeKind kind;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;

    final (Color bg, Color fg, Color border) = switch (kind) {
      TrustBadgeKind.verified => (
          colors.successContainer,
          colors.success,
          colors.successBorder,
        ),
      TrustBadgeKind.topLender => (
          colors.accentContainer,
          colors.onAccentContainer,
          colors.accentBorder,
        ),
      TrustBadgeKind.plus => (
          colors.infoContainer,
          colors.info,
          colors.infoBorder,
        ),
      TrustBadgeKind.pro => (
          colors.primaryContainer,
          colors.onPrimaryContainer,
          colors.borderFocused,
        ),
    };

    return DecoratedBox(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: sizes.pillBorderRadius,
        border: Border.all(color: border, width: sizes.borderWidth),
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.symmetric(
          horizontal: spacing.sm + spacing.xs / 2,
          vertical: spacing.xs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            RepaintBoundary(
              child: CustomPaint(
                size: Size.square(sizes.iconSm),
                painter: _TrustBadgeIconPainter(kind: kind, color: fg),
              ),
            ),
            SizedBox(width: spacing.xs),
            Text(
              label,
              style: textStyles.labelSmall?.copyWith(
                color: fg,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TrustBadgeIconPainter extends CustomPainter {
  const _TrustBadgeIconPainter({
    required this.kind,
    required this.color,
  });

  final TrustBadgeKind kind;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final w = size.width;
    final h = size.height;

    switch (kind) {
      case TrustBadgeKind.verified:
        // Shield with check
        final shield = Path()
          ..moveTo(w * 0.5, h * 0.08)
          ..lineTo(w * 0.86, h * 0.24)
          ..quadraticBezierTo(w * 0.86, h * 0.68, w * 0.5, h * 0.92)
          ..quadraticBezierTo(w * 0.14, h * 0.68, w * 0.14, h * 0.24)
          ..close();
        canvas.drawPath(shield, stroke);
        final check = Path()
          ..moveTo(w * 0.34, h * 0.5)
          ..lineTo(w * 0.46, h * 0.62)
          ..lineTo(w * 0.68, h * 0.38);
        canvas.drawPath(check, stroke);

      case TrustBadgeKind.topLender:
        // Wheat ear: central stem with 3 grain pairs
        canvas.drawLine(
          Offset(w * 0.5, h * 0.15),
          Offset(w * 0.5, h * 0.9),
          stroke,
        );
        for (final y in <double>[0.28, 0.46, 0.64]) {
          canvas.drawLine(
            Offset(w * 0.5, h * (y + 0.1)),
            Offset(w * 0.26, h * y),
            stroke,
          );
          canvas.drawLine(
            Offset(w * 0.5, h * (y + 0.1)),
            Offset(w * 0.74, h * y),
            stroke,
          );
        }

      case TrustBadgeKind.plus:
        // Rounded badge ring with +
        canvas.drawCircle(
          Offset(w * 0.5, h * 0.5),
          w * 0.38,
          stroke,
        );
        canvas.drawLine(
          Offset(w * 0.5, h * 0.32),
          Offset(w * 0.5, h * 0.68),
          stroke,
        );
        canvas.drawLine(
          Offset(w * 0.32, h * 0.5),
          Offset(w * 0.68, h * 0.5),
          stroke,
        );

      case TrustBadgeKind.pro:
        // Crown / 3-peak crest
        final crown = Path()
          ..moveTo(w * 0.16, h * 0.74)
          ..lineTo(w * 0.16, h * 0.34)
          ..lineTo(w * 0.38, h * 0.52)
          ..lineTo(w * 0.5, h * 0.22)
          ..lineTo(w * 0.62, h * 0.52)
          ..lineTo(w * 0.84, h * 0.34)
          ..lineTo(w * 0.84, h * 0.74)
          ..close();
        canvas.drawPath(crown, stroke);
    }
  }

  @override
  bool shouldRepaint(covariant _TrustBadgeIconPainter oldDelegate) {
    return oldDelegate.kind != kind || oldDelegate.color != color;
  }
}

/// Circular progress ring showing average rating out of 5 (`ratingSum / ratingCount`),
/// or [newLabel] when there are no reviews yet.
class TrustRing extends StatelessWidget {
  const TrustRing({
    required this.ratingSum,
    required this.ratingCount,
    required this.newLabel,
    this.size = 54,
    super.key,
  });

  final num ratingSum;
  final int ratingCount;
  final String newLabel;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textStyles = context.textStyles;
    final hasReviews = ratingCount > 0;
    final avg = hasReviews ? (ratingSum / ratingCount).clamp(0.0, 5.0) : 0.0;
    final progress = hasReviews ? (avg / 5.0).clamp(0.0, 1.0) : 0.0;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: AlignmentDirectional.center,
        children: <Widget>[
          RepaintBoundary(
            child: CustomPaint(
              size: Size.square(size),
              painter: _TrustRingPainter(
                progress: progress,
                trackColor: colors.borderSubtle,
                progressColor: hasReviews ? colors.accent : colors.border,
              ),
            ),
          ),
          Text(
            hasReviews ? avg.toStringAsFixed(1) : newLabel,
            maxLines: 1,
            style: (hasReviews ? textStyles.titleSmall : textStyles.labelSmall)
                ?.copyWith(
              color: hasReviews ? colors.textPrimary : colors.textMuted,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _TrustRingPainter extends CustomPainter {
  const _TrustRingPainter({
    required this.progress,
    required this.trackColor,
    required this.progressColor,
  });

  final double progress;
  final Color trackColor;
  final Color progressColor;

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 4.0;
    final rect = Offset(strokeWidth / 2, strokeWidth / 2) &
        Size(size.width - strokeWidth, size.height - strokeWidth);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final progressPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, 0, math.pi * 2, false, trackPaint);
    if (progress > 0) {
      canvas.drawArc(
        rect,
        -math.pi / 2,
        math.pi * 2 * progress,
        false,
        progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TrustRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.progressColor != progressColor;
  }
}
