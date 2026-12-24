import 'dart:async';

import 'package:flutter/material.dart';

/// Shared entrance wrapper: fade + 12px slide up, 250ms, 40ms stagger,
/// first load only. Respects system reduced-motion accessibility setting.
class EntranceMotion extends StatefulWidget {
  const EntranceMotion({
    required this.child,
    this.index = 0,
    super.key,
  });

  final Widget child;
  final int index;

  @override
  State<EntranceMotion> createState() => _EntranceMotionState();
}

class _EntranceMotionState extends State<EntranceMotion>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _offset;
  Timer? _delayTimer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    final curve = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    _opacity = Tween<double>(begin: 0.0, end: 1.0).animate(curve);
    _offset = Tween<Offset>(
      begin: const Offset(0, 12),
      end: Offset.zero,
    ).animate(curve);

    final staggerMs = (widget.index.clamp(0, 10)) * 40;
    if (staggerMs == 0) {
      _controller.forward();
    } else {
      _delayTimer = Timer(Duration(milliseconds: staggerMs), () {
        if (mounted) {
          _controller.forward();
        }
      });
    }
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return widget.child;
    }
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Opacity(
          opacity: _opacity.value,
          child: Transform.translate(
            offset: _offset.value,
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}
