import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:farmfleet/core/utils/paged.dart';
import 'package:farmfleet/features/bookings/domain/chat_message.dart';

class ChatRepository {
  ChatRepository({
    required FirebaseFirestore firestore,
  }) : _firestore = firestore;

  static const int maxRealtimeLimit = 50;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _messagesRef(String bookingId) =>
      _firestore.collection('bookings').doc(bookingId).collection('messages');

  /// Allowed real-time listener on the open booking's messages subcollection
  /// (limit 50) while the chat screen is open.
  Stream<List<ChatMessage>> watchMessages(
    String bookingId, {
    int limit = maxRealtimeLimit,
  }) {
    final safeLimit = limit.clamp(1, maxRealtimeLimit);
    return _messagesRef(bookingId)
        .orderBy('createdAt', descending: true)
        .limit(safeLimit)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(ChatMessage.fromFirestore)
              .toList(growable: false),
        );
  }

  /// Paginated message history (limit 15, `startAfterDocument`, no listeners).
  Future<Paged<ChatMessage>> fetchPage({
    required String bookingId,
    Paged<ChatMessage>? previousPage,
  }) {
    final query = _messagesRef(
      bookingId,
    ).orderBy('createdAt', descending: true);
    if (previousPage == null) {
      return Paged.fetchFirstPage<ChatMessage>(
        query: query,
        fromDoc: ChatMessage.fromFirestore,
      );
    }
    return Paged.fetchNextPage<ChatMessage>(
      query: query,
      previous: previousPage,
      fromDoc: ChatMessage.fromFirestore,
    );
  }

  /// Sends a chat message (`1..500` chars) on an active booking
  /// (`requested`, `accepted`, `ongoing`, or `returned-pending`).
  Future<ChatMessage> sendMessage({
    required String bookingId,
    required String fromUid,
    required String text,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || trimmed.length > 500) {
      throw ArgumentError.value(
        text,
        'text',
        'Chat message must be 1..500 characters.',
      );
    }

    final docRef = _messagesRef(bookingId).doc();
    final message = ChatMessage(
      id: docRef.id,
      fromUid: fromUid,
      text: trimmed,
    );
    await docRef.set(message.toMap(forCreate: true));
    return message;
  }
}
