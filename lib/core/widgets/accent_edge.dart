import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

enum AccentEdgeTone {
  featured,
  normal,
  alert,
  info,
  neutral,
}

/// Wraps a card with a 4px colored leading edge (RTL-safe).
/// Ochre = featured, green = normal, rust = alert.
class AccentEdge extends StatelessWidget {
  const AccentEdge({
    required this.child,
    this.tone = AccentEdgeTone.normal,
    this.color,
    this.backgroundColor,
    this.borderColor,
    this.padding,
    this.onTap,
    super.key,
  });

  final Widget child;
  final AccentEdgeTone tone;
  final Color? color;
  final Color? backgroundColor;
  final Color? borderColor;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final sizes = context.sizes;
    final spacing = context.spacing;

    final edgeColor = color ??
        switch (tone) {
          AccentEdgeTone.featured => colors.accent,
          AccentEdgeTone.normal => colors.success,
          AccentEdgeTone.alert => colors.warning,
          AccentEdgeTone.info => colors.info,
          AccentEdgeTone.neutral => colors.border,
        };

    final effectivePadding = padding ?? EdgeInsetsDirectional.all(spacing.lg);

    final body = IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SizedBox(
            width: sizes.accentEdgeWidth,
            child: ColoredBox(color: edgeColor),
          ),
          Expanded(
            child: Padding(
              padding: effectivePadding,
              child: child,
            ),
          ),
        ],
      ),
    );

    final shape = RoundedRectangleBorder(
      borderRadius: sizes.cardBorderRadius,
      side: BorderSide(
        color: borderColor ?? colors.borderSubtle,
        width: sizes.borderWidth,
      ),
    );

    return Material(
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
                child: body,
              ),
            )
          : body,
    );
  }
}
