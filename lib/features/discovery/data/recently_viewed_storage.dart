import 'dart:convert';

import 'package:farmfleet/core/l10n/locale_provider.dart';
import 'package:farmfleet/features/listings/domain/equipment.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

@immutable
class RecentlyViewedItem {
  const RecentlyViewedItem({
    required this.id,
    required this.title,
    required this.category,
    required this.city,
    required this.ratePerDay,
    required this.coverPhoto,
    this.isFeatured = false,
  });

  final String id;
  final String title;
  final String category;
  final String city;
  final int ratePerDay;
  final String coverPhoto;
  final bool isFeatured;

  factory RecentlyViewedItem.fromEquipment(Equipment eq) {
    return RecentlyViewedItem(
      id: eq.id,
      title: eq.title,
      category: eq.category,
      city: eq.city,
      ratePerDay: eq.ratePerDay,
      coverPhoto: eq.photos.isNotEmpty ? eq.photos.first : '',
      isFeatured: eq.isFeatured,
    );
  }

  factory RecentlyViewedItem.fromJson(Map<String, dynamic> map) {
    return RecentlyViewedItem(
      id: map['id'] as String? ?? '',
      title: map['title'] as String? ?? '',
      category: map['category'] as String? ?? '',
      city: map['city'] as String? ?? '',
      ratePerDay: (map['ratePerDay'] as num?)?.toInt() ?? 0,
      coverPhoto: map['coverPhoto'] as String? ?? '',
      isFeatured: map['isFeatured'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'category': category,
      'city': city,
      'ratePerDay': ratePerDay,
      'coverPhoto': coverPhoto,
      'isFeatured': isFeatured,
    };
  }
}

final recentlyViewedStorageProvider = Provider<RecentlyViewedStorage>((ref) {
  return RecentlyViewedStorage(ref.watch(sharedPreferencesProvider));
});

final recentlyViewedNotifierProvider =
    NotifierProvider<RecentlyViewedNotifier, List<RecentlyViewedItem>>(
      RecentlyViewedNotifier.new,
    );

class RecentlyViewedNotifier extends Notifier<List<RecentlyViewedItem>> {
  @override
  List<RecentlyViewedItem> build() {
    return ref.watch(recentlyViewedStorageProvider).load();
  }

  Future<void> record(Equipment equipment) async {
    final storage = ref.read(recentlyViewedStorageProvider);
    final updated = await storage.record(equipment);
    state = updated;
  }
}

class RecentlyViewedStorage {
  const RecentlyViewedStorage(this._prefs);

  static const String _key = 'farmfleet_recently_viewed_v1';
  static const int maxItems = 10;

  final SharedPreferences _prefs;

  List<RecentlyViewedItem> load() {
    final raw = _prefs.getString(_key);
    if (raw == null || raw.trim().isEmpty) {
      return const <RecentlyViewedItem>[];
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const <RecentlyViewedItem>[];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(RecentlyViewedItem.fromJson)
          .where((item) => item.id.isNotEmpty)
          .take(maxItems)
          .toList(growable: false);
    } catch (_) {
      return const <RecentlyViewedItem>[];
    }
  }

  Future<List<RecentlyViewedItem>> record(Equipment equipment) async {
    final current = load().where((e) => e.id != equipment.id).toList();
    final updated = <RecentlyViewedItem>[
      RecentlyViewedItem.fromEquipment(equipment),
      ...current,
    ].take(maxItems).toList(growable: false);
    await _prefs.setString(
      _key,
      jsonEncode(updated.map((e) => e.toJson()).toList(growable: false)),
    );
    return updated;
  }
}
