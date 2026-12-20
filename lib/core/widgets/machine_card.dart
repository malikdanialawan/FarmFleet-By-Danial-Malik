import 'package:cached_network_image/cached_network_image.dart';
import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:flutter/material.dart';

/// Photo-first 16:10 machine card with ochre price chip, featured ribbon,
/// operator/distance chips, and owner rating row. Supports a compact horizontal
/// variant for My machines / recently viewed.
class MachineCard extends StatelessWidget {
  const MachineCard({
    required this.title,
    required this.priceText,
    required this.onTap,
    this.imageUrl,
    this.subtitle,
    this.featuredLabel,
    this.operatorLabel,
    this.distanceLabel,
    this.ownerName,
    this.ratingText,
    this.statusWidget,
    this.trailingAction,
    this.compact = false,
    this.heroTag,
    super.key,
  });

  final String title;
  final String priceText;
  final VoidCallback onTap;
  final String? imageUrl;
  final String? subtitle;
  final String? featuredLabel;
  final String? operatorLabel;
  final String? distanceLabel;
  final String? ownerName;
  final String? ratingText;
  final Widget? statusWidget;
  final Widget? trailingAction;
  final bool compact;
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;

    final shape = RoundedRectangleBorder(
      borderRadius: sizes.cardBorderRadius,
      side: BorderSide(
        color: featuredLabel != null ? colors.accentBorder : colors.border,
        width: sizes.borderWidth,
      ),
    );

    if (compact) {
      return Material(
        color: colors.surface,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          customBorder: shape,
          child: Row(
            children: <Widget>[
              SizedBox(
                width: 108,
                height: 100,
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    _MachinePhoto(imageUrl: imageUrl),
                    if (featuredLabel != null)
                      PositionedDirectional(
                        top: spacing.xs,
                        start: spacing.xs,
                        child: _FeaturedRibbon(label: featuredLabel!),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsetsDirectional.all(spacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textStyles.titleSmall,
                            ),
                          ),
                          if (statusWidget != null) ...<Widget>[
                            SizedBox(width: spacing.xs),
                            statusWidget!,
                          ],
                        ],
                      ),
                      if (subtitle != null && subtitle!.isNotEmpty) ...<Widget>[
                        SizedBox(height: spacing.xs / 2),
                        Text(
                          subtitle!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textStyles.labelMedium?.copyWith(
                            color: colors.textMuted,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                      SizedBox(height: spacing.sm),
                      Row(
                        children: <Widget>[
                          DecoratedBox(
                            decoration: BoxDecoration(
                              color: colors.accentContainer,
                              borderRadius: sizes.pillBorderRadius,
                            ),
                            child: Padding(
                              padding: EdgeInsetsDirectional.symmetric(
                                horizontal: spacing.sm,
                                vertical: spacing.xs / 2,
                              ),
                              child: Text(
                                priceText,
                                style: textStyles.labelMedium?.copyWith(
                                  color: colors.onAccentContainer,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                          const Spacer(),
                          if (ratingText != null) ...<Widget>[
                            Icon(
                              Icons.star_rounded,
                              size: sizes.iconSm,
                              color: colors.accent,
                            ),
                            SizedBox(width: spacing.xs / 2),
                            Text(
                              ratingText!,
                              style: textStyles.labelMedium?.copyWith(
                                color: colors.textPrimary,
                              ),
                            ),
                          ],
                          if (trailingAction != null) trailingAction!,
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Material(
      color: colors.surface,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        customBorder: shape,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            AspectRatio(
              aspectRatio: 16 / 10,
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  heroTag != null
                      ? Hero(
                          tag: heroTag!,
                          child: _MachinePhoto(imageUrl: imageUrl),
                        )
                      : _MachinePhoto(imageUrl: imageUrl),
                  if (featuredLabel != null)
                    PositionedDirectional(
                      top: spacing.md,
                      start: spacing.md,
                      child: _FeaturedRibbon(label: featuredLabel!),
                    ),
                  if (statusWidget != null)
                    PositionedDirectional(
                      top: spacing.md,
                      end: spacing.md,
                      child: statusWidget!,
                    ),
                  PositionedDirectional(
                    bottom: spacing.md,
                    start: spacing.md,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors.photoScrim,
                        borderRadius: sizes.pillBorderRadius,
                      ),
                      child: Padding(
                        padding: EdgeInsetsDirectional.all(spacing.xs / 2),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: colors.accent,
                            borderRadius: sizes.pillBorderRadius,
                          ),
                          child: Padding(
                            padding: EdgeInsetsDirectional.symmetric(
                              horizontal: spacing.md,
                              vertical: spacing.xs,
                            ),
                            child: Text(
                              priceText,
                              style: textStyles.labelLarge?.copyWith(
                                color: colors.onAccent,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsetsDirectional.all(spacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: textStyles.titleMedium,
                        ),
                      ),
                      if (trailingAction != null) ...<Widget>[
                        SizedBox(width: spacing.xs),
                        trailingAction!,
                      ],
                    ],
                  ),
                  if (subtitle != null && subtitle!.isNotEmpty) ...<Widget>[
                    SizedBox(height: spacing.xs),
                    Text(
                      subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textStyles.bodySmall,
                    ),
                  ],
                  if (operatorLabel != null || distanceLabel != null) ...<Widget>[
                    SizedBox(height: spacing.sm),
                    Wrap(
                      spacing: spacing.sm,
                      runSpacing: spacing.xs,
                      children: <Widget>[
                        if (operatorLabel != null)
                          _MetaChip(
                            icon: Icons.person_outline_rounded,
                            label: operatorLabel!,
                          ),
                        if (distanceLabel != null)
                          _MetaChip(
                            icon: Icons.location_on_outlined,
                            label: distanceLabel!,
                          ),
                      ],
                    ),
                  ],
                  if (ownerName != null || ratingText != null) ...<Widget>[
                    SizedBox(height: spacing.md),
                    Divider(
                      height: sizes.borderWidth,
                      color: colors.borderSubtle,
                    ),
                    SizedBox(height: spacing.sm),
                    Row(
                      children: <Widget>[
                        if (ownerName != null)
                          Expanded(
                            child: Text(
                              ownerName!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textStyles.labelMedium?.copyWith(
                                color: colors.textMuted,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        if (ratingText != null) ...<Widget>[
                          Icon(
                            Icons.star_rounded,
                            size: sizes.iconSm,
                            color: colors.accent,
                          ),
                          SizedBox(width: spacing.xs),
                          Text(
                            ratingText!,
                            style: textStyles.labelMedium?.copyWith(
                              color: colors.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MachinePhoto extends StatelessWidget {
  const _MachinePhoto({required this.imageUrl});

  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final sizes = context.sizes;

    if (imageUrl == null || imageUrl!.trim().isEmpty) {
      return ColoredBox(
        color: colors.surfaceSubtle,
        child: Align(
          alignment: AlignmentDirectional.center,
          child: Icon(
            Icons.agriculture_rounded,
            size: sizes.iconXl,
            color: colors.textMuted,
          ),
        ),
      );
    }

    return CachedNetworkImage(
      imageUrl: imageUrl!,
      fit: BoxFit.cover,
      placeholder: (context, _) => ColoredBox(color: colors.skeletonBase),
      errorWidget: (context, _, _) => ColoredBox(
        color: colors.surfaceSubtle,
        child: Align(
          alignment: AlignmentDirectional.center,
          child: Icon(
            Icons.agriculture_rounded,
            size: sizes.iconXl,
            color: colors.textMuted,
          ),
        ),
      ),
    );
  }
}

class _FeaturedRibbon extends StatelessWidget {
  const _FeaturedRibbon({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.brandGreen,
        borderRadius: sizes.pillBorderRadius,
        border: Border.all(color: colors.accent, width: sizes.borderWidth),
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.symmetric(
          horizontal: spacing.sm + spacing.xs / 2,
          vertical: spacing.xs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.star_rounded,
              size: sizes.iconSm,
              color: colors.accent,
            ),
            SizedBox(width: spacing.xs),
            Text(
              label,
              style: textStyles.labelSmall?.copyWith(
                color: colors.onBrandGreen,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceSubtle,
        borderRadius: sizes.pillBorderRadius,
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.symmetric(
          horizontal: spacing.sm + spacing.xs / 2,
          vertical: spacing.xs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: sizes.iconSm, color: colors.textMuted),
            SizedBox(width: spacing.xs),
            Text(
              label,
              style: textStyles.labelSmall?.copyWith(
                color: colors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
