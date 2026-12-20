import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/widgets/app_card.dart';
import 'package:flutter/material.dart';

/// List row with 44dp rounded green-tint icon box + title + subtitle + chevron.
class ActionTile extends StatelessWidget {
  const ActionTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.iconBackgroundColor,
    this.iconColor,
    this.showChevron = true,
    this.wrapInCard = true,
    super.key,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? iconBackgroundColor;
  final Color? iconColor;
  final bool showChevron;
  final bool wrapInCard;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;

    final row = Row(
      children: <Widget>[
        DecoratedBox(
          decoration: BoxDecoration(
            color: iconBackgroundColor ?? colors.primaryContainer,
            borderRadius: BorderRadius.circular(sizes.buttonRadius),
          ),
          child: SizedBox(
            width: sizes.actionIconBox,
            height: sizes.actionIconBox,
            child: Align(
              alignment: AlignmentDirectional.center,
              child: Icon(
                icon,
                size: sizes.iconLg,
                color: iconColor ?? colors.onPrimaryContainer,
              ),
            ),
          ),
        ),
        SizedBox(width: spacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textStyles.titleSmall,
              ),
              if (subtitle != null && subtitle!.isNotEmpty) ...<Widget>[
                SizedBox(height: spacing.xs / 2),
                Text(
                  subtitle!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textStyles.bodySmall,
                ),
              ],
            ],
          ),
        ),
        if (trailing != null) ...<Widget>[
          SizedBox(width: spacing.sm),
          trailing!,
        ],
        if (showChevron) ...<Widget>[
          SizedBox(width: spacing.xs),
          Icon(
            Icons.chevron_right_rounded,
            size: sizes.iconLg,
            color: colors.textMuted,
          ),
        ],
      ],
    );

    if (!wrapInCard) {
      return InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: sizes.minTapTarget),
          child: Padding(
            padding: EdgeInsetsDirectional.symmetric(
              horizontal: spacing.lg,
              vertical: spacing.md,
            ),
            child: row,
          ),
        ),
      );
    }

    return AppCard(
      onTap: onTap,
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: spacing.md,
        vertical: spacing.md,
      ),
      child: row,
    );
  }
}
