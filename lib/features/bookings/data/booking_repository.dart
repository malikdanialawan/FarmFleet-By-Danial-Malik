import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:farmfleet/core/utils/booking_pricing.dart';
import 'package:farmfleet/core/utils/paged.dart';
import 'package:farmfleet/features/auth/domain/app_user.dart';
import 'package:farmfleet/features/bookings/domain/booking.dart';
import 'package:farmfleet/features/listings/domain/equipment.dart';
import 'package:farmfleet/features/notifications/domain/notification_item.dart';

class BookingRepository {
  BookingRepository({
    required FirebaseFirestore firestore,
    Random? random,
  }) : _firestore = firestore,
       _random = random ?? Random.secure();

  final FirebaseFirestore _firestore;
  final Random _random;

  CollectionReference<Map<String, dynamic>> get _bookingsRef =>
      _firestore.collection('bookings');

  CollectionReference<Map<String, dynamic>> get _usersRef =>
      _firestore.collection('users');

  CollectionReference<Map<String, dynamic>> _notificationsRef(String uid) =>
      _usersRef.doc(uid).collection('notifications');

  String generateReferenceId() {
    final digits = _random.nextInt(10000).toString().padLeft(4, '0');
    return 'FF-$digits';
  }

  static String _bookingDeepLink(String bookingId) => '/bookings/$bookingId';

  Future<bool> _isNotifAllowed(String targetUid, NotificationType type) async {
    final key = type.prefKey;
    if (key == null) return true;
    try {
      final snap = await _usersRef.doc(targetUid).get();
      final prefs = snap.data()?['notificationPrefs'];
      if (prefs is Map) {
        return prefs[key] as bool? ?? true;
      }
      return true;
    } catch (_) {
      return true;
    }
  }

  Future<void> _enqueueCounterpartyNotification({
    required WriteBatch batch,
    required String fromUid,
    required String targetUid,
    required String bookingId,
    required NotificationType type,
    required String title,
    required String body,
  }) async {
    if (!await _isNotifAllowed(targetUid, type)) {
      return;
    }
    final rawTitle = title.trim();
    final rawBody = body.trim();
    final trimmedTitle =
        rawTitle.length > 80 ? rawTitle.substring(0, 80) : rawTitle;
    final trimmedBody =
        rawBody.length > 300 ? rawBody.substring(0, 300) : rawBody;
    if (trimmedTitle.isEmpty) {
      throw ArgumentError.value(
        title,
        'notificationTitle',
        'Must be 1..80 characters.',
      );
    }
    if (trimmedBody.isEmpty) {
      throw ArgumentError.value(
        body,
        'notificationBody',
        'Must be 1..300 characters.',
      );
    }

    final notifRef = _notificationsRef(targetUid).doc();
    final notif = NotificationItem(
      id: notifRef.id,
      fromUid: fromUid,
      title: trimmedTitle,
      body: trimmedBody,
      type: type,
      bookingId: bookingId,
      deepLink: _bookingDeepLink(bookingId),
      read: false,
    );
    batch.set(notifRef, notif.toMap(forCreate: true));
  }

  /// Allowed real-time listener on the open booking detail document (AGENTS.md Rule 4).
  Stream<Booking?> watchBooking(String bookingId) {
    return _bookingsRef.doc(bookingId).snapshots().map((snapshot) {
      if (!snapshot.exists) {
        return null;
      }
      return Booking.fromFirestore(snapshot);
    });
  }

  Future<Booking?> getById(String bookingId) async {
    final doc = await _bookingsRef.doc(bookingId).get();
    if (!doc.exists) {
      return null;
    }
    return Booking.fromFirestore(doc);
  }

  Future<Paged<Booking>> listForRenter({
    required String renterId,
    BookingStatus? status,
    List<BookingStatus>? statuses,
    Paged<Booking>? previousPage,
  }) {
    Query<Map<String, dynamic>> query = _bookingsRef.where(
      'renterId',
      isEqualTo: renterId,
    );
    if (statuses != null && statuses.isNotEmpty) {
      query = query.where(
        'status',
        whereIn: statuses.map((s) => s.value).toList(growable: false),
      );
    } else if (status != null) {
      query = query.where('status', isEqualTo: status.value);
    }
    query = query.orderBy('createdAt', descending: true);

    if (previousPage == null) {
      return Paged.fetchFirstPage<Booking>(
        query: query,
        fromDoc: Booking.fromFirestore,
      );
    }
    return Paged.fetchNextPage<Booking>(
      query: query,
      previous: previousPage,
      fromDoc: Booking.fromFirestore,
    );
  }

  Future<Paged<Booking>> listForOwner({
    required String ownerId,
    BookingStatus? status,
    List<BookingStatus>? statuses,
    Paged<Booking>? previousPage,
  }) {
    Query<Map<String, dynamic>> query = _bookingsRef.where(
      'ownerId',
      isEqualTo: ownerId,
    );
    if (statuses != null && statuses.isNotEmpty) {
      query = query.where(
        'status',
        whereIn: statuses.map((s) => s.value).toList(growable: false),
      );
    } else if (status != null) {
      query = query.where('status', isEqualTo: status.value);
    }
    query = query.orderBy('createdAt', descending: true);

    if (previousPage == null) {
      return Paged.fetchFirstPage<Booking>(
        query: query,
        fromDoc: Booking.fromFirestore,
      );
    }
    return Paged.fetchNextPage<Booking>(
      query: query,
      previous: previousPage,
      fromDoc: Booking.fromFirestore,
    );
  }

  /// Creates a `requested` booking using the exact pricing & owner-plan
  /// commission formula verified by `firestore.rules`, and writes the
  /// `booking_request` notification to the owner in the SAME [WriteBatch].
  Future<Booking> create({
    required Equipment equipment,
    required AppUser owner,
    required String renterId,
    required String renterName,
    required DateTime startDate,
    required DateTime endDate,
    required int days,
    required RateBasis rateBasis,
    required num quantity,
    bool withOperator = false,
    int transportCost = 0,
    int advanceAmount = 0,
    required PaymentMethod paymentMethod,
    String pickupNote = '',
    String? referenceId,
    required String notificationTitle,
    required String notificationBody,
    DateTime? now,
  }) async {
    if (renterId == equipment.ownerId) {
      throw ArgumentError('Renter cannot book their own equipment.');
    }
    if (endDate.isBefore(startDate)) {
      throw ArgumentError('endDate must be on or after startDate.');
    }

    final totalCost = computeBookingTotal(
      rateBasis: rateBasis,
      ratePerDay: equipment.ratePerDay,
      ratePerAcre: equipment.ratePerAcre,
      ratePerHour: equipment.ratePerHour,
      quantity: quantity,
      days: days,
      transportCost: transportCost,
      withOperator: withOperator,
      operatorFeePerDay: equipment.operatorFeePerDay,
    );

    if (advanceAmount < 0 || advanceAmount > totalCost * 0.5) {
      throw ArgumentError.value(
        advanceAmount,
        'advanceAmount',
        'Must be between 0 and 50% of totalCost.',
      );
    }

    final commission = computeCommission(
      totalCost: totalCost,
      ownerPlan: owner.plan,
      ownerPlanExpiry: owner.planExpiry,
      now: now,
    );

    final bookingRef = _bookingsRef.doc();
    final booking = Booking(
      id: bookingRef.id,
      equipmentId: equipment.id,
      equipmentTitle: equipment.title,
      equipmentPhoto: equipment.photos.isNotEmpty ? equipment.photos.first : '',
      renterId: renterId,
      renterName: renterName,
      ownerId: equipment.ownerId,
      ownerName: equipment.ownerName,
      status: BookingStatus.requested,
      startDate: startDate,
      endDate: endDate,
      days: days,
      rateBasis: rateBasis,
      quantity: quantity,
      withOperator: withOperator,
      transportCost: transportCost,
      depositAmount: equipment.depositAmount,
      advanceAmount: advanceAmount,
      totalCost: totalCost,
      paymentMethod: paymentMethod,
      paymentStatus: PaymentStatus.unpaid,
      commissionRate: commission.commissionRate,
      commissionAmount: commission.commissionAmount,
      commissionPaid: false,
      referenceId: referenceId ?? generateReferenceId(),
      pickupNote: pickupNote,
    );

    final batch = _firestore.batch();
    batch.set(bookingRef, booking.toMap(forCreate: true));
    await _enqueueCounterpartyNotification(
      batch: batch,
      fromUid: renterId,
      targetUid: equipment.ownerId,
      bookingId: bookingRef.id,
      type: NotificationType.bookingRequest,
      title: notificationTitle,
      body: notificationBody,
    );
    await batch.commit();
    return booking;
  }

  /// Transition 1: Renter cancels a `requested` booking (`requested -> cancelled`).
  Future<void> cancelByRenter({
    required String bookingId,
    required String renterId,
    required String ownerId,
    String? cancelReason,
    required String notificationTitle,
    required String notificationBody,
  }) async {
    final batch = _firestore.batch();
    final trimmedReason = cancelReason?.trim();
    batch.update(_bookingsRef.doc(bookingId), <String, dynamic>{
      'status': BookingStatus.cancelled.value,
      'cancelledBy': 'renter',
      if (trimmedReason != null && trimmedReason.isNotEmpty)
        'cancelReason': trimmedReason,
      'cancelledAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    await _enqueueCounterpartyNotification(
      batch: batch,
      fromUid: renterId,
      targetUid: ownerId,
      bookingId: bookingId,
      type: NotificationType.bookingCancelled,
      title: notificationTitle,
      body: notificationBody,
    );
    await batch.commit();
  }

  /// Transition 2: Owner accepts a `requested` booking (`requested -> accepted`).
  ///
  /// Writes booking update, adds the booked range to `equipment.bookedRanges`
  /// when [equipmentId]/[startDate]/[endDate] are supplied, and enqueues the
  /// renter notification in ONE [WriteBatch].
  Future<void> acceptByOwner({
    required String bookingId,
    required String ownerId,
    required String renterId,
    String? equipmentId,
    DateTime? startDate,
    DateTime? endDate,
    String? ownerPhone,
    required String notificationTitle,
    required String notificationBody,
  }) async {
    final batch = _firestore.batch();
    final trimmedPhone = ownerPhone?.trim();
    batch.update(_bookingsRef.doc(bookingId), <String, dynamic>{
      'status': BookingStatus.accepted.value,
      'acceptedAt': FieldValue.serverTimestamp(),
      if (trimmedPhone != null && trimmedPhone.isNotEmpty)
        'ownerPhone': trimmedPhone,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    if (equipmentId != null &&
        equipmentId.trim().isNotEmpty &&
        startDate != null &&
        endDate != null) {
      final bookedRange = BookedDateRange(
        start: startDate,
        end: endDate,
        bookingId: bookingId,
      );
      batch.update(
        _firestore.collection('equipment').doc(equipmentId.trim()),
        <String, dynamic>{
          'bookedRanges': FieldValue.arrayUnion(<Map<String, dynamic>>[
            bookedRange.toMap(),
          ]),
          'updatedAt': FieldValue.serverTimestamp(),
        },
      );
    }
    await _enqueueCounterpartyNotification(
      batch: batch,
      fromUid: ownerId,
      targetUid: renterId,
      bookingId: bookingId,
      type: NotificationType.bookingAccepted,
      title: notificationTitle,
      body: notificationBody,
    );
    await batch.commit();
  }

  /// Transition 3: Owner rejects a `requested` booking (`requested -> rejected`).
  Future<void> rejectByOwner({
    required String bookingId,
    required String ownerId,
    required String renterId,
    required String rejectReason,
    required String notificationTitle,
    required String notificationBody,
  }) async {
    final trimmedReason = rejectReason.trim();
    if (trimmedReason.isEmpty) {
      throw ArgumentError.value(
        rejectReason,
        'rejectReason',
        'rejectReason is required.',
      );
    }
    final batch = _firestore.batch();
    batch.update(_bookingsRef.doc(bookingId), <String, dynamic>{
      'status': BookingStatus.rejected.value,
      'rejectReason': trimmedReason,
      'rejectedAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    await _enqueueCounterpartyNotification(
      batch: batch,
      fromUid: ownerId,
      targetUid: renterId,
      bookingId: bookingId,
      type: NotificationType.bookingRejected,
      title: notificationTitle,
      body: notificationBody,
    );
    await batch.commit();
  }

  /// Transition 4: Owner cancels a `requested` or `accepted` booking (`-> cancelled`).
  Future<void> cancelByOwner({
    required String bookingId,
    required String ownerId,
    required String renterId,
    required String cancelReason,
    required String notificationTitle,
    required String notificationBody,
  }) async {
    final trimmedReason = cancelReason.trim();
    if (trimmedReason.isEmpty) {
      throw ArgumentError.value(
        cancelReason,
        'cancelReason',
        'cancelReason is required for owner cancellations.',
      );
    }
    final batch = _firestore.batch();
    batch.update(_bookingsRef.doc(bookingId), <String, dynamic>{
      'status': BookingStatus.cancelled.value,
      'cancelledBy': 'owner',
      'cancelReason': trimmedReason,
      'cancelledAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    await _enqueueCounterpartyNotification(
      batch: batch,
      fromUid: ownerId,
      targetUid: renterId,
      bookingId: bookingId,
      type: NotificationType.bookingCancelled,
      title: notificationTitle,
      body: notificationBody,
    );
    await batch.commit();
  }

  /// Transition 5: Owner starts an `accepted` booking (`accepted -> ongoing`).
  Future<void> startByOwner({
    required String bookingId,
    required String ownerId,
    required String renterId,
    List<String>? pickupPhotos,
    required String notificationTitle,
    required String notificationBody,
  }) async {
    final batch = _firestore.batch();
    batch.update(_bookingsRef.doc(bookingId), <String, dynamic>{
      'status': BookingStatus.ongoing.value,
      'startedAt': FieldValue.serverTimestamp(),
      if (pickupPhotos != null)
        'pickupPhotos': List<String>.from(pickupPhotos),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    await _enqueueCounterpartyNotification(
      batch: batch,
      fromUid: ownerId,
      targetUid: renterId,
      bookingId: bookingId,
      type: NotificationType.bookingStarted,
      title: notificationTitle,
      body: notificationBody,
    );
    await batch.commit();
  }

  /// Transition 6: Owner marks an `ongoing` booking returned (`ongoing -> returned-pending`).
  Future<void> markReturnedByOwner({
    required String bookingId,
    required String ownerId,
    required String renterId,
    List<String>? returnPhotos,
    required String notificationTitle,
    required String notificationBody,
  }) async {
    final batch = _firestore.batch();
    batch.update(_bookingsRef.doc(bookingId), <String, dynamic>{
      'status': BookingStatus.returnedPending.value,
      'returnedAt': FieldValue.serverTimestamp(),
      if (returnPhotos != null)
        'returnPhotos': List<String>.from(returnPhotos),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    await _enqueueCounterpartyNotification(
      batch: batch,
      fromUid: ownerId,
      targetUid: renterId,
      bookingId: bookingId,
      type: NotificationType.bookingReturned,
      title: notificationTitle,
      body: notificationBody,
    );
    await batch.commit();
  }

  /// Transition 7: Renter confirms return (`returned-pending -> completed`).
  ///
  /// In ONE [WriteBatch]:
  /// 1. Sets booking `status: 'completed'`, `completedAt`, and `updatedAt`.
  /// 2. Increments `completedRentals` and sets `lastCountedBooking` on BOTH users.
  /// 3. Writes `booking_completed` notification to the owner (`target != uid()`).
  Future<void> completeByRenter({
    required String bookingId,
    required String renterId,
    required String ownerId,
    required String notificationTitle,
    required String notificationBody,
  }) async {
    final batch = _firestore.batch();

    batch.update(_bookingsRef.doc(bookingId), <String, dynamic>{
      'status': BookingStatus.completed.value,
      'completedAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    final completedPatch = <String, dynamic>{
      'completedRentals': FieldValue.increment(1),
      'lastCountedBooking': bookingId,
    };
    batch.update(_usersRef.doc(renterId), completedPatch);
    batch.update(_usersRef.doc(ownerId), completedPatch);

    await _enqueueCounterpartyNotification(
      batch: batch,
      fromUid: renterId,
      targetUid: ownerId,
      bookingId: bookingId,
      type: NotificationType.bookingCompleted,
      title: notificationTitle,
      body: notificationBody,
    );

    await batch.commit();
  }

  /// Allowed field update: Renter shares `renterPhone` while `status` is `accepted` or `ongoing`.
  Future<void> shareRenterPhone({
    required String bookingId,
    required String renterPhone,
  }) async {
    await _bookingsRef.doc(bookingId).update(<String, dynamic>{
      'renterPhone': renterPhone.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Payment transition 1: Renter marks `unpaid` booking payment as `pending`.
  Future<void> markPaymentByRenter({
    required String bookingId,
    required String renterId,
    required String ownerId,
    required String paymentReference,
    int? paidAmount,
    String? receiptUrl,
    required String notificationTitle,
    required String notificationBody,
  }) async {
    final trimmedRef = paymentReference.trim();
    if (trimmedRef.length > 40) {
      throw ArgumentError.value(
        paymentReference,
        'paymentReference',
        'Must be at most 40 characters.',
      );
    }
    final batch = _firestore.batch();
    batch.update(_bookingsRef.doc(bookingId), <String, dynamic>{
      'paymentStatus': PaymentStatus.pending.name,
      'paymentReference': trimmedRef,
      if (paidAmount != null) 'paidAmount': paidAmount,
      if (receiptUrl != null && receiptUrl.trim().isNotEmpty)
        'receiptUrl': receiptUrl.trim(),
      'paymentMarkedAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    await _enqueueCounterpartyNotification(
      batch: batch,
      fromUid: renterId,
      targetUid: ownerId,
      bookingId: bookingId,
      type: NotificationType.paymentMarked,
      title: notificationTitle,
      body: notificationBody,
    );
    await batch.commit();
  }

  /// Payment transition 2: Owner confirms payment `received` (`unpaid|pending -> received`).
  Future<void> confirmPaymentByOwner({
    required String bookingId,
    required String ownerId,
    required String renterId,
    required String notificationTitle,
    required String notificationBody,
  }) async {
    final batch = _firestore.batch();
    batch.update(_bookingsRef.doc(bookingId), <String, dynamic>{
      'paymentStatus': PaymentStatus.received.name,
      'receivedAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    await _enqueueCounterpartyNotification(
      batch: batch,
      fromUid: ownerId,
      targetUid: renterId,
      bookingId: bookingId,
      type: NotificationType.paymentReceived,
      title: notificationTitle,
      body: notificationBody,
    );
    await batch.commit();
  }
}
