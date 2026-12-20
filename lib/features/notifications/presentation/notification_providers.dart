import 'package:farmfleet/core/data/data_providers.dart';
import 'package:farmfleet/core/l10n/locale_provider.dart';
import 'package:farmfleet/core/services/local_notification_service.dart';
import 'package:farmfleet/core/utils/app_formatters.dart';
import 'package:farmfleet/features/auth/presentation/auth_providers.dart';
import 'package:farmfleet/features/notifications/data/notification_repository.dart';
import 'package:farmfleet/features/notifications/domain/notification_item.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Allowed real-time listener on the signed-in user's own notifications (`limit 20`, Rule 4).
final recentNotificationsStreamProvider =
    StreamProvider<List<NotificationItem>>((ref) {
      final uid = ref.watch(authStateProvider).value?.uid;
      if (uid == null || uid.isEmpty) {
        return Stream<List<NotificationItem>>.value(
          const <NotificationItem>[],
        );
      }
      return ref
          .watch(notificationRepositoryProvider)
          .watchRecent(uid, limit: NotificationRepository.maxRealtimeLimit);
    });

/// Unread notification badge count derived from [recentNotificationsStreamProvider].
final unreadNotificationsCountProvider = Provider<int>((ref) {
  final recent = ref.watch(recentNotificationsStreamProvider).value;
  if (recent == null || recent.isEmpty) {
    return 0;
  }
  var unread = 0;
  for (final item in recent) {
    if (!item.read) {
      unread++;
    }
  }
  return unread;
});

/// Watches [recentNotificationsStreamProvider] inside the active shell to:
/// 1. Request Android 13+ local notification permission once signed in.
/// 2. Fire a local device notification whenever a genuinely new unread doc appears.
/// 3. Schedule the 24h-before-start reminder when a `booking_accepted` notification arrives.
class NotificationRealtimeBridge {
  NotificationRealtimeBridge(this._ref);

  final WidgetRef _ref;
  String? _seededUid;
  final Set<String> _seenIds = <String>{};

  void handleSnapshot({
    required String? uid,
    required List<NotificationItem>? items,
    required String Function(String machine, String refId, String date)
    reminderBodyBuilder,
    required String reminderTitle,
  }) {
    if (uid == null || uid.isEmpty || items == null) {
      _seededUid = null;
      _seenIds.clear();
      return;
    }

    final localService = _ref.read(localNotificationServiceProvider);
    localService.requestPermissionIfNeeded();

    if (_seededUid != uid) {
      _seededUid = uid;
      _seenIds
        ..clear()
        ..addAll(items.map((e) => e.id));
      return;
    }

    for (final item in items) {
      final isNew = _seenIds.add(item.id);
      if (isNew && !item.read) {
        localService.showInstant(
          notificationId: item.id,
          title: item.title,
          body: item.body,
          deepLink: item.deepLink,
        );

        if (item.type == NotificationType.bookingAccepted &&
            item.bookingId != null &&
            item.bookingId!.isNotEmpty) {
          _scheduleAcceptedBookingReminder(
            bookingId: item.bookingId!,
            reminderTitle: reminderTitle,
            reminderBodyBuilder: reminderBodyBuilder,
          );
        }
      }
    }
  }

  Future<void> _scheduleAcceptedBookingReminder({
    required String bookingId,
    required String reminderTitle,
    required String Function(String machine, String refId, String date)
    reminderBodyBuilder,
  }) async {
    try {
      final booking = await _ref
          .read(bookingRepositoryProvider)
          .getById(bookingId);
      if (booking == null) return;
      final prefs = _ref.read(sharedPreferencesProvider);
      await _ref.read(localNotificationServiceProvider).schedule24hBeforeStart(
            bookingId: booking.id,
            startDate: booking.startDate,
            title: reminderTitle,
            body: reminderBodyBuilder(
              booking.equipmentTitle,
              booking.referenceId,
              AppFormatters.formatDate(booking.startDate),
            ),
            prefs: prefs,
          );
    } catch (_) {
      // Ignore background reminder errors.
    }
  }
}
