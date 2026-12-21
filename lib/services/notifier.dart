import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Real phone notifications (they show in the Android notification bar),
/// e.g. "You received $25.00 from Vanna Chea".
class Notifier {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _ready = false;
  static int _nextId = 1;

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'payments', // channel id
      'Payments', // channel name shown in Android settings
      channelDescription: 'Money sent and received',
      importance: Importance.high,
      priority: Priority.high,
      color: Color(0xFF4FB8D6),
    ),
  );

  static Future<void> init() async {
    try {
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        ),
      );
      _ready = true;
    } catch (e) {
      debugPrint('Notifications not available: $e');
    }
  }

  /// Android 13+ asks the user "Allow notifications?" once.
  static Future<void> askPermission() async {
    try {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await android?.requestNotificationsPermission();
    } catch (e) {
      debugPrint('Permission request failed: $e');
    }
  }

  static Future<void> show(String title, String body) async {
    if (!_ready) return;
    try {
      await _plugin.show(
        id: _nextId++,
        title: title,
        body: body,
        notificationDetails: _details,
      );
    } catch (e) {
      debugPrint('Could not show notification: $e');
    }
  }
}
