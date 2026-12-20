import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

@immutable
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.fromUid,
    required this.text,
    this.createdAt,
  });

  final String id;
  final String fromUid;
  final String text;
  final DateTime? createdAt;

  factory ChatMessage.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    return ChatMessage(
      id: doc.id,
      fromUid: data['fromUid'] as String? ?? '',
      text: data['text'] as String? ?? '',
      createdAt: _parseDate(data['createdAt']),
    );
  }

  Map<String, dynamic> toMap({bool forCreate = false}) {
    return <String, dynamic>{
      'fromUid': fromUid,
      'text': text.trim(),
      'createdAt': (forCreate || createdAt == null)
          ? FieldValue.serverTimestamp()
          : Timestamp.fromDate(createdAt!),
    };
  }

  ChatMessage copyWith({
    String? id,
    String? fromUid,
    String? text,
    DateTime? createdAt,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      fromUid: fromUid ?? this.fromUid,
      text: text ?? this.text,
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
