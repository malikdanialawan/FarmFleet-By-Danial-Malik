import 'dart:convert';

import 'package:farmfleet/features/listings/domain/equipment.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

@immutable
class ListingWizardDraft {
  const ListingWizardDraft({
    this.step = 0,
    this.category = '',
    this.title = '',
    this.description = '',
    this.ratePerDayText = '',
    this.ratePerAcreText = '',
    this.ratePerHourText = '',
    this.operatorAvailable = false,
    this.operatorFeePerDayText = '',
    this.depositAmountText = '',
    this.city = '',
    this.lat,
    this.lng,
    this.hasCustomGps = false,
    this.uploadedPhotos = const <String>[],
    this.hpText = '',
    this.modelYearText = '',
    this.fuel,
    this.isAvailable = true,
    this.blockedRanges = const <EquipmentDateRange>[],
  });

  final int step;
  final String category;
  final String title;
  final String description;
  final String ratePerDayText;
  final String ratePerAcreText;
  final String ratePerHourText;
  final bool operatorAvailable;
  final String operatorFeePerDayText;
  final String depositAmountText;
  final String city;
  final double? lat;
  final double? lng;
  final bool hasCustomGps;

  /// Remote Cloudinary `secure_url`s of photos already uploaded during an
  /// unfinished wizard session.
  final List<String> uploadedPhotos;

  final String hpText;
  final String modelYearText;
  final String? fuel;
  final bool isAvailable;
  final List<EquipmentDateRange> blockedRanges;

  bool get hasMeaningfulContent {
    return category.trim().isNotEmpty ||
        title.trim().isNotEmpty ||
        description.trim().isNotEmpty ||
        ratePerDayText.trim().isNotEmpty ||
        ratePerAcreText.trim().isNotEmpty ||
        ratePerHourText.trim().isNotEmpty ||
        operatorAvailable ||
        operatorFeePerDayText.trim().isNotEmpty ||
        depositAmountText.trim().isNotEmpty ||
        hasCustomGps ||
        uploadedPhotos.isNotEmpty ||
        hpText.trim().isNotEmpty ||
        modelYearText.trim().isNotEmpty ||
        (fuel != null && fuel!.trim().isNotEmpty) ||
        !isAvailable ||
        blockedRanges.isNotEmpty;
  }

  Map<String, dynamic> toJsonMap() {
    return <String, dynamic>{
      'step': step.clamp(0, 5),
      'category': category,
      'title': title,
      'description': description,
      'ratePerDayText': ratePerDayText,
      'ratePerAcreText': ratePerAcreText,
      'ratePerHourText': ratePerHourText,
      'operatorAvailable': operatorAvailable,
      'operatorFeePerDayText': operatorFeePerDayText,
      'depositAmountText': depositAmountText,
      'city': city,
      if (lat != null) 'lat': lat,
      if (lng != null) 'lng': lng,
      'hasCustomGps': hasCustomGps,
      'uploadedPhotos': uploadedPhotos,
      'hpText': hpText,
      'modelYearText': modelYearText,
      if (fuel != null) 'fuel': fuel,
      'isAvailable': isAvailable,
      'blockedRanges': blockedRanges
          .map(
            (r) => <String, int>{
              'startMs': r.start.millisecondsSinceEpoch,
              'endMs': r.end.millisecondsSinceEpoch,
            },
          )
          .toList(growable: false),
    };
  }

  factory ListingWizardDraft.fromJsonMap(Map<String, dynamic> map) {
    final rawStep = (map['step'] as num?)?.toInt() ?? 0;
    final rawPhotos = map['uploadedPhotos'];
    final photos = rawPhotos is List
        ? rawPhotos
              .whereType<String>()
              .map((s) => s.trim())
              .where((s) => s.isNotEmpty)
              .toList(growable: false)
        : const <String>[];

    final rawRanges = map['blockedRanges'];
    final ranges = <EquipmentDateRange>[];
    if (rawRanges is List) {
      for (final entry in rawRanges) {
        if (entry is Map) {
          final startMs = (entry['startMs'] as num?)?.toInt();
          final endMs = (entry['endMs'] as num?)?.toInt();
          if (startMs != null && endMs != null) {
            ranges.add(
              EquipmentDateRange(
                start: DateTime.fromMillisecondsSinceEpoch(startMs),
                end: DateTime.fromMillisecondsSinceEpoch(endMs),
              ),
            );
          }
        }
      }
    }

    final rawFuel = (map['fuel'] as String?)?.trim();
    return ListingWizardDraft(
      step: rawStep.clamp(0, 5),
      category: map['category'] as String? ?? '',
      title: map['title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      ratePerDayText: map['ratePerDayText'] as String? ?? '',
      ratePerAcreText: map['ratePerAcreText'] as String? ?? '',
      ratePerHourText: map['ratePerHourText'] as String? ?? '',
      operatorAvailable: map['operatorAvailable'] as bool? ?? false,
      operatorFeePerDayText: map['operatorFeePerDayText'] as String? ?? '',
      depositAmountText: map['depositAmountText'] as String? ?? '',
      city: map['city'] as String? ?? '',
      lat: (map['lat'] as num?)?.toDouble(),
      lng: (map['lng'] as num?)?.toDouble(),
      hasCustomGps: map['hasCustomGps'] as bool? ?? false,
      uploadedPhotos: photos,
      hpText: map['hpText'] as String? ?? '',
      modelYearText: map['modelYearText'] as String? ?? '',
      fuel: (rawFuel != null && rawFuel.isNotEmpty) ? rawFuel : null,
      isAvailable: map['isAvailable'] as bool? ?? true,
      blockedRanges: List<EquipmentDateRange>.unmodifiable(ranges),
    );
  }
}

class ListingDraftStorage {
  const ListingDraftStorage(this._prefs);

  static const String _keyPrefix = 'farmfleet_listing_wizard_draft_';

  final SharedPreferences _prefs;

  String _keyFor(String uid) => '$_keyPrefix$uid';

  ListingWizardDraft? load(String uid) {
    if (uid.trim().isEmpty) {
      return null;
    }
    final raw = _prefs.getString(_keyFor(uid));
    if (raw == null || raw.trim().isEmpty) {
      return null;
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) {
        return null;
      }
      final draft = ListingWizardDraft.fromJsonMap(
        Map<String, dynamic>.from(decoded),
      );
      return draft.hasMeaningfulContent ? draft : null;
    } catch (_) {
      return null;
    }
  }

  Future<void> save(String uid, ListingWizardDraft draft) async {
    if (uid.trim().isEmpty) {
      return;
    }
    if (!draft.hasMeaningfulContent) {
      await _prefs.remove(_keyFor(uid));
      return;
    }
    await _prefs.setString(_keyFor(uid), jsonEncode(draft.toJsonMap()));
  }

  Future<void> clear(String uid) async {
    if (uid.trim().isEmpty) {
      return;
    }
    await _prefs.remove(_keyFor(uid));
  }
}
