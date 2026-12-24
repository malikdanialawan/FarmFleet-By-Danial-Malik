import 'package:farmfleet/features/settings/domain/config_models.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart';

@immutable
class CropSeason {
  const CropSeason({
    required this.id,
    required this.startMonth,
    required this.endMonth,
    required this.categories,
    this.customName,
  });

  final String id;
  final int startMonth;
  final int endMonth;
  final List<String> categories;
  final String? customName;

  /// Handles both regular month intervals (`Apr..May`) and year-wrap intervals (`Nov..Mar`).
  bool isActiveInMonth(int month) {
    if (month < 1 || month > 12) return false;
    if (startMonth <= endMonth) {
      return month >= startMonth && month <= endMonth;
    }
    return month >= startMonth || month <= endMonth;
  }

  String localizedTitle(AppLocalizations l10n) {
    return switch (id) {
      'wheat_sowing' => l10n.seasonWheatSowing,
      'wheat_harvest' => l10n.seasonWheatHarvest,
      'rice_transplanting' => l10n.seasonRiceTransplanting,
      'rice_harvest' => l10n.seasonRiceHarvest,
      'cotton_sowing' => l10n.seasonCottonSowing,
      'cotton_picking' => l10n.seasonCottonPicking,
      'sugarcane_harvest' => l10n.seasonSugarcaneHarvest,
      'spraying' => l10n.seasonSpraying,
      'land_leveling' => l10n.seasonLandLeveling,
      'fodder_cutting' => l10n.seasonFodderCutting,
      'soil_prep' || 'soil_prep_autumn' => l10n.seasonSoilPrep,
      _ => (customName != null && customName!.trim().isNotEmpty)
          ? customName!.trim()
          : id,
    };
  }
}

abstract final class DefaultSeasons {
  static const List<CropSeason> defaults = <CropSeason>[
    CropSeason(
      id: 'wheat_sowing',
      startMonth: 10,
      endMonth: 11,
      categories: <String>['tractor', 'seed_drill', 'rotavator', 'trolley'],
    ),
    CropSeason(
      id: 'wheat_harvest',
      startMonth: 4,
      endMonth: 5,
      categories: <String>['harvester', 'thresher', 'trolley', 'tractor'],
    ),
    CropSeason(
      id: 'rice_transplanting',
      startMonth: 6,
      endMonth: 7,
      categories: <String>['tractor', 'rotavator'],
    ),
    CropSeason(
      id: 'rice_harvest',
      startMonth: 10,
      endMonth: 11,
      categories: <String>['harvester', 'trolley'],
    ),
    CropSeason(
      id: 'cotton_sowing',
      startMonth: 4,
      endMonth: 5,
      categories: <String>['tractor', 'seed_drill', 'rotavator'],
    ),
    CropSeason(
      id: 'cotton_picking',
      startMonth: 9,
      endMonth: 11,
      categories: <String>['trolley', 'trailer'],
    ),
    CropSeason(
      id: 'sugarcane_harvest',
      startMonth: 11,
      endMonth: 3,
      categories: <String>['trolley', 'trailer', 'tractor'],
    ),
    CropSeason(
      id: 'spraying',
      startMonth: 7,
      endMonth: 9,
      categories: <String>['sprayer', 'tractor'],
    ),
    CropSeason(
      id: 'land_leveling',
      startMonth: 2,
      endMonth: 4,
      categories: <String>['laser_leveler', 'tractor', 'cultivator'],
    ),
    CropSeason(
      id: 'fodder_cutting',
      startMonth: 5,
      endMonth: 8,
      categories: <String>['harvester', 'baler', 'tractor'],
    ),
    CropSeason(
      id: 'soil_prep',
      startMonth: 3,
      endMonth: 4,
      categories: <String>['plough', 'cultivator', 'rotavator', 'tractor'],
    ),
    CropSeason(
      id: 'soil_prep_autumn',
      startMonth: 9,
      endMonth: 10,
      categories: <String>['plough', 'cultivator', 'rotavator', 'tractor'],
    ),
  ];

  static String _normalizeSeasonId(String rawName) {
    final lower = rawName.trim().toLowerCase().replaceAll(RegExp(r'\s+'), '_');
    return switch (lower) {
      'wheat_sowing' ||
      'wheat_harvest' ||
      'rice_transplanting' ||
      'rice_harvest' ||
      'cotton_sowing' ||
      'cotton_picking' ||
      'sugarcane_harvest' ||
      'spraying' ||
      'land_leveling' ||
      'fodder_cutting' ||
      'soil_prep' ||
      'soil_prep_autumn' => lower,
      'crop_spraying' => 'spraying',
      _ => lower,
    };
  }

  static List<CropSeason> resolveAll([SeasonsConfig? remote]) {
    if (remote != null && remote.seasons.isNotEmpty) {
      return remote.seasons
          .map(
            (s) => CropSeason(
              id: _normalizeSeasonId(s.name),
              startMonth: s.startMonth.clamp(1, 12),
              endMonth: s.endMonth.clamp(1, 12),
              categories: s.categories,
              customName: s.name,
            ),
          )
          .toList(growable: false);
    }
    return defaults;
  }

  static List<CropSeason> activeForDate(
    DateTime date, [
    SeasonsConfig? remote,
  ]) {
    final all = resolveAll(remote);
    return all
        .where((s) => s.isActiveInMonth(date.month) && s.categories.isNotEmpty)
        .toList(growable: false);
  }
}
