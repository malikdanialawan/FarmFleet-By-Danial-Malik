import 'dart:math' as math;

import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:flutter/material.dart';

/// Pull-to-refresh wrapper that renders a custom rotating tractor-wheel badge
/// while refreshing, respecting [MediaQuery.disableAnimations].
class FurrowRefreshIndicator extends StatefulWidget {
  const FurrowRefreshIndicator({
    required this.onRefresh,
    required this.child,
    super.key,
  });

  final Future<void> Function() onRefresh;
  final Widget child;

  @override
  State<FurrowRefreshIndicator> createState() => _FurrowRefreshIndicatorState();
}

class _FurrowRefreshIndicatorState extends State<FurrowRefreshIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spinController;
  bool _isRefreshing = false;

  @override
  void initState() {
    super.initState();
    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
  }

  @override
  void dispose() {
    _spinController.dispose();
    super.dispose();
  }

  Future<void> _handleRefresh() async {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    setState(() => _isRefreshing = true);
    if (!disableAnimations) {
      _spinController.repeat();
    }
    try {
      await widget.onRefresh();
    } finally {
      _spinController.stop();
      if (mounted) {
        setState(() => _isRefreshing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final sizes = context.sizes;

    return Stack(
      children: <Widget>[
        RefreshIndicator(
          color: colors.primary,
          backgroundColor: colors.surface,
          onRefresh: _handleRefresh,
          child: widget.child,
        ),
        if (_isRefreshing)
          Positioned(
            top: MediaQuery.paddingOf(context).top + 8,
            left: 0,
            right: 0,
            child: IgnorePointer(
              child: Center(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.surface,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: colors.accent,
                      width: sizes.borderWidth,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: AnimatedBuilder(
                      animation: _spinController,
                      builder: (context, child) {
                        return Transform.rotate(
                          angle: _spinController.value * math.pi * 2,
                          child: child,
                        );
                      },
                      child: RepaintBoundary(
                        child: CustomPaint(
                          size: const Size.square(22),
                          painter: _TractorWheelPainter(color: colors.primary),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _TractorWheelPainter extends CustomPainter {
  const _TractorWheelPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.42;

    final rimPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4;

    final spokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, rimPaint);
    canvas.drawCircle(center, radius * 0.28, rimPaint);

    for (var i = 0; i < 6; i++) {
      final angle = (math.pi * 2 / 6) * i;
      final start = Offset(
        center.dx + math.cos(angle) * radius * 0.28,
        center.dy + math.sin(angle) * radius * 0.28,
      );
      final end = Offset(
        center.dx + math.cos(angle) * radius,
        center.dy + math.sin(angle) * radius,
      );
      canvas.drawLine(start, end, spokePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _TractorWheelPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
