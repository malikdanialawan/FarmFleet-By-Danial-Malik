import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:farmfleet/core/utils/paged.dart';
import 'package:farmfleet/features/notifications/domain/notification_item.dart';
import 'package:farmfleet/features/reviews/domain/review.dart';

class ReviewRepository {
  ReviewRepository({
    required FirebaseFirestore firestore,
  }) : _firestore = firestore;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _reviewsRef =>
      _firestore.collection('reviews');

  CollectionReference<Map<String, dynamic>> get _usersRef =>
      _firestore.collection('users');

  /// Creates `reviews/{bookingId}_{fromUserId}` and atomically increments
  /// `ratingSum`, `ratingCount`, and `lastReviewId` on `users/{toUserId}`
  /// (plus optional counterparty notification) in ONE [WriteBatch].
  Future<Review> createReview({
    required String bookingId,
    required String equipmentId,
    required String fromUserId,
    required String toUserId,
    required int rating,
    String? comment,
    String? notificationTitle,
    String? notificationBody,
  }) async {
    if (rating < 1 || rating > 5) {
      throw ArgumentError.value(rating, 'rating', 'Must be an int 1..5.');
    }
    final trimmedComment = comment?.trim();
    if (trimmedComment != null && trimmedComment.length > 300) {
      throw ArgumentError.value(
        comment,
        'comment',
        'Must be at most 300 characters.',
      );
    }

    final reviewId = Review.formatDocId(
      bookingId: bookingId,
      fromUserId: fromUserId,
    );
    final review = Review(
      id: reviewId,
      bookingId: bookingId,
      equipmentId: equipmentId,
      fromUserId: fromUserId,
      toUserId: toUserId,
      rating: rating,
      comment: trimmedComment,
      hidden: false,
    );

    final batch = _firestore.batch();
    batch.set(_reviewsRef.doc(reviewId), review.toMap(forCreate: true));
    batch.update(_usersRef.doc(toUserId), <String, dynamic>{
      'ratingSum': FieldValue.increment(rating),
      'ratingCount': FieldValue.increment(1),
      'lastReviewId': reviewId,
    });

    if (notificationTitle != null && notificationBody != null) {
      var allowNotif = true;
      try {
        final targetDoc = await _usersRef.doc(toUserId).get();
        final prefs = targetDoc.data()?['notificationPrefs'];
        if (prefs is Map) {
          allowNotif = prefs['review'] as bool? ?? true;
        }
      } catch (_) {}
      if (allowNotif) {
        final notifRef = _usersRef
            .doc(toUserId)
            .collection('notifications')
            .doc();
        final notif = NotificationItem(
          id: notifRef.id,
          fromUid: fromUserId,
          title: notificationTitle.trim(),
          body: notificationBody.trim(),
          type: NotificationType.review,
          bookingId: bookingId,
          deepLink: '/bookings/$bookingId',
          read: false,
        );
        batch.set(notifRef, notif.toMap(forCreate: true));
      }
    }

    await batch.commit();
    return review;
  }

  Future<Review?> getByBookingAndReviewer({
    required String bookingId,
    required String fromUserId,
  }) async {
    final reviewId = Review.formatDocId(
      bookingId: bookingId,
      fromUserId: fromUserId,
    );
    final doc = await _reviewsRef.doc(reviewId).get();
    if (!doc.exists) {
      return null;
    }
    return Review.fromFirestore(doc);
  }

  /// Paginated visible reviews for [toUserId] (`hidden == false` required by `firestore.rules`).
  Future<Paged<Review>> listForUser({
    required String toUserId,
    Paged<Review>? previousPage,
  }) {
    final query = _reviewsRef
        .where('toUserId', isEqualTo: toUserId)
        .where('hidden', isEqualTo: false)
        .orderBy('createdAt', descending: true);

    if (previousPage == null) {
      return Paged.fetchFirstPage<Review>(
        query: query,
        fromDoc: Review.fromFirestore,
      );
    }
    return Paged.fetchNextPage<Review>(
      query: query,
      previous: previousPage,
      fromDoc: Review.fromFirestore,
    );
  }

  /// Paginated visible reviews for [equipmentId] (`hidden == false` required by `firestore.rules`).
  Future<Paged<Review>> listForEquipment({
    required String equipmentId,
    Paged<Review>? previousPage,
  }) {
    final query = _reviewsRef
        .where('equipmentId', isEqualTo: equipmentId)
        .where('hidden', isEqualTo: false)
        .orderBy('createdAt', descending: true);

    if (previousPage == null) {
      return Paged.fetchFirstPage<Review>(
        query: query,
        fromDoc: Review.fromFirestore,
      );
    }
    return Paged.fetchNextPage<Review>(
      query: query,
      previous: previousPage,
      fromDoc: Review.fromFirestore,
    );
  }

  /// Fetches the latest [limit] (default 10) visible reviews for [equipmentId] on tap.
  Future<List<Review>> listLatestForEquipment({
    required String equipmentId,
    int limit = 10,
  }) async {
    final snap = await _reviewsRef
        .where('equipmentId', isEqualTo: equipmentId)
        .where('hidden', isEqualTo: false)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .get();
    return snap.docs.map(Review.fromFirestore).toList(growable: false);
  }
}
