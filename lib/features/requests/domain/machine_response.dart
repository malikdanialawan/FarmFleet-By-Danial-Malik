import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

@immutable
class MachineResponse {
  const MachineResponse({
    required this.id,
    required this.responderId,
    required this.responderName,
    required this.message,
    this.priceOffer,
    this.equipmentId,
    this.createdAt,
  });

  final String id;
  final String responderId;
  final String responderName;
  final String message;
  final int? priceOffer;
  final String? equipmentId;
  final DateTime? createdAt;

  factory MachineResponse.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    return MachineResponse(
      id: doc.id,
      responderId: data['responderId'] as String? ?? '',
      responderName: data['responderName'] as String? ?? '',
      message: data['message'] as String? ?? '',
      priceOffer: (data['priceOffer'] as num?)?.toInt(),
      equipmentId: data['equipmentId'] as String?,
      createdAt: _parseDate(data['createdAt']),
    );
  }

  Map<String, dynamic> toMap({bool forCreate = false}) {
    return <String, dynamic>{
      'responderId': responderId,
      'responderName': responderName.trim(),
      'message': message.trim(),
      if (priceOffer != null) 'priceOffer': priceOffer,
      if (equipmentId != null && equipmentId!.trim().isNotEmpty)
        'equipmentId': equipmentId!.trim(),
      'createdAt': (forCreate || createdAt == null)
          ? FieldValue.serverTimestamp()
          : Timestamp.fromDate(createdAt!),
    };
  }

  MachineResponse copyWith({
    String? id,
    String? responderId,
    String? responderName,
    String? message,
    int? priceOffer,
    bool clearPriceOffer = false,
    String? equipmentId,
    bool clearEquipmentId = false,
    DateTime? createdAt,
  }) {
    return MachineResponse(
      id: id ?? this.id,
      responderId: responderId ?? this.responderId,
      responderName: responderName ?? this.responderName,
      message: message ?? this.message,
      priceOffer: clearPriceOffer ? null : (priceOffer ?? this.priceOffer),
      equipmentId: clearEquipmentId ? null : (equipmentId ?? this.equipmentId),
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
