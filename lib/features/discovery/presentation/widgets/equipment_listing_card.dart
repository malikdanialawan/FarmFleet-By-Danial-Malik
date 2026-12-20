import 'package:cached_network_image/cached_network_image.dart';
import 'package:farmfleet/core/config/cities.dart';
import 'package:farmfleet/core/l10n/locale_provider.dart';
import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/widgets/widgets.dart';
import 'package:farmfleet/features/listings/domain/equipment.dart';
import 'package:farmfleet/features/listings/domain/equipment_category_helper.dart';
import 'package:farmfleet/features/settings/domain/config_models.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class EquipmentListingCard extends ConsumerWidget {
  const EquipmentListingCard({
    required this.equipment,
    required this.onTap,
    this.categories,
    this.distanceKm,
    this.ownerRatingLabel,
    super.key,
  });

  final Equipment equipment;
  final VoidCallback onTap;
  final List<CategoryConfigItem>? categories;
  final double? distanceKm;
  final String? ownerRatingLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;
    final l10n = AppLocalizations.of(context);
    final locale = ref.watch(localeProvider);

    final cityLabel =
        findSupportedCity(equipment.city)?.localizedName(locale) ??
        equipment.city;
    final categoryLabel = EquipmentCategoryHelper.localizedLabel(
      equipment.category,
      locale: locale,
      l10n: l10n,
      categories: categories,
    );
    final categoryIcon = EquipmentCategoryHelper.iconForCategory(
      equipment.category,
    );

    return AppCard(
      padding: EdgeInsetsDirectional.zero,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          AspectRatio(
            aspectRatio: 16 / 9,
            child: ColoredBox(
              color: colors.surfaceSubtle,
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  if (equipment.photos.isNotEmpty)
                    CachedNetworkImage(
                      imageUrl: equipment.photos.first,
                      fit: BoxFit.cover,
                      placeholder: (context, _) => ColoredBox(
                        color: colors.skeletonBase,
                      ),
                      errorWidget: (context, _, _) => Icon(
                        categoryIcon,
                        size: sizes.iconXl,
                        color: colors.textMuted,
                      ),
                    )
                  else
                    Icon(
                      categoryIcon,
                      size: sizes.iconXl,
                      color: colors.textMuted,
                    ),
                  PositionedDirectional(
                    top: spacing.sm,
                    start: spacing.sm,
                    child: Wrap(
                      spacing: spacing.xs,
                      runSpacing: spacing.xs,
                      children: <Widget>[
                        if (equipment.isFeatured)
                          const BadgePill(type: BadgePillType.featured),
                        StatusPill(
                          label: equipment.isAvailable
                              ? l10n.availableLabel
                              : l10n.statusPaused,
                          variant: equipment.isAvailable
                              ? StatusPillVariant.success
                              : StatusPillVariant.neutral,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsetsDirectional.all(spacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Icon(
                      categoryIcon,
                      size: sizes.iconSm,
                      color: colors.primary,
                    ),
                    SizedBox(width: spacing.xs),
                    Expanded(
                      child: Text(
                        categoryLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textStyles.bodySmall?.copyWith(
                          color: colors.textMuted,
                        ),
                      ),
                    ),
                    if (ownerRatingLabel != null &&
                        ownerRatingLabel!.isNotEmpty) ...<Widget>[
                      Icon(
                        Icons.star_rounded,
                        size: sizes.iconSm,
                        color: colors.accent,
                      ),
                      SizedBox(width: spacing.xs),
                      Text(
                        ownerRatingLabel!,
                        style: textStyles.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
                SizedBox(height: spacing.xs),
                Text(
                  equipment.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textStyles.titleMedium,
                ),
                SizedBox(height: spacing.sm),
                Row(
                  children: <Widget>[
                    Icon(
                      Icons.location_on_outlined,
                      size: sizes.iconSm,
                      color: colors.textMuted,
                    ),
                    SizedBox(width: spacing.xs),
                    Expanded(
                      child: Text(
                        distanceKm != null
                            ? '$cityLabel · ${l10n.distanceKmAway(distanceKm!.toStringAsFixed(1))}'
                            : cityLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textStyles.bodyMedium?.copyWith(
                          color: colors.textMuted,
                        ),
                      ),
                    ),
                    SizedBox(width: spacing.sm),
                    PriceText(
                      amount: equipment.ratePerDay,
                      unitLabel: l10n.perDay,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
