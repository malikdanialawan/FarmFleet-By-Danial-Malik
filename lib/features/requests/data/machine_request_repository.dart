import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:farmfleet/core/utils/paged.dart';
import 'package:farmfleet/features/notifications/domain/notification_item.dart';
import 'package:farmfleet/features/requests/domain/machine_request.dart';
import 'package:farmfleet/features/requests/domain/machine_response.dart';

class MachineRequestRepository {
  MachineRequestRepository({
    required FirebaseFirestore firestore,
  }) : _firestore = firestore;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _requestsRef =>
      _firestore.collection('machineRequests');

  CollectionReference<Map<String, dynamic>> _responsesRef(String requestId) =>
      _requestsRef.doc(requestId).collection('responses');

  Future<MachineRequest> createRequest({
    required String renterId,
    required String renterName,
    required String category,
    required String city,
    required int days,
    String? note,
  }) async {
    if (days < 1 || days > 90) {
      throw ArgumentError.value(days, 'days', 'Must be between 1 and 90.');
    }
    final trimmedNote = note?.trim();
    if (trimmedNote != null && trimmedNote.length > 300) {
      throw ArgumentError.value(
        note,
        'note',
        'Must be at most 300 characters.',
      );
    }

    final docRef = _requestsRef.doc();
    final request = MachineRequest(
      id: docRef.id,
      renterId: renterId,
      renterName: renterName,
      category: category,
      city: city,
      days: days,
      note: trimmedNote,
      status: MachineRequestStatus.open,
    );
    await docRef.set(request.toMap(forCreate: true));
    return request;
  }

  Future<MachineRequest?> getById(String requestId) async {
    final doc = await _requestsRef.doc(requestId).get();
    if (!doc.exists) {
      return null;
    }
    return MachineRequest.fromFirestore(doc);
  }

  Future<Paged<MachineRequest>> browseOpen({
    String? category,
    String? city,
    Paged<MachineRequest>? previousPage,
  }) {
    Query<Map<String, dynamic>> query = _requestsRef.where(
      'status',
      isEqualTo: MachineRequestStatus.open.name,
    );

    final trimmedCategory = category?.trim();
    if (trimmedCategory != null && trimmedCategory.isNotEmpty) {
      query = query.where('category', isEqualTo: trimmedCategory);
    }
    final trimmedCity = city?.trim();
    if (trimmedCity != null && trimmedCity.isNotEmpty) {
      query = query.where('city', isEqualTo: trimmedCity);
    }

    query = query.orderBy('createdAt', descending: true);

    if (previousPage == null) {
      return Paged.fetchFirstPage<MachineRequest>(
        query: query,
        fromDoc: MachineRequest.fromFirestore,
      );
    }
    return Paged.fetchNextPage<MachineRequest>(
      query: query,
      previous: previousPage,
      fromDoc: MachineRequest.fromFirestore,
    );
  }

  Future<Paged<MachineRequest>> listForRenter({
    required String renterId,
    Paged<MachineRequest>? previousPage,
  }) {
    final query = _requestsRef
        .where('renterId', isEqualTo: renterId)
        .orderBy('createdAt', descending: true);

    if (previousPage == null) {
      return Paged.fetchFirstPage<MachineRequest>(
        query: query,
        fromDoc: MachineRequest.fromFirestore,
      );
    }
    return Paged.fetchNextPage<MachineRequest>(
      query: query,
      previous: previousPage,
      fromDoc: MachineRequest.fromFirestore,
    );
  }

  /// Renter closes or marks a request fulfilled (`hasOnly(['status', 'updatedAt'])`).
  Future<void> updateStatus({
    required String requestId,
    required MachineRequestStatus status,
  }) async {
    if (status == MachineRequestStatus.open) {
      throw ArgumentError.value(
        status,
        'status',
        'Renter can only transition status to closed or fulfilled.',
      );
    }
    await _requestsRef.doc(requestId).update(<String, dynamic>{
      'status': status.name,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteRequest(String requestId) async {
    await _requestsRef.doc(requestId).delete();
  }

  /// Adds an owner's response to an open request AND writes the `request_response`
  /// notification to [requestRenterId] in the SAME [WriteBatch].
  Future<MachineResponse> addResponse({
    required String requestId,
    required String requestRenterId,
    required String responderId,
    required String responderName,
    required String message,
    int? priceOffer,
    String? equipmentId,
    required String notificationTitle,
    required String notificationBody,
  }) async {
    final trimmedMessage = message.trim();
    if (trimmedMessage.isEmpty || trimmedMessage.length > 300) {
      throw ArgumentError.value(
        message,
        'message',
        'Must be 1..300 characters.',
      );
    }

    final responseRef = _responsesRef(requestId).doc();
    final response = MachineResponse(
      id: responseRef.id,
      responderId: responderId,
      responderName: responderName,
      message: trimmedMessage,
      priceOffer: priceOffer,
      equipmentId: equipmentId,
    );

    final notifRef = _firestore
        .collection('users')
        .doc(requestRenterId)
        .collection('notifications')
        .doc();
    final notif = NotificationItem(
      id: notifRef.id,
      fromUid: responderId,
      title: notificationTitle.trim(),
      body: notificationBody.trim(),
      type: NotificationType.requestResponse,
      requestId: requestId,
      deepLink: '/requests/$requestId',
      read: false,
    );

    final batch = _firestore.batch();
    batch.set(responseRef, response.toMap(forCreate: true));
    batch.set(notifRef, notif.toMap(forCreate: true));
    await batch.commit();
    return response;
  }

  /// Lists all responses on [requestId] (accessible to the request's renter or admin).
  Future<Paged<MachineResponse>> listResponsesForRenter({
    required String requestId,
    Paged<MachineResponse>? previousPage,
  }) {
    final query = _responsesRef(
      requestId,
    ).orderBy('createdAt', descending: true);
    if (previousPage == null) {
      return Paged.fetchFirstPage<MachineResponse>(
        query: query,
        fromDoc: MachineResponse.fromFirestore,
      );
    }
    return Paged.fetchNextPage<MachineResponse>(
      query: query,
      previous: previousPage,
      fromDoc: MachineResponse.fromFirestore,
    );
  }

  /// Lists [responderId]'s own responses on [requestId].
  Future<Paged<MachineResponse>> listResponsesByResponder({
    required String requestId,
    required String responderId,
    Paged<MachineResponse>? previousPage,
  }) {
    final query = _responsesRef(requestId)
        .where('responderId', isEqualTo: responderId)
        .orderBy('createdAt', descending: true);

    if (previousPage == null) {
      return Paged.fetchFirstPage<MachineResponse>(
        query: query,
        fromDoc: MachineResponse.fromFirestore,
      );
    }
    return Paged.fetchNextPage<MachineResponse>(
      query: query,
      previous: previousPage,
      fromDoc: MachineResponse.fromFirestore,
    );
  }

  Future<void> deleteResponse({
    required String requestId,
    required String responseId,
  }) async {
    await _responsesRef(requestId).doc(responseId).delete();
  }
}
