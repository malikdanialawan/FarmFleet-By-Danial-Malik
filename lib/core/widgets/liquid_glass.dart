import 'dart:ui';

import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Subtle iOS-inspired frosted liquid-glass surface using [BackdropFilter].
class LiquidGlass extends StatelessWidget {
  const LiquidGlass({
    required this.child,
    this.borderRadius,
    this.blurSigma = 14.0,
    this.tintOpacity = 0.72,
    this.borderOpacity = 0.35,
    this.tintColor,
    this.padding,
    super.key,
  });

  final Widget child;
  final BorderRadius? borderRadius;
  final double blurSigma;
  final double tintOpacity;
  final double borderOpacity;
  final Color? tintColor;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final sizes = context.sizes;
    final radius = borderRadius ?? BorderRadius.circular(sizes.radius);
    final baseTint = tintColor ?? colors.surface;

    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: baseTint.withValues(alpha: tintOpacity),
            borderRadius: radius,
            border: Border.all(
              color: colors.heroText.withValues(alpha: borderOpacity),
              width: sizes.borderWidth,
            ),
            gradient: LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: <Color>[
                baseTint.withValues(alpha: (tintOpacity + 0.1).clamp(0.0, 1.0)),
                baseTint.withValues(alpha: tintOpacity),
              ],
            ),
          ),
          child: padding != null
              ? Padding(padding: padding!, child: child)
              : child,
        ),
      ),
    );
  }
}

/// Spring-like iOS tap-scale gesture wrapper with optional haptic feedback.
class TapScale extends StatefulWidget {
  const TapScale({
    required this.child,
    this.onTap,
    this.pressedScale = 0.96,
    this.haptic = true,
    super.key,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;
  final bool haptic;

  @override
  State<TapScale> createState() => _TapScaleState();
}

class _TapScaleState extends State<TapScale> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: widget.onTap == null ? null : (_) => _setPressed(true),
      onTapUp: widget.onTap == null
          ? null
          : (_) {
              _setPressed(false);
              if (widget.haptic) {
                HapticFeedback.selectionClick();
              }
              widget.onTap?.call();
            },
      onTapCancel: widget.onTap == null ? null : () => _setPressed(false),
      child: AnimatedScale(
        scale: _pressed ? widget.pressedScale : 1.0,
        duration: disableAnimations
            ? Duration.zero
            : const Duration(milliseconds: 140),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}
