import 'package:cached_network_image/cached_network_image.dart';
import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/widgets/badge_pill.dart';
import 'package:flutter/material.dart';

/// 16:9 photo-backed featured equipment card with gradient overlay, white title,
/// ochre price, and Featured pill.
class FeaturedEquipmentCard extends StatelessWidget {
  const FeaturedEquipmentCard({
    required this.title,
    required this.priceText,
    required this.featuredLabel,
    required this.onTap,
    this.imageUrl,
    this.width = 272,
    super.key,
  });

  final String title;
  final String priceText;
  final String featuredLabel;
  final VoidCallback onTap;
  final String? imageUrl;
  final double width;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;

    final shape = RoundedRectangleBorder(
      borderRadius: sizes.cardBorderRadius,
      side: BorderSide(color: colors.border, width: sizes.borderWidth),
    );

    return SizedBox(
      width: width,
      child: Material(
        color: colors.brandGreen,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          customBorder: shape,
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                if (imageUrl != null && imageUrl!.trim().isNotEmpty)
                  CachedNetworkImage(
                    imageUrl: imageUrl!,
                    fit: BoxFit.cover,
                    placeholder: (context, _) =>
                        ColoredBox(color: colors.skeletonBase),
                    errorWidget: (context, _, _) => ColoredBox(
                      color: colors.brandGreen,
                      child: Icon(
                        Icons.agriculture_rounded,
                        size: sizes.iconXl,
                        color: colors.onBrandGreen.withValues(alpha: 0.5),
                      ),
                    ),
                  )
                else
                  ColoredBox(
                    color: colors.brandGreen,
                    child: Icon(
                      Icons.agriculture_rounded,
                      size: sizes.iconXl,
                      color: colors.onBrandGreen.withValues(alpha: 0.5),
                    ),
                  ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: AlignmentDirectional.topCenter,
                      end: AlignmentDirectional.bottomCenter,
                      colors: <Color>[
                        colors.brandGreen.withValues(alpha: 0.25),
                        colors.heroGradientEnd.withValues(alpha: 0.88),
                      ],
                    ),
                  ),
                ),
                PositionedDirectional(
                  top: spacing.sm,
                  start: spacing.sm,
                  child: const BadgePill(type: BadgePillType.featured),
                ),
                PositionedDirectional(
                  start: spacing.md,
                  end: spacing.md,
                  bottom: spacing.md,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textStyles.titleMedium?.copyWith(
                          color: colors.onBrandGreen,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        priceText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textStyles.labelLarge?.copyWith(
                          color: colors.accent,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
