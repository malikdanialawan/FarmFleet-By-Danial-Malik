import 'package:flutter/material.dart';

/// Animates an integer value from 0 to [target] over 600ms using
/// [TweenAnimationBuilder], skipping animation when [MediaQuery.disableAnimations]
/// is enabled.
class CountUpNumber extends StatelessWidget {
  const CountUpNumber({
    required this.target,
    required this.builder,
    this.duration = const Duration(milliseconds: 600),
    super.key,
  });

  final int target;
  final Widget Function(BuildContext context, int value) builder;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    if (disableAnimations) {
      return builder(context, target);
    }

    return TweenAnimationBuilder<int>(
      tween: IntTween(begin: 0, end: target),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (context, value, _) => builder(context, value),
    );
  }
}
