import 'package:farmfleet/core/config/cities.dart';
import 'package:farmfleet/core/l10n/locale_provider.dart';
import 'package:farmfleet/core/utils/app_formatters.dart';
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
    final distanceLabel = distanceKm != null
        ? '$cityLabel · ${l10n.distanceKmAway(distanceKm!.toStringAsFixed(1))}'
        : cityLabel;

    return MachineCard(
      heroTag: 'equip-photo-${equipment.id}',
      title: equipment.title,
      subtitle: categoryLabel,
      priceText: '${AppFormatters.formatPkr(equipment.ratePerDay)} ${l10n.perDay}',
      imageUrl: equipment.photos.isNotEmpty ? equipment.photos.first : null,
      featuredLabel: equipment.isFeatured ? l10n.badgeFeatured : null,
      operatorLabel:
          equipment.operatorAvailable ? l10n.operatorIncludedNote : null,
      distanceLabel: distanceLabel,
      ownerName:
          equipment.ownerName.trim().isNotEmpty ? equipment.ownerName.trim() : null,
      ratingText: ownerRatingLabel,
      statusWidget: !equipment.isAvailable
          ? StatusPill(
              label: l10n.statusPaused,
              variant: StatusPillVariant.neutral,
            )
          : null,
      onTap: onTap,
    );
  }
}
