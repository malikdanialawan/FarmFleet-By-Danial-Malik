import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
// ignore: depend_on_referenced_packages
import 'package:timezone/data/latest.dart' as tz_data;
// ignore: depend_on_referenced_packages
import 'package:timezone/timezone.dart' as tz;

final localNotificationServiceProvider = Provider<LocalNotificationService>((
  ref,
) {
  final service = LocalNotificationService();
  ref.onDispose(service.dispose);
  return service;
});

class LocalNotificationService {
  LocalNotificationService({
    FlutterLocalNotificationsPlugin? plugin,
  }) : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const String _channelId = 'farmfleet_updates';
  static const String _channelName = 'FarmFleet Updates';
  static const String _reminderPrefPrefix = 'farmfleet_rem_24h_';

  final FlutterLocalNotificationsPlugin _plugin;
  final StreamController<String> _tapController =
      StreamController<String>.broadcast();

  bool _initialized = false;
  bool _permissionRequested = false;

  Stream<String> get tapStream => _tapController.stream;

  Future<void> initialize() async {
    if (_initialized || kIsWeb) {
      return;
    }
    try {
      tz_data.initializeTimeZones();
      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const darwinInit = DarwinInitializationSettings();
      const linuxInit = LinuxInitializationSettings(
        defaultActionName: 'Open',
      );
      const initSettings = InitializationSettings(
        android: androidInit,
        iOS: darwinInit,
        macOS: darwinInit,
        linux: linuxInit,
      );

      await _plugin.initialize(
        initSettings,
        onDidReceiveNotificationResponse: (NotificationResponse response) {
          final payload = response.payload?.trim();
          if (payload != null && payload.isNotEmpty) {
            _tapController.add(payload);
          }
        },
      );
      _initialized = true;
    } catch (_) {
      // Never block UI on platforms without local notification support.
    }
  }

  /// Requests Android 13+ (`POST_NOTIFICATIONS`) permission once per session.
  Future<void> requestPermissionIfNeeded() async {
    if (_permissionRequested || kIsWeb) {
      return;
    }
    _permissionRequested = true;
    await initialize();
    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        await _plugin
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>()
            ?.requestNotificationsPermission();
      } else if (defaultTargetPlatform == TargetPlatform.iOS) {
        await _plugin
            .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin>()
            ?.requestPermissions(alert: true, badge: true, sound: true);
      }
    } catch (_) {
      // Ignore permission request errors on unsupported devices/tests.
    }
  }

  NotificationDetails _defaultDetails() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );
  }

  Future<void> showInstant({
    required String notificationId,
    required String title,
    required String body,
    String? deepLink,
  }) async {
    if (kIsWeb) return;
    await initialize();
    try {
      final intId = notificationId.hashCode & 0x7fffffff;
      await _plugin.show(
        intId,
        title,
        body,
        _defaultDetails(),
        payload: deepLink,
      );
    } catch (_) {
      // Never block app flow if notification display fails.
    }
  }

  /// Schedules a local device reminder 24 hours before [startDate] once per [bookingId].
  Future<void> schedule24hBeforeStart({
    required String bookingId,
    required DateTime startDate,
    required String title,
    required String body,
    required SharedPreferences prefs,
  }) async {
    if (kIsWeb) return;
    final prefKey = '$_reminderPrefPrefix$bookingId';
    if (prefs.getBool(prefKey) == true) {
      return;
    }
    final reminderAt = startDate.subtract(const Duration(hours: 24));
    if (!reminderAt.isAfter(DateTime.now())) {
      return;
    }

    await initialize();
    try {
      final scheduledDate = tz.TZDateTime.from(reminderAt, tz.local);
      final intId = ('rem_$bookingId').hashCode & 0x7fffffff;
      await _plugin.zonedSchedule(
        intId,
        title,
        body,
        scheduledDate,
        _defaultDetails(),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: '/bookings/$bookingId',
      );
      await prefs.setBool(prefKey, true);
    } catch (_) {
      // Ignore scheduling failures gracefully.
    }
  }

  void dispose() {
    _tapController.close();
  }
}
