import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

enum DisputeStatus {
  open,
  resolved,
  rejected;

  static DisputeStatus fromString(String? raw) {
    return switch (raw) {
      'resolved' => DisputeStatus.resolved,
      'rejected' => DisputeStatus.rejected,
      _ => DisputeStatus.open,
    };
  }
}

@immutable
class Dispute {
  const Dispute({
    required this.id,
    required this.bookingId,
    required this.raisedBy,
    required this.reason,
    this.description,
    this.status = DisputeStatus.open,
    this.adminNote,
    this.createdAt,
  });

  final String id;
  final String bookingId;
  final String raisedBy;
  final String reason;
  final String? description;
  final DisputeStatus status;
  final String? adminNote;
  final DateTime? createdAt;

  factory Dispute.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    return Dispute(
      id: doc.id,
      bookingId: data['bookingId'] as String? ?? '',
      raisedBy: data['raisedBy'] as String? ?? '',
      reason: data['reason'] as String? ?? '',
      description: data['description'] as String?,
      status: DisputeStatus.fromString(data['status'] as String?),
      adminNote: data['adminNote'] as String?,
      createdAt: _parseDate(data['createdAt']),
    );
  }

  /// Omits `description` and `adminNote` when null so
  /// `request.resource.data.get('description', '').size() <= 500` succeeds.
  Map<String, dynamic> toMap({bool forCreate = false}) {
    final trimmedDesc = description?.trim();
    final trimmedNote = adminNote?.trim();
    return <String, dynamic>{
      'bookingId': bookingId,
      'raisedBy': raisedBy,
      'reason': reason.trim(),
      if (trimmedDesc != null && trimmedDesc.isNotEmpty)
        'description': trimmedDesc,
      'status': status.name,
      if (trimmedNote != null && trimmedNote.isNotEmpty)
        'adminNote': trimmedNote,
      'createdAt': (forCreate || createdAt == null)
          ? FieldValue.serverTimestamp()
          : Timestamp.fromDate(createdAt!),
    };
  }

  Dispute copyWith({
    String? id,
    String? bookingId,
    String? raisedBy,
    String? reason,
    String? description,
    bool clearDescription = false,
    DisputeStatus? status,
    String? adminNote,
    bool clearAdminNote = false,
    DateTime? createdAt,
  }) {
    return Dispute(
      id: id ?? this.id,
      bookingId: bookingId ?? this.bookingId,
      raisedBy: raisedBy ?? this.raisedBy,
      reason: reason ?? this.reason,
      description: clearDescription ? null : (description ?? this.description),
      status: status ?? this.status,
      adminNote: clearAdminNote ? null : (adminNote ?? this.adminNote),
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
