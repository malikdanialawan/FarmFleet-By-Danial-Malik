import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

enum NotificationType {
  bookingRequest('booking_request'),
  bookingAccepted('booking_accepted'),
  bookingRejected('booking_rejected'),
  bookingCancelled('booking_cancelled'),
  bookingStarted('booking_started'),
  bookingReturned('booking_returned'),
  bookingCompleted('booking_completed'),
  paymentMarked('payment_marked'),
  paymentReceived('payment_received'),
  review('review'),
  planActive('plan_active'),
  planRejected('plan_rejected'),
  planExpiry('plan_expiry'),
  requestResponse('request_response'),
  broadcast('broadcast');

  const NotificationType(this.value);
  final String value;

  static NotificationType fromString(String? raw) {
    for (final candidate in NotificationType.values) {
      if (candidate.value == raw) {
        return candidate;
      }
    }
    return NotificationType.broadcast;
  }

  /// Maps this notification type to the corresponding `users/{uid}.notificationPrefs` key,
  /// or `null` for admin broadcasts which are always delivered.
  String? get prefKey {
    return switch (this) {
      NotificationType.bookingRequest ||
      NotificationType.bookingAccepted ||
      NotificationType.bookingRejected ||
      NotificationType.bookingCancelled ||
      NotificationType.bookingStarted ||
      NotificationType.bookingReturned ||
      NotificationType.bookingCompleted ||
      NotificationType.requestResponse => 'booking',
      NotificationType.paymentMarked ||
      NotificationType.paymentReceived => 'payment',
      NotificationType.review => 'review',
      NotificationType.planActive ||
      NotificationType.planRejected ||
      NotificationType.planExpiry => 'plan',
      NotificationType.broadcast => null,
    };
  }
}

@immutable
class NotificationItem {
  const NotificationItem({
    required this.id,
    required this.fromUid,
    required this.title,
    required this.body,
    required this.type,
    this.bookingId,
    this.requestId,
    required this.deepLink,
    this.read = false,
    this.createdAt,
  });

  final String id;
  final String fromUid;
  final String title;
  final String body;
  final NotificationType type;
  final String? bookingId;
  final String? requestId;
  final String deepLink;
  final bool read;
  final DateTime? createdAt;

  factory NotificationItem.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    return NotificationItem(
      id: doc.id,
      fromUid: data['fromUid'] as String? ?? '',
      title: data['title'] as String? ?? '',
      body: data['body'] as String? ?? '',
      type: NotificationType.fromString(data['type'] as String?),
      bookingId: data['bookingId'] as String?,
      requestId: data['requestId'] as String?,
      deepLink: data['deepLink'] as String? ?? '',
      read: data['read'] as bool? ?? false,
      createdAt: _parseDate(data['createdAt']),
    );
  }

  Map<String, dynamic> toMap({bool forCreate = false}) {
    return <String, dynamic>{
      'fromUid': fromUid,
      'title': title.trim(),
      'body': body.trim(),
      'type': type.value,
      if (bookingId != null) 'bookingId': bookingId,
      if (requestId != null) 'requestId': requestId,
      'deepLink': deepLink,
      'read': read,
      'createdAt': (forCreate || createdAt == null)
          ? FieldValue.serverTimestamp()
          : Timestamp.fromDate(createdAt!),
    };
  }

  NotificationItem copyWith({
    String? id,
    String? fromUid,
    String? title,
    String? body,
    NotificationType? type,
    String? bookingId,
    bool clearBookingId = false,
    String? requestId,
    bool clearRequestId = false,
    String? deepLink,
    bool? read,
    DateTime? createdAt,
  }) {
    return NotificationItem(
      id: id ?? this.id,
      fromUid: fromUid ?? this.fromUid,
      title: title ?? this.title,
      body: body ?? this.body,
      type: type ?? this.type,
      bookingId: clearBookingId ? null : (bookingId ?? this.bookingId),
      requestId: clearRequestId ? null : (requestId ?? this.requestId),
      deepLink: deepLink ?? this.deepLink,
      read: read ?? this.read,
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
