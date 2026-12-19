import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/widgets/app_card.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

class SkeletonBox extends StatelessWidget {
  const SkeletonBox({
    required this.height,
    this.width,
    this.isCircle = false,
    this.color,
    super.key,
  });

  final double height;
  final double? width;
  final bool isCircle;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final sizes = context.sizes;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: color ?? colors.skeletonBase,
        shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: isCircle ? null : sizes.cardBorderRadius,
      ),
      child: SizedBox(
        width: width,
        height: height,
      ),
    );
  }
}

/// Flat pulse skeleton loader for paginated list cards (no gradients).
class SkeletonLoader extends StatefulWidget {
  const SkeletonLoader({
    this.itemCount = 2,
    this.animate = true,
    super.key,
  });

  final int itemCount;
  final bool animate;

  @override
  State<SkeletonLoader> createState() => _SkeletonLoaderState();
}

class _SkeletonLoaderState extends State<SkeletonLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    if (widget.animate) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant SkeletonLoader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animate != oldWidget.animate) {
      if (widget.animate) {
        _controller.repeat(reverse: true);
      } else {
        _controller.stop();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final l10n = AppLocalizations.of(context);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    return Semantics(
      label: l10n.loading,
      excludeSemantics: true,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final fill = (!widget.animate || disableAnimations)
              ? colors.skeletonBase
              : Color.lerp(
                  colors.skeletonBase,
                  colors.skeletonHighlight,
                  _controller.value,
                )!;

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: List<Widget>.generate(widget.itemCount, (index) {
              return Padding(
                padding: EdgeInsetsDirectional.only(
                  bottom: index < widget.itemCount - 1
                      ? spacing.md
                      : spacing.zero,
                ),
                child: AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      SkeletonBox(
                        height: spacing.xxl * 3,
                        width: double.infinity,
                        color: fill,
                      ),
                      SizedBox(height: spacing.md),
                      Row(
                        children: <Widget>[
                          SkeletonBox(
                            height: sizes.avatarSm,
                            width: sizes.avatarSm,
                            isCircle: true,
                            color: fill,
                          ),
                          SizedBox(width: spacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                FractionallySizedBox(
                                  widthFactor: 0.72,
                                  child: SkeletonBox(
                                    height: spacing.lg,
                                    color: fill,
                                  ),
                                ),
                                SizedBox(height: spacing.sm),
                                FractionallySizedBox(
                                  widthFactor: 0.45,
                                  child: SkeletonBox(
                                    height: spacing.md,
                                    color: fill,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: spacing.md),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          SkeletonBox(
                            height: spacing.xl,
                            width: spacing.xxl * 2.5,
                            color: fill,
                          ),
                          SkeletonBox(
                            height: spacing.xl,
                            width: spacing.xxl * 2.2,
                            color: fill,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
          );
        },
      ),
    );
  }
}
