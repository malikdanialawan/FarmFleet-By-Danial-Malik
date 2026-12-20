import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:farmfleet/features/bookings/domain/booking.dart';
import 'package:flutter/foundation.dart';

enum RequestedPlan {
  plus,
  pro,
  featured;

  static RequestedPlan fromString(String? raw) {
    return switch (raw) {
      'pro' => RequestedPlan.pro,
      'featured' => RequestedPlan.featured,
      _ => RequestedPlan.plus,
    };
  }
}

enum PaymentRequestStatus {
  pending,
  approved,
  rejected;

  static PaymentRequestStatus fromString(String? raw) {
    return switch (raw) {
      'approved' => PaymentRequestStatus.approved,
      'rejected' => PaymentRequestStatus.rejected,
      _ => PaymentRequestStatus.pending,
    };
  }
}

@immutable
class PaymentRequest {
  const PaymentRequest({
    required this.id,
    required this.userId,
    required this.requestedPlan,
    this.equipmentId,
    required this.amount,
    required this.method,
    required this.transactionId,
    this.screenshotUrl,
    this.status = PaymentRequestStatus.pending,
    this.reviewedBy,
    this.reviewedAt,
    this.adminNote = '',
    this.createdAt,
  });

  final String id;
  final String userId;
  final RequestedPlan requestedPlan;
  final String? equipmentId;
  final int amount;
  final PaymentMethod method;
  final String transactionId;
  final String? screenshotUrl;
  final PaymentRequestStatus status;
  final String? reviewedBy;
  final DateTime? reviewedAt;
  final String adminNote;
  final DateTime? createdAt;

  factory PaymentRequest.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    return PaymentRequest(
      id: doc.id,
      userId: data['userId'] as String? ?? '',
      requestedPlan: RequestedPlan.fromString(data['requestedPlan'] as String?),
      equipmentId: data['equipmentId'] as String?,
      amount: (data['amount'] as num?)?.toInt() ?? 0,
      method: PaymentMethod.fromString(data['method'] as String?),
      transactionId: data['transactionId'] as String? ?? '',
      screenshotUrl: data['screenshotUrl'] as String?,
      status: PaymentRequestStatus.fromString(data['status'] as String?),
      reviewedBy: data['reviewedBy'] as String?,
      reviewedAt: _parseDate(data['reviewedAt']),
      adminNote: data['adminNote'] as String? ?? '',
      createdAt: _parseDate(data['createdAt']),
    );
  }

  /// Note: `reviewedBy` is explicitly written (even when `null`) because
  /// `firestore.rules` requires `request.resource.data.reviewedBy == null` on create.
  Map<String, dynamic> toMap({bool forCreate = false}) {
    return <String, dynamic>{
      'userId': userId,
      'requestedPlan': requestedPlan.name,
      if (equipmentId != null) 'equipmentId': equipmentId,
      'amount': amount,
      'method': method.name,
      'transactionId': transactionId.trim(),
      if (screenshotUrl != null) 'screenshotUrl': screenshotUrl,
      'status': status.name,
      'reviewedBy': forCreate ? null : reviewedBy,
      if (!forCreate && reviewedAt != null)
        'reviewedAt': Timestamp.fromDate(reviewedAt!),
      'adminNote': adminNote.trim(),
      'createdAt': (forCreate || createdAt == null)
          ? FieldValue.serverTimestamp()
          : Timestamp.fromDate(createdAt!),
    };
  }

  PaymentRequest copyWith({
    String? id,
    String? userId,
    RequestedPlan? requestedPlan,
    String? equipmentId,
    bool clearEquipmentId = false,
    int? amount,
    PaymentMethod? method,
    String? transactionId,
    String? screenshotUrl,
    bool clearScreenshotUrl = false,
    PaymentRequestStatus? status,
    String? reviewedBy,
    bool clearReviewedBy = false,
    DateTime? reviewedAt,
    bool clearReviewedAt = false,
    String? adminNote,
    DateTime? createdAt,
  }) {
    return PaymentRequest(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      requestedPlan: requestedPlan ?? this.requestedPlan,
      equipmentId: clearEquipmentId ? null : (equipmentId ?? this.equipmentId),
      amount: amount ?? this.amount,
      method: method ?? this.method,
      transactionId: transactionId ?? this.transactionId,
      screenshotUrl: clearScreenshotUrl
          ? null
          : (screenshotUrl ?? this.screenshotUrl),
      status: status ?? this.status,
      reviewedBy: clearReviewedBy ? null : (reviewedBy ?? this.reviewedBy),
      reviewedAt: clearReviewedAt ? null : (reviewedAt ?? this.reviewedAt),
      adminNote: adminNote ?? this.adminNote,
      createdAt: createdAt ?? this.createdAt,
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
