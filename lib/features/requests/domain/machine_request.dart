import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

enum MachineRequestStatus {
  open,
  closed,
  fulfilled;

  static MachineRequestStatus fromString(String? raw) {
    return switch (raw) {
      'closed' => MachineRequestStatus.closed,
      'fulfilled' => MachineRequestStatus.fulfilled,
      _ => MachineRequestStatus.open,
    };
  }
}

@immutable
class MachineRequest {
  const MachineRequest({
    required this.id,
    required this.renterId,
    required this.renterName,
    required this.category,
    required this.city,
    required this.days,
    this.note,
    this.status = MachineRequestStatus.open,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String renterId;
  final String renterName;
  final String category;
  final String city;
  final int days;
  final String? note;
  final MachineRequestStatus status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory MachineRequest.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    return MachineRequest(
      id: doc.id,
      renterId: data['renterId'] as String? ?? '',
      renterName: data['renterName'] as String? ?? '',
      category: data['category'] as String? ?? '',
      city: data['city'] as String? ?? '',
      days: (data['days'] as num?)?.toInt() ?? 1,
      note: data['note'] as String?,
      status: MachineRequestStatus.fromString(data['status'] as String?),
      createdAt: _parseDate(data['createdAt']),
      updatedAt: _parseDate(data['updatedAt']),
    );
  }

  /// Omits `note` when null so `request.resource.data.get('note', '').size() <= 300`
  /// in `firestore.rules` evaluates cleanly.
  Map<String, dynamic> toMap({bool forCreate = false}) {
    final trimmedNote = note?.trim();
    return <String, dynamic>{
      'renterId': renterId,
      'renterName': renterName.trim(),
      'category': category.trim(),
      'city': city.trim(),
      'days': days,
      if (trimmedNote != null && trimmedNote.isNotEmpty) 'note': trimmedNote,
      'status': status.name,
      'createdAt': (forCreate || createdAt == null)
          ? FieldValue.serverTimestamp()
          : Timestamp.fromDate(createdAt!),
      'updatedAt': (forCreate || updatedAt == null)
          ? FieldValue.serverTimestamp()
          : Timestamp.fromDate(updatedAt!),
    };
  }

  MachineRequest copyWith({
    String? id,
    String? renterId,
    String? renterName,
    String? category,
    String? city,
    int? days,
    String? note,
    bool clearNote = false,
    MachineRequestStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return MachineRequest(
      id: id ?? this.id,
      renterId: renterId ?? this.renterId,
      renterName: renterName ?? this.renterName,
      category: category ?? this.category,
      city: city ?? this.city,
      days: days ?? this.days,
      note: clearNote ? null : (note ?? this.note),
      status: status ?? this.status,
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
