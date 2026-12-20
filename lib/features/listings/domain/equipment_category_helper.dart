import 'package:farmfleet/features/settings/domain/config_models.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

abstract final class EquipmentCategoryHelper {
  static const List<String> fallbackIds = <String>[
    'tractor',
    'harvester',
    'trolley',
    'rotavator',
    'thresher',
    'sprayer',
    'seed_drill',
    'cultivator',
    'plough',
    'baler',
    'laser_leveler',
    'trailer',
    'other',
  ];

  static List<CategoryConfigItem> fallbackCategories(AppLocalizations l10n) {
    return <CategoryConfigItem>[
      CategoryConfigItem(
        id: 'tractor',
        nameEn: l10n.catTractorEn,
        nameUr: l10n.catTractorUr,
      ),
      CategoryConfigItem(
        id: 'harvester',
        nameEn: l10n.catHarvesterEn,
        nameUr: l10n.catHarvesterUr,
      ),
      CategoryConfigItem(
        id: 'trolley',
        nameEn: l10n.catTrolleyEn,
        nameUr: l10n.catTrolleyUr,
      ),
      CategoryConfigItem(
        id: 'rotavator',
        nameEn: l10n.catRotavatorEn,
        nameUr: l10n.catRotavatorUr,
      ),
      CategoryConfigItem(
        id: 'thresher',
        nameEn: l10n.catThresherEn,
        nameUr: l10n.catThresherUr,
      ),
      CategoryConfigItem(
        id: 'sprayer',
        nameEn: l10n.catSprayerEn,
        nameUr: l10n.catSprayerUr,
      ),
      CategoryConfigItem(
        id: 'seed_drill',
        nameEn: l10n.catSeedDrillEn,
        nameUr: l10n.catSeedDrillUr,
      ),
      CategoryConfigItem(
        id: 'cultivator',
        nameEn: l10n.catCultivatorEn,
        nameUr: l10n.catCultivatorUr,
      ),
      CategoryConfigItem(
        id: 'plough',
        nameEn: l10n.catPloughEn,
        nameUr: l10n.catPloughUr,
      ),
      CategoryConfigItem(
        id: 'baler',
        nameEn: l10n.catBalerEn,
        nameUr: l10n.catBalerUr,
      ),
      CategoryConfigItem(
        id: 'laser_leveler',
        nameEn: l10n.catLaserLevelerEn,
        nameUr: l10n.catLaserLevelerUr,
      ),
      CategoryConfigItem(
        id: 'trailer',
        nameEn: l10n.catTrailerEn,
        nameUr: l10n.catTrailerUr,
      ),
      CategoryConfigItem(
        id: 'other',
        nameEn: l10n.catOtherEn,
        nameUr: l10n.catOtherUr,
      ),
    ];
  }

  /// Resolves active categories from `config/categories` if non-empty,
  /// otherwise returns the 13 built-in fallback categories.
  static List<CategoryConfigItem> resolveCategories(
    CategoriesConfig? config,
    AppLocalizations l10n,
  ) {
    if (config != null) {
      final active = config.items
          .where((item) => item.isActive && item.id.trim().isNotEmpty)
          .toList(growable: false);
      if (active.isNotEmpty) {
        return active;
      }
    }
    return fallbackCategories(l10n);
  }

  static IconData iconForCategory(String categoryId) {
    return switch (categoryId.trim().toLowerCase()) {
      'tractor' => Icons.agriculture_rounded,
      'harvester' => Icons.grass_rounded,
      'trolley' => Icons.local_shipping_rounded,
      'rotavator' => Icons.settings_suggest_rounded,
      'thresher' => Icons.grain_rounded,
      'sprayer' => Icons.water_drop_rounded,
      'seed_drill' => Icons.spa_rounded,
      'cultivator' => Icons.waves_rounded,
      'plough' => Icons.terrain_rounded,
      'baler' => Icons.inventory_2_rounded,
      'laser_leveler' => Icons.straighten_rounded,
      'trailer' => Icons.rv_hookup_rounded,
      _ => Icons.handyman_rounded,
    };
  }

  static CategoryConfigItem findOrFallback(
    String categoryId,
    AppLocalizations l10n, {
    List<CategoryConfigItem>? categories,
  }) {
    final normalized = categoryId.trim().toLowerCase();
    final pool = categories ?? fallbackCategories(l10n);
    for (final item in pool) {
      if (item.id.trim().toLowerCase() == normalized) {
        return item;
      }
    }
    for (final item in fallbackCategories(l10n)) {
      if (item.id == normalized) {
        return item;
      }
    }
    return CategoryConfigItem(
      id: categoryId.trim().isEmpty ? 'other' : categoryId.trim(),
      nameEn: categoryId.trim().isEmpty ? l10n.catOtherEn : categoryId.trim(),
      nameUr: categoryId.trim().isEmpty ? l10n.catOtherUr : categoryId.trim(),
    );
  }

  static String localizedLabel(
    String categoryId, {
    required Locale locale,
    required AppLocalizations l10n,
    List<CategoryConfigItem>? categories,
  }) {
    final item = findOrFallback(categoryId, l10n, categories: categories);
    return locale.languageCode == 'ur' ? item.nameUr : item.nameEn;
  }
}
