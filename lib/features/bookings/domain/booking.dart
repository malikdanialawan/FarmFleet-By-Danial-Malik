import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

enum BookingStatus {
  requested('requested'),
  accepted('accepted'),
  ongoing('ongoing'),
  returnedPending('returned-pending'),
  completed('completed'),
  rejected('rejected'),
  cancelled('cancelled');

  const BookingStatus(this.value);
  final String value;

  static BookingStatus fromString(String? raw) {
    return switch (raw) {
      'accepted' => BookingStatus.accepted,
      'ongoing' => BookingStatus.ongoing,
      'returned-pending' => BookingStatus.returnedPending,
      'completed' => BookingStatus.completed,
      'rejected' => BookingStatus.rejected,
      'cancelled' => BookingStatus.cancelled,
      _ => BookingStatus.requested,
    };
  }
}

enum RateBasis {
  day,
  acre,
  hour;

  static RateBasis fromString(String? raw) {
    return switch (raw) {
      'acre' => RateBasis.acre,
      'hour' => RateBasis.hour,
      _ => RateBasis.day,
    };
  }
}

enum PaymentMethod {
  cash,
  jazzcash,
  easypaisa,
  bank;

  static PaymentMethod fromString(String? raw) {
    return switch (raw) {
      'jazzcash' => PaymentMethod.jazzcash,
      'easypaisa' => PaymentMethod.easypaisa,
      'bank' => PaymentMethod.bank,
      _ => PaymentMethod.cash,
    };
  }
}

enum PaymentStatus {
  unpaid,
  pending,
  received;

  static PaymentStatus fromString(String? raw) {
    return switch (raw) {
      'pending' => PaymentStatus.pending,
      'received' => PaymentStatus.received,
      _ => PaymentStatus.unpaid,
    };
  }
}

@immutable
class Booking {
  const Booking({
    required this.id,
    required this.equipmentId,
    required this.equipmentTitle,
    required this.equipmentPhoto,
    required this.renterId,
    required this.renterName,
    required this.ownerId,
    required this.ownerName,
    this.status = BookingStatus.requested,
    required this.startDate,
    required this.endDate,
    required this.days,
    required this.rateBasis,
    required this.quantity,
    this.withOperator = false,
    this.transportCost = 0,
    this.depositAmount = 0,
    this.advanceAmount = 0,
    required this.totalCost,
    required this.paymentMethod,
    this.paymentStatus = PaymentStatus.unpaid,
    this.paymentReference,
    this.paidAmount,
    this.receiptUrl,
    required this.commissionRate,
    required this.commissionAmount,
    this.commissionPaid = false,
    this.commissionPaidAt,
    required this.referenceId,
    this.pickupNote = '',
    this.ownerPhone,
    this.renterPhone,
    this.pickupPhotos = const <String>[],
    this.returnPhotos = const <String>[],
    this.rejectReason,
    this.cancelReason,
    this.cancelledBy,
    this.acceptedAt,
    this.rejectedAt,
    this.cancelledAt,
    this.startedAt,
    this.returnedAt,
    this.completedAt,
    this.paymentMarkedAt,
    this.receivedAt,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String equipmentId;
  final String equipmentTitle;
  final String equipmentPhoto;
  final String renterId;
  final String renterName;
  final String ownerId;
  final String ownerName;
  final BookingStatus status;
  final DateTime startDate;
  final DateTime endDate;
  final int days;
  final RateBasis rateBasis;
  final num quantity;
  final bool withOperator;
  final int transportCost;
  final int depositAmount;
  final int advanceAmount;
  final int totalCost;
  final PaymentMethod paymentMethod;
  final PaymentStatus paymentStatus;
  final String? paymentReference;
  final int? paidAmount;
  final String? receiptUrl;
  final double commissionRate;
  final int commissionAmount;
  final bool commissionPaid;
  final DateTime? commissionPaidAt;
  final String referenceId;
  final String pickupNote;
  final String? ownerPhone;
  final String? renterPhone;
  final List<String> pickupPhotos;
  final List<String> returnPhotos;
  final String? rejectReason;
  final String? cancelReason;
  final String? cancelledBy;
  final DateTime? acceptedAt;
  final DateTime? rejectedAt;
  final DateTime? cancelledAt;
  final DateTime? startedAt;
  final DateTime? returnedAt;
  final DateTime? completedAt;
  final DateTime? paymentMarkedAt;
  final DateTime? receivedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory Booking.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};

    final rawPickup = data['pickupPhotos'];
    final pickupPhotos = rawPickup is List
        ? rawPickup.whereType<String>().toList(growable: false)
        : const <String>[];

    final rawReturn = data['returnPhotos'];
    final returnPhotos = rawReturn is List
        ? rawReturn.whereType<String>().toList(growable: false)
        : const <String>[];

    return Booking(
      id: doc.id,
      equipmentId: data['equipmentId'] as String? ?? '',
      equipmentTitle: data['equipmentTitle'] as String? ?? '',
      equipmentPhoto: data['equipmentPhoto'] as String? ?? '',
      renterId: data['renterId'] as String? ?? '',
      renterName: data['renterName'] as String? ?? '',
      ownerId: data['ownerId'] as String? ?? '',
      ownerName: data['ownerName'] as String? ?? '',
      status: BookingStatus.fromString(data['status'] as String?),
      startDate:
          _parseDate(data['startDate']) ??
          DateTime.fromMillisecondsSinceEpoch(0),
      endDate:
          _parseDate(data['endDate']) ??
          DateTime.fromMillisecondsSinceEpoch(0),
      days: (data['days'] as num?)?.toInt() ?? 1,
      rateBasis: RateBasis.fromString(data['rateBasis'] as String?),
      quantity: data['quantity'] as num? ?? 1,
      withOperator: data['withOperator'] as bool? ?? false,
      transportCost: (data['transportCost'] as num?)?.toInt() ?? 0,
      depositAmount: (data['depositAmount'] as num?)?.toInt() ?? 0,
      advanceAmount: (data['advanceAmount'] as num?)?.toInt() ?? 0,
      totalCost: (data['totalCost'] as num?)?.toInt() ?? 0,
      paymentMethod: PaymentMethod.fromString(data['paymentMethod'] as String?),
      paymentStatus: PaymentStatus.fromString(data['paymentStatus'] as String?),
      paymentReference: data['paymentReference'] as String?,
      paidAmount: (data['paidAmount'] as num?)?.toInt(),
      receiptUrl: data['receiptUrl'] as String?,
      commissionRate: (data['commissionRate'] as num?)?.toDouble() ?? 0.05,
      commissionAmount: (data['commissionAmount'] as num?)?.toInt() ?? 0,
      commissionPaid: data['commissionPaid'] as bool? ?? false,
      commissionPaidAt: _parseDate(data['commissionPaidAt']),
      referenceId: data['referenceId'] as String? ?? '',
      pickupNote: data['pickupNote'] as String? ?? '',
      ownerPhone: data['ownerPhone'] as String?,
      renterPhone: data['renterPhone'] as String?,
      pickupPhotos: pickupPhotos,
      returnPhotos: returnPhotos,
      rejectReason: data['rejectReason'] as String?,
      cancelReason: data['cancelReason'] as String?,
      cancelledBy: data['cancelledBy'] as String?,
      acceptedAt: _parseDate(data['acceptedAt']),
      rejectedAt: _parseDate(data['rejectedAt']),
      cancelledAt: _parseDate(data['cancelledAt']),
      startedAt: _parseDate(data['startedAt']),
      returnedAt: _parseDate(data['returnedAt']),
      completedAt: _parseDate(data['completedAt']),
      paymentMarkedAt: _parseDate(data['paymentMarkedAt']),
      receivedAt: _parseDate(data['receivedAt']),
      createdAt: _parseDate(data['createdAt']),
      updatedAt: _parseDate(data['updatedAt']),
    );
  }

  /// Serializes booking fields. When [forCreate] is true, `ownerPhone` and
  /// `renterPhone` are strictly omitted (`!('renterPhone' in b)` in `firestore.rules`)
  /// and server timestamps are used for `createdAt` and `updatedAt`.
  Map<String, dynamic> toMap({bool forCreate = false}) {
    return <String, dynamic>{
      'equipmentId': equipmentId,
      'equipmentTitle': equipmentTitle.trim(),
      'equipmentPhoto': equipmentPhoto.trim(),
      'renterId': renterId,
      'renterName': renterName.trim(),
      'ownerId': ownerId,
      'ownerName': ownerName.trim(),
      'status': status.value,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'days': days,
      'rateBasis': rateBasis.name,
      'quantity': quantity,
      'withOperator': withOperator,
      'transportCost': transportCost,
      'depositAmount': depositAmount,
      'advanceAmount': advanceAmount,
      'totalCost': totalCost,
      'paymentMethod': paymentMethod.name,
      'paymentStatus': paymentStatus.name,
      if (paymentReference != null) 'paymentReference': paymentReference,
      if (paidAmount != null) 'paidAmount': paidAmount,
      if (receiptUrl != null) 'receiptUrl': receiptUrl,
      'commissionRate': commissionRate,
      'commissionAmount': commissionAmount,
      'commissionPaid': commissionPaid,
      if (commissionPaidAt != null)
        'commissionPaidAt': Timestamp.fromDate(commissionPaidAt!),
      'referenceId': referenceId,
      'pickupNote': pickupNote.trim(),
      if (!forCreate && ownerPhone != null) 'ownerPhone': ownerPhone,
      if (!forCreate && renterPhone != null) 'renterPhone': renterPhone,
      'pickupPhotos': List<String>.from(pickupPhotos),
      'returnPhotos': List<String>.from(returnPhotos),
      if (rejectReason != null) 'rejectReason': rejectReason,
      if (cancelReason != null) 'cancelReason': cancelReason,
      if (cancelledBy != null) 'cancelledBy': cancelledBy,
      if (acceptedAt != null) 'acceptedAt': Timestamp.fromDate(acceptedAt!),
      if (rejectedAt != null) 'rejectedAt': Timestamp.fromDate(rejectedAt!),
      if (cancelledAt != null) 'cancelledAt': Timestamp.fromDate(cancelledAt!),
      if (startedAt != null) 'startedAt': Timestamp.fromDate(startedAt!),
      if (returnedAt != null) 'returnedAt': Timestamp.fromDate(returnedAt!),
      if (completedAt != null) 'completedAt': Timestamp.fromDate(completedAt!),
      if (paymentMarkedAt != null)
        'paymentMarkedAt': Timestamp.fromDate(paymentMarkedAt!),
      if (receivedAt != null) 'receivedAt': Timestamp.fromDate(receivedAt!),
      'createdAt': (forCreate || createdAt == null)
          ? FieldValue.serverTimestamp()
          : Timestamp.fromDate(createdAt!),
      'updatedAt': (forCreate || updatedAt == null)
          ? FieldValue.serverTimestamp()
          : Timestamp.fromDate(updatedAt!),
    };
  }

  Booking copyWith({
    String? id,
    String? equipmentId,
    String? equipmentTitle,
    String? equipmentPhoto,
    String? renterId,
    String? renterName,
    String? ownerId,
    String? ownerName,
    BookingStatus? status,
    DateTime? startDate,
    DateTime? endDate,
    int? days,
    RateBasis? rateBasis,
    num? quantity,
    bool? withOperator,
    int? transportCost,
    int? depositAmount,
    int? advanceAmount,
    int? totalCost,
    PaymentMethod? paymentMethod,
    PaymentStatus? paymentStatus,
    String? paymentReference,
    bool clearPaymentReference = false,
    int? paidAmount,
    bool clearPaidAmount = false,
    String? receiptUrl,
    bool clearReceiptUrl = false,
    double? commissionRate,
    int? commissionAmount,
    bool? commissionPaid,
    DateTime? commissionPaidAt,
    bool clearCommissionPaidAt = false,
    String? referenceId,
    String? pickupNote,
    String? ownerPhone,
    bool clearOwnerPhone = false,
    String? renterPhone,
    bool clearRenterPhone = false,
    List<String>? pickupPhotos,
    List<String>? returnPhotos,
    String? rejectReason,
    bool clearRejectReason = false,
    String? cancelReason,
    bool clearCancelReason = false,
    String? cancelledBy,
    bool clearCancelledBy = false,
    DateTime? acceptedAt,
    DateTime? rejectedAt,
    DateTime? cancelledAt,
    DateTime? startedAt,
    DateTime? returnedAt,
    DateTime? completedAt,
    DateTime? paymentMarkedAt,
    DateTime? receivedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Booking(
      id: id ?? this.id,
      equipmentId: equipmentId ?? this.equipmentId,
      equipmentTitle: equipmentTitle ?? this.equipmentTitle,
      equipmentPhoto: equipmentPhoto ?? this.equipmentPhoto,
      renterId: renterId ?? this.renterId,
      renterName: renterName ?? this.renterName,
      ownerId: ownerId ?? this.ownerId,
      ownerName: ownerName ?? this.ownerName,
      status: status ?? this.status,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      days: days ?? this.days,
      rateBasis: rateBasis ?? this.rateBasis,
      quantity: quantity ?? this.quantity,
      withOperator: withOperator ?? this.withOperator,
      transportCost: transportCost ?? this.transportCost,
      depositAmount: depositAmount ?? this.depositAmount,
      advanceAmount: advanceAmount ?? this.advanceAmount,
      totalCost: totalCost ?? this.totalCost,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      paymentReference: clearPaymentReference
          ? null
          : (paymentReference ?? this.paymentReference),
      paidAmount: clearPaidAmount ? null : (paidAmount ?? this.paidAmount),
      receiptUrl: clearReceiptUrl ? null : (receiptUrl ?? this.receiptUrl),
      commissionRate: commissionRate ?? this.commissionRate,
      commissionAmount: commissionAmount ?? this.commissionAmount,
      commissionPaid: commissionPaid ?? this.commissionPaid,
      commissionPaidAt: clearCommissionPaidAt
          ? null
          : (commissionPaidAt ?? this.commissionPaidAt),
      referenceId: referenceId ?? this.referenceId,
      pickupNote: pickupNote ?? this.pickupNote,
      ownerPhone: clearOwnerPhone ? null : (ownerPhone ?? this.ownerPhone),
      renterPhone: clearRenterPhone ? null : (renterPhone ?? this.renterPhone),
      pickupPhotos: pickupPhotos ?? this.pickupPhotos,
      returnPhotos: returnPhotos ?? this.returnPhotos,
      rejectReason: clearRejectReason
          ? null
          : (rejectReason ?? this.rejectReason),
      cancelReason: clearCancelReason
          ? null
          : (cancelReason ?? this.cancelReason),
      cancelledBy: clearCancelledBy ? null : (cancelledBy ?? this.cancelledBy),
      acceptedAt: acceptedAt ?? this.acceptedAt,
      rejectedAt: rejectedAt ?? this.rejectedAt,
      cancelledAt: cancelledAt ?? this.cancelledAt,
      startedAt: startedAt ?? this.startedAt,
      returnedAt: returnedAt ?? this.returnedAt,
      completedAt: completedAt ?? this.completedAt,
      paymentMarkedAt: paymentMarkedAt ?? this.paymentMarkedAt,
      receivedAt: receivedAt ?? this.receivedAt,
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
