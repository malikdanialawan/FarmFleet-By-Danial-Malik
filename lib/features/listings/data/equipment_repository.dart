import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:farmfleet/core/utils/paged.dart';
import 'package:farmfleet/features/auth/domain/app_user.dart';
import 'package:farmfleet/features/listings/domain/equipment.dart';
import 'package:farmfleet/features/settings/data/config_repository.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum EquipmentSort {
  featuredNewest,
  priceLowToHigh,
  priceHighToLow,
}

class EquipmentSlotLimitException implements Exception {
  const EquipmentSlotLimitException({
    required this.plan,
    required this.maxSlots,
  });

  final UserPlan plan;
  final int maxSlots;

  @override
  String toString() =>
      'EquipmentSlotLimitException(plan: ${plan.name}, maxSlots: $maxSlots)';
}

class EquipmentDeleteBlockedException implements Exception {
  const EquipmentDeleteBlockedException();

  @override
  String toString() =>
      'EquipmentDeleteBlockedException(active or pending bookings exist)';
}

class EquipmentRepository {
  EquipmentRepository({
    required FirebaseFirestore firestore,
    required SharedPreferences sharedPreferences,
    ConfigRepository? configRepository,
    FirebaseAnalytics? analytics,
  }) : _firestore = firestore,
       _prefs = sharedPreferences,
       _configRepository =
           configRepository ?? ConfigRepository(firestore: firestore),
       _analytics = analytics;

  static const String _viewPrefPrefix = 'farmfleet_eq_view_ts_';
  static const Duration _viewDedupeWindow = Duration(hours: 24);

  static const List<String> deleteBlockingBookingStatuses = <String>[
    'requested',
    'accepted',
    'ongoing',
    'returned-pending',
  ];

  static const List<String> rateLockedBookingStatuses = <String>[
    'accepted',
    'ongoing',
  ];

  final FirebaseFirestore _firestore;
  final SharedPreferences _prefs;
  final ConfigRepository _configRepository;
  final FirebaseAnalytics? _analytics;

  CollectionReference<Map<String, dynamic>> get _equipmentRef =>
      _firestore.collection('equipment');

  CollectionReference<Map<String, dynamic>> get _bookingsRef =>
      _firestore.collection('bookings');

  /// Picks the lowest free 1-based integer slot `1..maxSlots` among [existingDocIds].
  ///
  /// Max slots: Free = 3, Plus = 15, Pro = 200.
  static int pickLowestFreeSlot({
    required String ownerId,
    required UserPlan effectivePlan,
    required Iterable<String> existingDocIds,
  }) {
    final maxSlots = Equipment.slotLimitForPlan(effectivePlan);
    final usedSlots = <int>{};
    for (final docId in existingDocIds) {
      final parsed = Equipment.parseSlotForOwner(docId, ownerId);
      if (parsed != null && parsed >= 1) {
        usedSlots.add(parsed);
      }
    }
    for (var slot = 1; slot <= maxSlots; slot++) {
      if (!usedSlots.contains(slot)) {
        return slot;
      }
    }
    throw EquipmentSlotLimitException(plan: effectivePlan, maxSlots: maxSlots);
  }

  /// Stable client-side partition pinning `isFeatured == true` listings to the
  /// top of a single page while preserving their server-side `ratePerDay` order.
  static List<Equipment> pinFeaturedWithinPage(List<Equipment> pageItems) {
    final featured = <Equipment>[];
    final regular = <Equipment>[];
    for (final item in pageItems) {
      if (item.isFeatured) {
        featured.add(item);
      } else {
        regular.add(item);
      }
    }
    return <Equipment>[...featured, ...regular];
  }

  /// Creates an equipment listing in the lowest free `{uid}_{slot}` document ID
  /// allowed for [owner]'s effective plan and reconciles `approved`/`status`
  /// with `config/app.approvalMode` read once via [ConfigRepository].
  Future<Equipment> create({
    required Equipment draft,
    required AppUser owner,
    DateTime? now,
    bool logPublishAnalytics = false,
  }) async {
    final effectivePlan = owner.effectivePlan(now: now);
    final maxPhotos = Equipment.photoLimitForPlan(effectivePlan);
    if (draft.photos.length > maxPhotos) {
      throw ArgumentError(
        'Plan ${effectivePlan.name} allows at most $maxPhotos photos.',
      );
    }
    if (draft.ratePerDay < 100 || draft.ratePerDay > 500000) {
      throw ArgumentError.value(
        draft.ratePerDay,
        'ratePerDay',
        'Must be between 100 and 500000.',
      );
    }

    final existingSnapshot = await _equipmentRef
        .where('ownerId', isEqualTo: owner.uid)
        .get();
    final slot = pickLowestFreeSlot(
      ownerId: owner.uid,
      effectivePlan: effectivePlan,
      existingDocIds: existingSnapshot.docs.map((d) => d.id),
    );
    final docId = Equipment.formatDocId(owner.uid, slot);

    final appConfig = await _configRepository.getAppConfig();
    final approvalMode = appConfig.approvalMode;

    final resolvedStatus = switch (draft.status) {
      EquipmentStatus.draft => EquipmentStatus.draft,
      EquipmentStatus.pending => EquipmentStatus.pending,
      EquipmentStatus.active =>
        approvalMode ? EquipmentStatus.pending : EquipmentStatus.active,
      EquipmentStatus.paused || EquipmentStatus.archived =>
        approvalMode ? EquipmentStatus.pending : EquipmentStatus.draft,
    };

    final prepared = draft.copyWith(
      id: docId,
      ownerId: owner.uid,
      status: resolvedStatus,
      approved: !approvalMode,
      isFeatured: false,
      clearFeaturedUntil: true,
      viewCount: 0,
    );

    await _equipmentRef
        .doc(docId)
        .set(prepared.toMap(useServerTimestamps: true));

    if (logPublishAnalytics && resolvedStatus != EquipmentStatus.draft) {
      await _safeLogListingCreated(prepared);
    }

    return prepared;
  }

  /// Updates mutable owner fields on an existing equipment document.
  ///
  /// Never sends `ownerId`, `isFeatured`, `featuredUntil`, `approved`,
  /// `viewCount`, or `createdAt`. When [original] is supplied and photos are
  /// unchanged, omits `photos` so listings retaining grandfathered photos from
  /// an expired higher plan can still edit text/prices.
  Future<Equipment> update({
    required Equipment equipment,
    Equipment? original,
    bool logPublishAnalytics = false,
  }) async {
    if (equipment.ratePerDay < 100 || equipment.ratePerDay > 500000) {
      throw ArgumentError.value(
        equipment.ratePerDay,
        'ratePerDay',
        'Must be between 100 and 500000.',
      );
    }

    var resolved = equipment;
    if (original != null &&
        original.status != EquipmentStatus.active &&
        equipment.status == EquipmentStatus.active &&
        !original.approved) {
      final appConfig = await _configRepository.getAppConfig();
      if (appConfig.approvalMode) {
        resolved = equipment.copyWith(status: EquipmentStatus.pending);
      }
    }

    final includePhotos =
        original == null || !listEquals(resolved.photos, original.photos);

    await _equipmentRef.doc(resolved.id).update(
          resolved.toOwnerUpdateMap(
            includePhotos: includePhotos,
            includeBookedRanges: false,
          ),
        );

    if (logPublishAnalytics && resolved.status != EquipmentStatus.draft) {
      await _safeLogListingCreated(resolved);
    }

    return resolved;
  }

  /// Updates only `isAvailable` and `updatedAt` on [equipmentId].
  Future<void> setAvailability({
    required String equipmentId,
    required bool isAvailable,
  }) async {
    await _equipmentRef.doc(equipmentId).update(<String, dynamic>{
      'isAvailable': isAvailable,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Toggles `active <-> paused`.
  ///
  /// If [equipment] is paused, unapproved (`approved == false`), and
  /// `config/app.approvalMode` is currently enabled, reactivating to `active`
  /// is disallowed by `firestore.rules`; the listing transitions to `pending`
  /// instead.
  Future<EquipmentStatus> togglePauseResume(Equipment equipment) async {
    if (equipment.status == EquipmentStatus.active) {
      await _equipmentRef.doc(equipment.id).update(<String, dynamic>{
        'status': EquipmentStatus.paused.name,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return EquipmentStatus.paused;
    }

    if (equipment.status == EquipmentStatus.paused) {
      final appConfig = await _configRepository.getAppConfig();
      final nextStatus = (appConfig.approvalMode && !equipment.approved)
          ? EquipmentStatus.pending
          : EquipmentStatus.active;
      await _equipmentRef.doc(equipment.id).update(<String, dynamic>{
        'status': nextStatus.name,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return nextStatus;
    }

    return equipment.status;
  }

  /// Sets listing status to `archived`.
  Future<void> archive(String equipmentId) async {
    await _equipmentRef.doc(equipmentId).update(<String, dynamic>{
      'status': EquipmentStatus.archived.name,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Checks whether any booking in `[requested, accepted, ongoing, returned-pending]`
  /// exists on [equipmentId] for [ownerId].
  Future<bool> hasBlockingBookingsForDelete({
    required String ownerId,
    required String equipmentId,
  }) async {
    final snap = await _bookingsRef
        .where('ownerId', isEqualTo: ownerId)
        .where('equipmentId', isEqualTo: equipmentId)
        .where('status', whereIn: deleteBlockingBookingStatuses)
        .limit(1)
        .get();
    return snap.docs.isNotEmpty;
  }

  /// Checks whether an active (`accepted` or `ongoing`) booking exists on
  /// [equipmentId] whose rate is locked on the booking document.
  Future<bool> hasLockedRateBooking({
    required String ownerId,
    required String equipmentId,
  }) async {
    final snap = await _bookingsRef
        .where('ownerId', isEqualTo: ownerId)
        .where('equipmentId', isEqualTo: equipmentId)
        .where('status', whereIn: rateLockedBookingStatuses)
        .limit(1)
        .get();
    return snap.docs.isNotEmpty;
  }

  /// Deletes [equipmentId] after verifying no open/in-progress booking exists.
  ///
  /// Note: Uploaded photos intentionally remain in Cloudinary when an equipment
  /// document is deleted. Because FarmFleet runs on Firebase Spark with no
  /// Cloud Functions or server secrets, unsigned clients cannot call
  /// Cloudinary's authenticated destroy API, and past completed bookings may
  /// still reference `equipmentPhoto`.
  Future<void> safeDelete({
    required String ownerId,
    required String equipmentId,
  }) async {
    final hasBlocking = await hasBlockingBookingsForDelete(
      ownerId: ownerId,
      equipmentId: equipmentId,
    );
    if (hasBlocking) {
      throw const EquipmentDeleteBlockedException();
    }
    await _equipmentRef.doc(equipmentId).delete();
  }

  /// Direct delete helper (kept for low-level repository calls).
  /// Photos intentionally stay in Cloudinary (see [safeDelete] comment).
  Future<void> delete(String equipmentId) async {
    await _equipmentRef.doc(equipmentId).delete();
  }

  /// Returns the total number of equipment slots currently occupied by
  /// [ownerId] across all statuses (including `archived` and `draft`).
  Future<int> countOwnerSlotsUsed(String ownerId) async {
    try {
      final agg = await _equipmentRef
          .where('ownerId', isEqualTo: ownerId)
          .count()
          .get();
      return agg.count ?? 0;
    } on FirebaseException {
      final cached = await _equipmentRef
          .where('ownerId', isEqualTo: ownerId)
          .get(const GetOptions(source: Source.cache));
      return cached.docs.length;
    }
  }

  Future<Equipment?> getById(String equipmentId) async {
    final doc = await _equipmentRef.doc(equipmentId).get();
    if (!doc.exists) {
      return null;
    }
    return Equipment.fromFirestore(doc);
  }

  /// Renter discovery query (always filters `status == 'active'`).
  ///
  /// When a price filter or price sort is active, orders by `ratePerDay`
  /// server-side and pins `isFeatured` listings to the top client-side within
  /// each page. Otherwise orders by `isFeatured desc, createdAt desc`.
  Future<Paged<Equipment>> browse({
    String? category,
    String? city,
    int? minPrice,
    int? maxPrice,
    bool availableOnly = false,
    EquipmentSort sort = EquipmentSort.featuredNewest,
    Paged<Equipment>? previousPage,
  }) {
    Query<Map<String, dynamic>> query = _equipmentRef.where(
      'status',
      isEqualTo: EquipmentStatus.active.name,
    );

    final trimmedCategory = category?.trim();
    if (trimmedCategory != null && trimmedCategory.isNotEmpty) {
      query = query.where('category', isEqualTo: trimmedCategory);
    }

    final trimmedCity = city?.trim();
    if (trimmedCity != null && trimmedCity.isNotEmpty) {
      query = query.where('city', isEqualTo: trimmedCity);
    }

    if (availableOnly) {
      query = query.where('isAvailable', isEqualTo: true);
    }

    final hasPriceFilter = minPrice != null || maxPrice != null;
    final isPriceSort =
        sort == EquipmentSort.priceLowToHigh ||
        sort == EquipmentSort.priceHighToLow;
    final usePriceOrdering = hasPriceFilter || isPriceSort;

    if (usePriceOrdering) {
      if (minPrice != null) {
        query = query.where('ratePerDay', isGreaterThanOrEqualTo: minPrice);
      }
      if (maxPrice != null) {
        query = query.where('ratePerDay', isLessThanOrEqualTo: maxPrice);
      }
      query = query.orderBy(
        'ratePerDay',
        descending: sort == EquipmentSort.priceHighToLow,
      );
    } else {
      query = query
          .orderBy('isFeatured', descending: true)
          .orderBy('createdAt', descending: true);
    }

    final pageTransform = usePriceOrdering ? pinFeaturedWithinPage : null;

    if (previousPage == null) {
      return Paged.fetchFirstPage<Equipment>(
        query: query,
        fromDoc: Equipment.fromFirestore,
        transformPage: pageTransform,
      );
    }
    return Paged.fetchNextPage<Equipment>(
      query: query,
      previous: previousPage,
      fromDoc: Equipment.fromFirestore,
      transformPage: pageTransform,
    );
  }

  /// Paginated listings belonging to [ownerId].
  ///
  /// Pass `onlyActive: true` when a non-owner views another owner's public profile
  /// so the query satisfies `resource.data.status == 'active'` in `firestore.rules`.
  Future<Paged<Equipment>> ownerListings({
    required String ownerId,
    bool onlyActive = false,
    Paged<Equipment>? previousPage,
  }) {
    Query<Map<String, dynamic>> query = _equipmentRef.where(
      'ownerId',
      isEqualTo: ownerId,
    );
    if (onlyActive) {
      query = query.where('status', isEqualTo: EquipmentStatus.active.name);
    }
    query = query.orderBy('createdAt', descending: true);

    if (previousPage == null) {
      return Paged.fetchFirstPage<Equipment>(
        query: query,
        fromDoc: Equipment.fromFirestore,
      );
    }
    return Paged.fetchNextPage<Equipment>(
      query: query,
      previous: previousPage,
      fromDoc: Equipment.fromFirestore,
    );
  }

  /// Increments `viewCount` by 1 on an active listing at most once per 24 hours
  /// locally via [SharedPreferences]. Returns `true` if incremented.
  Future<bool> incrementView(String equipmentId, {DateTime? now}) async {
    final currentTime = now ?? DateTime.now();
    final key = '$_viewPrefPrefix$equipmentId';
    final lastViewedMs = _prefs.getInt(key);
    if (lastViewedMs != null) {
      final elapsed = currentTime.difference(
        DateTime.fromMillisecondsSinceEpoch(lastViewedMs),
      );
      if (elapsed < _viewDedupeWindow) {
        return false;
      }
    }

    await _equipmentRef.doc(equipmentId).update(<String, dynamic>{
      'viewCount': FieldValue.increment(1),
    });
    await _prefs.setInt(key, currentTime.millisecondsSinceEpoch);
    return true;
  }

  Future<void> _safeLogListingCreated(Equipment listing) async {
    try {
      await _analytics?.logEvent(
        name: 'listing_created',
        parameters: <String, Object>{
          'equipment_id': listing.id,
          'category': listing.category,
          'city': listing.city,
          'rate_per_day': listing.ratePerDay,
          'status': listing.status.name,
        },
      );
    } catch (_) {
      // Analytics errors must not interrupt listing creation.
    }
  }
}
