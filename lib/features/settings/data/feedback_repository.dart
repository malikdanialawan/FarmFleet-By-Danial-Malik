import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:farmfleet/core/utils/paged.dart';
import 'package:farmfleet/features/settings/domain/feedback.dart';

class FeedbackRepository {
  FeedbackRepository({
    required FirebaseFirestore firestore,
  }) : _firestore = firestore;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _feedbackRef =>
      _firestore.collection('feedback');

  Future<Feedback> submit({
    required String userId,
    required String category,
    required String message,
  }) async {
    final trimmedMessage = message.trim();
    if (trimmedMessage.isEmpty || trimmedMessage.length > 1000) {
      throw ArgumentError.value(
        message,
        'message',
        'Must be 1..1000 characters.',
      );
    }

    final docRef = _feedbackRef.doc();
    final item = Feedback(
      id: docRef.id,
      userId: userId,
      category: category.trim(),
      message: trimmedMessage,
    );
    await docRef.set(item.toMap(forCreate: true));
    return item;
  }

  /// Admin-only paginated feedback list (`allow read: if isAdmin()`).
  Future<Paged<Feedback>> listForAdmin({
    String? category,
    Paged<Feedback>? previousPage,
  }) {
    Query<Map<String, dynamic>> query = _feedbackRef;
    final trimmedCategory = category?.trim();
    if (trimmedCategory != null && trimmedCategory.isNotEmpty) {
      query = query.where('category', isEqualTo: trimmedCategory);
    }
    query = query.orderBy('createdAt', descending: true);

    if (previousPage == null) {
      return Paged.fetchFirstPage<Feedback>(
        query: query,
        fromDoc: Feedback.fromFirestore,
      );
    }
    return Paged.fetchNextPage<Feedback>(
      query: query,
      previous: previousPage,
      fromDoc: Feedback.fromFirestore,
    );
  }

  Future<void> deleteByAdmin(String feedbackId) async {
    await _feedbackRef.doc(feedbackId).delete();
  }
}
