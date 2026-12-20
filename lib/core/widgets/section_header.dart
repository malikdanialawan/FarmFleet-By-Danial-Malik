import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/widgets/app_button.dart';
import 'package:flutter/material.dart';

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                title,
                style: textStyles.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: spacing.xs),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.accent,
                  borderRadius: sizes.pillBorderRadius,
                ),
                child: SizedBox(
                  width: sizes.underlineWidth,
                  height: sizes.underlineHeight,
                ),
              ),
              if (subtitle != null && subtitle!.isNotEmpty) ...<Widget>[
                SizedBox(height: spacing.xs),
                Text(subtitle!, style: textStyles.bodySmall),
              ],
            ],
          ),
        ),
        if (actionLabel != null && onAction != null) ...<Widget>[
          SizedBox(width: spacing.sm),
          AppButton.text(
            label: actionLabel!,
            onPressed: onAction,
          ),
        ],
      ],
    );
  }
}
