import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';

import '../core/constants/app_constants.dart';

class NotificationService {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;
  int _nextId = 100;

  Future<void> initialize() async {
    if (_initialized) return;

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidSettings);

    try {
      await _plugin.initialize(settings: initSettings);
      _initialized = true;
    } catch (e) {
      debugPrint('Notification initialization skipped: $e');
    }
  }

  Future<bool> isPermissionGranted() async {
    if (kIsWeb) return false;
    try {
      final status = await Permission.notification.status;
      return status.isGranted;
    } catch (_) {
      return false;
    }
  }

  Future<bool> requestPermission() async {
    if (kIsWeb) return false;
    try {
      final status = await Permission.notification.request();
      return status.isGranted;
    } catch (_) {
      return false;
    }
  }

  Future<bool> showAlert({
    required String title,
    required String body,
    bool playSound = true,
    String? payload,
  }) async {
    if (!_initialized) {
      await initialize();
    }
    if (!_initialized) return false;

    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        AppConstants.notificationChannelId,
        AppConstants.notificationChannelName,
        channelDescription: AppConstants.notificationChannelDescription,
        importance: Importance.high,
        priority: Priority.high,
        playSound: playSound,
        enableVibration: playSound,
      ),
    );

    try {
      final id = _nextId++;
      await _plugin.show(
        id: id,
        title: title,
        body: body,
        notificationDetails: details,
        payload: payload,
      );
      return true;
    } catch (e) {
      debugPrint('Notification show failed: $e');
      return false;
    }
  }

  Future<bool> showGeofenceAlert({
    required String reminderTitle,
    required String locationName,
    required bool isArrival,
    bool simulated = false,
    bool playSound = true,
  }) {
    final prefix = simulated ? '[Test Simulation] ' : '';
    final action = isArrival ? 'Arrived at' : 'Left';
    return showAlert(
      title: '$prefix$action $locationName',
      body: reminderTitle,
      playSound: playSound,
    );
  }

  Future<bool> showTestNotification({bool playSound = true}) {
    return showAlert(
      title: 'RemindMeThere Test Notification',
      body: 'Local notifications are working on this device.',
      playSound: playSound,
    );
  }
}
