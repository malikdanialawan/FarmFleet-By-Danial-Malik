import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

/// Generic cursor-based pagination result for Firestore queries.
///
/// Enforces AGENTS.md Rule 3: limit 15 with `startAfterDocument` and zero
/// real-time snapshot listeners.
@immutable
class Paged<T> {
  const Paged({
    required this.items,
    required this.lastPageItems,
    required this.lastDoc,
    required this.hasMore,
  });

  const Paged.empty()
    : items = const <Never>[],
      lastPageItems = const <Never>[],
      lastDoc = null,
      hasMore = false;

  static const int defaultLimit = 15;

  /// Accumulated items across all pages fetched so far.
  final List<T> items;

  /// Items returned in the most recently fetched page.
  final List<T> lastPageItems;

  /// Cursor pointing to the last Firestore document of the latest page.
  final DocumentSnapshot<Map<String, dynamic>>? lastDoc;

  /// Whether another page may exist in Firestore.
  final bool hasMore;

  bool get isEmpty => items.isEmpty;

  /// Fetches the first page (`limit` defaults to 15) without snapshot listeners.
  static Future<Paged<T>> fetchFirstPage<T>({
    required Query<Map<String, dynamic>> query,
    required T Function(DocumentSnapshot<Map<String, dynamic>> doc) fromDoc,
    int limit = defaultLimit,
    List<T> Function(List<T> pageItems)? transformPage,
  }) async {
    assert(limit > 0 && limit <= defaultLimit);
    final snapshot = await query.limit(limit).get();
    final rawItems = snapshot.docs.map(fromDoc).toList(growable: false);
    final pageItems = transformPage != null
        ? List<T>.unmodifiable(transformPage(rawItems))
        : List<T>.unmodifiable(rawItems);

    return Paged<T>(
      items: pageItems,
      lastPageItems: pageItems,
      lastDoc: snapshot.docs.isEmpty ? null : snapshot.docs.last,
      hasMore: snapshot.docs.length >= limit,
    );
  }

  /// Fetches the next page after [previous.lastDoc] (`limit` defaults to 15)
  /// and appends the newly fetched items to [previous.items].
  static Future<Paged<T>> fetchNextPage<T>({
    required Query<Map<String, dynamic>> query,
    required Paged<T> previous,
    required T Function(DocumentSnapshot<Map<String, dynamic>> doc) fromDoc,
    int limit = defaultLimit,
    List<T> Function(List<T> pageItems)? transformPage,
  }) async {
    assert(limit > 0 && limit <= defaultLimit);
    if (!previous.hasMore || previous.lastDoc == null) {
      return Paged<T>(
        items: previous.items,
        lastPageItems: const <Never>[],
        lastDoc: previous.lastDoc,
        hasMore: false,
      );
    }

    final snapshot = await query
        .startAfterDocument(previous.lastDoc!)
        .limit(limit)
        .get();
    final rawItems = snapshot.docs.map(fromDoc).toList(growable: false);
    final pageItems = transformPage != null
        ? List<T>.unmodifiable(transformPage(rawItems))
        : List<T>.unmodifiable(rawItems);

    final combined = List<T>.unmodifiable(<T>[
      ...previous.items,
      ...pageItems,
    ]);

    return Paged<T>(
      items: combined,
      lastPageItems: pageItems,
      lastDoc: snapshot.docs.isEmpty ? previous.lastDoc : snapshot.docs.last,
      hasMore: snapshot.docs.length >= limit,
    );
  }
}
