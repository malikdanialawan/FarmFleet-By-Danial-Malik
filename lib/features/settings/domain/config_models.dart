import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

/// `config/app`: `{minVersion, latestVersion, approvalMode}`.
@immutable
class AppConfigDoc {
  const AppConfigDoc({
    this.minVersion = '1.0.0',
    this.latestVersion = '1.0.0',
    this.approvalMode = false,
  });

  final String minVersion;
  final String latestVersion;
  final bool approvalMode;

  factory AppConfigDoc.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    return AppConfigDoc(
      minVersion: '${data['minVersion'] ?? '1.0.0'}',
      latestVersion: '${data['latestVersion'] ?? '1.0.0'}',
      approvalMode: data['approvalMode'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'minVersion': minVersion,
      'latestVersion': latestVersion,
      'approvalMode': approvalMode,
    };
  }

  AppConfigDoc copyWith({
    String? minVersion,
    String? latestVersion,
    bool? approvalMode,
  }) {
    return AppConfigDoc(
      minVersion: minVersion ?? this.minVersion,
      latestVersion: latestVersion ?? this.latestVersion,
      approvalMode: approvalMode ?? this.approvalMode,
    );
  }
}

@immutable
class CategoryConfigItem {
  const CategoryConfigItem({
    required this.id,
    required this.nameEn,
    required this.nameUr,
    this.isActive = true,
  });

  final String id;
  final String nameEn;
  final String nameUr;
  final bool isActive;

  factory CategoryConfigItem.fromDynamic(Object? raw) {
    if (raw is String) {
      return CategoryConfigItem(id: raw, nameEn: raw, nameUr: raw);
    }
    final map = raw is Map ? raw : const <String, dynamic>{};
    final id = (map['id'] as String? ?? '').trim();
    return CategoryConfigItem(
      id: id,
      nameEn: (map['nameEn'] as String?) ?? id,
      nameUr: (map['nameUr'] as String?) ?? id,
      isActive: map['isActive'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'nameEn': nameEn,
      'nameUr': nameUr,
      'isActive': isActive,
    };
  }

  CategoryConfigItem copyWith({
    String? id,
    String? nameEn,
    String? nameUr,
    bool? isActive,
  }) {
    return CategoryConfigItem(
      id: id ?? this.id,
      nameEn: nameEn ?? this.nameEn,
      nameUr: nameUr ?? this.nameUr,
      isActive: isActive ?? this.isActive,
    );
  }
}

/// `config/categories`: `{items}`.
@immutable
class CategoriesConfig {
  const CategoriesConfig({
    this.items = const <CategoryConfigItem>[],
  });

  final List<CategoryConfigItem> items;

  factory CategoriesConfig.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    final rawItems = data['items'];
    final items = rawItems is List
        ? rawItems.map(CategoryConfigItem.fromDynamic).toList(growable: false)
        : const <CategoryConfigItem>[];
    return CategoriesConfig(items: items);
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'items': items.map((e) => e.toMap()).toList(growable: false),
    };
  }

  CategoriesConfig copyWith({
    List<CategoryConfigItem>? items,
  }) {
    return CategoriesConfig(
      items: items ?? this.items,
    );
  }
}

/// `config/payment`: `{jazzcash, easypaisa, bank, invoiceFooter}`.
@immutable
class PaymentConfig {
  const PaymentConfig({
    this.jazzcash = const <String, dynamic>{},
    this.easypaisa = const <String, dynamic>{},
    this.bank = const <String, dynamic>{},
    this.invoiceFooter = '',
  });

  final Map<String, dynamic> jazzcash;
  final Map<String, dynamic> easypaisa;
  final Map<String, dynamic> bank;
  final String invoiceFooter;

  static Map<String, dynamic> _parseChannel(Object? raw) {
    if (raw is Map) {
      return Map<String, dynamic>.from(raw);
    }
    if (raw is String && raw.trim().isNotEmpty) {
      return <String, dynamic>{'accountNumber': raw.trim()};
    }
    return const <String, dynamic>{};
  }

  factory PaymentConfig.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    return PaymentConfig(
      jazzcash: _parseChannel(data['jazzcash']),
      easypaisa: _parseChannel(data['easypaisa']),
      bank: _parseChannel(data['bank']),
      invoiceFooter: data['invoiceFooter'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'jazzcash': Map<String, dynamic>.from(jazzcash),
      'easypaisa': Map<String, dynamic>.from(easypaisa),
      'bank': Map<String, dynamic>.from(bank),
      'invoiceFooter': invoiceFooter,
    };
  }

  PaymentConfig copyWith({
    Map<String, dynamic>? jazzcash,
    Map<String, dynamic>? easypaisa,
    Map<String, dynamic>? bank,
    String? invoiceFooter,
  }) {
    return PaymentConfig(
      jazzcash: jazzcash ?? this.jazzcash,
      easypaisa: easypaisa ?? this.easypaisa,
      bank: bank ?? this.bank,
      invoiceFooter: invoiceFooter ?? this.invoiceFooter,
    );
  }
}

@immutable
class PlanDisplayTier {
  const PlanDisplayTier({
    required this.monthlyPrice,
    required this.slotLimit,
    required this.photoLimit,
    required this.commissionRate,
  });

  final int monthlyPrice;
  final int slotLimit;
  final int photoLimit;
  final double commissionRate;

  factory PlanDisplayTier.fromMap(
    Object? raw, {
    required PlanDisplayTier fallback,
  }) {
    final map = raw is Map ? raw : const <String, dynamic>{};
    return PlanDisplayTier(
      monthlyPrice:
          (map['monthlyPrice'] as num? ?? map['price'] as num?)?.toInt() ??
          fallback.monthlyPrice,
      slotLimit:
          (map['slotLimit'] as num?)?.toInt() ?? fallback.slotLimit,
      photoLimit:
          (map['photoLimit'] as num?)?.toInt() ?? fallback.photoLimit,
      commissionRate:
          (map['commissionRate'] as num?)?.toDouble() ??
          fallback.commissionRate,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'monthlyPrice': monthlyPrice,
      'slotLimit': slotLimit,
      'photoLimit': photoLimit,
      'commissionRate': commissionRate,
    };
  }

  PlanDisplayTier copyWith({
    int? monthlyPrice,
    int? slotLimit,
    int? photoLimit,
    double? commissionRate,
  }) {
    return PlanDisplayTier(
      monthlyPrice: monthlyPrice ?? this.monthlyPrice,
      slotLimit: slotLimit ?? this.slotLimit,
      photoLimit: photoLimit ?? this.photoLimit,
      commissionRate: commissionRate ?? this.commissionRate,
    );
  }
}

/// `config/plans`: `{prices and limits for display}`.
@immutable
class PlansConfig {
  const PlansConfig({
    this.free = defaultFree,
    this.plus = defaultPlus,
    this.pro = defaultPro,
    this.featuredPrice = 199,
    this.featuredDays = 30,
  });

  static const PlanDisplayTier defaultFree = PlanDisplayTier(
    monthlyPrice: 0,
    slotLimit: 3,
    photoLimit: 3,
    commissionRate: 0.05,
  );
  static const PlanDisplayTier defaultPlus = PlanDisplayTier(
    monthlyPrice: 999,
    slotLimit: 15,
    photoLimit: 5,
    commissionRate: 0.03,
  );
  static const PlanDisplayTier defaultPro = PlanDisplayTier(
    monthlyPrice: 2499,
    slotLimit: 200,
    photoLimit: 8,
    commissionRate: 0.01,
  );

  final PlanDisplayTier free;
  final PlanDisplayTier plus;
  final PlanDisplayTier pro;
  final int featuredPrice;
  final int featuredDays;

  factory PlansConfig.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    return PlansConfig(
      free: PlanDisplayTier.fromMap(data['free'], fallback: defaultFree),
      plus: PlanDisplayTier.fromMap(data['plus'], fallback: defaultPlus),
      pro: PlanDisplayTier.fromMap(data['pro'], fallback: defaultPro),
      featuredPrice: (data['featuredPrice'] as num?)?.toInt() ?? 199,
      featuredDays: (data['featuredDays'] as num?)?.toInt() ?? 30,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'free': free.toMap(),
      'plus': plus.toMap(),
      'pro': pro.toMap(),
      'featuredPrice': featuredPrice,
      'featuredDays': featuredDays,
    };
  }

  PlansConfig copyWith({
    PlanDisplayTier? free,
    PlanDisplayTier? plus,
    PlanDisplayTier? pro,
    int? featuredPrice,
    int? featuredDays,
  }) {
    return PlansConfig(
      free: free ?? this.free,
      plus: plus ?? this.plus,
      pro: pro ?? this.pro,
      featuredPrice: featuredPrice ?? this.featuredPrice,
      featuredDays: featuredDays ?? this.featuredDays,
    );
  }
}

@immutable
class SeasonConfig {
  const SeasonConfig({
    required this.name,
    required this.startMonth,
    required this.endMonth,
    this.categories = const <String>[],
  });

  final String name;
  final int startMonth;
  final int endMonth;
  final List<String> categories;

  factory SeasonConfig.fromMap(Map<dynamic, dynamic> map) {
    final rawCats = map['categories'];
    final categories = rawCats is List
        ? rawCats.whereType<String>().toList(growable: false)
        : const <String>[];
    return SeasonConfig(
      name: map['name'] as String? ?? '',
      startMonth: (map['startMonth'] as num?)?.toInt() ?? 1,
      endMonth: (map['endMonth'] as num?)?.toInt() ?? 12,
      categories: categories,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'name': name,
      'startMonth': startMonth,
      'endMonth': endMonth,
      'categories': List<String>.from(categories),
    };
  }

  SeasonConfig copyWith({
    String? name,
    int? startMonth,
    int? endMonth,
    List<String>? categories,
  }) {
    return SeasonConfig(
      name: name ?? this.name,
      startMonth: startMonth ?? this.startMonth,
      endMonth: endMonth ?? this.endMonth,
      categories: categories ?? this.categories,
    );
  }
}

/// `config/seasons`: `{list of {name, startMonth, endMonth, categories}}`.
@immutable
class SeasonsConfig {
  const SeasonsConfig({
    this.seasons = const <SeasonConfig>[],
  });

  final List<SeasonConfig> seasons;

  factory SeasonsConfig.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    final rawList = data['seasons'] ?? data['items'];
    final seasons = rawList is List
        ? rawList
              .whereType<Map<dynamic, dynamic>>()
              .map(SeasonConfig.fromMap)
              .toList(growable: false)
        : const <SeasonConfig>[];
    return SeasonsConfig(seasons: seasons);
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'seasons': seasons.map((s) => s.toMap()).toList(growable: false),
    };
  }

  SeasonsConfig copyWith({
    List<SeasonConfig>? seasons,
  }) {
    return SeasonsConfig(
      seasons: seasons ?? this.seasons,
    );
  }
}
