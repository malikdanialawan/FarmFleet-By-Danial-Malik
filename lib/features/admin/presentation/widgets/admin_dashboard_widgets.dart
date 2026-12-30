import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/widgets/widgets.dart';
import 'package:flutter/material.dart';

/// Compact Bento finance card for primary admin revenue/GMV metrics.
class AdminBentoFinanceCard extends StatelessWidget {
  const AdminBentoFinanceCard({
    required this.label,
    required this.value,
    required this.icon,
    this.tone = AccentEdgeTone.featured,
    this.darkContrast = false,
    this.onTap,
    super.key,
  });

  final String label;
  final String value;
  final IconData icon;
  final AccentEdgeTone tone;
  final bool darkContrast;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;

    final (Color badgeBg, Color badgeFg) = darkContrast
        ? (colors.accent.withValues(alpha: 0.2), colors.accent)
        : switch (tone) {
            AccentEdgeTone.featured => (
                colors.accentContainer,
                colors.onAccentContainer,
              ),
            AccentEdgeTone.normal => (
                colors.successContainer,
                colors.success,
              ),
            AccentEdgeTone.alert => (
                colors.warningContainer,
                colors.warning,
              ),
            AccentEdgeTone.info => (
                colors.infoContainer,
                colors.info,
              ),
            AccentEdgeTone.neutral => (
                colors.surfaceSubtle,
                colors.textMuted,
              ),
          };

    final bgColor = darkContrast ? context.capsuleDarkBg : colors.surface;
    final valueColor = darkContrast ? context.onCapsuleDark : colors.textPrimary;
    final labelColor = darkContrast
        ? context.onCapsuleDark.withValues(alpha: 0.72)
        : colors.textMuted;

    return AppCard(
      onTap: onTap,
      backgroundColor: bgColor,
      borderColor: darkContrast ? context.capsuleDarkBg : colors.borderSubtle,
      padding: EdgeInsetsDirectional.all(spacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              DecoratedBox(
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: SizedBox(
                  width: 34,
                  height: 34,
                  child: Center(
                    child: Icon(icon, size: sizes.iconSm + 2, color: badgeFg),
                  ),
                ),
              ),
              const Spacer(),
              if (onTap != null)
                Icon(
                  Icons.arrow_outward_rounded,
                  size: sizes.iconSm,
                  color: labelColor,
                ),
            ],
          ),
          SizedBox(height: spacing.md),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              value,
              maxLines: 1,
              style: textStyles.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: valueColor,
              ),
            ),
          ),
          SizedBox(height: spacing.xs / 2),
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: textStyles.labelSmall?.copyWith(
              color: labelColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

/// Tight KPI stat tile with fixed compact padding and zero dead vertical space.
class AdminCompactStatTile extends StatelessWidget {
  const AdminCompactStatTile({
    required this.label,
    required this.value,
    required this.icon,
    this.accentColor,
    this.onTap,
    super.key,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color? accentColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;
    final indicatorColor = accentColor ?? colors.primary;

    final parsed = int.tryParse(value.replaceAll(',', '').trim());
    final valueStyle = textStyles.headlineSmall?.copyWith(
      fontWeight: FontWeight.w800,
      color: colors.textPrimary,
    );

    return AppCard(
      onTap: onTap,
      backgroundColor: colors.surface,
      borderColor: colors.borderSubtle,
      padding: EdgeInsetsDirectional.all(spacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(sizes.radius * 0.5),
                ),
                child: SizedBox(
                  width: sizes.iconLg + spacing.xs,
                  height: sizes.iconLg + spacing.xs,
                  child: Center(
                    child: Icon(
                      icon,
                      size: sizes.iconSm,
                      color: indicatorColor,
                    ),
                  ),
                ),
              ),
              const Spacer(),
            ],
          ),
          SizedBox(height: spacing.sm),
          if (parsed != null && parsed >= 0)
            CountUpNumber(
              target: parsed,
              builder: (context, animatedVal) => Text(
                '$animatedVal',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: valueStyle,
              ),
            )
          else
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: valueStyle,
            ),
          SizedBox(height: spacing.xs / 2),
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: textStyles.labelSmall?.copyWith(
              color: colors.textMuted,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

/// Prominent action-required banner for pending admin items (e.g. payment requests).
class AdminActionBanner extends StatelessWidget {
  const AdminActionBanner({
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.countText,
    required this.onTap,
    super.key,
  });

  final String title;
  final String subtitle;
  final String actionLabel;
  final String countText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;

    return AccentEdge(
      tone: AccentEdgeTone.alert,
      backgroundColor: colors.warningContainer,
      borderColor: colors.warningBorder,
      onTap: onTap,
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: spacing.md,
        vertical: spacing.md,
      ),
      child: Row(
        children: <Widget>[
          DecoratedBox(
            decoration: BoxDecoration(
              color: colors.warning.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: SizedBox(
              width: sizes.avatarSm,
              height: sizes.avatarSm,
              child: Center(
                child: Icon(
                  Icons.pending_actions_rounded,
                  size: sizes.iconMd,
                  color: colors.warning,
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
                Row(
                  children: <Widget>[
                    Flexible(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textStyles.labelLarge?.copyWith(
                          color: colors.warning,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    SizedBox(width: spacing.xs),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors.warning,
                        borderRadius: sizes.pillBorderRadius,
                      ),
                      child: Padding(
                        padding: EdgeInsetsDirectional.symmetric(
                          horizontal: spacing.sm,
                          vertical: 2,
                        ),
                        child: Text(
                          countText,
                          style: textStyles.labelSmall?.copyWith(
                            color: colors.onWarning,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: spacing.xs / 2),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textStyles.bodySmall?.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: spacing.sm),
          DecoratedBox(
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: sizes.pillBorderRadius,
              border: Border.all(
                color: colors.warningBorder,
                width: sizes.borderWidth,
              ),
            ),
            child: Padding(
              padding: EdgeInsetsDirectional.symmetric(
                horizontal: spacing.md,
                vertical: spacing.xs + 2,
              ),
              child: Text(
                actionLabel,
                style: textStyles.labelMedium?.copyWith(
                  color: colors.warning,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Compact 2-column grid action tile for admin management tools.
class AdminQuickActionTile extends StatelessWidget {
  const AdminQuickActionTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.badgeText,
    this.highlight = false,
    super.key,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final String? badgeText;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;

    final iconBg = highlight ? colors.warningContainer : colors.primaryContainer;
    final iconFg = highlight ? colors.warning : colors.onPrimaryContainer;

    return AppCard(
      onTap: onTap,
      backgroundColor: highlight ? colors.warningContainer : colors.surface,
      borderColor: highlight ? colors.warningBorder : colors.borderSubtle,
      padding: EdgeInsetsDirectional.all(spacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              DecoratedBox(
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(sizes.radius * 0.6),
                ),
                child: SizedBox(
                  width: sizes.avatarSm,
                  height: sizes.avatarSm,
                  child: Center(
                    child: Icon(icon, size: sizes.iconMd, color: iconFg),
                  ),
                ),
              ),
              const Spacer(),
              if (badgeText != null && badgeText!.isNotEmpty)
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.warning,
                    borderRadius: sizes.pillBorderRadius,
                  ),
                  child: Padding(
                    padding: EdgeInsetsDirectional.symmetric(
                      horizontal: spacing.sm,
                      vertical: 2,
                    ),
                    child: Text(
                      badgeText!,
                      style: textStyles.labelSmall?.copyWith(
                        color: colors.onWarning,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                )
              else
                Icon(
                  Icons.chevron_right_rounded,
                  size: sizes.iconSm,
                  color: colors.textMuted,
                ),
            ],
          ),
          SizedBox(height: spacing.md),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: textStyles.titleSmall?.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// Compact Bento skeleton matching the admin overview layout.
class AdminOverviewSkeleton extends StatelessWidget {
  const AdminOverviewSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            const Expanded(child: SkeletonBox(height: 92)),
            SizedBox(width: spacing.sm),
            const Expanded(child: SkeletonBox(height: 92)),
          ],
        ),
        SizedBox(height: spacing.sm),
        Row(
          children: <Widget>[
            const Expanded(child: SkeletonBox(height: 84)),
            SizedBox(width: spacing.sm),
            const Expanded(child: SkeletonBox(height: 84)),
            SizedBox(width: spacing.sm),
            const Expanded(child: SkeletonBox(height: 84)),
          ],
        ),
      ],
    );
  }
}
