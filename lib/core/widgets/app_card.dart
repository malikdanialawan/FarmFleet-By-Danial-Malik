import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppCard extends StatelessWidget {
  const AppCard({
    required this.child,
    this.padding,
    this.onTap,
    this.backgroundColor,
    this.borderColor,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;

    final effectivePadding = padding ?? EdgeInsetsDirectional.all(spacing.lg);
    final shape = RoundedRectangleBorder(
      borderRadius: sizes.cardBorderRadius,
      side: BorderSide(
        color: borderColor ?? colors.borderSubtle,
        width: sizes.borderWidth,
      ),
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: sizes.cardBorderRadius,
        boxShadow: context.cardShadow,
      ),
      child: Material(
        color: backgroundColor ?? colors.surface,
        elevation: 0,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: onTap != null
            ? InkWell(
                onTap: () {
                  HapticFeedback.lightImpact();
                  onTap!();
                },
                customBorder: shape,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: sizes.minTapTarget),
                  child: Padding(
                    padding: effectivePadding,
                    child: child,
                  ),
                ),
              )
            : Padding(
                padding: effectivePadding,
                child: child,
              ),
      ),
    );
  }
}
