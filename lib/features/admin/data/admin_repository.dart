import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:farmfleet/core/utils/paged.dart';
import 'package:farmfleet/features/admin/domain/report.dart';
import 'package:farmfleet/features/auth/domain/app_user.dart';
import 'package:farmfleet/features/bookings/domain/booking.dart';
import 'package:farmfleet/features/listings/domain/equipment.dart';
import 'package:farmfleet/features/notifications/domain/notification_item.dart';
import 'package:farmfleet/features/plans/domain/payment_request.dart';
import 'package:flutter/foundation.dart';

@immutable
class AdminOverviewStats {
  const AdminOverviewStats({
    required this.usersCount,
    required this.usersHasMore,
    required this.activeMachinesCount,
    required this.activeMachinesHasMore,
    required this.bookingsThisMonthCount,
    required this.bookingsThisMonthHasMore,
    required this.gmvThisMonth,
    required this.commissionEarnedThisMonth,
    required this.pendingPaymentRequestsCount,
    required this.pendingPaymentRequestsHasMore,
  });

  final int usersCount;
  final bool usersHasMore;
  final int activeMachinesCount;
  final bool activeMachinesHasMore;
  final int bookingsThisMonthCount;
  final bool bookingsThisMonthHasMore;
  final int gmvThisMonth;
  final int commissionEarnedThisMonth;
  final int pendingPaymentRequestsCount;
  final bool pendingPaymentRequestsHasMore;
}

@immutable
class AdminMonthlyRevenue {
  const AdminMonthlyRevenue({
    required this.approvedPlansTotal,
    required this.paidCommissionsTotal,
    required this.isApproximate,
  });

  final int approvedPlansTotal;
  final int paidCommissionsTotal;
  final bool isApproximate;

  int get total => approvedPlansTotal + paidCommissionsTotal;
}

class AdminRepository {
  AdminRepository({
    required FirebaseFirestore firestore,
  }) : _firestore = firestore;

  final FirebaseFirestore _firestore;

  static const int maxOverviewPages = 10; // up to 150 docs per metric
  static const int maxBroadcastRecipients = 200;

  CollectionReference<Map<String, dynamic>> get _usersRef =>
      _firestore.collection('users');
  CollectionReference<Map<String, dynamic>> get _equipmentRef =>
      _firestore.collection('equipment');
  CollectionReference<Map<String, dynamic>> get _bookingsRef =>
      _firestore.collection('bookings');
  CollectionReference<Map<String, dynamic>> get _paymentRequestsRef =>
      _firestore.collection('paymentRequests');
  CollectionReference<Map<String, dynamic>> get _reviewsRef =>
      _firestore.collection('reviews');
  CollectionReference<Map<String, dynamic>> get _reportsRef =>
      _firestore.collection('reports');

  /// Approximate overview counts via paginated queries (limit 15, startAfterDocument).
  Future<AdminOverviewStats> fetchOverviewStats() async {
    final now = DateTime.now();
    final monthStart = DateTime(now.year, now.month, 1);

    final usersResult = await _countPaginated(
      _usersRef.orderBy('createdAt', descending: true),
    );
    final machinesResult = await _countPaginated(
      _equipmentRef
          .where('status', isEqualTo: EquipmentStatus.active.name)
          .orderBy('createdAt', descending: true),
    );

    var bookingsCount = 0;
    var gmv = 0;
    var bookingsHasMore = false;
    DocumentSnapshot<Map<String, dynamic>>? lastDoc;

    final bookingsQuery = _bookingsRef
        .where(
          'createdAt',
          isGreaterThanOrEqualTo: Timestamp.fromDate(monthStart),
        )
        .orderBy('createdAt', descending: true);

    for (var page = 0; page < maxOverviewPages; page++) {
      var q = bookingsQuery.limit(Paged.defaultLimit);
      if (lastDoc != null) {
        q = q.startAfterDocument(lastDoc);
      }
      final snap = await q.get();
      for (final doc in snap.docs) {
        bookingsCount++;
        final data = doc.data();
        final status = BookingStatus.fromString(data['status'] as String?);
        if (status != BookingStatus.rejected &&
            status != BookingStatus.cancelled) {
          gmv += (data['totalCost'] as num?)?.toInt() ?? 0;
        }
      }
      if (snap.docs.length < Paged.defaultLimit) {
        bookingsHasMore = false;
        break;
      }
      lastDoc = snap.docs.last;
      bookingsHasMore = true;
    }

    final pendingPaymentsResult = await _countPaginated(
      _paymentRequestsRef
          .where('status', isEqualTo: PaymentRequestStatus.pending.name)
          .orderBy('createdAt', descending: true),
    );

    var commissionEarned = 0;
    DocumentSnapshot<Map<String, dynamic>>? lastCommDoc;
    final commQuery = _bookingsRef
        .where('commissionPaid', isEqualTo: true)
        .where(
          'commissionPaidAt',
          isGreaterThanOrEqualTo: Timestamp.fromDate(monthStart),
        )
        .orderBy('commissionPaidAt', descending: true);

    for (var page = 0; page < maxOverviewPages; page++) {
      var q = commQuery.limit(Paged.defaultLimit);
      if (lastCommDoc != null) {
        q = q.startAfterDocument(lastCommDoc);
      }
      final snap = await q.get();
      for (final doc in snap.docs) {
        commissionEarned +=
            (doc.data()['commissionAmount'] as num?)?.toInt() ?? 0;
      }
      if (snap.docs.length < Paged.defaultLimit) {
        break;
      }
      lastCommDoc = snap.docs.last;
    }

    return AdminOverviewStats(
      usersCount: usersResult.count,
      usersHasMore: usersResult.hasMore,
      activeMachinesCount: machinesResult.count,
      activeMachinesHasMore: machinesResult.hasMore,
      bookingsThisMonthCount: bookingsCount,
      bookingsThisMonthHasMore: bookingsHasMore,
      gmvThisMonth: gmv,
      commissionEarnedThisMonth: commissionEarned,
      pendingPaymentRequestsCount: pendingPaymentsResult.count,
      pendingPaymentRequestsHasMore: pendingPaymentsResult.hasMore,
    );
  }

  Future<({int count, bool hasMore})> _countPaginated(
    Query<Map<String, dynamic>> baseQuery,
  ) async {
    var count = 0;
    var hasMore = false;
    DocumentSnapshot<Map<String, dynamic>>? lastDoc;
    for (var page = 0; page < maxOverviewPages; page++) {
      var q = baseQuery.limit(Paged.defaultLimit);
      if (lastDoc != null) {
        q = q.startAfterDocument(lastDoc);
      }
      final snap = await q.get();
      count += snap.docs.length;
      if (snap.docs.length < Paged.defaultLimit) {
        hasMore = false;
        break;
      }
      lastDoc = snap.docs.last;
      hasMore = true;
    }
    return (count: count, hasMore: hasMore);
  }

  // ---------- Users ----------
  Future<Paged<AppUser>> listUsers({
    Paged<AppUser>? previousPage,
  }) {
    final query = _usersRef.orderBy('createdAt', descending: true);
    if (previousPage == null) {
      return Paged.fetchFirstPage<AppUser>(
        query: query,
        fromDoc: AppUser.fromFirestore,
      );
    }
    return Paged.fetchNextPage<AppUser>(
      query: query,
      previous: previousPage,
      fromDoc: AppUser.fromFirestore,
    );
  }

  Future<void> setUserSuspended({
    required String uid,
    required bool suspend,
    String? suspensionNote,
  }) async {
    await _usersRef.doc(uid).update(<String, dynamic>{
      'isActive': !suspend,
      'suspensionNote': suspend ? (suspensionNote?.trim() ?? '') : null,
    });
  }

  Future<void> setUserVerified({
    required String uid,
    required bool verified,
  }) async {
    await _usersRef.doc(uid).update(<String, dynamic>{
      'verified': verified,
    });
  }

  Future<void> setUserPlan({
    required String uid,
    required UserPlan plan,
    DateTime? planExpiry,
  }) async {
    await _usersRef.doc(uid).update(<String, dynamic>{
      'plan': plan.name,
      'planExpiry': plan == UserPlan.free || planExpiry == null
          ? null
          : Timestamp.fromDate(planExpiry),
    });
  }

  // ---------- Listings ----------
  Future<Paged<Equipment>> listEquipment({
    EquipmentStatus? status,
    Paged<Equipment>? previousPage,
  }) {
    Query<Map<String, dynamic>> query = _equipmentRef;
    if (status != null) {
      query = query.where('status', isEqualTo: status.name);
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

  Future<void> approveEquipment(String equipmentId) async {
    await _equipmentRef.doc(equipmentId).update(<String, dynamic>{
      'status': EquipmentStatus.active.name,
      'approved': true,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> pauseEquipment({
    required String equipmentId,
    required String note,
  }) async {
    await _equipmentRef.doc(equipmentId).update(<String, dynamic>{
      'status': EquipmentStatus.paused.name,
      'adminNote': note.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> archiveEquipment(String equipmentId) async {
    await _equipmentRef.doc(equipmentId).update(<String, dynamic>{
      'status': EquipmentStatus.archived.name,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // ---------- Bookings ----------
  Future<Paged<Booking>> listBookings({
    BookingStatus? status,
    Paged<Booking>? previousPage,
  }) {
    Query<Map<String, dynamic>> query = _bookingsRef;
    if (status != null) {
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

  // ---------- Commission Ledger ----------
  Future<Paged<Booking>> listUnpaidCompletedBookings({
    Paged<Booking>? previousPage,
  }) {
    final query = _bookingsRef
        .where('status', isEqualTo: BookingStatus.completed.value)
        .where('commissionPaid', isEqualTo: false)
        .orderBy('createdAt', descending: true);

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

  Future<void> markCommissionsPaid(List<String> bookingIds) async {
    if (bookingIds.isEmpty) return;
    final batch = _firestore.batch();
    for (final id in bookingIds) {
      batch.update(_bookingsRef.doc(id), <String, dynamic>{
        'commissionPaid': true,
        'commissionPaidAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();
  }

  Future<AdminMonthlyRevenue> fetchMonthlyRevenueEstimate() async {
    final now = DateTime.now();
    final monthStart = DateTime(now.year, now.month, 1);

    var plansTotal = 0;
    var commissionsTotal = 0;
    var approx = false;

    DocumentSnapshot<Map<String, dynamic>>? lastPlanDoc;
    final plansQuery = _paymentRequestsRef
        .where('status', isEqualTo: PaymentRequestStatus.approved.name)
        .where(
          'reviewedAt',
          isGreaterThanOrEqualTo: Timestamp.fromDate(monthStart),
        )
        .orderBy('reviewedAt', descending: true);

    for (var page = 0; page < maxOverviewPages; page++) {
      var q = plansQuery.limit(Paged.defaultLimit);
      if (lastPlanDoc != null) {
        q = q.startAfterDocument(lastPlanDoc);
      }
      final snap = await q.get();
      for (final doc in snap.docs) {
        plansTotal += (doc.data()['amount'] as num?)?.toInt() ?? 0;
      }
      if (snap.docs.length < Paged.defaultLimit) {
        break;
      }
      lastPlanDoc = snap.docs.last;
      if (page == maxOverviewPages - 1) approx = true;
    }

    DocumentSnapshot<Map<String, dynamic>>? lastCommDoc;
    final commQuery = _bookingsRef
        .where('commissionPaid', isEqualTo: true)
        .where(
          'commissionPaidAt',
          isGreaterThanOrEqualTo: Timestamp.fromDate(monthStart),
        )
        .orderBy('commissionPaidAt', descending: true);

    for (var page = 0; page < maxOverviewPages; page++) {
      var q = commQuery.limit(Paged.defaultLimit);
      if (lastCommDoc != null) {
        q = q.startAfterDocument(lastCommDoc);
      }
      final snap = await q.get();
      for (final doc in snap.docs) {
        commissionsTotal +=
            (doc.data()['commissionAmount'] as num?)?.toInt() ?? 0;
      }
      if (snap.docs.length < Paged.defaultLimit) {
        break;
      }
      lastCommDoc = snap.docs.last;
      if (page == maxOverviewPages - 1) approx = true;
    }

    return AdminMonthlyRevenue(
      approvedPlansTotal: plansTotal,
      paidCommissionsTotal: commissionsTotal,
      isApproximate: approx,
    );
  }

  // ---------- Reports ----------
  Future<void> hideReportedReview({
    required String reportId,
    required String reviewId,
  }) async {
    final batch = _firestore.batch();
    batch.update(_reviewsRef.doc(reviewId), <String, dynamic>{
      'hidden': true,
    });
    batch.update(_reportsRef.doc(reportId), <String, dynamic>{
      'status': ReportStatus.actioned.name,
    });
    await batch.commit();
  }

  // ---------- Broadcast ----------
  /// Sends a broadcast notification to up to [maxBroadcastRecipients] users
  /// (paginated by 15, written in batches). Returns number of recipients notified.
  Future<int> sendBroadcast({
    required String adminUid,
    required String title,
    required String body,
  }) async {
    final cleanTitle = title.trim();
    final cleanBody = body.trim();
    if (cleanTitle.isEmpty || cleanBody.isEmpty) {
      return 0;
    }

    final recipientIds = <String>[];
    DocumentSnapshot<Map<String, dynamic>>? lastDoc;

    while (recipientIds.length < maxBroadcastRecipients) {
      var q = _usersRef
          .orderBy('createdAt', descending: true)
          .limit(Paged.defaultLimit);
      if (lastDoc != null) {
        q = q.startAfterDocument(lastDoc);
      }
      final snap = await q.get();
      if (snap.docs.isEmpty) break;
      for (final doc in snap.docs) {
        if (recipientIds.length >= maxBroadcastRecipients) break;
        final isActive = doc.data()['isActive'] as bool? ?? true;
        if (isActive) {
          recipientIds.add(doc.id);
        }
      }
      if (snap.docs.length < Paged.defaultLimit) break;
      lastDoc = snap.docs.last;
    }

    // Write in batches of 50 (well within Firestore's 500-op limit).
    const chunkSize = 50;
    for (var i = 0; i < recipientIds.length; i += chunkSize) {
      final end = (i + chunkSize > recipientIds.length)
          ? recipientIds.length
          : i + chunkSize;
      final chunk = recipientIds.sublist(i, end);
      final batch = _firestore.batch();
      for (final uid in chunk) {
        final notifRef = _usersRef.doc(uid).collection('notifications').doc();
        final item = NotificationItem(
          id: notifRef.id,
          fromUid: adminUid,
          title: cleanTitle.length > 80
              ? cleanTitle.substring(0, 80)
              : cleanTitle,
          body: cleanBody.length > 300
              ? cleanBody.substring(0, 300)
              : cleanBody,
          type: NotificationType.broadcast,
          deepLink: '',
          read: false,
        );
        batch.set(notifRef, item.toMap(forCreate: true));
      }
      await batch.commit();
    }

    return recipientIds.length;
  }
}
