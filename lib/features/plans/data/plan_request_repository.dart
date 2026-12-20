import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:farmfleet/core/utils/paged.dart';
import 'package:farmfleet/features/bookings/domain/booking.dart';
import 'package:farmfleet/features/notifications/domain/notification_item.dart';
import 'package:farmfleet/features/plans/domain/payment_request.dart';

class PlanRequestRepository {
  PlanRequestRepository({
    required FirebaseFirestore firestore,
  }) : _firestore = firestore;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _requestsRef =>
      _firestore.collection('paymentRequests');

  CollectionReference<Map<String, dynamic>> get _usersRef =>
      _firestore.collection('users');

  CollectionReference<Map<String, dynamic>> get _equipmentRef =>
      _firestore.collection('equipment');

  Future<PaymentRequest> create({
    required String userId,
    required RequestedPlan requestedPlan,
    String? equipmentId,
    required int amount,
    required PaymentMethod method,
    required String transactionId,
    String? screenshotUrl,
  }) async {
    if (amount <= 0) {
      throw ArgumentError.value(amount, 'amount', 'Must be a positive integer.');
    }
    final trimmedTx = transactionId.trim();
    if (trimmedTx.length < 4 || trimmedTx.length > 40) {
      throw ArgumentError.value(
        transactionId,
        'transactionId',
        'Must be 4..40 characters.',
      );
    }

    final docRef = _requestsRef.doc();
    final request = PaymentRequest(
      id: docRef.id,
      userId: userId,
      requestedPlan: requestedPlan,
      equipmentId: equipmentId,
      amount: amount,
      method: method,
      transactionId: trimmedTx,
      screenshotUrl: screenshotUrl,
      status: PaymentRequestStatus.pending,
      reviewedBy: null,
      adminNote: '',
    );

    await docRef.set(request.toMap(forCreate: true));
    return request;
  }

  Future<PaymentRequest?> getById(String requestId) async {
    final doc = await _requestsRef.doc(requestId).get();
    if (!doc.exists) {
      return null;
    }
    return PaymentRequest.fromFirestore(doc);
  }

  Future<Paged<PaymentRequest>> listForUser({
    required String userId,
    Paged<PaymentRequest>? previousPage,
  }) {
    final query = _requestsRef
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true);

    if (previousPage == null) {
      return Paged.fetchFirstPage<PaymentRequest>(
        query: query,
        fromDoc: PaymentRequest.fromFirestore,
      );
    }
    return Paged.fetchNextPage<PaymentRequest>(
      query: query,
      previous: previousPage,
      fromDoc: PaymentRequest.fromFirestore,
    );
  }

  Future<Paged<PaymentRequest>> listForAdmin({
    PaymentRequestStatus? status,
    Paged<PaymentRequest>? previousPage,
  }) {
    Query<Map<String, dynamic>> query = _requestsRef;
    if (status != null) {
      query = query.where('status', isEqualTo: status.name);
    }
    query = query.orderBy('createdAt', descending: true);

    if (previousPage == null) {
      return Paged.fetchFirstPage<PaymentRequest>(
        query: query,
        fromDoc: PaymentRequest.fromFirestore,
      );
    }
    return Paged.fetchNextPage<PaymentRequest>(
      query: query,
      previous: previousPage,
      fromDoc: PaymentRequest.fromFirestore,
    );
  }

  /// Admin-only approval/rejection of a payment request, updating user plan
  /// or featured listing and notifying the user in ONE [WriteBatch].
  Future<void> reviewByAdmin({
    required PaymentRequest request,
    required String adminUid,
    required bool approve,
    String adminNote = '',
    DateTime? planOrFeatureExpiry,
    required String notificationTitle,
    required String notificationBody,
  }) async {
    final batch = _firestore.batch();
    batch.update(_requestsRef.doc(request.id), <String, dynamic>{
      'status': approve
          ? PaymentRequestStatus.approved.name
          : PaymentRequestStatus.rejected.name,
      'reviewedBy': adminUid,
      'reviewedAt': FieldValue.serverTimestamp(),
      'adminNote': adminNote.trim(),
    });

    if (approve) {
      final expiry =
          planOrFeatureExpiry ?? DateTime.now().add(const Duration(days: 30));
      if (request.requestedPlan == RequestedPlan.featured &&
          request.equipmentId != null) {
        batch.update(_equipmentRef.doc(request.equipmentId!), <String, dynamic>{
          'isFeatured': true,
          'featuredUntil': Timestamp.fromDate(expiry),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      } else {
        batch.update(_usersRef.doc(request.userId), <String, dynamic>{
          'plan': request.requestedPlan.name,
          'planExpiry': Timestamp.fromDate(expiry),
        });
      }
    }

    var allowPlanNotif = true;
    try {
      final targetDoc = await _usersRef.doc(request.userId).get();
      final prefs = targetDoc.data()?['notificationPrefs'];
      if (prefs is Map) {
        allowPlanNotif = prefs['plan'] as bool? ?? true;
      }
    } catch (_) {}

    if (allowPlanNotif) {
      final notifRef = _usersRef
          .doc(request.userId)
          .collection('notifications')
          .doc();
      final notif = NotificationItem(
        id: notifRef.id,
        fromUid: adminUid,
        title: notificationTitle.trim(),
        body: notificationBody.trim(),
        type: approve
            ? NotificationType.planActive
            : NotificationType.planRejected,
        deepLink: '/plans',
        read: false,
      );
      batch.set(notifRef, notif.toMap(forCreate: true));
    }

    await batch.commit();
  }
}
