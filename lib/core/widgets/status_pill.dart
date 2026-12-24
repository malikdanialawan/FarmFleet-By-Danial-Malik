import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:flutter/material.dart';

enum StatusPillVariant {
  success,
  warning,
  info,
  neutral,
  ochre,
}

class StatusPill extends StatelessWidget {
  const StatusPill({
    required this.label,
    this.variant = StatusPillVariant.neutral,
    this.icon,
    this.showDot = true,
    super.key,
  });

  final String label;
  final StatusPillVariant variant;
  final IconData? icon;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;

    final (Color bg, Color border, Color fg) = switch (variant) {
      StatusPillVariant.success => (
          colors.successContainer,
          colors.successBorder,
          colors.success,
        ),
      StatusPillVariant.warning => (
          colors.warningContainer,
          colors.warningBorder,
          colors.warning,
        ),
      StatusPillVariant.info => (
          colors.infoContainer,
          colors.infoBorder,
          colors.info,
        ),
      StatusPillVariant.neutral => (
          colors.surfaceSubtle,
          colors.border,
          colors.textMuted,
        ),
      StatusPillVariant.ochre => (
          colors.accentContainer,
          colors.accentBorder,
          colors.onAccentContainer,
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
          horizontal: spacing.md,
          vertical: spacing.xs + 1,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (icon != null) ...<Widget>[
              Icon(icon, size: sizes.iconSm, color: fg),
              SizedBox(width: spacing.xs),
            ] else if (showDot) ...<Widget>[
              DecoratedBox(
                decoration: BoxDecoration(
                  color: fg,
                  shape: BoxShape.circle,
                ),
                child: const SizedBox(width: 7, height: 7),
              ),
              SizedBox(width: spacing.xs + 2),
            ],
            Text(
              label,
              style: textStyles.labelMedium?.copyWith(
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
