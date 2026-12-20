import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

enum ReportType {
  review,
  user,
  listing;

  static ReportType fromString(String? raw) {
    return switch (raw) {
      'user' => ReportType.user,
      'listing' => ReportType.listing,
      _ => ReportType.review,
    };
  }
}

enum ReportStatus {
  open,
  actioned,
  dismissed;

  static ReportStatus fromString(String? raw) {
    return switch (raw) {
      'actioned' => ReportStatus.actioned,
      'dismissed' => ReportStatus.dismissed,
      _ => ReportStatus.open,
    };
  }
}

@immutable
class Report {
  const Report({
    required this.id,
    required this.type,
    required this.targetId,
    required this.reporterId,
    required this.reason,
    this.status = ReportStatus.open,
    this.createdAt,
  });

  final String id;
  final ReportType type;
  final String targetId;
  final String reporterId;
  final String reason;
  final ReportStatus status;
  final DateTime? createdAt;

  factory Report.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    return Report(
      id: doc.id,
      type: ReportType.fromString(data['type'] as String?),
      targetId: data['targetId'] as String? ?? '',
      reporterId: data['reporterId'] as String? ?? '',
      reason: data['reason'] as String? ?? '',
      status: ReportStatus.fromString(data['status'] as String?),
      createdAt: _parseDate(data['createdAt']),
    );
  }

  Map<String, dynamic> toMap({bool forCreate = false}) {
    return <String, dynamic>{
      'type': type.name,
      'targetId': targetId,
      'reporterId': reporterId,
      'reason': reason.trim(),
      'status': status.name,
      'createdAt': (forCreate || createdAt == null)
          ? FieldValue.serverTimestamp()
          : Timestamp.fromDate(createdAt!),
    };
  }

  Report copyWith({
    String? id,
    ReportType? type,
    String? targetId,
    String? reporterId,
    String? reason,
    ReportStatus? status,
    DateTime? createdAt,
  }) {
    return Report(
      id: id ?? this.id,
      type: type ?? this.type,
      targetId: targetId ?? this.targetId,
      reporterId: reporterId ?? this.reporterId,
      reason: reason ?? this.reason,
      status: status ?? this.status,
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
