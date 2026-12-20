import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:farmfleet/core/utils/paged.dart';
import 'package:farmfleet/features/bookings/domain/dispute.dart';

class DisputeRepository {
  DisputeRepository({
    required FirebaseFirestore firestore,
  }) : _firestore = firestore;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _disputesRef =>
      _firestore.collection('disputes');

  Future<Dispute> create({
    required String bookingId,
    required String raisedBy,
    required String reason,
    String? description,
  }) async {
    final trimmedDesc = description?.trim();
    if (trimmedDesc != null && trimmedDesc.length > 500) {
      throw ArgumentError.value(
        description,
        'description',
        'Must be at most 500 characters.',
      );
    }

    final docRef = _disputesRef.doc();
    final dispute = Dispute(
      id: docRef.id,
      bookingId: bookingId,
      raisedBy: raisedBy,
      reason: reason.trim(),
      description: trimmedDesc,
      status: DisputeStatus.open,
    );
    await docRef.set(dispute.toMap(forCreate: true));
    return dispute;
  }

  Future<Dispute?> getById(String disputeId) async {
    final doc = await _disputesRef.doc(disputeId).get();
    if (!doc.exists) {
      return null;
    }
    return Dispute.fromFirestore(doc);
  }

  Future<Paged<Dispute>> listByRaiser({
    required String raisedBy,
    Paged<Dispute>? previousPage,
  }) {
    final query = _disputesRef
        .where('raisedBy', isEqualTo: raisedBy)
        .orderBy('createdAt', descending: true);

    if (previousPage == null) {
      return Paged.fetchFirstPage<Dispute>(
        query: query,
        fromDoc: Dispute.fromFirestore,
      );
    }
    return Paged.fetchNextPage<Dispute>(
      query: query,
      previous: previousPage,
      fromDoc: Dispute.fromFirestore,
    );
  }

  Future<Paged<Dispute>> listForBooking({
    required String bookingId,
    Paged<Dispute>? previousPage,
  }) {
    final query = _disputesRef
        .where('bookingId', isEqualTo: bookingId)
        .orderBy('createdAt', descending: true);

    if (previousPage == null) {
      return Paged.fetchFirstPage<Dispute>(
        query: query,
        fromDoc: Dispute.fromFirestore,
      );
    }
    return Paged.fetchNextPage<Dispute>(
      query: query,
      previous: previousPage,
      fromDoc: Dispute.fromFirestore,
    );
  }

  Future<Paged<Dispute>> listForAdmin({
    DisputeStatus? status,
    Paged<Dispute>? previousPage,
  }) {
    Query<Map<String, dynamic>> query = _disputesRef;
    if (status != null) {
      query = query.where('status', isEqualTo: status.name);
    }
    query = query.orderBy('createdAt', descending: true);

    if (previousPage == null) {
      return Paged.fetchFirstPage<Dispute>(
        query: query,
        fromDoc: Dispute.fromFirestore,
      );
    }
    return Paged.fetchNextPage<Dispute>(
      query: query,
      previous: previousPage,
      fromDoc: Dispute.fromFirestore,
    );
  }

  /// Admin-only resolution of a dispute.
  Future<void> updateStatusByAdmin({
    required String disputeId,
    required DisputeStatus status,
    String? adminNote,
  }) async {
    final trimmedNote = adminNote?.trim();
    await _disputesRef.doc(disputeId).update(<String, dynamic>{
      'status': status.name,
      if (trimmedNote != null) 'adminNote': trimmedNote,
    });
  }
}
