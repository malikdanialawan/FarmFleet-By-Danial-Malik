import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

@immutable
class Review {
  const Review({
    required this.id,
    required this.bookingId,
    required this.equipmentId,
    required this.fromUserId,
    required this.toUserId,
    required this.rating,
    this.comment,
    this.hidden = false,
    this.createdAt,
  });

  /// Document ID in format `"{bookingId}_{fromUserId}"`.
  final String id;
  final String bookingId;
  final String equipmentId;
  final String fromUserId;
  final String toUserId;
  final int rating;
  final String? comment;
  final bool hidden;
  final DateTime? createdAt;

  static String formatDocId({
    required String bookingId,
    required String fromUserId,
  }) => '${bookingId}_$fromUserId';

  factory Review.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    return Review(
      id: doc.id,
      bookingId: data['bookingId'] as String? ?? '',
      equipmentId: data['equipmentId'] as String? ?? '',
      fromUserId: data['fromUserId'] as String? ?? '',
      toUserId: data['toUserId'] as String? ?? '',
      rating: (data['rating'] as num?)?.toInt() ?? 5,
      comment: data['comment'] as String?,
      hidden: data['hidden'] as bool? ?? false,
      createdAt: _parseDate(data['createdAt']),
    );
  }

  /// Omits `comment` when null so `d.get('comment', '').size() <= 300` in
  /// `firestore.rules` evaluates cleanly.
  Map<String, dynamic> toMap({bool forCreate = false}) {
    final trimmedComment = comment?.trim();
    return <String, dynamic>{
      'bookingId': bookingId,
      'equipmentId': equipmentId,
      'fromUserId': fromUserId,
      'toUserId': toUserId,
      'rating': rating,
      if (trimmedComment != null && trimmedComment.isNotEmpty)
        'comment': trimmedComment,
      'hidden': hidden,
      'createdAt': (forCreate || createdAt == null)
          ? FieldValue.serverTimestamp()
          : Timestamp.fromDate(createdAt!),
    };
  }

  Review copyWith({
    String? id,
    String? bookingId,
    String? equipmentId,
    String? fromUserId,
    String? toUserId,
    int? rating,
    String? comment,
    bool clearComment = false,
    bool? hidden,
    DateTime? createdAt,
  }) {
    return Review(
      id: id ?? this.id,
      bookingId: bookingId ?? this.bookingId,
      equipmentId: equipmentId ?? this.equipmentId,
      fromUserId: fromUserId ?? this.fromUserId,
      toUserId: toUserId ?? this.toUserId,
      rating: rating ?? this.rating,
      comment: clearComment ? null : (comment ?? this.comment),
      hidden: hidden ?? this.hidden,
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
