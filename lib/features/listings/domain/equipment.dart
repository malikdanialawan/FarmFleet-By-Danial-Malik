import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:farmfleet/features/auth/domain/app_user.dart';
import 'package:flutter/foundation.dart';

enum EquipmentStatus {
  draft,
  pending,
  active,
  paused,
  archived;

  static EquipmentStatus fromString(String? raw) {
    return switch (raw) {
      'draft' => EquipmentStatus.draft,
      'pending' => EquipmentStatus.pending,
      'active' => EquipmentStatus.active,
      'paused' => EquipmentStatus.paused,
      'archived' => EquipmentStatus.archived,
      _ => EquipmentStatus.draft,
    };
  }
}

@immutable
class EquipmentSpecs {
  const EquipmentSpecs({
    this.hp,
    this.modelYear,
    this.fuel,
  });

  final int? hp;
  final int? modelYear;
  final String? fuel;

  factory EquipmentSpecs.fromMap(Object? raw) {
    final map = raw is Map ? raw : const <String, dynamic>{};
    final rawFuel = (map['fuel'] as String?)?.trim();
    return EquipmentSpecs(
      hp: (map['hp'] as num?)?.toInt(),
      modelYear: (map['modelYear'] as num?)?.toInt(),
      fuel: (rawFuel != null && rawFuel.isNotEmpty) ? rawFuel : null,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      if (hp != null) 'hp': hp,
      if (modelYear != null) 'modelYear': modelYear,
      if (fuel != null && fuel!.trim().isNotEmpty) 'fuel': fuel!.trim(),
    };
  }

  EquipmentSpecs copyWith({
    int? hp,
    bool clearHp = false,
    int? modelYear,
    bool clearModelYear = false,
    String? fuel,
    bool clearFuel = false,
  }) {
    return EquipmentSpecs(
      hp: clearHp ? null : (hp ?? this.hp),
      modelYear: clearModelYear ? null : (modelYear ?? this.modelYear),
      fuel: clearFuel ? null : (fuel ?? this.fuel),
    );
  }
}

@immutable
class EquipmentDateRange {
  const EquipmentDateRange({
    required this.start,
    required this.end,
  });

  final DateTime start;
  final DateTime end;

  factory EquipmentDateRange.fromMap(Map<dynamic, dynamic> map) {
    return EquipmentDateRange(
      start: _parseDate(map['start']) ?? DateTime.fromMillisecondsSinceEpoch(0),
      end: _parseDate(map['end']) ?? DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'start': Timestamp.fromDate(start),
      'end': Timestamp.fromDate(end),
    };
  }

  EquipmentDateRange copyWith({
    DateTime? start,
    DateTime? end,
  }) {
    return EquipmentDateRange(
      start: start ?? this.start,
      end: end ?? this.end,
    );
  }
}

@immutable
class BookedDateRange {
  const BookedDateRange({
    required this.start,
    required this.end,
    required this.bookingId,
  });

  final DateTime start;
  final DateTime end;
  final String bookingId;

  factory BookedDateRange.fromMap(Map<dynamic, dynamic> map) {
    return BookedDateRange(
      start: _parseDate(map['start']) ?? DateTime.fromMillisecondsSinceEpoch(0),
      end: _parseDate(map['end']) ?? DateTime.fromMillisecondsSinceEpoch(0),
      bookingId: map['bookingId'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'start': Timestamp.fromDate(start),
      'end': Timestamp.fromDate(end),
      'bookingId': bookingId,
    };
  }

  BookedDateRange copyWith({
    DateTime? start,
    DateTime? end,
    String? bookingId,
  }) {
    return BookedDateRange(
      start: start ?? this.start,
      end: end ?? this.end,
      bookingId: bookingId ?? this.bookingId,
    );
  }
}

@immutable
class Equipment {
  const Equipment({
    required this.id,
    required this.ownerId,
    required this.ownerName,
    required this.title,
    required this.category,
    this.description = '',
    required this.ratePerDay,
    this.ratePerAcre,
    this.ratePerHour,
    this.operatorAvailable = false,
    this.operatorFeePerDay = 0,
    this.depositAmount = 0,
    required this.city,
    required this.lat,
    required this.lng,
    this.photos = const <String>[],
    this.specs = const EquipmentSpecs(),
    this.isAvailable = true,
    this.status = EquipmentStatus.active,
    this.approved = true,
    this.isFeatured = false,
    this.featuredUntil,
    this.viewCount = 0,
    this.blockedRanges = const <EquipmentDateRange>[],
    this.bookedRanges = const <BookedDateRange>[],
    this.createdAt,
    this.updatedAt,
  });

  /// Document ID in format `"{uid}_{slot}"` where `slot` is `1..slotLimit(plan)`.
  final String id;
  final String ownerId;
  final String ownerName;
  final String title;
  final String category;
  final String description;
  final int ratePerDay;
  final int? ratePerAcre;
  final int? ratePerHour;
  final bool operatorAvailable;
  final int operatorFeePerDay;
  final int depositAmount;
  final String city;
  final double lat;
  final double lng;
  final List<String> photos;
  final EquipmentSpecs specs;
  final bool isAvailable;
  final EquipmentStatus status;
  final bool approved;
  final bool isFeatured;
  final DateTime? featuredUntil;
  final int viewCount;
  final List<EquipmentDateRange> blockedRanges;
  final List<BookedDateRange> bookedRanges;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  static int slotLimitForPlan(UserPlan plan) {
    return switch (plan) {
      UserPlan.pro => 200,
      UserPlan.plus => 15,
      UserPlan.free => 3,
    };
  }

  static int photoLimitForPlan(UserPlan plan) {
    return switch (plan) {
      UserPlan.pro => 8,
      UserPlan.plus => 5,
      UserPlan.free => 3,
    };
  }

  static bool canDuplicateForPlan(UserPlan plan) {
    return plan == UserPlan.plus || plan == UserPlan.pro;
  }

  static String formatDocId(String uid, int slot) => '${uid}_$slot';

  /// Parses the trailing slot integer from `"{uid}_{slot}"` for [ownerId].
  static int? parseSlotForOwner(String docId, String ownerId) {
    final prefix = '${ownerId}_';
    if (!docId.startsWith(prefix)) {
      return null;
    }
    final suffix = docId.substring(prefix.length);
    return int.tryParse(suffix);
  }

  factory Equipment.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};

    final rawPhotos = data['photos'];
    final photos = rawPhotos is List
        ? rawPhotos.whereType<String>().toList(growable: false)
        : const <String>[];

    final rawBlocked = data['blockedRanges'];
    final blockedRanges = rawBlocked is List
        ? rawBlocked
              .whereType<Map<dynamic, dynamic>>()
              .map(EquipmentDateRange.fromMap)
              .toList(growable: false)
        : const <EquipmentDateRange>[];

    final rawBooked = data['bookedRanges'];
    final bookedRanges = rawBooked is List
        ? rawBooked
              .whereType<Map<dynamic, dynamic>>()
              .map(BookedDateRange.fromMap)
              .toList(growable: false)
        : const <BookedDateRange>[];

    return Equipment(
      id: doc.id,
      ownerId: data['ownerId'] as String? ?? '',
      ownerName: data['ownerName'] as String? ?? '',
      title: data['title'] as String? ?? '',
      category: data['category'] as String? ?? '',
      description: data['description'] as String? ?? '',
      ratePerDay: (data['ratePerDay'] as num?)?.toInt() ?? 0,
      ratePerAcre: (data['ratePerAcre'] as num?)?.toInt(),
      ratePerHour: (data['ratePerHour'] as num?)?.toInt(),
      operatorAvailable: data['operatorAvailable'] as bool? ?? false,
      operatorFeePerDay: (data['operatorFeePerDay'] as num?)?.toInt() ?? 0,
      depositAmount: (data['depositAmount'] as num?)?.toInt() ?? 0,
      city: data['city'] as String? ?? '',
      lat: (data['lat'] as num?)?.toDouble() ?? 0.0,
      lng: (data['lng'] as num?)?.toDouble() ?? 0.0,
      photos: photos,
      specs: EquipmentSpecs.fromMap(data['specs']),
      isAvailable: data['isAvailable'] as bool? ?? true,
      status: EquipmentStatus.fromString(data['status'] as String?),
      approved: data['approved'] as bool? ?? false,
      isFeatured: data['isFeatured'] as bool? ?? false,
      featuredUntil: _parseDate(data['featuredUntil']),
      viewCount: (data['viewCount'] as num?)?.toInt() ?? 0,
      blockedRanges: blockedRanges,
      bookedRanges: bookedRanges,
      createdAt: _parseDate(data['createdAt']),
      updatedAt: _parseDate(data['updatedAt']),
    );
  }

  Map<String, dynamic> toMap({bool useServerTimestamps = false}) {
    return <String, dynamic>{
      'ownerId': ownerId,
      'ownerName': ownerName.trim(),
      'title': title.trim(),
      'category': category.trim(),
      'description': description.trim(),
      'ratePerDay': ratePerDay,
      if (ratePerAcre != null) 'ratePerAcre': ratePerAcre,
      if (ratePerHour != null) 'ratePerHour': ratePerHour,
      'operatorAvailable': operatorAvailable,
      'operatorFeePerDay': operatorFeePerDay,
      'depositAmount': depositAmount,
      'city': city.trim(),
      'lat': lat,
      'lng': lng,
      'photos': List<String>.from(photos),
      'specs': specs.toMap(),
      'isAvailable': isAvailable,
      'status': status.name,
      'approved': approved,
      'isFeatured': isFeatured,
      if (featuredUntil != null)
        'featuredUntil': Timestamp.fromDate(featuredUntil!),
      'viewCount': viewCount,
      'blockedRanges': blockedRanges.map((r) => r.toMap()).toList(),
      'bookedRanges': bookedRanges.map((r) => r.toMap()).toList(),
      'createdAt': (useServerTimestamps || createdAt == null)
          ? FieldValue.serverTimestamp()
          : Timestamp.fromDate(createdAt!),
      'updatedAt': (useServerTimestamps || updatedAt == null)
          ? FieldValue.serverTimestamp()
          : Timestamp.fromDate(updatedAt!),
    };
  }

  /// Owner-safe update map excluding immutable/locked keys
  /// (`ownerId`, `isFeatured`, `featuredUntil`, `approved`, `viewCount`, `createdAt`).
  Map<String, dynamic> toOwnerUpdateMap({
    bool includePhotos = true,
    bool includeBookedRanges = false,
  }) {
    return <String, dynamic>{
      'ownerName': ownerName.trim(),
      'title': title.trim(),
      'category': category.trim(),
      'description': description.trim(),
      'ratePerDay': ratePerDay,
      'ratePerAcre': ratePerAcre ?? FieldValue.delete(),
      'ratePerHour': ratePerHour ?? FieldValue.delete(),
      'operatorAvailable': operatorAvailable,
      'operatorFeePerDay': operatorFeePerDay,
      'depositAmount': depositAmount,
      'city': city.trim(),
      'lat': lat,
      'lng': lng,
      if (includePhotos) 'photos': List<String>.from(photos),
      'specs': specs.toMap(),
      'isAvailable': isAvailable,
      'status': status.name,
      'blockedRanges': blockedRanges.map((r) => r.toMap()).toList(),
      if (includeBookedRanges)
        'bookedRanges': bookedRanges.map((r) => r.toMap()).toList(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  Equipment copyWith({
    String? id,
    String? ownerId,
    String? ownerName,
    String? title,
    String? category,
    String? description,
    int? ratePerDay,
    int? ratePerAcre,
    bool clearRatePerAcre = false,
    int? ratePerHour,
    bool clearRatePerHour = false,
    bool? operatorAvailable,
    int? operatorFeePerDay,
    int? depositAmount,
    String? city,
    double? lat,
    double? lng,
    List<String>? photos,
    EquipmentSpecs? specs,
    bool? isAvailable,
    EquipmentStatus? status,
    bool? approved,
    bool? isFeatured,
    DateTime? featuredUntil,
    bool clearFeaturedUntil = false,
    int? viewCount,
    List<EquipmentDateRange>? blockedRanges,
    List<BookedDateRange>? bookedRanges,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Equipment(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      ownerName: ownerName ?? this.ownerName,
      title: title ?? this.title,
      category: category ?? this.category,
      description: description ?? this.description,
      ratePerDay: ratePerDay ?? this.ratePerDay,
      ratePerAcre: clearRatePerAcre ? null : (ratePerAcre ?? this.ratePerAcre),
      ratePerHour: clearRatePerHour ? null : (ratePerHour ?? this.ratePerHour),
      operatorAvailable: operatorAvailable ?? this.operatorAvailable,
      operatorFeePerDay: operatorFeePerDay ?? this.operatorFeePerDay,
      depositAmount: depositAmount ?? this.depositAmount,
      city: city ?? this.city,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      photos: photos ?? this.photos,
      specs: specs ?? this.specs,
      isAvailable: isAvailable ?? this.isAvailable,
      status: status ?? this.status,
      approved: approved ?? this.approved,
      isFeatured: isFeatured ?? this.isFeatured,
      featuredUntil: clearFeaturedUntil
          ? null
          : (featuredUntil ?? this.featuredUntil),
      viewCount: viewCount ?? this.viewCount,
      blockedRanges: blockedRanges ?? this.blockedRanges,
      bookedRanges: bookedRanges ?? this.bookedRanges,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

DateTime? _parseDate(Object? value) {
  if (value is Timestamp) {
    return value.toDate();
  }
  if (value is DateTime) {
    return value;
  }
  return null;
}
