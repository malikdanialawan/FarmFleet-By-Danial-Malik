import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

typedef AppFeedback = Feedback;

@immutable
class Feedback {
  const Feedback({
    required this.id,
    required this.userId,
    required this.category,
    required this.message,
    this.createdAt,
  });

  final String id;
  final String userId;
  final String category;
  final String message;
  final DateTime? createdAt;

  factory Feedback.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    return Feedback(
      id: doc.id,
      userId: data['userId'] as String? ?? '',
      category: data['category'] as String? ?? '',
      message: data['message'] as String? ?? '',
      createdAt: _parseDate(data['createdAt']),
    );
  }

  Map<String, dynamic> toMap({bool forCreate = false}) {
    return <String, dynamic>{
      'userId': userId,
      'category': category.trim(),
      'message': message.trim(),
      'createdAt': (forCreate || createdAt == null)
          ? FieldValue.serverTimestamp()
          : Timestamp.fromDate(createdAt!),
    };
  }

  Feedback copyWith({
    String? id,
    String? userId,
    String? category,
    String? message,
    DateTime? createdAt,
  }) {
    return Feedback(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      category: category ?? this.category,
      message: message ?? this.message,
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
