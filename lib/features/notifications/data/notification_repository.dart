import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:farmfleet/core/utils/paged.dart';
import 'package:farmfleet/features/notifications/domain/notification_item.dart';

class NotificationRepository {
  NotificationRepository({
    required FirebaseFirestore firestore,
  }) : _firestore = firestore;

  static const int maxRealtimeLimit = 20;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _notificationsRef(String uid) =>
      _firestore.collection('users').doc(uid).collection('notifications');

  /// Allowed real-time listener on own notifications (limit 20, AGENTS.md Rule 4).
  Stream<List<NotificationItem>> watchRecent(
    String uid, {
    int limit = maxRealtimeLimit,
  }) {
    final safeLimit = limit.clamp(1, maxRealtimeLimit);
    return _notificationsRef(uid)
        .orderBy('createdAt', descending: true)
        .limit(safeLimit)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(NotificationItem.fromFirestore)
              .toList(growable: false),
        );
  }

  /// Paginated notification history (limit 15, `startAfterDocument`, no listeners).
  Future<Paged<NotificationItem>> fetchPage({
    required String uid,
    Paged<NotificationItem>? previousPage,
  }) {
    final query = _notificationsRef(
      uid,
    ).orderBy('createdAt', descending: true);
    if (previousPage == null) {
      return Paged.fetchFirstPage<NotificationItem>(
        query: query,
        fromDoc: NotificationItem.fromFirestore,
      );
    }
    return Paged.fetchNextPage<NotificationItem>(
      query: query,
      previous: previousPage,
      fromDoc: NotificationItem.fromFirestore,
    );
  }

  /// Paginated notifications feed (latest 20 first, newest first, with `startAfterDocument`).
  Future<({
    List<NotificationItem> items,
    DocumentSnapshot<Map<String, dynamic>>? lastDoc,
    bool hasMore,
  })> fetchFeedBatch({
    required String uid,
    DocumentSnapshot<Map<String, dynamic>>? startAfterDoc,
    int limit = maxRealtimeLimit,
  }) async {
    Query<Map<String, dynamic>> query = _notificationsRef(uid)
        .orderBy('createdAt', descending: true);
    if (startAfterDoc != null) {
      query = query.startAfterDocument(startAfterDoc);
    }
    final snapshot = await query.limit(limit).get();
    final items = snapshot.docs
        .map(NotificationItem.fromFirestore)
        .toList(growable: false);
    return (
      items: items,
      lastDoc: snapshot.docs.isEmpty ? startAfterDoc : snapshot.docs.last,
      hasMore: snapshot.docs.length >= limit,
    );
  }

  /// Marks a single notification as read (`affectedKeys().hasOnly(['read'])`).
  Future<void> markAsRead({
    required String uid,
    required String notificationId,
  }) async {
    await _notificationsRef(uid).doc(notificationId).update(<String, dynamic>{
      'read': true,
    });
  }

  /// Marks a batch of unread notifications as read (`affectedKeys().hasOnly(['read'])`).
  Future<void> markBatchAsRead({
    required String uid,
    required Iterable<String> notificationIds,
  }) async {
    final ids = notificationIds.toList(growable: false);
    if (ids.isEmpty) {
      return;
    }
    final batch = _firestore.batch();
    for (final id in ids) {
      batch.update(_notificationsRef(uid).doc(id), <String, dynamic>{
        'read': true,
      });
    }
    await batch.commit();
  }

  Future<void> delete({
    required String uid,
    required String notificationId,
  }) async {
    await _notificationsRef(uid).doc(notificationId).delete();
  }

  /// Returns whether [targetUid] has enabled notifications for [type]
  /// in `users/{targetUid}.notificationPrefs` (defaults to `true`).
  Future<bool> isAllowedForUser({
    required String targetUid,
    required NotificationType type,
  }) async {
    final key = type.prefKey;
    if (key == null) return true;
    try {
      final doc = await _firestore.collection('users').doc(targetUid).get();
      final prefs = doc.data()?['notificationPrefs'];
      if (prefs is Map) {
        return prefs[key] as bool? ?? true;
      }
      return true;
    } catch (_) {
      return true;
    }
  }

  /// Writes a self-targeted `plan_expiry` notification permitted by `notifCreateOk`.
  Future<NotificationItem?> createPlanExpiryReminder({
    required String uid,
    required String title,
    required String body,
    String deepLink = '/plans',
  }) async {
    final allowed = await isAllowedForUser(
      targetUid: uid,
      type: NotificationType.planExpiry,
    );
    if (!allowed) return null;

    final docRef = _notificationsRef(uid).doc();
    final item = NotificationItem(
      id: docRef.id,
      fromUid: uid,
      title: title,
      body: body,
      type: NotificationType.planExpiry,
      deepLink: deepLink,
      read: false,
    );
    await docRef.set(item.toMap(forCreate: true));
    return item;
  }
}
